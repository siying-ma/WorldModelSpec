"""Concurrent transport on the real review stage: sequential samples, one candidate, serialized
state, durable recovery and budget/stop gates. No provider call or Lean process is launched."""
import json
import threading
import unittest
from dataclasses import replace

from harness.phases import behaviour_review as br
from harness.store import jsonl, paths
from harness.store.budget import BudgetPaused
from scripts.tests.test_behaviour_review_stage import Base, node_rec, reload, rworld, script
from scripts.tests.test_spec_two_samples import spec_answer, two_samples


class ParallelReview(Base):
    def test_serial_and_parallel_send_identical_prompts_and_keep_identical_judgments(self):
        outcomes = []
        for workers in (1, 4):
            with rworld() as (run, ledger, fake, persist):
                run.opts = replace(run.opts, workers=workers)
                two_samples(fake)
                send, requests = fake.send, {}
                def capture(run, rendered, call_dir, label, **kw):
                    requests[(rendered.context['law'], label.rsplit('|', 1)[-1])] = rendered.prompt
                    return send(run, rendered, call_dir, label, **kw)
                fake.send = capture
                for law in ledger.entries:
                    script(fake, law, spec_answer(law), spec_answer(law))
                br.review_iteration(run, ledger, persist, [])
                rows = {law: br.own_status(run, ledger, law)['row'] for law in ledger.entries}
                outcomes.append((requests, {law: {k: row[k] for k in
                                 ('check_key', 'spec_input_key', 'disposition', 'findings', 'holes', 'samples')}
                                 for law, row in rows.items()}))
        # The candidate directories differ by launch, so compare sample identity and judgments,
        # not the physical location of the kept evidence.
        for _, rows in outcomes:
            for row in rows.values():
                row['samples'] = [{k: s[k] for k in ('sample', 'request_sha', 'answer_sha', 'disposition', 'findings', 'holes')}
                                  for s in row['samples']]
        self.assertEqual(outcomes[0], outcomes[1])

    def test_parallel_laws_keep_sequential_samples_candidate_paths_and_all_progress(self):
        with rworld() as (run, ledger, fake, persist):
            run.opts = replace(run.opts, workers=4)
            seen = two_samples(fake)
            barriers = [threading.Barrier(3), threading.Barrier(3)]
            send = fake.send
            samples, active = {}, set()
            send_lock = threading.Lock()

            def together(run, rendered, call_dir, label, **kw):
                law = rendered.context['law']
                with send_lock:
                    self.assertNotIn(law, active)
                    active.add(law)
                    sample = samples.get(law, 0)
                    samples[law] = sample + 1
                barriers[sample].wait(timeout=10)
                try:
                    return send(run, rendered, call_dir, label, **kw)
                finally:
                    with send_lock:
                        active.remove(law)

            prepare = fake.prepare
            def in_candidate(*args, **kw):
                self.assertIn('candidate', str(paths.LIBRARY))
                return prepare(*args, **kw)

            for law in ledger.entries:
                script(fake, law, spec_answer(law), spec_answer(law))
            fake.send, fake.prepare = together, in_candidate
            snapshots = []
            def save():
                persist()
                snapshots.append(jsonl.read_json(run.state_file, {})['review_states'])

            done = br.review_iteration(run, ledger, save, [])
            self.assertEqual(len(done['reviewed']), 3)
            self.assertEqual(len(fake.sends), 6)
            self.assertEqual(samples, {law: 2 for law in ledger.entries})
            fresh = reload(run, ledger)
            self.assertEqual(set(fresh.review_states), set(ledger.entries))
            for law in ledger.entries:
                row = br.own_status(fresh, ledger, law)['row']
                self.assertEqual([s['sample'] for s in row['samples']], [0, 1])
                self.assertEqual([sha for ident, sha in seen if ident == law], [None, row['answer_sha']])
            counts = [sum('last' in st for st in snap.values()) for snap in snapshots]
            self.assertEqual(counts, sorted(counts))
            self.assertEqual(br.integrity_defects(fresh), [])
            self.assertEqual(br.work(fresh, ledger)['review'], [])
            br.review_iteration(fresh, ledger, persist, [])
            self.assertEqual(len(fake.sends), 6)  # no repeated paid calls on resume

    def test_concurrency_follows_workers_and_serial_mode_stays_on_callers_thread(self):
        nodes = {f'TEST_PAR_{i}': node_rec(f'TEST_PAR_{i}') for i in range(1, 7)}
        for workers, peak in ((1, 1), (4, 4), (16, 6)):              # six laws: sixteen workers run all six
            with self.subTest(workers=workers), rworld(nodes) as (run, ledger, fake, persist):
                run.opts = replace(run.opts, workers=workers)
                barrier = threading.Barrier(peak) if workers > 1 else None
                lock = threading.Lock()
                send = fake.send
                state = {'active': 0, 'peak': 0, 'started': 0}
                caller = threading.get_ident()

                def measured(*args, **kw):
                    if workers == 1:
                        self.assertEqual(threading.get_ident(), caller)
                    with lock:
                        state['active'] += 1
                        state['started'] += 1
                        first_batch = state['started'] <= peak
                        state['peak'] = max(state['peak'], state['active'])
                    try:
                        if barrier and first_batch:
                            barrier.wait(timeout=10)
                        return send(*args, **kw)
                    finally:
                        with lock:
                            state['active'] -= 1

                fake.send = measured
                for law in ledger.entries:
                    script(fake, law, spec_answer(law))
                done = br.review_iteration(run, ledger, persist, [])
                self.assertEqual(len(done['reviewed']), 6)
                self.assertEqual(state['peak'], peak)

    def test_budget_pause_drains_started_calls_and_leaves_queued_laws_unsent(self):
        nodes = {f'TEST_PAR_{i}': node_rec(f'TEST_PAR_{i}') for i in range(1, 7)}
        with rworld(nodes) as (run, ledger, fake, persist):
            run.opts = replace(run.opts, workers=4)
            barrier = threading.Barrier(4)
            send = fake.send
            failing = sorted(ledger.entries)[0]
            for law in ledger.entries:
                script(fake, law, spec_answer(law))

            def limited(run, rendered, *args, **kw):
                barrier.wait(timeout=10)
                if rendered.context['law'] == failing:
                    raise BudgetPaused('test review budget exhausted')
                return send(run, rendered, *args, **kw)

            fake.send = limited
            with self.assertRaisesRegex(BudgetPaused, 'budget exhausted'):
                br.review_iteration(run, ledger, persist, [])
            ops = br.read_ops(run)
            self.assertEqual(len(ops), 4)
            self.assertFalse(any(o['state'] in br.UNRESOLVED for o in ops.values()))
            self.assertEqual(sum(o['state'] == 'answered' for o in ops.values()), 3)
            self.assertEqual(len(br.read_rows(br.evidence_file(run))), 3)
            self.assertEqual(br.integrity_defects(run), [])

    def test_pause_lets_inflight_first_samples_finish_without_charging_their_laws(self):
        nodes = {f'TEST_PAR_{i}': node_rec(f'TEST_PAR_{i}') for i in range(1, 5)}
        with rworld(nodes) as (run, ledger, fake, persist):
            run.opts = replace(run.opts, workers=4)
            two_samples(fake)
            barrier = threading.Barrier(4)
            paused = threading.Event()
            send = fake.send
            failing = sorted(ledger.entries)[0]
            for law in ledger.entries:
                script(fake, law, spec_answer(law), spec_answer(law))

            def limited(run, rendered, *args, **kw):
                law = rendered.context['law']
                if law == failing:
                    barrier.wait(timeout=10)
                    paused.set()
                    raise BudgetPaused('test review budget exhausted')
                if not paused.is_set():
                    barrier.wait(timeout=10)
                    paused.wait(timeout=10)
                return send(run, rendered, *args, **kw)

            fake.send = limited
            with self.assertRaisesRegex(BudgetPaused, 'budget exhausted'):
                br.review_iteration(run, ledger, persist, [])
            fresh = reload(run, ledger)
            self.assertEqual({law: int(st.get('infra_failures', 0)) for law, st in fresh.review_states.items()},
                             {law: 0 for law in fresh.review_states})
            ops = br.read_ops(fresh)
            self.assertFalse(any(o['state'] in br.UNRESOLVED for o in ops.values()))
            self.assertEqual(sum(o['state'] == 'answered' for o in ops.values()), 3)
            fake.send = send
            sent = len(fake.sends)
            br.review_iteration(fresh, ledger, persist, [])
            self.assertEqual(len(fake.sends) - sent, 5)   # the paused law's two samples and three second samples
            for law in ledger.entries:
                self.assertEqual([s['sample'] for s in br.own_status(fresh, ledger, law)['row']['samples']], [0, 1])

    def test_the_first_failure_escapes_not_a_later_laws_refusal(self):
        nodes = {f'TEST_PAR_{i}': node_rec(f'TEST_PAR_{i}') for i in range(1, 5)}
        with rworld(nodes) as (run, ledger, fake, persist):
            run.opts = replace(run.opts, workers=4)
            barrier = threading.Barrier(4)
            failed = threading.Event()
            send = fake.send
            two_samples(fake)
            first, last = sorted(ledger.entries)[0], sorted(ledger.entries)[-1]
            for law in ledger.entries:
                script(fake, law, spec_answer(law), spec_answer(law))

            def crash(run, rendered, *args, **kw):
                law = rendered.context['law']
                barrier.wait(timeout=10)
                if law == last:
                    failed.set()
                    raise KeyError('transport crashed')
                failed.wait(timeout=10)
                return send(run, rendered, *args, **kw)

            fake.send = crash
            with self.assertRaisesRegex(KeyError, 'transport crashed'):
                br.review_iteration(run, ledger, persist, [])
            self.assertNotEqual(first, last)


if __name__ == '__main__':
    unittest.main()
