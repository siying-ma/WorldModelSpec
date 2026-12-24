"""The gate: the only acceptance authority for a node, run by the harness itself."""
from __future__ import annotations
import functools
import hashlib
import json
import os
import re
import time
from contextlib import ExitStack, contextmanager, nullcontext
from contextvars import ContextVar
from typing import Callable
from dataclasses import dataclass, field
from pathlib import Path
from ..store import paths
from ..model import nodeid
from ..lean import lean, index_sync, relations
from ..model.blueprint import Node, EXCEPTION_KINDS, standard_scenarios, unless_case_checks, no_effect_checks, normalize_verdict, NARROWING_KINDS, CONCEPT_NARROWING_KINDS, ABSTRACTION
from ..model.reading import Reading
from . import reuse

VERDICTS = ["SCOPE_VIOLATION", "BUILD_FAIL", "UNSOUND", "CHECK_FAIL", "UNANCHORED_VARIABLE", "DECLARATION_MISMATCH",
            "SCOPE_NARROWED", "UNEXPRESSED", "UNCLAIMED_ATOM", "UNUSED_CLAIM", "BARE_LITERAL", "WITNESS_FAIL", "VACUOUS",
            "PARAM_MISMATCH", "GATE_TIMEOUT", "OK"]
#: Roles whose span decides when a rule applies: a coder may not narrow one (the rule would apply
#: where the law does not), and a plan may not carry one as a residue.
SCOPE_ROLES = {"trigger", "subject", "condition", "exception"}
#: Roles a narrowing may be declared on: the duty and its standards, which the plan carries by an
#: element or an operationalization.
NARROWABLE_ROLES = {"obligation", "standard"}
#: Not a verdict on the node: the toolchain did not run or was stopped (a missing `lake`, a build or a
#: harness stopped before evaluation, a failure located outside the candidate, a resource failure the
#: isolated run did not reproduce). The loop holds the node without counting an attempt and stops
#: after the iteration.
INFRA = "INFRA"
#: A verdict on the candidate's evaluation, not on its mapping: its harness ran out of time while
#: evaluating its witnesses or its adequacy check, the rows printed before the deadline deciding no
#: other verdict, or a resource failure or a panic (`extras["panic"]`) recurred in isolation. It never accepts and never counts an attempt: the loop gates the saved candidate again
#: once at the same deadline (codes the record again if its context changed) and then holds it for the
#: operator, and holds it at once after a panic (a Core defect), with the candidate, the gate harness
#: and its output kept in the task directory.
GATE_TIMEOUT = "GATE_TIMEOUT"
#: Keywords and attributes that make a declaration something other than a closed, total value.
#: Scanned in the code only (`lean.code_only`): a law's words in a header comment or in the
#: `standard` string of an operationalization are not Lean.
FORBIDDEN_TOKENS = ["sorry", "admit", "axiom", "unsafe", "partial", "opaque", "implemented_by", "extern", "native_decide", "panic!",
                    "#eval", "run_cmd", "initialize", "elab"]
STANDARD_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
ALLOWED_RULE_IMPORTS = {"TrafficSpec.Core.Language.Rule"}
ALLOWED_WITNESS_IMPORTS_EXTRA = {"TrafficSpec.Core.Evidence.Builders"}
GENERATED = {"library/TrafficSpec/Index.lean", "library/TrafficSpecWitness.lean"}   # written by index_sync, never by a session
#: Names a formula reads that no node claims: the clock, which every window over time reads and
#: no source can fail to observe.
FREE_USES = {"kin_time"}
#: The carrier reads the lane-first guard holds (`st.lane_enters`, `st.lane_direction`, and the
#: primitives that measure along `st.lane_direction`), each with the argument that is the carrier.
LANE_FIRST_READS = {"st_lane_enters": 0, "st_lane_direction": 0, "prim_region_offset_along": 2, "prim_region_gap_along": 2}
#: What the guard reads, the lane kind test and the occupancy: a record that claims a read above, or a
#: concept that makes one, may use them unclaimed. They are no claim of the record.
LANE_FIRST_GUARD_ATOMS = frozenset({"st_lane", "rel_occupies"})


def narrowing_key(n: dict) -> tuple[str, str, str]:
    """A narrowing by its span, kind and words, whitespace aside: two declarations of one reading are one."""
    return (" ".join(str(n.get("span", "")).split()), str(n.get("kind", "reading")), " ".join(str(n.get("why", "")).split()))

def reads_of_used(used: set[str], accepted_concepts: dict[str, dict] | None) -> set[str]:
    """Lean names a body reads through the primitives and accepted concepts it uses: a claim among
    them is used, although no leaf of the body names it."""
    from ..lean import surface
    prim = surface.primitive_reads()
    out: set[str] = set()
    for n in used:
        if n.startswith("prim_"):
            out.update(prim.get(n, []))
        elif n.startswith("drv_") and accepted_concepts:
            for cid, rec in accepted_concepts.items():
                if cid.replace(".", "_") == n:
                    out.update(a.replace(".", "_") for a in rec.get("reads", []))
    return out


def implied_uses(claimed: set[str], accepted_concepts: dict[str, dict] | None) -> frozenset[str]:
    """Names a body may use although its record does not claim them: the lane-first guard's atoms,
    where the record claims a carrier read the guard holds, itself or through a claimed concept."""
    reads = set(claimed) | reads_of_used(claimed, accepted_concepts)
    return LANE_FIRST_GUARD_ATOMS if reads & LANE_FIRST_READS.keys() else frozenset()


#: Directories the repository digest does not enter: version control, build outputs, caches, the
#: launcher's local logs (`.runtime`, kept out of git; nothing of the pipeline reads them), and the
#: per-iteration task directories (a running session writes its own stream there).
DIGEST_SKIP_DIRS = {".git", ".lake", "__pycache__", ".venv", "node_modules", ".mypy_cache", ".pytest_cache", ".runtime"}
#: Offline verification and archived scratch files are outside every coding session's jail.
DIGEST_SKIP_RESULTS_DIRS = {"_verify", "_discarded"}
#: Files the harness itself writes while sessions run, and operator logs: a run's ledgers and
#: records (saved after every transition, so a session coding beside another would otherwise see
#: them change), the review's append-only infrastructure log (written when a review call inside a
#: candidate could not run), and any log or pid file. The jail denies a session these paths already.
DIGEST_SKIP_RUN_FILES = {"ledger.jsonl", "concept_ledger.jsonl", "node_ledger.jsonl", "accepted_nodes.jsonl", "accepted_concepts.jsonl",
                         "state.json", "mapping.json", "summary.json", "AUTO_NOTES.md",
                         "rulings.jsonl", "recheck_answers.jsonl", "usage.jsonl", "reading.json", "definition_resolution.json",
                         "aggregate_selection.jsonl", "aggregate_certificates.jsonl", "aggregate_input_manifest.json", "TO_USER.md", "AGGREGATE_DOWNGRADES.md", "OBSERVABLE_READINGS.md",
                         "gaps_measured.jsonl", "candidate_journal.json", "coder_doubts.jsonl", "review_infra.jsonl"}
DIGEST_SKIP_SUFFIXES = (".log", ".pid", ".lock")


@dataclass
class Verdict:
    verdict: str
    details: list[str] = field(default_factory=list)
    extras: dict = field(default_factory=dict)    # what an OK carries back: residues the coder added

    def to_dict(self) -> dict:
        return {"verdict": self.verdict, "details": self.details, **({"extras": self.extras} if self.extras else {})}


def repo_digest(root: Path | None = None) -> dict[str, str]:
    """A digest of every file of the pipeline a session could touch, keyed by path relative to
    the pipeline root: the library, the harness, the prompts, the ontology, the corpus, the
    readings, the gap ledger, the run records. Build outputs, caches, version control and the
    per-iteration task directories are left out, and so are the harness's own files in the library
    (the owner's record and the inactive records, with their crash-safe writes' temporary files),
    by name: the owner rewrites them while sessions run, and no session may write them. The scope
    check compares two of these. Inside a candidate scope the root is the candidate's tree."""
    from ..store import owner
    scope = _CANDIDATE.get()
    root = (root or (scope.root if scope is not None else paths.REPO)).resolve()
    harness_own = {f"library/{n}" for n in owner.HARNESS_FILES}
    harness_tmp = tuple(f"library/.{n}.tmp-" for n in owner.HARNESS_FILES)
    out: dict[str, str] = {}
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = sorted(d for d in dirnames if d not in DIGEST_SKIP_DIRS and not d.startswith("iter-"))
        if Path(dirpath) == root / "results":
            dirnames[:] = [d for d in dirnames if d not in DIGEST_SKIP_RESULTS_DIRS]
        for f in filenames:
            p = Path(dirpath) / f
            rel = p.relative_to(root).as_posix()
            if rel in GENERATED or p.is_symlink() or f.endswith(DIGEST_SKIP_SUFFIXES) or rel in harness_own or rel.startswith(harness_tmp):
                continue
            if rel.startswith("results/") and rel.count("/") == 2 and (f in DIGEST_SKIP_RUN_FILES or (f.startswith(".") and ".tmp-" in f)):
                continue                                   # a harness file, or the temporary file of its crash-safe write
            try:
                out[rel] = hashlib.sha256(p.read_bytes()).hexdigest()
            except OSError:
                continue
    return out


def lib_rel(rel: str) -> str:
    """A path under the library, as the repository digest keys it."""
    return "library/" + rel


def task_registry(work: Path) -> tuple[list[str] | None, list[str] | None]:
    """The ids a gate run from this task directory registers: the accepted ones and the task's
    own (`registry.json`, written by the code phase), or everything on disk when absent."""
    f = work / "registry.json"
    if not f.exists():
        return None, None
    d = json.loads(f.read_text(encoding="utf-8"))
    return d.get("nodes"), d.get("concepts")


def task_keep(work: Path) -> set[str]:
    """Inactive records a gate run from this task directory registers all the same (`registry.json`,
    `keep`): a fenced record checked again, and what it calls."""
    f = work / "registry.json"
    return set(json.loads(f.read_text(encoding="utf-8")).get("keep", [])) if f.exists() else set()


def task_concurrent(work: Path) -> set[str]:
    """Files other tasks running beside this one own, or the loop writes for them, which this task's
    scope check does not count."""
    f = work / "concurrent.json"
    return set(json.loads(f.read_text(encoding="utf-8"))) if f.exists() else set()


@dataclass(frozen=True)
class CandidateScope:
    """The scope of a gate run inside a candidate transaction: `root` is the candidate's tree (its
    library at `root/library`), `write_set` every file the transaction declared it writes, keyed as
    the repository digest keys them."""
    root: Path
    write_set: frozenset


#: The candidate scope in force in this thread's context (`candidate_scope`).
_CANDIDATE: ContextVar[CandidateScope | None] = ContextVar("candidate_scope", default=None)


@contextmanager
def candidate_scope(scope: CandidateScope):
    """Gate inside a candidate for the duration: the scope check digests the candidate's tree and
    tolerates its declared write set, and nothing else. Set by the harness's own process only (a
    session cannot), in the calling thread's context: a gate of another candidate in another thread
    keeps its own."""
    token = _CANDIDATE.set(scope)
    try:
        yield
    finally:
        _CANDIDATE.reset(token)


#: The temporary file a coding session's Edit or Write tool writes beside its target and renames over
#: it: `<target>.tmp.<pid>.<suffix>`, the pid in decimal and the suffix six random bytes in lowercase
#: hex. The name says which file is being written, not who writes it.
ATOMIC_WRITE_SIBLING = re.compile(r"(?P<target>.+)\.tmp\.[1-9][0-9]*\.[0-9a-f]{12}")


def _atomic_write_target(rel: str) -> str | None:
    """The file `rel` is the atomic-write temporary file of, when its name has exactly that form."""
    m = ATOMIC_WRITE_SIBLING.fullmatch(rel)
    return m["target"] if m else None


def scope_stray(baseline: dict[str, str], own: set[str], work: Path) -> list[str]:
    """The files of the pipeline changed since `baseline` that are neither the task's `own` nor
    tolerated by its task directory (`task_concurrent`). Inside a candidate (`candidate_scope`) the
    files are the candidate's tree and the only ones that may change are its declared write set (a
    record's own files among them only when declared); a gate there whose library is not the
    candidate's is out of scope as a whole. A changed file that is the atomic-write temporary file
    (`ATOMIC_WRITE_SIBLING`) of a tolerated file in the same directory is tolerated with it: a session
    beside this task may be writing that file at the moment of the digest. A tolerated entry ending
    in `/` is a task directory another task writes beside this one: every file under it is
    tolerated. It tolerates no other file, and nothing is removed."""
    scope = _CANDIDATE.get()
    if scope is None:
        now = repo_digest()
        tolerated = own | task_concurrent(work)
    else:
        if paths.LIBRARY.resolve() != (scope.root / "library").resolve():
            return [f"the gate runs in the candidate scope of {scope.root}, but its library is {paths.LIBRARY}"]
        now = repo_digest(scope.root)
        tolerated = set(scope.write_set)
    changed = {p for p in (set(now) | set(baseline)) - GENERATED if now.get(p) != baseline.get(p)}
    dirs = tuple(t for t in tolerated if t.endswith("/"))
    return sorted(p for p in changed - tolerated if _atomic_write_target(p) not in tolerated and not p.startswith(dirs))


_OCC_DEFS = '''-- Variable connectivity: each atom, derived-concept or measure occurrence groups the variables it
-- relates (a comparison does not); `?v` marks a quantifier variable, `$` a composition or a
-- rule-set operator (its mapped variables, or its road user, are anchored by the rules it reads). A comparison with a literal zero ties nothing: a
-- measure compared with zero says that it is measured, not which entity it is measured of. An
-- identity (`same`) ties nothing where, counted from the quantifier of the inner of its variables
-- (from the rule's root for binders), it lies under an odd number of negations (`not`, and the
-- antecedent of `implies`): within that variable's scope it says the two are distinct, which
-- places neither. Every other operator keeps the parity of its operands. `n` is the parity from
-- the root, `ρ` the parity at each enclosing quantifier, innermost first.
def argVars (as : List TrafficSpec.Arg) : List String := as.filterMap fun a => match a with | .var v => some v | _ => none
def isZeroLit : TrafficSpec.Term → Bool
  | .lit q _ => TrafficSpec.Q.isZero q
  | _ => false
mutual
partial def occTn (n : Bool) (ρ : List (String × Bool)) : TrafficSpec.Term → List (List String)
  | .measure _ as => [argVars as]
  | .quantity _ as ps => argVars as :: ps.flatMap (occTn n ρ)
  | .distanceWhile s φ => [s] :: occFn n ρ φ
  | .sinceRise φ => occFn n ρ φ
  | .headingSince s g φ => [s] :: (occTn n ρ g ++ occFn n ρ φ)
  | .aggregate _ v φ t => ["?" ++ v] :: (occFn n ((v, n) :: ρ) φ ++ occTn n ((v, n) :: ρ) t)
  | .add a b | .sub a b | .mul a b | .div a b => occTn n ρ a ++ occTn n ρ b
  | .neg a | .abs a => occTn n ρ a
  | .cond φ a b => occFn n ρ φ ++ occTn n ρ a ++ occTn n ρ b
  | _ => []
partial def occFn (n : Bool) (ρ : List (String × Bool)) : TrafficSpec.Formula → List (List String)
  | .atom _ as ps => argVars as :: ps.flatMap (occTn n ρ)
  | .same a b =>
    let vs := argVars [a, b]
    if n != ((ρ.find? fun q => vs.contains q.1).map (·.2)).getD false then [] else [vs]
  | .cmp l _ r =>                        -- a comparison relates magnitudes, not entities: no tie
    if isZeroLit l || isZeroLit r then (occTn n ρ l ++ occTn n ρ r).flatMap (·.map fun v => [v]) else occTn n ρ l ++ occTn n ρ r
  | .derived _ as ps => argVars as :: ps.flatMap (occTn n ρ)
  | .rule _ m | .ruleApplies _ m | .ruleCase _ _ m => [("$" :: m.map (·.2))]
  | .requiredBy _ w | .lawful _ w => [["$", w]]
  | .not φ => occFn (!n) ρ φ
  | .implies φ ψ => occFn (!n) ρ φ ++ occFn n ρ ψ
  | .always φ | .eventually φ => occFn n ρ φ
  | .and φ ψ | .or φ ψ | .until φ ψ | .since φ ψ => occFn n ρ φ ++ occFn n ρ ψ
  | .holdsFor _ d s φ | .within _ d s φ | .onceWithin _ d s φ | .countWithin _ d s φ _ _ => [s] :: (occTn n ρ d ++ occFn n ρ φ)
  | .untilWithin _ d s φ ψ => [s] :: (occTn n ρ d ++ occFn n ρ φ ++ occFn n ρ ψ)
  | .atLast _ d s ψ φ => [s] :: (occTn n ρ d ++ occFn n ρ ψ ++ occFn n ρ φ)
  | .count e s _ _ => occFn n ρ e ++ occFn n ρ s
  | .durationWithin w g φ _ b => occTn n ρ w ++ occTn n ρ g ++ occFn n ρ φ ++ occTn n ρ b
  | .rises φ => occFn n ρ φ
  | .definedWhen p φ => occFn n ρ p ++ occFn n ρ φ
  | .existsRegion _ v φ | .forallRegion _ v φ | .existsDevice _ v φ | .forallDevice _ v φ
  | .existsUser v φ | .forallUser v φ => ["?" ++ v] :: occFn n ((v, n) :: ρ) φ
  | _ => []
end
def occF : TrafficSpec.Formula → List (List String) := occFn false []
-- The groups the anchoring check reads, each with the formula it belongs to (`class <binder>`,
-- `applicability`, `obligation`, `case <name> when`, `case <name> shown`): each formula is
-- anchored on its own, so a relation of one formula anchors no variable of another.
def occRows (r : TrafficSpec.Rule) : List (List String × String) :=
  r.binders.flatMap (fun b => (occF b.cls).map (·, "class " ++ b.name)) ++ (occF r.applicability).map (·, "applicability") ++
  (occF r.obligation).map (·, "obligation") ++
  r.cases.flatMap fun c => (occF c.when).map (·, "case " ++ c.name ++ " when") ++ (occF c.shown).map (·, "case " ++ c.name ++ " shown")
'''


#: The suspension controls of a case on a span an `unless` composition scopes (`unlessControls`).
_UNLESS_DEFS = """namespace TrafficSpec
/-- Per observation of witness `sc` within its window: the value of `target` and of case `k` of the
    witness's rule, on the admitted trace and the grounding of the witness, with `rules`. -/
def unlessRows (rules : List Rule) (sc : Scenario) (concepts : List Concept) (k : Nat) (target : Formula) :
    Option (List (Tri × Tri)) :=
  let rules := rules.map (Concept.expandRule concepts)
  match rules.find? (·.id == sc.rule), Grounding.Setup.admit rules (maskTrace sc.manifest sc.trace) sc.reading sc.manifest.reidGap with
  | some r, .ok S0 =>
    (r.cases[k]?).map fun c =>
      let S := S0.withSets (some (sc.setMembers.map (Concept.expandRule concepts))) []
      let g : Grounding.Grounding := ⟨sc.grounding.map (fun (n, t) => (n, Grounding.canon S.cm t)), sc.regions⟩
      let ctx := S.ctx g.binding
      let cv := (RuleSet.caseRule r c).engagedAll ctx
      let tv := Rule.evalRuleFormula ctx target
      let vs := (Grounding.evaluate S r g).verdicts
      (List.range vs.size).filterMap fun i =>
        match vs[i]?, cv[i]?, tv[i]? with
        | some (t, _), some x, some y =>
          let inWin := match sc.window with | some (lo, hi) => lo ≤ t && t ≤ hi | none => true
          if inWin then some (y.v, x.v) else none
        | _, _, _ => none
  | _, _ => none

/-- The suspension controls of case `k` on witness `sc`, for an `unless` composition of rule `rid`
    with the record's map `m` (and the case `rc` of it the composition names): the composed reading,
    evaluated with the library's rules on the bindings the map gives, holds at some observation
    (else the suspension is not verified); at every such observation the case does not hold with
    the library's rules, and holds with the composed rule's applicability replaced by `.ff` on the
    same trace. Controls on one witness, not a proof. -/
def unlessControls (rules : List Rule) (sc : Scenario) (concepts : List Concept) (k : Nat)
    (rid : String) (m : List (String × String)) (rc : Option String) : List String :=
  let target : Formula := match rc with | some n => .ruleCase rid n m | none => .ruleApplies rid m
  let off := rules.map fun x => if x.id == rid then { x with applicability := .ff } else x
  match unlessRows rules sc concepts k target, unlessRows off sc concepts k target with
  | some on, some without =>
    let rows := (on.zip without).filter fun ((y, _), _) => y == .t
    if rows.isEmpty then
      [s!"not verified: `{rid}` applies at no observation of {sc.name} to the road users the composition maps; the witness must make it apply"]
    else
      (if rows.all (fun ((_, x), _) => x == .f) then []
       else [s!"in {sc.name} the case holds, or is unknown, where `{rid}` applies: its `when` does not carry the suspension"]) ++
      (if rows.all (fun (_, (_, x)) => x == .t) then []
       else [s!"in {sc.name}, with the applicability of `{rid}` removed, the case does not hold where `{rid}` applied: the witness does not show that the suspension alone removes it"])
  | _, _ => [s!"not verified: {sc.name} is not evaluated (its rule, its case or its trace)"]

/-- The binders of rule `rid` in `rules` that map `m` leaves out, in the rule's order. -/
def noEffectFree (rules : List Rule) (rid : String) (m : List (String × String)) : List String :=
  match rules.find? (·.id == rid) with
  | some t => (t.binders.map (·.name)).filter fun b => !(m.any (·.1 == b))
  | none => []

/-- Rule `rid` read with map `m` (its binder ↦ a variable of the reader), each of its binders `free`
    the map leaves out bound to a road user of the scene other than those the map binds and those
    bound before it: with `applies`, that it applies for some such road user; else that it is
    complied with (not engaged counts as complied with) for every such road user, false where one
    violates it and unknown where none does and one is unknown. -/
def noEffectRead (applies : Bool) (rid : String) (m : List (String × String)) (free : List String) : Formula :=
  go 1 m free
where
  go (k : Nat) (done : List (String × String)) : List String → Formula
    | [] => if applies then .ruleApplies rid done else .rule rid done
    | b :: rest =>
      let v := s!"#ne{k}"
      let distinct : Formula := (done.map (·.2)).foldr (fun u acc => .and (.not (.same (.var v) (.var u))) acc) .tt
      let inner := go (k + 1) (done ++ [(b, v)]) rest
      if applies then .existsUser v (.and distinct inner) else .forallUser v (.implies distinct inner)

/-- Per observation of witness `sc` within its window, for the rule `rid` read with map `m` on the
    witness's grounding (its binders the map leaves out read by `noEffectRead`): whether it applies,
    whether it is complied with, and whether the witness's rule is engaged; with `rules`. -/
def noEffectRows (rules : List Rule) (sc : Scenario) (concepts : List Concept) (rid : String) (m : List (String × String)) :
    Option (List (Tri × Tri × Tri)) :=
  let rules := rules.map (Concept.expandRule concepts)
  match rules.find? (·.id == sc.rule), Grounding.Setup.admit rules (maskTrace sc.manifest sc.trace) sc.reading sc.manifest.reidGap with
  | some r, .ok S0 =>
    let S := S0.withSets (some (sc.setMembers.map (Concept.expandRule concepts))) []
    let g : Grounding.Grounding := ⟨sc.grounding.map (fun (n, t) => (n, Grounding.canon S.cm t)), sc.regions⟩
    let ctx := S.ctx g.binding
    let ev := r.engagedAll ctx
    let free := noEffectFree rules rid m
    let ta := Rule.evalRuleFormula ctx (noEffectRead true rid m free)
    let tc := Rule.evalRuleFormula ctx (noEffectRead false rid m free)
    let vs := (Grounding.evaluate S r g).verdicts
    some ((List.range vs.size).filterMap fun i =>
      match vs[i]?, ta[i]?, tc[i]?, ev[i]? with
      | some (t, _), some a, some c, some e =>
        let inWin := match sc.window with | some (lo, hi) => lo ≤ t && t ≤ hi | none => true
        if inWin then some (a.v, c.v, e.v) else none
      | _, _, _, _ => none)
  | _, _ => none

/-- The controls of a `no_effect` entry naming rule `rid` with the record's map `m`, on its two
    witnesses `a` and `b`. A binder of `rid` the map leaves out is any road user of the scene other
    than those the map binds and those its other unmapped binders bind: the rule applies where it
    applies for some such road user, is complied with where it is complied with for every one, and
    is violated where it is violated for one; a failed control names those binders so.
    Disjoint (`cumulative` false): on `a` the rule applies at some observation and the witness's rule
    is engaged at none; on `b` the witness's rule is engaged at some observation and the rule applies
    at none. Cumulative: on `a` the rule applies at some observation and is complied with at every
    one; on `b` it applies and is violated at some observation; the witness's rule is engaged at
    some observation of `a` or `b`. Controls of the stated reason on two witnesses, not a proof that
    the rule has no effect. -/
def noEffectControls (rules : List Rule) (a b : Scenario) (concepts : List Concept) (cumulative : Bool)
    (rid : String) (m : List (String × String)) : List String :=
  let free := noEffectFree rules rid m
  let names := ", ".intercalate (free.map fun x => s!"`{x}`") ++ s!" of `{rid}`"
  let andSome := if free.isEmpty then "" else s!" and some other road user as {names}"
  let forSome := if free.isEmpty then "" else s!" for some other road user as {names}"
  let forEvery := if free.isEmpty then "" else s!" for every other road user as {names}"
  match noEffectRows rules a concepts rid m, noEffectRows rules b concepts rid m with
  | some ra, some rb =>
    if cumulative then
      (if ra.any (fun (x, _, _) => x == .t) && ra.all (fun (_, c, _) => c == .t) then []
       else [s!"in {a.name} `{rid}` does not apply to the road users the entry maps{andSome}, or is not complied with{forEvery} (or is unknown) at some observation"]) ++
      (if rb.any (fun (x, c, _) => x == .t && c == .f) then []
       else [s!"in {b.name} `{rid}` is violated{forSome} at no observation at which it applies to the road users the entry maps"]) ++
      (if (ra ++ rb).any (fun (_, _, e) => e == .t) then []
       else [s!"this rule applies at no observation of {a.name} or {b.name}: its situation never meets that of `{rid}` there, which is the disjoint reason"])
    else
      (if ra.any (fun (x, _, _) => x == .t) then []
       else [s!"in {a.name} `{rid}` applies at no observation to the road users the entry maps{andSome}"]) ++
      (if ra.all (fun (_, _, e) => e == .f) then []
       else [s!"in {a.name} this rule applies, or is unknown, at some observation: the witness does not show the situation of `{rid}` without this rule's"]) ++
      (if rb.any (fun (_, _, e) => e == .t) then []
       else [s!"in {b.name} this rule applies at no observation"]) ++
      (if rb.all (fun (x, _, _) => x == .f) then []
       else [s!"in {b.name} `{rid}` applies, or is unknown, at some observation to the road users the entry maps{andSome}: the witness does not show this rule's situation without its"])
  | _, _ => [s!"not verified: {a.name} or {b.name} is not evaluated (its rule or its trace)"]

/-- Witness `sc` run with its rule-set operators ranging over `lib` instead of its own members: the
    decided tag Core's `Scenario.run` confirms there, else `unknown` with the error of the run that
    expected the witness's own tag. -/
def realSetRun (rules lib : List Rule) (sc : Scenario) (concepts : List Concept) : String × String :=
  let real : Scenario := { sc with setMembers := lib }
  let holds := fun (x : Verdict) => match ({ real with expected := x } : Scenario).run rules concepts with
    | .ok _ => true
    | .error _ => false
  match real.run rules concepts with
  | .ok v => (v.tag, "")
  | .error e =>
    match [Verdict.compliant, .violated, .notApplicable].find? holds with
    | some x => (x.tag, "")
    | none => ("unknown", (e.replace "\\t" " ").replace "\\n" " ")
end TrafficSpec
"""

#: The phases of a gate harness, one program: run with no argument it prints everything up to
#: and including the witnesses and ends with `DONE_WITNESSES`; run with `adequacy` it prints the
#: adequacy check (`ADEQ_SIZE` per rule it checks: its leaves and the witnesses expecting a decided
#: verdict; `TIME adequacy_start`, ms after `main` began; `ADEQ` rows; `TIME adequacy`) and ends
#: with `DONE`. A node's harness has a third phase, `realset`, the report-only run of its witnesses
#: with its rule-set operators ranging over the run's library (`REALSET` rows; `TIME realset`),
#: ending with `DONE_REALSET`. The gate runs each phase only when its checks of the ones before
#: reject nothing. A node's harness has a fourth phase, `library`, run in place of the witness and
#: adequacy phases when only the run's library changed since they passed (`library_recheck`): the
#: static check whose clauses read every registered rule (`CHECK` rows), each witness with its
#: expected tag (`EXPECT` rows) and each rule its own set members compose that is neither one of
#: them nor in the rule's closure (`SETREF` rows), ending with `DONE_LIBRARY`. Every `TIME`,
#: `SCEN`, `ADEQ` and `REALSET` row is flushed as it is printed, so a run stopped at the deadline
#: keeps the rows before it.
def _phases(*extra: str) -> str:
    """The head of a harness's `main`: the phases it accepts (`adequacy` and `extra`), the output
    handle and the time `main` began."""
    allowed = " && ".join(f'args != ["{p}"]' for p in ("adequacy", *extra))
    return f"""  if !args.isEmpty && {allowed} then throw (IO.userError s!"unknown phase {{args}}")
  let out ← IO.getStdout
  let tMain ← IO.monoMsNow"""
#: The line that ends each phase's output.
PHASE_END = {"witnesses": "DONE_WITNESSES", "adequacy": "DONE", "realset": "DONE_REALSET", "library": "DONE_LIBRARY"}
#: Phases whose rows are reported and judge nothing: their run is read as far as it got, never
#: reproduced in isolation, and nothing it gives becomes the gate's verdict.
REPORT_PHASES = {"realset"}
#: The deadline of a gate's judged evaluation, in seconds: the witness phase's run has it whole, the
#: adequacy phase's run what the witness phase left of it; the library phase's run has it whole.
GATE_DEADLINE = 1800.0
#: The deadline of the report-only real-library phase, in seconds, apart from `GATE_DEADLINE`: the
#: witnesses it has not finished by then are reported as not finished, never as passed.
REAL_SET_DEADLINE = 300.0


def _unless_lean(checks: list[dict]) -> str:
    """The suspension checks (`unless_case_checks`) as a Lean list literal."""
    q = lambda x: json.dumps(str(x), ensure_ascii=True)
    return "[" + ", ".join(f"({q(u['witness'])}, {q(u['case'])}, {q(u['rule'])}, [{', '.join(f'({q(k)}, {q(v)})' for k, v in u['map'].items())}], "
                           + (f"some {q(u['rule_case'])}" if u.get("rule_case") else "none") + ")" for u in checks) + "]"


def _no_effect_lean(checks: list[dict]) -> str:
    """The witness pairs of the `no_effect` entries (`no_effect_checks`) as a Lean list literal."""
    q = lambda x: json.dumps(str(x), ensure_ascii=True)
    return "[" + ", ".join(f"({q(u['n'])}, {q(u['witnesses'][0])}, {q(u['witnesses'][1])}, {'true' if u['reason'] == 'cumulative' else 'false'}, "
                           f"{q(u['rule'])}, [{', '.join(f'({q(k)}, {q(v)})' for k, v in u['map'].items())}])" for u in checks) + "]"


def _harness_head(registry: tuple[str, str], modules: tuple[str, str], axioms: tuple[str, ...], defs: tuple[str, ...],
                  phases: tuple[str, ...]) -> str:
    """The head of a gate harness, up to the phases `main` accepts: `registry` (its own registry,
    `index_sync.registry_source`, so the evaluation reads no generated file another gate may be
    rewriting), the evidence and runtime imports, the candidate's two `modules`, the `#print axioms`
    of each declaration in `axioms`, the variable-connectivity definitions, `defs`, the relation and
    witness-run definitions, and `main`'s head over the `phases` besides `adequacy` (`_phases`)."""
    imports, reg_defs = registry
    return (f"{imports}import TrafficSpec.Core.Evidence.Adequacy\nimport TrafficSpec.Core.Runtime.Decode\n"
            "import TrafficSpec.Core.Language.Export\nimport TrafficSpec.Core.Evidence.TraceLint\n"
            + "".join(f"import {m}\n" for m in modules) + f"{reg_defs}open TrafficSpec Lean\n"
            + "".join(f"#print axioms {a}\n" for a in axioms)
            + "".join(f"{d}\n" for d in (_OCC_DEFS, *defs, relations.lean_defs(), index_sync.WITNESS_RUN_DEFS))
            + f"def main (args : List String) : IO Unit := do\n{_phases(*phases)}\n")


def _read_reading(reading_json_path: Path) -> str:
    """The harness lines that read the run's reading into `ρ`; a reading that does not decode is
    reported (`READING_DECODE`) and read as empty."""
    return f'''  let text ← IO.FS.readFile {json.dumps(str(reading_json_path.resolve()))}
  let ρ ← match Decode.parse Decode.reading text with
    | .ok v => pure v
    | .error e => do IO.println s!"READING_DECODE\\t{{e}}"; pure ({{}} : Reading)'''


def _harness_source(node_id: str, reading_json_path: Path, registry: tuple[str, str], unless: list[dict] | None = None,
                    no_effect: list[dict] | None = None) -> str:
    """The node's gate harness; `registry` is its own registry (`index_sync.registry_source`), so the
    evaluation reads no generated file another gate may be rewriting."""
    rns, wns = nodeid.rule_namespace(node_id), nodeid.witness_namespace(node_id)
    head = _harness_head(registry, (nodeid.rule_module(node_id), nodeid.witness_module(node_id)), (f"{rns}.rule", f"{wns}.scenarios"),
                         (_UNLESS_DEFS,), ("realset", "library"))
    return head + f'''  let r := {rns}.rule
  let scs := {wns}.scenarios
  let rules := (allRules.filter (·.id != r.id)) ++ [r]
{_read_reading(reading_json_path)}
  let scs' := scs.map fun sc => {{ sc with reading := ρ }}
  if args == ["adequacy"] then
    IO.println s!"ADEQ_SIZE\\t{{r.id}}\\t{{r.applicability.leafCount + r.obligation.leafCount}}\\t{{(scs'.filter (·.expected.tag != "unknown")).length}}"
    let tAdq ← IO.monoMsNow
    IO.println s!"TIME\\tadequacy_start\\t{{tAdq - tMain}}"
    out.flush
    for u in Adequacy.unexercised rules r scs' allConcepts do IO.println s!"ADEQ\\t{{u}}"; out.flush
    IO.println s!"TIME\\tadequacy\\t{{(← IO.monoMsNow) - tAdq}}"
    out.flush
    IO.println "DONE"
    return
  if args == ["realset"] then
    let tReal ← IO.monoMsNow
    if !(r.formulas.flatMap Formula.ruleSets).isEmpty then
      let lib := rules.filter (·.id != r.id)
      for sc in scs' do
        if sc.expected.tag != "unknown" then
          let (got, why) := realSetRun rules lib sc allConcepts
          IO.println s!"REALSET\\t{{sc.name}}\\t{{sc.expected.tag}}\\t{{got}}\\t{{why}}"
          out.flush
    IO.println s!"TIME\\trealset\\t{{(← IO.monoMsNow) - tReal}}"
    out.flush
    IO.println "DONE_REALSET"
    return
  if args == ["library"] then
    let tLib ← IO.monoMsNow
    for e in Rule.check (rules.map (Concept.expandRule allConcepts)) (Concept.expandRule allConcepts r) do IO.println s!"CHECK\\t{{e}}"
    let closure := (Rule.closure rules r).map (·.id)
    for sc in scs' do
      IO.println s!"EXPECT\\t{{sc.name}}\\t{{sc.expected.tag}}"
      let mine := sc.setMembers.map (·.id)
      for x in (sc.setMembers.flatMap Rule.composes).eraseDups do
        if !mine.contains x && !closure.contains x then IO.println s!"SETREF\\t{{sc.name}}\\t{{x}}"
    IO.println s!"TIME\\tlibrary\\t{{(← IO.monoMsNow) - tLib}}"
    out.flush
    IO.println "DONE_LIBRARY"
    return
  let decl := Json.mkObj [
    ("id", r.id), ("laws", Json.arr (r.laws.map Json.str).toArray),
    ("binders", Json.arr (r.binders.map fun b => Json.str b.name).toArray),
    ("assumptions", Json.arr (r.assumptions.map Json.str).toArray),
    ("intentions", Json.arr (r.intentions.map Json.str).toArray),
    ("facts", Json.arr (r.facts.map Json.str).toArray),
    ("operationalizations", Json.arr (r.operationalizations.map fun o => Json.mkObj [("standard", o.standard), ("concepts", Json.arr (o.concepts.map Json.str).toArray), ("params", Json.arr (o.params.map Json.str).toArray), ("surrogate", o.surrogate)]).toArray),
    ("residues", Json.arr (r.residues.map Json.str).toArray),
    ("narrowings", Json.arr (r.narrowings.map fun n => Json.mkObj [("span", n.span), ("why", n.why), ("kind", n.kind)]).toArray), ("surrogate", r.surrogate),
    ("abstractions", Json.arr (r.abstractions.map Json.str).toArray),
    ("cases", Json.arr (r.cases.map fun c => Json.mkObj [("name", c.name), ("kind", c.kind.toJson)]).toArray), ("permission", r.permission),
    ("purposes", Json.arr (r.purposes.map fun p => Json.str p.toString).toArray),
    ("rule_sets", Json.arr ((r.formulas.flatMap Formula.ruleSets).filterMap RuleSet.idOf |>.eraseDups.map Json.str).toArray)]
  IO.println s!"DECL\\t{{decl.compress}}"
  IO.println s!"RULEJSON\\t{{(Rule.toJson r).compress}}"
  IO.println s!"RULEXJSON\\t{{(Rule.toJson (Concept.expandRule allConcepts r)).compress}}"
  for ((n, i), ks) in TraceLint.regionArgKinds do
    if let some ks := ks then IO.println s!"REGIONKINDS\\t{{n}}\\t{{i}}\\t{{String.intercalate "," (ks.map (·.toString))}}"
  out.flush
  IO.println s!"ATOMS\\t{{String.intercalate "," r.atoms}}"
  IO.println s!"COMPOSES\\t{{String.intercalate "," r.composes}}"
  IO.println s!"AGGREGATES\\t{{String.intercalate "\\t" (Concept.ruleAggregateIds allConcepts r)}}"
  for sc in scs do IO.println s!"MANIFEST\\t{{sc.name}}\\t{{String.intercalate "," sc.manifest.absentIds}}"
  let tOcc ← IO.monoMsNow
  for (g, k) in occRows r do
    IO.println s!"OCC\\t{{String.intercalate "," g}}\\t{{k}}"
  for (q, u) in r.formulas.flatMap Formula.literals do IO.println s!"LITERAL\\t{{q.num}}/{{q.den}}\\t{{repr u}}"
  IO.println s!"TIME\\toccurrences\\t{{(← IO.monoMsNow) - tOcc}}"
  out.flush
  let tChk ← IO.monoMsNow
  let rulesX := rules.map (Concept.expandRule allConcepts)
  for e in Rule.check rulesX (Concept.expandRule allConcepts r) do IO.println s!"CHECK\\t{{e}}"
  for e in Concept.ruleCallDefects allConcepts r do IO.println s!"CHECK\\t{{e}}"
  for e in Rule.checkReading rules r ρ allConcepts do IO.println s!"READING\\t{{e}}"
  for e in DimCheck.rule (DimCheck.envOf ρ allConcepts) r do IO.println s!"DIM\\t{{e.tag}}\\t{{e.render}}"
  IO.println s!"TIME\\tchecks\\t{{(← IO.monoMsNow) - tChk}}"
  out.flush
  let tLint ← IO.monoMsNow
  for sc in scs do
    let τ := TraceLint.completeOccupancy sc.trace
    for e in TraceLint.checkTrace τ do IO.println s!"REF\\t{{sc.name}}\\t{{e}}"
    RelCheck.run sc.name τ
    if let some (a, b) := sc.window then
      if !(sc.trace.any fun s => decide (a ≤ s.t) && decide (s.t ≤ b)) then IO.println s!"NOWINDOW\\t{{sc.name}}"
  IO.println s!"TIME\\tlint\\t{{(← IO.monoMsNow) - tLint}}"
  out.flush
  let tWit ← IO.monoMsNow
  for sc in scs' do
    let tSc ← IO.monoMsNow
    match witnessRun rules sc allConcepts with
    | .ok v => IO.println s!"SCEN\\t{{sc.name}}\\t{{sc.expected.tag}}\\t{{v.tag}}\\tok"
    | .error e => IO.println s!"SCEN\\t{{sc.name}}\\t{{sc.expected.tag}}\\t?\\t{{e}}"
    out.flush
    IO.println s!"TIME\\tscenario:{{sc.name}}\\t{{(← IO.monoMsNow) - tSc}}"
    out.flush
  for sc in scs' do
    for k in List.range r.cases.length do
      let (defects, controls) := Scenario.caseControls rules sc allConcepts k
      for d in defects do IO.println s!"CASEDEFECT\\t{{k}}\\t{{d}}"
      for c in controls do IO.println s!"CASE\\t{{sc.name}}\\t{{k}}\\t{{c}}"
  let byName := fun (n : String) => scs'.find? (·.name == n)
  for (c, k) in r.cases.zipIdx do
    if c.kind == .requires .halt then
      let (h, d, w) := Scenario.stopNames c
      match byName h, byName d, byName w with
      | some a, some b, some e =>
        for x in Scenario.stopControls rules a b e allConcepts k do IO.println s!"PAIRDEFECT\\tcase {{c.name}}\\t{{x}}"
      | _, _, _ => IO.println s!"PAIRDEFECT\\tcase {{c.name}}\\tthe witnesses {{h}}, {{d}} and {{w}} are not all written"
  for p in r.purposes.eraseDups do
    let (a, b) := Scenario.purposeNames p
    match byName a, byName b with
    | some x, some y =>
      for e in Scenario.purposeControls rules x y allConcepts p do IO.println s!"PAIRDEFECT\\tpurpose {{p}}\\t{{e}}"
    | _, _ => IO.println s!"PAIRDEFECT\\tpurpose {{p}}\\tthe witnesses {{a}} and {{b}} are not both written"
  let unlessChecks : List (String × String × String × List (String × String) × Option String) := {_unless_lean(unless or [])}
  for (w, cn, rid, m, rc) in unlessChecks do
    match (r.cases.zipIdx.find? (·.1.name == cn)).map (·.2) with
    | none => pure ()
    | some k =>
      match byName w with
      | some sc => for e in unlessControls rules sc allConcepts k rid m rc do IO.println s!"PAIRDEFECT\\tunless {{cn}}\\t{{e}}"
      | none => IO.println s!"PAIRDEFECT\\tunless {{cn}}\\tnot verified: the witness {{w}}, on which `{{rid}}` applies, is not written"
  let noEffectChecks : List (String × String × String × Bool × String × List (String × String)) := {_no_effect_lean(no_effect or [])}
  for (n, wa, wb, cum, rid, m) in noEffectChecks do
    match byName wa, byName wb with
    | some a, some b =>
      for e in noEffectControls rules a b allConcepts cum rid m do IO.println s!"PAIRDEFECT\\tno_effect {{n}}\\t{{e}}"
      IO.println s!"NOEFFECT\\t{{n}}\\t{{rid}}\\t{{wa}}\\t{{wb}}"
    | _, _ => IO.println s!"PAIRDEFECT\\tno_effect {{n}}\\tthe witnesses {{wa}} and {{wb}} are not both written"
  IO.println s!"TIME\\twitnesses\\t{{(← IO.monoMsNow) - tWit}}"
  out.flush
  IO.println "DONE_WITNESSES"
'''


#: Signals that end a toolchain run for a reason the run itself may cause (memory, stack, a fault):
#: unresolved until reproduced in isolation.
RESOURCE_SIGNALS = {6: "SIGABRT", 7: "SIGBUS", 9: "SIGKILL", 11: "SIGSEGV"}
#: Signals that stop a run deliberately: never the candidate's.
STOP_SIGNALS = {1: "SIGHUP", 2: "SIGINT", 15: "SIGTERM"}
GENERATED_LIB = {"TrafficSpec/Index.lean", "TrafficSpecWitness.lean"}


def _record(work: Path, phase: str, code: int, out: str, seconds: float | None = None) -> dict:
    """One toolchain run of the gate, appended to the task's `toolchain.jsonl`: the phase, the exit
    code and signal, the origin of a stop (the gate's own deadline, the run's stop event, a stopping
    signal, a resource failure), any panic, the first lines it printed, and its wall time."""
    from ..store import owner
    sig = -code if code < 0 else None
    stop = ("deadline" if lean.timed_out(out) else "run_stop" if owner.STOP.is_set()
            else "stop_signal" if sig in STOP_SIGNALS else "resource" if sig in RESOURCE_SIGNALS or lean.STACK_OVERFLOW.search(out) else None)
    row = {"phase": phase, "exit": code, "signal": sig, "stop": stop, "panic": lean.panicked(out), "head": out.splitlines()[:3],
           "seconds": None if seconds is None else round(seconds, 3)}
    with open(work / "toolchain.jsonl", "a", encoding="utf-8") as f:
        f.write(json.dumps(row, ensure_ascii=False) + "\n")
    return row


@contextmanager
def _timed(work: Path, phase: str, lock):
    """`lock` (the library lock, `lock`, or the evaluation lock, `evaluation_lock`), with a row of
    that phase appended to the task's `toolchain.jsonl` once it is released: how long it was waited
    for and how long it was held."""
    asked = time.monotonic()
    with lock:
        got = time.monotonic()
        try:
            yield
        finally:
            held = time.monotonic() - got
            with open(work / "toolchain.jsonl", "a", encoding="utf-8") as f:
                f.write(json.dumps({"phase": phase, "wait": round(got - asked, 3), "held": round(held, 3)}) + "\n")


def _located(out: str, own: set[str], namespaces: tuple[str, ...], generated: dict[str, Path]) -> tuple[list[str], list[str], list[str]]:
    """The located errors of a failed build or harness: (in the candidate's own files, on a line of a
    generated file that names the candidate — its interface —, elsewhere)."""
    lib = paths.LIBRARY.resolve()
    mine, iface, other = [], [], []
    for f, line, msg in lean.error_sites(out):
        rel = f
        while rel.startswith("./"):
            rel = rel[2:]
        if Path(rel).is_absolute() and Path(rel).is_relative_to(lib):
            rel = Path(rel).relative_to(lib).as_posix()
        where = f"{rel}:{line}: {msg}"
        if rel in own:
            mine.append(where); continue
        src = generated.get(rel) or generated.get(f)
        try:
            text = src.read_text(encoding="utf-8").splitlines()[line - 1] if src else ""
        except (OSError, IndexError):
            text = ""
        (iface if any(ns in text for ns in namespaces) else other).append(where)
    return mine, iface, other


def _toolchain(work: Path, targets: list[str], own: set[str], namespaces: tuple[str, ...], harness: Path,
               register: "Callable[[], None] | None" = None, phase: str = "witnesses",
               timeout: float = GATE_DEADLINE, build: bool | None = None) -> "Verdict | tuple[str, str]":
    """Build the candidate and run one phase of its harness (`PHASE_END`): the witness phase after the
    build, the adequacy and real-library phases on the build the witness phase made, the library
    phase after a build of its own (`build`, by default only the witness phase builds), with `timeout`
    the deadline of the run. The build holds the library lock, after `register`
    has written the registries it builds; the harness run reads no generated file and holds the
    evaluation lock shared, so it runs beside other gates' evaluations and the reviews. Returns the
    (build, harness) outputs (the build's empty in the adequacy phase), or the verdict a failure is
    attributed to:
    - a located error in the candidate's files, or on a line of a generated file (the registry, the
      harness) that names the candidate's declarations, is the candidate's (`BUILD_FAIL`);
    - a located error elsewhere, a failure with no located error, the toolchain's absence, a deadline
      before evaluation, the run's stop or a stopping signal is `INFRA`, never the candidate's;
    - the harness's deadline during the evaluation of the candidate (in the adequacy phase, at any
      point) returns the output for the gate to classify;
    - a resource failure (a signal the gate did not send, a stack overflow) or a panic is reproduced
      once in isolation, holding the evaluation lock exclusive across the phase's build and run, so
      that no other evaluation's load is charged to the candidate: reproduced, it is the
      candidate's (`GATE_TIMEOUT`, a panic also in `extras`, a possible Core defect); not
      reproduced, the isolated run's outputs stand;
    - a report phase's run (`REPORT_PHASES`) returns its output however it ended, for the gate to
      read as far as it got."""
    lib = paths.LIBRARY
    generated = {**{g: lib / g for g in GENERATED_LIB}, str(harness.resolve()): harness}
    first: dict | None = None
    witnesses = phase == "witnesses"
    build = witnesses if build is None else build
    for trial in (1, 2):
        with ExitStack() as alone:
            if trial == 2:
                alone.enter_context(_timed(work, "evaluation_lock", lean.evaluation_lock(lib, exclusive=True)))
            bcode, out = 0, ""
            if build:
                with _timed(work, "lock", lean.library_lock(lib)):
                    if register is not None:
                        register()
                    try:
                        t0 = time.monotonic()
                        bcode, out = lean.lake_build(lib, targets)
                    except lean.LeanUnavailable as e:
                        return Verdict(INFRA, [str(e)])
                (work / "build.log").write_text(out, encoding="utf-8")
                b = _record(work, "build", bcode, out, time.monotonic() - t0)
            if bcode != 0:
                if b["stop"] in ("deadline", "run_stop", "stop_signal"):
                    return Verdict(INFRA, [f"the build was stopped ({b['stop']}) before evaluation"] + out.splitlines()[:1])
                if b["stop"] == "resource":
                    if trial == 1:
                        first = b; continue
                    return Verdict(GATE_TIMEOUT, [f"the build failed twice on a resource limit ({RESOURCE_SIGNALS.get(b['signal'], 'stack overflow')})"])
                mine, iface, other = _located(out, own, namespaces, generated)
                if mine or iface:
                    return Verdict("BUILD_FAIL", (mine + [f"the registry does not accept the candidate's declaration: {x}" for x in iface])[:8])
                return Verdict(INFRA, ["the build failed outside the candidate's files"] + (other or out.splitlines()[-3:])[:6])
            with (nullcontext() if trial == 2 else _timed(work, "evaluation_lock", lean.evaluation_lock(lib))):
                try:
                    t0 = time.monotonic()
                    hcode, hout = lean.lean_run(lib, harness, timeout=timeout, args=() if witnesses else (phase,))
                except lean.LeanUnavailable as e:
                    return Verdict(INFRA, [str(e)])
            h = _record(work, "harness" if witnesses else f"harness_{phase}", hcode, hout, time.monotonic() - t0)
        if phase in REPORT_PHASES:
            return out, hout
        evaluated = bool(re.search(r"^[A-Z_]+\t", hout, re.M))
        if h["stop"] in ("run_stop", "stop_signal") or (h["stop"] == "deadline" and not evaluated and witnesses):
            return Verdict(INFRA, [f"the gate harness was stopped ({h['stop']}) before it evaluated the candidate"])
        if h["stop"] == "resource" or h["panic"]:
            if trial == 1:
                first = h; continue
            why = (f"the evaluation panicked twice (a possible Core defect): {h['panic'][0]}" if h["panic"]
                   else f"the evaluation failed twice on a resource limit ({RESOURCE_SIGNALS.get(h['signal'], 'stack overflow')})")
            _save_output(work, phase, hout)
            return Verdict(GATE_TIMEOUT, [why], extras={"panic": h["panic"]} if h["panic"] else {})
        if hcode != 0 and h["stop"] != "deadline":
            mine, iface, other = _located(hout, own, namespaces, generated)
            if mine or iface:
                return Verdict("BUILD_FAIL", (mine + [f"the gate harness does not accept the candidate's declaration: {x}" for x in iface])[:8])
            if not ended(hout, phase):
                return Verdict(INFRA, ["gate harness did not run"] + (other or hout.splitlines()[:3])[:6])
        if first is not None:
            print(f"[gate] the first run failed ({first['phase']}: {first['stop'] or first['panic']}); the isolated run did not reproduce it")
        return out, hout
    raise AssertionError("unreachable")


def ended(hout: str, phase: str) -> bool:
    """Whether a harness phase printed the line that ends it."""
    return PHASE_END[phase] in hout.splitlines()


def _save_output(work: Path, phase: str, hout: str) -> None:
    """The harness output kept in the task directory: the first phase's (the witness or the library
    phase's), then those after it."""
    with open(work / "gate_harness.out", "w" if phase in ("witnesses", "library") else "a", encoding="utf-8") as f:
        f.write(hout if hout.endswith("\n") or not hout else hout + "\n")


#: A Lean file's import line; its group is the imported module.
IMPORT_LINE = re.compile(r"^import (\S+)", re.M)


def _imports(text: str) -> set[str]:
    return set(IMPORT_LINE.findall(text))


def _admitted(budget_used: int, budget: int, reading: Reading, baseline: dict[str, str], work: Path, owner: str,
              rels: tuple[str, str], allowed_imports: set[str], own_module: str, namespaces: tuple[str, str]) -> "Verdict | tuple[str, str]":
    """The opening checks a node's and a concept's gate share, or the verdict of the first that fails:
    the gate budget, the reading's inputs, and the scope, by which nothing in the pipeline changed but
    the candidate's two files `rels` (and the files the tasks running beside it own or the loop writes
    for them), both files exist, the first imports only `allowed_imports` and the witness only the
    first's module `own_module` and the builders, and each opens its namespace of `namespaces`. Passed,
    the two files' texts. `owner` names the candidate's kind in the scope messages."""
    lib = paths.LIBRARY
    main_rel, wit_rel = rels
    main_file, wit_file = lib / main_rel, lib / wit_rel
    if budget_used >= budget:
        return Verdict("BUDGET_EXHAUSTED", [f"{budget} gate runs used"])
    bad_reading = reading_input_defects(reading)
    if bad_reading:
        return bad_reading
    stray = scope_stray(baseline, {lib_rel(main_rel), lib_rel(wit_rel)}, work)
    if stray:
        return Verdict("SCOPE_VIOLATION", [f"changed outside the {owner}'s files: {stray[:8]}"] + ([f"… and {len(stray) - 8} more"] if len(stray) > 8 else []),
                       extras={"stray": stray})
    if not main_file.exists() or not wit_file.exists():
        return Verdict("SCOPE_VIOLATION", [f"missing {main_rel if not main_file.exists() else wit_rel}"])
    mtext, wtext = main_file.read_text(encoding="utf-8"), wit_file.read_text(encoding="utf-8")
    bad_imports = (_imports(mtext) - allowed_imports) | (_imports(wtext) - ALLOWED_WITNESS_IMPORTS_EXTRA - {own_module})
    if bad_imports:
        return Verdict("SCOPE_VIOLATION", [f"imports not allowed: {sorted(bad_imports)}"])
    if f"namespace {namespaces[0]}" not in mtext or f"namespace {namespaces[1]}" not in wtext:
        return Verdict("SCOPE_VIOLATION", [f"namespace must be derived from the {owner} id"])
    return mtext, wtext


def _harness_toolchain(work: Path, reading: Reading, files: tuple[tuple[str, str], tuple[str, str]], source: Callable[[Path], str],
                       modules: tuple[str, str], rels: tuple[str, str], namespaces: tuple[str, str]) -> "Verdict | Callable":
    """The candidate's harness, written into `work` with the run's reading (`source`, given the
    reading's path), and the toolchain run over its two `modules`; a forbidden construct in `files`
    (label, text) is refused first (`UNSOUND`), before anything is compiled: the compiler runs what a
    file elaborates."""
    bad = forbidden_tokens(files)
    if bad:
        return Verdict("UNSOUND", bad)
    harness = work / "gate_harness.lean"
    reading_json = work / "reading.json"
    reading_json.write_text(reading.lean_json(), encoding="utf-8")
    harness.write_text(source(reading_json), encoding="utf-8")
    return functools.partial(_toolchain, work, ["TrafficSpec.Index", *modules], set(rels),
                             (namespaces[0] + ".", namespaces[1] + "."), harness)


def _witness_rows(work: Path, toolchain: Callable, register: Callable[[], None]) -> "Verdict | tuple[str, Cut]":
    """The build and the harness's witness phase (`toolchain`), its output kept, or the verdict that
    ends the gate there: the toolchain's own, `INFRA` for a reading that does not decode, `UNSOUND`
    for `sorry` or a non-standard axiom, a harness failure for a run that ended early before its
    deadline. Otherwise the output and the rows it decides (`Cut`)."""
    details: list[str] = []
    ran = toolchain(register=register)
    if isinstance(ran, Verdict):
        return ran
    out, hout = ran
    if lean.sorry_warnings(out):
        details.append("build reports a declaration that uses sorry")
    _save_output(work, "witnesses", hout)
    decode = [l.split("\t", 1)[1] for l in hout.splitlines() if l.startswith("READING_DECODE\t")]
    if decode:
        return Verdict(INFRA, ["the reading does not decode (an input error, not the candidate's): " + decode[0]])
    for m in re.finditer(r"depends on axioms: \[([^\]]*)\]", hout):
        axioms = {a.strip() for a in m.group(1).split(",") if a.strip()}
        if axioms - STANDARD_AXIOMS:
            details.append(f"non-standard axioms: {sorted(axioms - STANDARD_AXIOMS)}")
    if details:
        return Verdict("UNSOUND", details)
    # the witness phase's rows; after its deadline, only what they already decide (`Cut`)
    cut = Cut(hout)
    if not cut.stopped and not ended(hout, "witnesses"):
        return harness_failure(hout)
    return hout, cut


def _claim_verdict(used: set[str], claimed: set[str], accepted: dict[str, dict] | None, aggregates: list[list[str]],
                   claimed_atoms: Callable[[], set[str]]) -> "Verdict | None":
    """The claims check both gates share: every name `used` is claimed (or implied by a claimed
    concept, or free), every claim is used (directly or through the reads of a used concept), and an
    aggregate the candidate reads, through the concepts it calls too (`aggregates`, the harness's
    rows), is one its record claims, by id (`ru.aggregate=<id>`)."""
    canon = owner_name
    implied = implied_uses(claimed, accepted)
    unclaimed = sorted({n for n in used if canon(n) not in claimed | implied and n not in FREE_USES})
    if unclaimed:
        return Verdict("UNCLAIMED_ATOM", unclaimed)
    used_via = {canon(n) for n in reads_of_used(used, accepted)}
    unused = sorted(c for c in claimed if not any(canon(n) == c for n in used) and c not in used_via)
    if unused:
        return Verdict("UNUSED_CLAIM", unused)
    agg_used = {a for row in aggregates for a in row if a}
    agg_claimed = {c.split("=", 1)[1] for c in claimed_atoms() if c.startswith("ru.aggregate=")}
    if agg_used - agg_claimed:
        return Verdict("UNCLAIMED_ATOM", [f"ru_aggregate \"{a}\" (the record claims {sorted(agg_claimed) or 'no aggregate'})" for a in sorted(agg_used - agg_claimed)])
    return None


def _literals(rows: list[list[str]], lits: list[dict]) -> "Verdict | tuple[list, list]":
    """The figures the harness found written (`LITERAL` rows) and those the record declares, each
    counted once however often it is written, as (value, Core unit) pairs; `BARE_LITERAL` for a
    declared literal of an unknown unit."""
    from fractions import Fraction
    from ..model import units
    used_lits = sorted((Fraction(q), u.split(".")[-1].strip()) for q, u in rows)
    declared = []
    for lit in lits:
        try:
            core, v = units.to_core(lit.get("value"), lit.get("unit", ""))
            declared.append((v, core))
        except (KeyError, ValueError):
            return Verdict("BARE_LITERAL", [f"declared literal {lit} has an unknown unit"])
    return sorted(set(used_lits)), sorted(set(declared))


def _vacuous(work: Path, toolchain: Callable, hout: str) -> "Verdict | None":
    """The adequacy phase, run only once every check before it passed, within what the witness phase
    left of the deadline: its own failure, `VACUOUS` for a part no witness exercises, or None."""
    adequacy = adequacy_phase(work, toolchain, hout)
    if isinstance(adequacy, Verdict):
        return adequacy
    adeq = [r[1] for r in (l.split("\t") for l in adequacy.splitlines()) if r[0] == "ADEQ" and len(r) > 1]
    if adeq:
        return Verdict("VACUOUS", adeq)
    return None


def run_gate(node: Node, reading: Reading, baseline: dict[str, str], work: Path, budget_used: int, budget: int,
             accepted_concepts: dict[str, dict] | None = None, acquisition: str | None = None, judged: bool = True) -> Verdict:
    """The gate for one node. `work` is the node's task directory (harness file, reports);
    `accepted_concepts` the catalogue, whose recorded reads count a claim as used; `acquisition` the
    run's acquisition profile, whose parameter every `heading_since` step bound of the rule must be.
    Without `judged` (a node reading a rule-set operator whose witness and adequacy phases passed on
    everything its verdict rests on but the run's library), those phases are not run again:
    `library_recheck` runs what reads the library, and the full gate runs only where it finds that the
    judged phases read the library too."""
    work.mkdir(parents=True, exist_ok=True)
    lib = paths.LIBRARY
    rels = (nodeid.rule_path(node.id), nodeid.witness_path(node.id))
    modules = (nodeid.rule_module(node.id), nodeid.witness_module(node.id))
    namespaces = (nodeid.rule_namespace(node.id), nodeid.witness_namespace(node.id))

    # 1. scope; the registries carry the accepted nodes and this one
    texts = _admitted(budget_used, budget, reading, baseline, work, "node", rels, ALLOWED_RULE_IMPORTS, modules[0], namespaces)
    if isinstance(texts, Verdict):
        return texts
    rtext, wtext = texts

    # 2. build, under the library lock, so the registries this gate writes are the ones its build
    # sees; and 3. the harness run, over the harness's own registry, beside other evaluations
    only_nodes, only_concepts = task_registry(work)
    reg = dict(only_nodes=None if only_nodes is None else sorted(set(only_nodes) | {node.id}), only_concepts=only_concepts,
               keep=task_keep(work) | {node.id})
    toolchain = _harness_toolchain(work, reading, (("rule", rtext), ("witness", wtext)),
                                   lambda reading_json: _harness_source(node.id, reading_json, index_sync.registry_source(**reg),
                                                                        unless_case_checks(node), no_effect_checks(node)),
                                   modules, rels, namespaces)
    if isinstance(toolchain, Verdict):
        return toolchain
    if not judged and node.get("rule_sets"):
        kept = library_recheck(work, toolchain, lambda: index_sync.write_index(**reg), node, library_version(lib))
        if kept is not None:
            return kept
    ran = _witness_rows(work, toolchain, lambda: index_sync.write_index(**reg))
    if isinstance(ran, Verdict):
        return ran
    hout, cut = ran
    col = cut.col

    # 4. static check
    checks = [r[0] for r in col("CHECK")] + [r[0] for r in col("READING")] + [f"units: {r[1]}" for r in col("DIM")]
    checks += deep_checks(lambda: (divisions_by_measure(json.loads(col("RULEJSON")[0][0])) if col("RULEJSON") else [])
                          + (slot_range_defects(json.loads(col("RULEJSON")[0][0]), reading, accepted_concepts) if col("RULEJSON") else [])
                          + (region_kind_defects(json.loads(col("RULEJSON")[0][0]), region_kinds_of(col("REGIONKINDS"))) if col("RULEJSON") else [])
                          + (lane_first_defects(json.loads(col("RULEJSON")[0][0]), accepted_concepts) if col("RULEJSON") else [])
                          + (composition_read_defects(node, json.loads(col("RULEJSON")[0][0])) if col("RULEJSON") else [])
                          + (reuse.inline_defects(json.loads(col("RULEJSON")[0][0]), accepted_concepts or {}) if col("RULEJSON") else [])
                          + (rule_step_defects(node.id, json.loads(col("RULEXJSON")[0][0]), acquisition, reading)
                             if col("RULEXJSON") else []))
    checks += rule_set_defects(node)
    if checks:
        return Verdict("CHECK_FAIL", checks + cut.note())
    if cut.stopped and not cut.reached("checks"):
        return harness_failure(hout)

    # 4b. anchoring: every quantifier variable reaches a binder through shared arguments, within its formula
    unanchored = rule_unanchored([b["name"] for b in node.get("binders", [])], col("OCC"))
    if unanchored:
        return Verdict("UNANCHORED_VARIABLE", unanchored)

    # 5. declarations
    decl = json.loads(col("DECL")[0][0])
    exp_binders = [b["name"] for b in node.get("binders", [])]
    from ..model.blueprint import concepts_of
    ws = lambda t: " ".join(str(t or "").split())          # prose: whitespace carries no meaning; ids compare exactly
    exp_ops = sorted((ws(o.get("standard", "")), tuple(sorted(concepts_of(o)))) for o in node.get("operationalizations", []))
    got_ops = sorted((ws(o.get("standard", "")), tuple(sorted(o.get("concepts", [])))) for o in decl["operationalizations"])
    mism = []
    if decl["id"] != node.id: mism.append(f"id {decl['id']} ≠ {node.id}")
    if sorted(decl["laws"]) != sorted(node["law_refs"]): mism.append(f"laws {decl['laws']} ≠ {node['law_refs']}")
    if decl["binders"] != exp_binders: mism.append(f"binders {decl['binders']} ≠ {exp_binders}")
    if sorted(decl["assumptions"]) != sorted(a.get("id") for a in node.get("assumptions", [])): mism.append("assumptions differ")
    if sorted(decl["intentions"]) != sorted({a.get("id") for a in node.get("intentions", [])}): mism.append("intentions differ")
    if sorted(decl["facts"]) != sorted({a.get("id") for a in node.get("facts", [])}): mism.append("facts differ")
    if got_ops != exp_ops: mism.append(f"operationalizations {got_ops} ≠ {exp_ops}")
    node_residues = [ws(r.get("why", "")) for r in node.get("residues", [])]
    decl_residues = [ws(w) for w in decl["residues"]]
    missing_res = [w for w in node_residues if w not in decl_residues]
    if missing_res: mism.append(f"residues of the node missing from the rule: {missing_res[:3]}")
    added_res = [w for w in decl_residues if w not in node_residues]
    if added_res: mism.append(f"residues added to the rule: {added_res[:3]}; a residue is the plan's — a reading you chose on a carried span is a narrowing ⟨span, why⟩")
    spans = node.spans()
    narrowings = [n for n in decl.get("narrowings", []) if isinstance(n, dict)]
    for n in narrowings:
        if n.get("span") not in spans: mism.append(f"narrowing on `{n.get('span')}`, which is no span of the node")
        elif not str(n.get("why", "")).strip(): mism.append(f"narrowing on {n.get('span')} states no why")
        elif spans[n["span"]].get("role") not in NARROWABLE_ROLES | SCOPE_ROLES:
            mism.append(f"narrowing on {n['span']} ({spans[n['span']].get('role')}), a span this node does not carry")
        elif n.get("kind", "reading") not in NARROWING_KINDS:
            mism.append(f"narrowing on {n['span']} has kind {n.get('kind')!r}; one of {sorted(NARROWING_KINDS)}")
        elif n.get("kind") == ABSTRACTION:
            mism.append(f"narrowing on {n['span']} has kind {ABSTRACTION!r}: an approved abstraction is the record's, carried by the "
                        "rule's `abstractions`, never a narrowing the rule adds")
    if list(decl.get("abstractions", [])) != node.abstractions():
        mism.append(f"abstractions {list(decl.get('abstractions', []))} ≠ the record's {node.abstractions()} (the ids of its `abstraction` "
                    "narrowings, in order)")
    got_cases, exp_cases = sorted(case_key(c) for c in decl.get("cases", [])), sorted(record_case_key(c) for c in node.get("cases", []))
    if got_cases != exp_cases:
        mism.append(f"cases {got_cases} ≠ the node's {exp_cases}")
    if sorted(set(decl.get("purposes", []))) != sorted({str(p.get("purpose")) for p in node.get("purposes", [])}):
        mism.append(f"purposes {sorted(set(decl.get('purposes', [])))} ≠ the node's {sorted({str(p.get('purpose')) for p in node.get('purposes', [])})}")
    if bool(decl.get("permission")) != bool(node.get("permission")):
        mism.append(f"permission {bool(decl.get('permission'))} ≠ the node's {bool(node.get('permission'))}")
    if sorted(set(decl.get("rule_sets", []))) != sorted({rule_set_id(x) for x in node.get("rule_sets", [])}):
        mism.append(f"rule-set operators {sorted(set(decl.get('rule_sets', [])))} ≠ the node's {sorted({rule_set_id(x) for x in node.get('rule_sets', [])})}")
    exp_surrogate = any(o.get("surrogate") for o in node.get("operationalizations", []))
    if bool(decl["surrogate"]) != exp_surrogate: mism.append(f"surrogate {decl['surrogate']} ≠ {exp_surrogate}")
    if mism:
        return Verdict("DECLARATION_MISMATCH", mism)
    # the record's own narrowings are the plan's: what is left is what the coder added
    on_record = {narrowing_key(x) for x in node.get("narrowings", []) if isinstance(x, dict)}
    narrowings = [n for n in narrowings if narrowing_key(n) not in on_record]
    # an observable reading the plan declared on a span is the plan's own reading of it, not a narrowing of its scope
    planned_obs = {n.get("span") for n in node.get("narrowings", []) if isinstance(n, dict) and n.get("kind") == "observable_reading"}
    # words the coder reports it cannot state and stopped on: not a reading of the span, so never a narrowing of its scope
    unexpressed = [n for n in narrowings if n.get("kind") in ("no_atom", "no_operator")]
    unexpressed_lines = [f"{n['span']} ({n['kind']}): {str(n.get('why', ''))[:200]}" for n in unexpressed]
    narrowed_scope = [f"narrowing on {n['span']} ({spans[n['span']].get('role')}): {str(n.get('why', ''))[:160]}" for n in narrowings
                      if n.get("span") in spans and spans[n["span"]].get("role") in SCOPE_ROLES
                      and n.get("kind") not in ("no_atom", "no_operator")
                      and not (n.get("kind") == "observable_reading" and n.get("span") in planned_obs)]
    # a narrowed scope decides the verdict however much else the coder reports unstatable; that is listed beside it
    if narrowed_scope:
        return Verdict("SCOPE_NARROWED", narrowed_scope + ["also reported as not statable: " + l for l in unexpressed_lines]
                       + ["a span that decides when the rule applies is carried as the node maps it, or the node is wrong: report it in the result note"])
    if unexpressed:
        return Verdict("UNEXPRESSED", unexpressed_lines
                       + ["the vocabulary or the language cannot state these words: the repair session withdraws the span as a gap or re-maps it"],
                       extras={"unexpressed": unexpressed})

    # 6. claims and literals
    used = {a for a in col("ATOMS")[0][0].split(",") if a}
    claims = _claim_verdict(used, node.claimed_names(), accepted_concepts, col("AGGREGATES"), node.claimed_atoms)
    if claims is not None:
        return claims
    lits = _literals(col("LITERAL"), node.literals())
    if isinstance(lits, Verdict):
        return lits
    used_lits, declared = lits
    if used_lits != declared:
        return Verdict("BARE_LITERAL", [f"formula literals {[(str(q), u) for q, u in used_lits]} ≠ the node's declared literals {[(str(q), u) for q, u in declared]}; a figure the law states is declared on its span, any other magnitude belongs in the reading"])
    mism = param_mismatches(json.loads(col("RULEJSON")[0][0]), accepted_concepts, node.literals())
    mism += occasion_window_defects(node, json.loads(col("RULEJSON")[0][0]), accepted_concepts)
    if mism:
        return Verdict("PARAM_MISMATCH", mism)

    # 7. witnesses
    std = standard_scenarios(node)
    scen = col("SCEN")
    planned = {s["name"]: s for s in node.get("scenarios", [])}
    fails = []
    masked = planned.get("blind", {}).get("masked", [])
    masked = set([masked] if isinstance(masked, str) else masked)
    for name, absent in col("MANIFEST"):
        if name == "blind" and set(a for a in absent.split(",") if a) != masked:
            fails.append(f"blind: the manifest masks {sorted(a for a in absent.split(',') if a)}, the node masks {sorted(masked)}")
    refs = {}
    for name, msg in col("REF"):
        refs.setdefault(name, []).append(msg)
    manifests = {r[0]: [a for a in r[1].split(",") if a] for r in col("MANIFEST") if len(r) > 1}
    for name, expected, got, status in scen:
        if name in refs:                  # a trace no adapter can write: its verdict is not considered
            fails.append(f"{name}: its trace is not one the adapter can produce: {'; '.join(refs[name][:3])}")
        elif status != "ok":
            fails.append(witness_failure(name, status, manifests.get(name) if expected == "unknown" else None))
        elif expected != got:
            fails.append(f"{name}: expected {expected}, got {got}")
        elif name in planned and expected != (std.get(name) or normalize_verdict(planned[name].get("expected", ""))):
            fails.append(f"{name}: the witness declares {expected}, the plan requires {std.get(name) or normalize_verdict(planned[name].get('expected', ''))}")
    for name in list(std) + [p for p in planned if p not in std]:   # every planned scenario is a test
        if name not in {s[0] for s in scen} and not cut.stopped:
            fails.append(f"{name}: no witness of that name")
    fails += witness_trace_defects(col)
    fails += [] if cut.stopped else case_defects(node, col("CASEDEFECT"), col("CASE"))
    fails += [] if cut.stopped else [f"{r[0]}: {r[1]}" for r in col("PAIRDEFECT") if len(r) > 1]
    if fails:
        return Verdict("WITNESS_FAIL", fails + cut.note())
    if cut.stopped:
        return harness_failure(hout)

    # 8. adequacy: the harness's second phase
    vacuous = _vacuous(work, toolchain, hout)
    if vacuous is not None:
        return vacuous
    # 9. the report against the run's library, once every judged check passed: it changes no verdict
    real_set = real_set_phase(work, toolchain, node, scen, library_version(lib)) if node.get("rule_sets") else []
    return Verdict("OK", [f"{len(scen)} witnesses, {len(used)} names, composes {col('COMPOSES')[0][0] or 'nothing'}"]
                   + [f"no_effect {r[0]} of `{r[1]}` checked on {r[2]} and {r[3]}" for r in col("NOEFFECT") if len(r) > 3]
                   + ([f"narrowings declared by the coder: {len(narrowings)}"] if narrowings else []) + real_set_details(real_set),
                   extras={"rule_json": json.loads(col("RULEJSON")[0][0]),
                           **({"narrowings_added": narrowings} if narrowings else {}),
                           **({REAL_SET: real_set} if real_set else {})})


def library_recheck(work: Path, toolchain: Callable, register: Callable[[], None], node: Node, library: str) -> "Verdict | None":
    """The gate of a node reading a rule-set operator whose judged verdict `OK` rests on everything
    but the run's library, which changed since: the witness and adequacy phases evaluate the witnesses
    with their own set members, so only what reads the library runs, after a build of the registry as
    it is now: the library phase, then the real-library phase. The library phase holds the rule to
    the static check whose clauses read the registered rules (a rule-set operator read ahead of the
    judged observation where a rule of its set, one it ranges over or one whose verdicts those read,
    reads a declared intention, or inside a search into the past where one reads the distance
    travelled since the trace began): a row is
    `CHECK_FAIL`. Where a witness's own set members compose a rule outside them and the rule's
    closure, the judged phases read the library too: None, and the caller runs the full gate. Else
    the verdict is `OK`, with what the real-library phase reports (`extras[REAL_SET]`) and `judged`
    false in `extras`; a build or a library phase that did not judge is its verdict."""
    ran = toolchain(register=register, phase="library", build=True)
    if isinstance(ran, Verdict):
        return ran
    _out, lout = ran
    _save_output(work, "library", lout)
    if not ended(lout, "library"):
        if lean.timed_out(lout):
            return Verdict(GATE_TIMEOUT, ["the library phase was stopped at its deadline"] + lout.splitlines()[:1])
        return Verdict(INFRA, ["gate harness did not run (the library phase)"] + lout.splitlines()[:3])
    tagged = lambda tag: [r[1:] for r in (l.split("\t") for l in lout.splitlines()) if r[0] == tag]
    checks = [r[0] for r in tagged("CHECK") if r]
    if checks:
        return Verdict("CHECK_FAIL", checks + ["found by the static check against the run's library; the witness and adequacy "
                                               "phases were not run again"])
    if tagged("SETREF"):
        return None
    scen = [r[:2] for r in tagged("EXPECT") if len(r) > 1]
    real_set = real_set_phase(work, toolchain, node, scen, library)
    return Verdict("OK", ["the witness and adequacy phases were not run again: only the run's library changed since they passed"]
                   + real_set_details(real_set), extras={"judged": False, **({REAL_SET: real_set} if real_set else {})})


#: The beginnings of the lines `real_set_details` writes.
REAL_SET_DETAILS = ("reported, not judged: ", "real-library check not finished: ")


def real_set_details(real_set: list[dict]) -> list[str]:
    """The lines a passing verdict carries about its real-library report (`REAL_SET_DETAILS`): how
    many witnesses it left undecided, and how many of them the real-library check did not finish."""
    unfinished = sum(1 for f in real_set if f.get("cause") == "not_run")
    return (([f"{REAL_SET_DETAILS[0]}{len(real_set)} witness(es) not decided with the run's library as the rule-set members"]
             if real_set else [])
            + ([f"{REAL_SET_DETAILS[1]}{unfinished} witness(es)"] if unfinished else []))


def owner_name(n: str) -> str:
    """The Lean name of the atom a name read in a formula belongs to: an accessor resolves to its
    owning atom (`dev_traffic_signal_shows` to `dev_traffic_signal`), the longest atom id of the
    active Core whose name it extends, so a claim never covers another atom that merely shares its
    prefix; a concept's or a primitive's name is itself."""
    from ..lean import surface
    if n.startswith(("drv_", "prim_")):
        return n
    a = surface.atom_id_of(n, _atom_ids())
    return a.replace(".", "_") if a else n


@functools.lru_cache(maxsize=1)
def _atom_ids() -> frozenset:
    from ..lean import surface
    return frozenset(surface.core_atom_ids())


def reading_input_defects(reading: Reading) -> Verdict | None:
    """A reading that cannot be read whole stops the gate before anything is judged: an input error,
    never the candidate's, and never evaluated as an empty reading."""
    from ..model.reading import reading_defects
    bad = reading_defects(reading.data)
    return Verdict(INFRA, ["the reading cannot be read whole (an input error, not the candidate's): " + "; ".join(bad[:6])]) if bad else None


def slot_range_defects(tree, reading: Reading, concepts: dict[str, dict] | None = None) -> list[str]:
    """The values a formula passes to a cosine slot (the tolerance of a relation Core reads as the
    cosine of an angle: the relations that take a parameter, `harness/lean/relations.py`) that lie
    outside [-1, 1]: a literal, a reading parameter, or a concept's formal through the reading
    parameter the call passes for it. A dimensionless value is not therefore a valid one."""
    from fractions import Fraction
    from ..model import units
    slots = {a for a, n, _k, _f in relations.computable() if n}
    by_lean = {cid.replace(".", "_"): rec for cid, rec in (concepts or {}).items()}
    out: list[str] = []

    def value(t, env):
        if isinstance(t, dict) and isinstance(t.get("lit"), dict):
            return Fraction(int(t["lit"]["num"]), int(t["lit"]["den"])), "a literal"
        if isinstance(t, dict) and "param" in t:
            if t["param"] in env:
                return env[t["param"]]
            prm = reading.params.get(t["param"])
            if prm is not None and prm.get("unit") in units.FACTORS:
                return units.to_core(prm["value"], prm["unit"])[1], f"`{t['param']}`"
        return None

    # an explicit stack, so no nesting hides a slot; `calls` are the concepts expanded on the way,
    # each entered once per path (accepted concepts are acyclic; this only keeps the walk finite)
    stack = [(tree, {}, ())]
    while stack:
        x, env, calls = stack.pop()
        if isinstance(x, dict):
            if x.get("atom") in slots:
                for t in x.get("params") or []:
                    v = value(t, env)
                    if v is not None and not (-1 <= v[0] <= 1):
                        out.append(f"`{x['atom']}` reads its tolerance as a cosine, between -1 and 1; {v[1]} gives {float(v[0]):g}")
            name = x.get("derived") or x.get("quantity")
            if isinstance(name, str) and name in by_lean and name not in calls:
                rec = by_lean[name]
                formals = [f.get("name") for f in rec.get("params", [])]
                inner = {f: v for f, t in zip(formals, x.get("params") or []) if (v := value(t, env)) is not None}
                stack.append((rec.get("body_json"), inner, calls + (name,)))
            stack.extend((v, env, calls) for v in x.values())
        elif isinstance(x, list):
            stack.extend((v, env, calls) for v in x)
    return sorted(set(out))


#: How `Scenario.run` states a verdict other than the expected one: the tag and its unknown reasons.
_GOT = re.compile(r"expected (\S+), got (\S+) \[(.*)\]")


def witness_failure(name: str, error: str, masked: list[str] | None = None) -> str:
    """A witness `Scenario.run` rejected, as the repair reads it: the witness's name once, the result
    the rule reached with its unknown reasons (none is listed for a decided verdict), and for a
    witness expecting unknown what its manifest masks (`masked`; None leaves it out)."""
    msg = error[len(name) + 2:] if error.startswith(f"{name}: ") else error
    m = _GOT.fullmatch(msg)
    if m:
        msg = f"expected {m[1]}, got {m[2]}" + (f" for [{m[3]}]" if m[3] else "")
    if masked is not None:
        msg += f"; the manifest masks {', '.join(masked) if masked else 'no atom'}"
    return f"{name}: {msg}"


def rule_set_id(entry: dict) -> str:
    """The composition id Core gives a rule-set operator the record declares, spelled as
    `RuleSet.requiredId` and `RuleSet.lawfulId` spell it: `#requiredBy:<conduct>`; `#lawful:every`,
    `#lawful:class:<aggregate>`, `#lawful:as:<aggregate>`, `#lawful:purpose:<purpose>` and
    `#lawful:aspurpose:<purpose>:<aggregate>` for the scopes `every` (the default), `subject_class`,
    `as_class`, `purpose` and `as_class_purpose`. An operator, a scope or a missing name that has no
    such id raises `ValueError`: no id is made up for it."""
    def name(key: str) -> str:
        v = entry.get(key)
        if not isinstance(v, str) or not v:
            raise ValueError(f"rule-set operator {entry!r} names no `{key}`, which its id carries")
        return v
    op = entry.get("op")
    if op == "required_by":
        return f"#requiredBy:{name('conduct')}"
    if op != "lawful":
        raise ValueError(f"rule-set operator {entry!r}: `op` is neither `required_by` nor `lawful`")
    scope = entry.get("scope", "every")
    if scope == "every":
        return "#lawful:every"
    if scope == "subject_class":
        return f"#lawful:class:{name('aggregate')}"
    if scope == "as_class":
        return f"#lawful:as:{name('aggregate')}"
    if scope == "purpose":
        return f"#lawful:purpose:{name('purpose')}"
    if scope == "as_class_purpose":
        return f"#lawful:aspurpose:{name('purpose')}:{name('aggregate')}"
    raise ValueError(f"rule-set operator {entry!r}: scope {scope!r} is none of Core's (every, subject_class, as_class, purpose, "
                     "as_class_purpose)")


#: The key of a verdict's `extras` under which the gate reports what the run's library leaves undecided.
REAL_SET = "real_set_unknown"
#: Unknown reasons that say the witness's trace lacks what a rule read: an atom not observed, a gap in
#: the observations, a lost track, or a declaration the scene did not make.
UNOBSERVED_REASONS = ("absent_atom:", "sampling_gap:", "identity_gap:", "assumption_missing:",
                      "intention_missing:", "fact_missing:")
#: The unknown reason Core gives where a composed rule, a member of a rule set among them, is unknown.
MEMBER_REASON = "composition_unknown:"


def real_set_phase(work: Path, toolchain: Callable, node: Node, scen: list[list[str]], library: str) -> list[dict]:
    """The harness's real-library phase (`realset`), run once every judged check has passed, within
    its own deadline `REAL_SET_DEADLINE`, and its findings (`real_set_findings`). It judges nothing:
    whatever its run gives (every row, the rows printed before that deadline, a run that failed or
    did not start), the verdict stands, and each decided witness without its row is reported as not
    finished, with why."""
    ran = toolchain(phase="realset", timeout=REAL_SET_DEADLINE)
    if isinstance(ran, Verdict):
        return real_set_findings(node, scen, [], f"the run with the run's library did not evaluate ({ran.verdict}: "
                                                 f"{'; '.join(ran.details[:1])[:200]})", library)
    _out, rout = ran
    _save_output(work, "realset", rout)
    rows = [l.split("\t")[1:] for l in rout.splitlines() if l.startswith("REALSET\t")]
    cut = ("" if ended(rout, "realset") else
           f"stopped at the real-library check's own deadline of {REAL_SET_DEADLINE:.0f} s" if lean.timed_out(rout) else
           "the run with the run's library ended before it finished: " + "; ".join(rout.splitlines()[:2])[:200])
    return real_set_findings(node, scen, rows, cut, library)


def real_set_findings(node: Node, scen: list[list[str]], rows: list[list[str]], cut: str = "", library: str = "") -> list[dict]:
    """A node that reads a rule-set operator, run against the run's library, reported and never
    judged: every witness expecting a decided verdict is run again with the operators ranging over
    the rules its gate registers (the run's library, `integrate.set_library`) in place of the
    witness's own members (`REALSET` rows: name, expected, the tag there, the error). Each witness
    unknown there is one finding: `witness`, `expected`, `sets` (the composition ids), `reasons` (the
    unknown reasons Core gave, or its error where it gave none) and `cause`, which tells what the
    reasons show (`real_set_reason_kind`): `unobserved` (each says the witness's trace lacks what a
    rule read: the witness cannot decide), `no_member` (each says no rule of the library is in the
    set), `set_member` (each says a set member, or another composed rule, is unknown, or no rule is in
    the set), `mixed` (a missing observation beside a member's verdict or an empty set) or `other`.
    A decided witness without its row is a finding of cause `not_run` (the real-library check did not
    finish it: never passed), its reasons `cut` (why the phase did not finish) when one is given. A
    witness the run's library decides otherwise than its own members (another decided tag) is a
    finding of cause `decided_other`, with that tag (`got`). Every finding names the `library` it was
    run against (`library_version`). A finding changes no verdict and routes nothing."""
    ids = sorted({rule_set_id(x) for x in node.get("rule_sets", []) if isinstance(x, dict)})
    out, seen = [], set()
    for r in rows:
        name, expected, got, why = (list(r) + ["", "", "", ""])[:4]
        seen.add(name)
        if got != "unknown":
            if expected not in ("", "unknown") and got not in ("", expected):
                out.append({"witness": name, "expected": expected, "got": got, "sets": ids, "reasons": [],
                            "cause": "decided_other", "library": library})
            continue
        m = _GOT.search(why)
        reasons = [x.strip() for x in m[3].split(", ") if x.strip()] if m else [why.strip()]
        kinds = {real_set_reason_kind(x) for x in reasons}
        if len(kinds) == 1:
            cause = kinds.pop()
        elif "unobserved" in kinds and kinds - {"unobserved"} <= {"set_member", "no_member"}:
            cause = "mixed"
        elif kinds <= {"set_member", "no_member"}:
            cause = "set_member"
        else:
            cause = "other"
        out.append({"witness": name, "expected": expected, "sets": ids, "reasons": reasons, "cause": cause, "library": library})
    out += [{"witness": s[0], "expected": s[1], "sets": ids, "reasons": [cut] if cut else [], "cause": "not_run", "library": library}
            for s in scen if len(s) > 1 and s[1] != "unknown" and s[0] not in seen]
    return out


def real_set_reason_kind(reason: str) -> str:
    """What one unknown reason (or error) of a witness run against the run's library shows:
    `unobserved` (the witness's trace lacks what a rule read), `no_member` (Core reports that no rule
    of the library is in the set), `set_member` (another composed rule, a set member among them, is
    unknown) or `other`."""
    if reason.startswith(UNOBSERVED_REASONS):
        return "unobserved"
    if "no rule of the library declares" in reason or "holds no rule of the library" in reason:
        return "no_member"
    return "set_member" if reason.startswith(MEMBER_REASON) else "other"


#: What each cause of a reported finding says, in the operator's words.
REAL_SET_CAUSES = {"unobserved": "the witness's trace lacks what the library's members read: the witness cannot decide",
                   "set_member": "a member of the set is unknown on the witness",
                   "mixed": "both a missing observation in the witness and a member unknown on it",
                   "no_member": "no rule of the run's library is in the set",
                   "not_run": "real-library check not finished",
                   "decided_other": "the run's library decides it otherwise than the witness's own members",
                   "other": "a reason that is neither a missing observation nor a member's verdict"}


def real_set_notes(ident: str, findings: list[dict]) -> list[str]:
    """The operator's lines for the findings of `real_set_findings` on node `ident`: one per witness,
    with its reasons and their cause, the verdict the run's library gives where it decides otherwise,
    and the library's version; a report that blocks, fences and routes nothing."""
    return [f"`{ident}` (rule-set reader, reported only): witness `{f.get('witness')}` expects {f.get('expected')} with its own set "
            f"members; with the run's library{' ' + f['library'] if f.get('library') else ''} as the members of "
            f"{', '.join(f.get('sets') or [])} "
            + (f"it is {f.get('got')} — " if f.get("cause") == "decided_other" else "it is not decided — ")
            + f"{REAL_SET_CAUSES.get(f.get('cause'), f.get('cause'))}"
            + (f" ({'; '.join(f.get('reasons'))[:300]})" if f.get("reasons") else "") for f in findings]


def library_version(lib: Path) -> str:
    """The version of the rules and concepts a gate registers: a digest of the text of every rule and
    concept file of the library, by path."""
    h = hashlib.sha256()
    for f in sorted([*(lib / "TrafficSpec" / "Rules").rglob("*.lean"), *(lib / "TrafficSpec" / "Concepts").rglob("*.lean")]):
        h.update(str(f.relative_to(lib)).encode()); h.update(b"\0"); h.update(f.read_bytes())
    return "library " + h.hexdigest()[:12]


def rule_set_defects(node: Node) -> list[str]:
    """Each rule-set operator of the record that has no composition id (`rule_set_id`)."""
    out = []
    for x in node.get("rule_sets", []) or []:
        try:
            rule_set_id(x if isinstance(x, dict) else {})
        except ValueError as e:
            out.append(f"{e}: the rule cannot be held to it")
    return out


def case_key(c: dict) -> tuple[str, str]:
    """A case the rule declares, as (name, kind): `requires:<conduct>` or `permits`."""
    k = c.get("kind")
    return (str(c.get("name")), f"requires:{k['requires']}" if isinstance(k, dict) and "requires" in k else str(k))


def record_case_key(c: dict) -> tuple[str, str]:
    """A case the record declares, as `case_key` spells it."""
    return (str(c.get("name")), f"requires:{c.get('conduct')}" if c.get("kind") == "requires" else str(c.get("kind")))


@dataclass(frozen=True)
class RuleRead:
    """A reading of another rule in a formula: its leaf (`rule`, `rule_applies` or `rule_case`), the
    rule, the case (`rule_case` only), the map, its sign towards a violation (`_rule_reads`), the
    variables the quantifiers around it bind, outermost first, each with the kind of quantifier
    (`user`, `aggregate`, or `region or device`), and whether it places a compliance's observation
    (`_compliance_anchors`)."""
    kind: str
    rule: str
    case: str | None
    map: dict
    sign: int = 1
    bound: tuple = ()
    anchor: bool = False

    def show(self) -> str:
        return f"{self.kind} `{self.rule}`" + (f" case `{self.case}`" if self.case else "") + f" map {self.map}"


#: The operands of a formula's JSON that keep the formula's sign. `not` and the antecedent of
#: `implies` reverse it; the formula of `duration_within` keeps it where the comparison is `gt`
#: (more than its bound grows with the time that formula holds) and is read both ways under any
#: other comparison; every other operand (a comparison's terms, the formula of `rises`, of `count`,
#: of `at_last`'s `when`, a `defined_when` guard, a term's formula) is read both ways.
_SAME_SIGN = {"and", "or", "always", "eventually", "until", "since", "body", "hold", "reach"}


def _leaf(f, kind: str) -> tuple[str, dict] | None:
    """The rule and map of `f` where it is exactly a `kind` leaf (`rule` or `rule_applies`)."""
    if isinstance(f, dict) and isinstance(f.get(kind), str) and isinstance(f.get("map"), dict):
        return f[kind], {str(k): str(v) for k, v in f["map"].items()}
    return None


def _compliance_anchors(f) -> set[int]:
    """The `rule_applies` leaves (by object id) that place the observation at which a compliance is
    judged: the `when` of an `at_last` whose `when` is exactly the composed rule's `ruleApplies` and
    whose body is exactly its `rule`, with the same map (`atLast m d s (.ruleApplies R map) (.rule R
    map)`: complied with at the last observation of the window behind at which it applied); and,
    where that `at_last` is one disjunct of an `or`, the leaf of the other disjunct when that disjunct
    is exactly `holdsFor` over the same window of `.not (.ruleApplies R map)` (it applied at no
    observation of that window). No other leaf is an anchor."""
    out: set[int] = set()

    def anchored(x) -> tuple | None:
        if isinstance(x, dict) and "at_last" in x:
            w, b = _leaf(x.get("when"), "rule_applies"), _leaf(x.get("body"), "rule")
            if w is not None and w == b:
                return w, (x.get("at_last"), x.get("length"), x.get("subject"))
        return None

    def walk(x) -> None:
        if isinstance(x, list):
            for v in x:
                walk(v)
            return
        if not isinstance(x, dict):
            return
        if anchored(x):
            out.add(id(x["when"]))
        ops = x.get("or")
        if isinstance(ops, list) and len(ops) == 2:
            for a, b in (ops, ops[::-1]):
                at = anchored(a)
                inner = b.get("body", {}).get("not") if isinstance(b, dict) and isinstance(b.get("body"), dict) else None
                if at and "holds_for" in b and (b.get("holds_for"), b.get("length"), b.get("subject")) == at[1] \
                        and _leaf(inner, "rule_applies") == at[0]:
                    out.add(id(inner))
        for v in x.values():
            walk(v)
    walk(f)
    return out


def _rule_reads(f, sign: int = 1, bound: tuple = (), anchors: frozenset | set = frozenset()) -> list[RuleRead]:
    """Every reading of another rule in a formula's JSON, with its sign, the quantifiers around it and
    whether it is one of `anchors`. The sign is 1 where the read holding can only make the formula
    hold, -1 where it can only make it fail, 0 where it can do either."""
    out: list[RuleRead] = []
    if isinstance(f, list):
        for v in f:
            out += _rule_reads(v, sign, bound, anchors)
        return out
    if not isinstance(f, dict):
        return out
    for kind in ("rule", "rule_applies", "rule_case"):
        if isinstance(f.get(kind), str) and isinstance(f.get("map"), dict):
            return [RuleRead(kind, f[kind], f.get("case") if kind == "rule_case" else None,
                             {str(k): str(v) for k, v in f["map"].items()}, sign, bound, id(f) in anchors)]
    user = next((f[k] for k in ("exists_user", "forall_user") if isinstance(f.get(k), str)), None)
    if user is not None:
        bound = bound + ((user, "user"),)
    elif isinstance(f.get("var"), str) and ("body" in f or "aggregate" in f):
        bound = bound + ((f["var"], "aggregate" if "aggregate" in f else "region or device"),)
    for k, v in f.items():
        if k == "not":
            out += _rule_reads(v, -sign, bound, anchors)
        elif k == "implies" and isinstance(v, list) and len(v) == 2:
            out += _rule_reads(v[0], -sign, bound, anchors) + _rule_reads(v[1], sign, bound, anchors)
        elif k == "duration_within" and f.get("op") == "gt":
            out += _rule_reads(v, sign, bound, anchors)
        else:
            out += _rule_reads(v, sign if k in _SAME_SIGN else 0, bound, anchors)
    return out


#: The sign towards a violation a read of a composed rule has, by the composition's kind: the
#: composed rule holding can only remove a violation for an exception (-1), can only bring one for a
#: condition (1), and either for a compliance (None). An unless takes its sign from the span it
#: scopes (`_unless_sign`).
_COMPOSED_SIGN = {"exception": -1, "condition": 1, "compliance": None}
_SIGN_WORDS = {1: "where its holding can only bring a violation", -1: "where its holding can only remove a violation",
               0: "where its holding can bring or remove a violation"}


def _carried_sign(node: Node, span) -> int | None:
    """The sign towards a violation at which the rule carries the content of the record's own span
    `span`: a condition holds in the applicability (1); an exception recorded as `lifts_duty` is
    negated in the applicability, and one recorded as `meets_duty` stands beside the duty in the
    obligation (-1 for both). None for any other span, and for an exception whose kind the record
    does not state."""
    role = node.spans().get(span, {}).get("role")
    if role == "condition":
        return 1
    if role == "exception" and node.exception_kind(span) in EXCEPTION_KINDS:
        return -1
    return None


def _unless_sign(node: Node, c: dict, on_span=None) -> int:
    """The sign towards a violation of a read of an `unless` composition `c`. The unless conjoins
    `.not (.ruleApplies …)`, or `.not (.ruleCase …)` with the case it names, into the formula of the
    span it scopes, so its read has the sign opposite to the one at which that span's content is
    carried: in the `when` of a case on that span (`on_span`), which carries the content positively,
    -1; elsewhere the opposite of `_carried_sign`: -1 for a condition, 1 for an exception. A scoped
    span carried at no known sign reads -1."""
    if on_span is not None and on_span == c.get("scopes"):
        return -1
    carried = _carried_sign(node, c.get("scopes"))
    return -carried if carried is not None else -1


def _composed_form(c: dict, sign: int | None) -> tuple[str, str | None, dict, int | None]:
    """How an execution composition reads its rule: the leaf (`rule` for a compliance; `rule_case`
    where the composition names a case, else `rule_applies`), the case, the record's map and the sign
    towards a violation `sign` the read must have there (`_COMPOSED_SIGN`, `_unless_sign`)."""
    kind = "rule" if c.get("as") == "compliance" else ("rule_case" if c.get("case") else "rule_applies")
    return kind, c.get("case") if kind == "rule_case" else None, {str(k): str(v) for k, v in (c.get("map") or {}).items()}, sign


def _fits(c: dict, r: RuleRead, sign: int | None) -> bool:
    kind, case, m, sign = _composed_form(c, sign)
    return str(c.get("rule")) == r.rule and (r.kind, r.case, r.map) == (kind, case, m) and sign in (None, r.sign)


def _show_composed(c: dict, sign: int | None) -> str:
    kind, case, m, sign = _composed_form(c, sign)
    return (f"as {c.get('as')}: {kind} `{c.get('rule')}`" + (f" case `{case}`" if case else "") + f" map {m}"
            + (f", {_SIGN_WORDS[sign]}" if sign is not None else ""))


def composition_read_defects(node: Node, rule_json: dict) -> list[str]:
    """Each execution composition of the record (exception, condition, compliance, unless) read in
    the rule exactly as the record composes it. Every read of a composed rule, in a binder's class,
    the applicability, the obligation or a case, is one of the record's compositions of that rule:
    the record's map variable by variable, the leaf its kind names (`ruleApplies`, or `ruleCase`
    with the case the composition names, for an exception, a condition and an unless; `rule` for a
    compliance, beside which the composed rule's `ruleApplies` with the same map is admitted only
    where it places the observation compliance is judged at (`_compliance_anchors`), never counting
    as the composition's read), and its sign towards
    a violation: the composed rule holding can only remove a violation for an exception (an odd
    number of negations, `not` or the antecedent of `implies`, around it in a binder's class, the
    applicability or a case's `when`; an even number in the obligation or a case's `shown`), can
    only bring one for a condition (the reverse), and either for a compliance; for an unless it has
    the sign opposite to the one at which the span it scopes is carried (`_unless_sign`): it can
    only remove a violation where it suspends a condition, or a case's `when` on the scoped span,
    and only bring one where it suspends an exception; a read
    inside a comparison, `rises`, `count`, `at_last`'s `when` or a `defined_when` guard can do both,
    so it carries no exception, condition or unless. A variable the map names is reached as the
    record names it: one of the rule's binders is bound by no quantifier around the read (else the
    read ranges over the road users that quantifier admits, not the binder); any other name, a road
    user the rule quantifies over, is bound by exactly one quantifier around the read (a second
    re-binds it, so what the outer one states of it does not reach the read). Which road users that
    quantifier admits is the rule's own writing, which the record does not state. Every composition
    is read at least once, and each case the rule declares on a span an `unless` composition scopes
    reads that composition in its `when`. A node the record names only in `no_effect` entries is
    read nowhere (`.rule`, `.ruleApplies` or `.ruleCase`): it provides nothing otherwise for the duty,
    and only its witnesses evaluate it. A case the rule does not declare is the declaration check's;
    an unbound variable, or a map key that is no binder of the composed rule, is Core's check's."""
    comps = [c for c in node.compositions_read() if c.get("rule")]
    composed = {str(c["rule"]) for c in comps}
    unread = {str(e.get("rule")) for e in node.no_effect() if e.get("rule")} - composed
    if not comps and not unread:
        return []
    binders = {b.get("name") for b in rule_json.get("binders", []) if isinstance(b, dict)}
    cases = [c for c in rule_json.get("cases", []) if isinstance(c, dict)]
    case_span = {c.get("name"): c.get("span") for c in node.get("cases", []) or [] if isinstance(c, dict)}
    formulas = ([(f"binder `{b.get('name')}`", b.get("cls"), 1, None) for b in rule_json.get("binders", []) if isinstance(b, dict)]
                + [("the applicability", rule_json.get("applicability"), 1, None), ("the obligation", rule_json.get("obligation"), -1, None)]
                + [(f"case `{c.get('name')}` {k}", c.get(k), sign, case_span.get(c.get("name")) if k == "when" else None)
                   for c in cases for k, sign in (("when", 1), ("shown", -1))])
    want = lambda c, on_span=None: _unless_sign(node, c, on_span) if c.get("as") == "unless" else _COMPOSED_SIGN.get(c.get("as"))
    placed = lambda r: r.anchor and any(c.get("as") == "compliance" and str(c["rule"]) == r.rule
                                         and _composed_form(c, None)[2] == r.map for c in comps)
    out, read = [], set()
    for where, f, sign, on_span in formulas:
        for r in _rule_reads(f, sign, anchors=_compliance_anchors(f)):
            if r.rule in unread:
                out.append(f"{where} reads {r.show()}; the record names `{r.rule}` only in `no_effect` entries: it provides nothing "
                           "otherwise for this duty, so no formula of the rule reads it (no `.rule`, `.ruleApplies` or `.ruleCase`); "
                           "its witnesses evaluate it beside the rule")
                continue
            if r.rule not in composed:
                continue
            fits = [i for i, c in enumerate(comps) if _fits(c, r, want(c, on_span))]
            if not fits and not placed(r):
                out.append(f"{where} reads {r.show()}, {_SIGN_WORDS[r.sign]}; the record composes `{r.rule}` "
                           + " or ".join(_show_composed(c, want(c, on_span)) for c in comps if str(c["rule"]) == r.rule)
                           + ": a composed rule is read as the record composes it, its map variable by variable (an exception "
                             "`.not (.ruleApplies …)`, or `.not (.ruleCase …)` with the case it names, in the applicability; an unless "
                             "that negated read conjoined into the formula of the span it scopes, wherever the rule carries that span, so "
                             "its sign is the opposite of the one that span is carried at; a condition `.ruleApplies` or `.ruleCase` in the applicability, not "
                             "negated; a compliance `.rule`, its `.ruleApplies` only as the `when` of an `atLast` whose body is that "
                             "`.rule`, or that window's `holdsFor` of its negation beside it in an `or`)")
                continue
            read.update(fits)
            for k, v in r.map.items():
                again = [q for q in r.bound if q[0] == v]
                if v in binders and again:
                    out.append(f"{where} reads {r.show()} inside a {again[-1][1]} quantifier that binds `{v}` again: the record maps "
                               f"`{k}` to the rule's binder `{v}`, and the read ranges over the road users that quantifier admits instead")
                elif v not in binders and len(again) > 1:
                    out.append(f"{where} reads {r.show()} inside {len(again)} quantifiers that bind `{v}`: the innermost re-binds the road "
                               f"user the record maps `{k}` to, so what the outer one states of it does not reach the read")
    for i, c in enumerate(comps):
        if i not in read:
            out.append(f"no formula of the rule reads `{c.get('rule')}` {_show_composed(c, want(c))}, the record's composition on span "
                       f"{c.get('span')}")
    when = {c.get("name"): c.get("when") for c in cases}
    for u in unless_case_checks(node):
        c = {"as": "unless", "rule": u["rule"], "case": u["rule_case"], "map": u["map"]}
        if u["case"] in when and not any(_fits(c, r, -1) for r in _rule_reads(when[u["case"]])):
            out.append(f"case `{u['case']}`: its `when` does not read `{u['rule']}` {_show_composed(c, -1)}: a case on a span an "
                       "`unless` scopes conjoins that suspension")
    return out


def case_defects(node: Node, defects: list[list[str]], rows: list[list[str]]) -> list[str]:
    """Each declared case held to the rule's own verdicts on the witnesses (`Scenario.caseControls`):
    no witness breaks an invariant (a case holding where the rule is not engaged; a `requires` case
    holding where the conduct is not shown and the rule is not violated; a `permits` case holding
    where the act is shown and the rule is violated), and the witnesses exercise its controls: the
    positive one (`requires`: not showing the conduct where the case holds is violated; `permits`:
    the act shown where it holds is compliant), `met` for a `requires` case (showing the conduct
    there is compliant), `outside` (where the classes hold and the applicability does not, the case
    does not hold) and, for a node with an exception span not recorded as `lifts_duty`, `exception`
    (where the rule is engaged and an exception removes the duty, the case does not hold); an
    exception that lifts the duty leaves the rule not engaged, which `outside` exercises."""
    out = [f"case {r[0]}: {r[1]}" for r in defects if len(r) > 1]
    has_exception = any(s.get("role") == "exception" and node.exception_kind(s.get("id")) != "lifts_duty" for s in node.get("segmentation", []))
    for k, c in enumerate(node.get("cases", [])):
        got = {r[2] for r in rows if len(r) > 2 and r[1] == str(k)}
        want = (["positive", "met"] if c.get("kind") == "requires" else ["positive"]) + ["outside"] + \
               (["exception"] if has_exception and c.get("kind") == "requires" else [])
        for w in want:
            if w not in got:
                out.append(f"case {k} (`{c.get('name')}`, span {c.get('span')}): no witness exercises its `{w}` control")
    return out


def witness_trace_defects(col) -> list[str]:
    """What fails a witness's trace beyond its verdict: a measured relation it supplies that Core
    computes from the scene (`RELCHECK`: a hand-written trace supplies only what Core cannot compute),
    and a window holding no observation to judge (`NOWINDOW`)."""
    return ([f"{r[0]} at t={r[1]} ({r[2]}): {r[3]}" for r in col("RELCHECK")]
            + [f"{r[0]}: its window holds no observation of the trace, so it judges nothing" for r in col("NOWINDOW")])


def divisions_by_measure(tree) -> list[str]:
    """Each division whose divisor reads a measured quantity, in an exported rule or concept body.
    A measurement can be zero (a straight road's curvature, a halted vehicle's speed), and a
    division by zero is unknown, never a verdict: the comparison is written with products."""
    out: list[str] = []

    def measures(x) -> list[str]:
        if isinstance(x, dict):
            return ([x["measure"]] if isinstance(x.get("measure"), str) else []) + [m for v in x.values() for m in measures(v)]
        return [m for v in x for m in measures(v)] if isinstance(x, list) else []

    def walk(x) -> None:
        if isinstance(x, dict):
            d = x.get("div")
            if isinstance(d, list) and len(d) == 2 and measures(d[1]):
                out.append(f"a division by a term that reads {', '.join(f'`{m}`' for m in sorted(set(measures(d[1]))))}: a measured quantity "
                           "can be zero, and a division by zero is unknown, never a verdict — multiply instead (a bound on a ratio "
                           "is a bound on a product: a radius below a bound is a curvature above the bound's reciprocal)")
            for v in x.values():
                walk(v)
        elif isinstance(x, list):
            for v in x:
                walk(v)
    walk(tree)
    return out


def forbidden_tokens(files) -> list[str]:
    """The forbidden keywords each file uses in code (comments and strings blanked)."""
    out = []
    for name, text in files:
        code = lean.code_only(text)
        for tok in FORBIDDEN_TOKENS:
            if re.search(r"(?<![A-Za-z_.])" + re.escape(tok) + r"(?![A-Za-z_])", code):
                out.append(f"{name} file contains `{tok}`")
    return out


class Cut:
    """A witness phase's output, whole or stopped at the deadline (`stopped`). Stopped, its rows decide
    only what more rows could not undo: a static check's row, a witness that did not pass, a trace
    defect; a check whose rows are incomplete (`reached`: the part's `TIME` row is printed) and a
    witness that did not run decide nothing, and a witness that did not run is never counted as
    passed. What they leave undecided is `GATE_TIMEOUT`."""

    def __init__(self, hout: str):
        self.stopped = lean.timed_out(hout)
        self.rows = [l.split("\t") for l in hout.splitlines() if "\t" in l]

    def col(self, tag: str) -> list[list[str]]:
        """The fields after the tag of every row tagged `tag`, in order."""
        return [r[1:] for r in self.rows if r[0] == tag]

    def reached(self, part: str) -> bool:
        return any(r[0] == "TIME" and len(r) > 1 and r[1] == part for r in self.rows)

    def note(self) -> list[str]:
        """What a verdict decided on a stopped phase's rows says about the stop."""
        if not self.stopped:
            return []
        missing = not_run(self.rows)
        return ["the evaluation was stopped at its deadline; the rows printed before it decide this verdict"
                + (f"; not run, never counted as passed: {', '.join(missing)}" if missing else "")]


def not_run(rows: list[list[str]]) -> list[str]:
    """The witnesses a harness lists (a node's `MANIFEST`, a concept's `WITNESS` rows) with no `SCEN` row."""
    listed = [(r[1], r[2] if r[0] == "WITNESS" else "") for r in rows if r[0] in ("MANIFEST", "WITNESS") and len(r) > 2]
    ran = {(r[1], r[2] if len(r) > 5 else "") for r in rows if r[0] == "SCEN" and len(r) > 4}
    return [f"{n} ({rule})" if rule else n for n, rule in listed if (n, rule) not in ran]


def _harness_seconds(work: Path) -> float:
    """The wall time of the task's latest run of the witness phase (`harness`), as `toolchain.jsonl`
    records it."""
    f = work / "toolchain.jsonl"
    rows = [json.loads(l) for l in f.read_text(encoding="utf-8").splitlines() if l.strip()] if f.exists() else []
    return next((float(r.get("seconds") or 0.0) for r in reversed(rows) if r.get("phase") == "harness"), 0.0)


def adequacy_phase(work: Path, toolchain: Callable, hout: str) -> "Verdict | str":
    """The harness's adequacy phase, run once the witness phase's rows (`hout`) reject nothing, with
    what the witness phase left of `GATE_DEADLINE`: its output, or the verdict on its run (a
    deadline, when nothing or not enough was left, is `GATE_TIMEOUT`)."""
    spent = _harness_seconds(work)
    left = GATE_DEADLINE - spent
    took = f"the witness phase took {spent:.0f} s of the {GATE_DEADLINE:.0f} s deadline"
    if left <= 0:
        return Verdict(GATE_TIMEOUT, [f"{took}; none was left for the adequacy check"] + evaluation_progress(hout))
    ran = toolchain(phase="adequacy", timeout=left)
    if isinstance(ran, Verdict):
        return ran
    _out, aout = ran
    _save_output(work, "adequacy", aout)
    if ended(aout, "adequacy"):
        return aout
    if lean.timed_out(aout):
        first, *rest = aout.splitlines()
        return Verdict(GATE_TIMEOUT, [first, f"{took}; the adequacy phase had the {left:.0f} s left"]
                       + evaluation_progress("\n".join([hout] + rest)))
    return Verdict(INFRA, ["gate harness did not run (the adequacy phase)"] + aout.splitlines()[:3])


def _ms(v: str) -> int:
    try:
        return int(v)
    except ValueError:
        return 0


def evaluation_progress(hout: str) -> list[str]:
    """What a gate harness stopped at its deadline had printed: the part it was in (each part ends
    with its `TIME` row: the occurrences, for a node, the static checks, the trace lint, the
    witnesses, one row each and `TIME witnesses` after them, a concept's supersession check, then,
    in the adequacy phase, the adequacy check from `TIME adequacy_start` to `TIME adequacy`), the
    witnesses that passed, did not pass and did not run, with their time, and, stopped in the
    adequacy check, when it began and its input (`ADEQ_SIZE`: the leaves it mutates and the decided
    witnesses it re-runs). Only what the harness printed; no cause is inferred."""
    rows = [l.split("\t") for l in hout.splitlines() if "\t" in l]
    times = {r[1]: _ms(r[2]) for r in rows if r[0] == "TIME" and len(r) >= 3}
    scen = [r[1:] for r in rows if r[0] == "SCEN" and len(r) >= 5]
    witness_ms = [(k.split(":", 1)[1], v) for k, v in times.items() if k.startswith("scenario:")]
    ok = lambda sc: sc[-1] == "ok" and sc[-3] == sc[-2]
    passed, failed = [sc for sc in scen if ok(sc)], [sc for sc in scen if not ok(sc)]
    named = lambda sc: f"{sc[1]}/{sc[0]}" if len(sc) == 5 else sc[0]
    node = any(r[0] == "RULEJSON" for r in rows)
    if node and "occurrences" not in times:
        part = "the variable occurrences, before the static checks"
    elif "checks" not in times:
        part = "the static checks"
    elif "lint" not in times:
        part = "the trace lint"
    elif "witnesses" not in times:
        part = f"the witnesses, after {len(witness_ms)} had finished"
    elif not ended(hout, "witnesses"):
        part = "the end of the witness phase" if node else "the supersession check"
    elif "adequacy_start" not in times:
        part = "the adequacy phase, before the adequacy check began"
    elif "adequacy" not in times:
        part = "the adequacy check"
    else:
        part = "the end of the adequacy phase"
    out = [f"the evaluation was stopped in {part}"]
    slow = max(witness_ms, key=lambda kv: kv[1]) if witness_ms else None
    out.append(f"{len(passed)} witness(es) passed and {len(failed)} did not; the {len(witness_ms)} that finished took "
               f"{sum(v for _k, v in witness_ms) / 1000:.1f} s" + (f" in all, the slowest `{slow[0]}` {slow[1] / 1000:.1f} s" if slow else ""))
    if failed:
        out.append("not passed: " + "; ".join(f"{named(sc)}: " + (f"expected {sc[-3]}, got {sc[-2]}" if sc[-1] == "ok" else sc[-1])
                                             for sc in failed[:6]))
    missing = not_run(rows)
    if missing:
        out.append(f"not run: {', '.join(missing)}")
    if "adequacy_start" in times and "adequacy" not in times:
        size = [r[1:] for r in rows if r[0] == "ADEQ_SIZE" and len(r) >= 4]
        out.append(f"the adequacy check began {times['adequacy_start'] / 1000:.1f} s after the adequacy phase's program started "
                   "and did not finish: "
                   + "; ".join(f"`{z[0]}` has {z[1]} leaves, each replaced by true and by false and judged on its {z[2]} decided witness(es)"
                               for z in size))
    return out


def harness_failure(hout: str) -> Verdict:
    """A gate harness that evaluated the candidate and did not end its phase. One that ran out of time
    is the candidate's: its formulas take longer to evaluate on its witnesses than the gate allows,
    and the details give what the harness printed before the deadline (`evaluation_progress`).
    Every other failure `_toolchain` has attributed already; what is left is the toolchain's."""
    if lean.timed_out(hout):
        return Verdict(GATE_TIMEOUT, [hout.splitlines()[0]] + evaluation_progress(hout))
    return Verdict(INFRA, ["gate harness did not run"] + hout.splitlines()[:3])


#: Operators whose reading starts at an observed event: an edge, a past-time "since", the time, the
#: distance or the heading change since a formula rose or held, edges counted since one, and edges
#: counted in a window behind. The step bound of `heading_since` is a sampling standard, not a window:
#: it never stands as a look-back length.
ONSET_OPERATORS = {"rises", "since", "since_rise", "count", "count_within", "distance_while", "heading_since"}
#: Operators whose `length` is a window behind the judged observation. `within` and `until_within`
#: look ahead and are not among them.
LOOKBACK_OPERATORS = {"holds_for", "once_within", "count_within", "at_last"}
#: The parameter position of each primitive that is a window behind the judged observation, from the
#: primitive's semantics: the heading change is taken over the window behind. A closest-approach
#: horizon projects motion ahead and is no look-back; the other primitives take no time parameter.
LOOKBACK_PRIMITIVE_PARAMS = {"prim_heading_change": 0}


#: The operators that integrate over sampling intervals, with the key of their step bound in Core's
#: export: each step bound is the acquisition profile's reviewed parameter.
STEP_OPERATORS = {"heading_since": "max_step", "duration_within": "step"}


def step_bounds(x) -> list[tuple[str, object]]:
    """The step bound of every `heading_since` and `duration_within` in a formula or term as Core
    exports it, with its operator, at any depth (walked with an explicit stack, so no nesting hides
    one)."""
    out, stack = [], [x]
    while stack:
        y = stack.pop()
        if isinstance(y, dict):
            out += [(op, y.get(key)) for op, key in STEP_OPERATORS.items() if op in y]
            stack.extend(reversed(list(y.values())))
        elif isinstance(y, list):
            stack.extend(reversed(y))
    return out


#: The refusal of a formula nested deeper than Python reads it: the static checks have not read it
#: whole, so nothing they would find is ruled out.
TOO_DEEP = ("the formula nests deeper than the gate's static checks can read: it is refused, not taken as passing; "
            "write it with less nesting")


def region_kinds_of(rows: list[list[str]]) -> dict[tuple[str, int], frozenset[str]]:
    """The harness's `REGIONKINDS` rows (`TraceLint.regionArgKinds` of the Core the gate built: name,
    argument index, the kinds admitted there), for the arguments where Core admits only some kinds."""
    return {(r[0], int(r[1])): frozenset(k for k in r[2].split(",") if k) for r in rows if len(r) >= 3}


def kinds_covered(parent: dict[str, str], k: str) -> set[str]:
    """The kind `k` and every kind refining it, by `surface.kind_refinements` (`parent`)."""
    out = set()
    for j in set(parent) | set(parent.values()) | {k}:
        i = j
        while i and i != k:
            i = parent.get(i)
        if i == k:
            out.add(j)
    return out


def region_kind_defects(tree, admitted: dict[tuple[str, int], frozenset[str]]) -> list[str]:
    """Every region a formula passes to an atom or a measure where Core admits only some kinds
    (`admitted`, from `region_kinds_of`), bound by a quantifier whose kind ranges over none of them:
    the quantifier's kind and every kind refining it meet no admitted kind. A region the formula does
    not quantify (a concept's region formal) is the caller's quantifier's, checked where the caller is
    gated."""
    from ..lean import surface
    if not admitted:
        return []
    parent = surface.kind_refinements()
    covers = lambda k: kinds_covered(parent, k)
    out: list[str] = []
    stack = [(tree, {})]
    while stack:
        x, env = stack.pop()
        if isinstance(x, list):
            stack.extend((y, env) for y in x)
            continue
        if not isinstance(x, dict):
            continue
        q = next((x[key] for key in ("exists_region", "forall_region") if key in x), None)
        if q is not None:
            env = {**env, x.get("var"): q.get("lit") if isinstance(q, dict) else None}
        name = x.get("atom") or x.get("measure")
        if isinstance(name, str):
            for i, a in enumerate(x.get("args") or []):
                adm = admitted.get((name, i))
                v = a.get("var") if isinstance(a, dict) else None
                k = env.get(v) if v is not None else None
                if adm is not None and k and not (covers(k) & adm):
                    out.append(f"`{name}` reads region `{v}`, quantified over `{k}`, at argument {i + 1}, where Core admits only "
                               f"{', '.join(f'`{s}`' for s in sorted(adm))}")
        stack.extend((y, env) for key, y in x.items() if isinstance(y, (dict, list)))
    return sorted(set(out))


def _flat(f, op: str) -> list:
    """The operands of a chain of `op` (`and`, `or`) as Core exports it, at any depth; a formula of
    another shape is its own single operand."""
    out, stack = [], [f]
    while stack:
        x = stack.pop()
        if isinstance(x, dict) and isinstance(x.get(op), list):
            stack.extend(reversed(x[op]))
        else:
            out.append(x)
    return out


def _arg_vars(args) -> list:
    return [a.get("var") if isinstance(a, dict) else None for a in args or []]


def _no_lane_occupied(f, lane: set[str]) -> tuple[set[str], set[str], str, list[dict]] | None:
    """`(users, intersections, l, filters)` where `f` states that a road user occupies no lane, or no
    lane that enters one of the intersections: `¬∃ lane l. rel_occupies u l [∧ st_lane_enters l j]`,
    or `∀ lane l. ¬(…)`, over a lane kind, the occupancy read now or at an instant the formula names
    (`since(φ, rel_occupies u l)`, as the carrier's own occupancy may be). `filters` are its other
    conjuncts, atoms on `l` the caller holds to the carrier's own; None for any other formula."""
    if not isinstance(f, dict):
        return None
    if isinstance(f.get("not"), dict) and "exists_region" in f["not"]:
        q, body = f["not"], f["not"].get("body")
    elif "forall_region" in f and isinstance(f.get("body"), dict) and "not" in f["body"]:
        q, body = f, f["body"]["not"]
    else:
        return None
    kind = q.get("exists_region") or q.get("forall_region")
    if not (isinstance(kind, dict) and kind.get("lit") in lane):
        return None
    l, users, js, filters = q.get("var"), set(), set(), []
    for c in _flat(body, "and"):
        vs = _arg_vars(c.get("args")) if isinstance(c, dict) else []
        if isinstance(c, dict) and c.get("atom") == "st_lane_enters" and len(vs) == 2 and vs[0] == l and vs[1]:
            js.add(vs[1])
            continue
        occ = set()
        stack = [c]
        while stack:
            x = stack.pop()
            if isinstance(x, dict):
                xs = _arg_vars(x.get("args")) if x.get("atom") == "rel_occupies" else []
                if len(xs) == 2 and xs[1] == l and xs[0]:
                    occ.add(xs[0])
                stack.extend(y for y in x.values() if isinstance(y, (dict, list)))
            elif isinstance(x, list):
                stack.extend(x)
        if occ:
            users |= occ
        elif isinstance(c, dict) and isinstance(c.get("atom"), str) and l in vs:
            filters.append(c)
        else:
            return None
    return (users, js, l, filters) if users else None


def _lane_test(f, v: str, lane: set[str]) -> bool:
    """`f` has a conjunct that makes region `v` a lane: `st_lane v` (or a kind refining a lane), or
    `∃ lane k. … ∧ same v k ∧ …`."""
    for c in _flat(f, "and"):
        if not isinstance(c, dict):
            continue
        if c.get("atom") in {f"st_{k}" for k in lane} and _arg_vars(c.get("args"))[:1] == [v]:
            return True
        kind = c.get("exists_region")
        if isinstance(kind, dict) and kind.get("lit") in lane and any(
                isinstance(x, dict) and isinstance(x.get("same"), list) and sorted(map(str, _arg_vars(x["same"]))) == sorted([v, str(c.get("var"))])
                for x in _flat(c.get("body"), "and")):
            return True
    return False


def _lane_first_scan(tree, roots: dict[str, tuple], carriers_of) -> dict:
    """One walk of a formula for the lane-first check. `roots` binds region formals (name → key);
    `carriers_of(name)` gives a concept's carrier formals and occupancy ties, or None. Returns the
    region binders (key → kind), the carrier reads (key, variable, atom, intersection, concept, trail),
    the occupancy ties (key → road user → trails; an occupancy negated in place takes no carrier), the
    atoms each binder's scope reads, and the disjunctions with the bindings they see."""
    binders: dict = {}
    scopes: dict = {r: tree for r in roots.values()}
    reads: list[tuple] = []
    ties: dict = {}
    ors: list[tuple] = []
    stack = [(tree, dict(roots), None)]
    while stack:
        x, env, trail = stack.pop()
        if isinstance(x, list):
            stack.extend((y, env, trail) for y in x)
            continue
        if not isinstance(x, dict):
            continue
        q = next((x[key] for key in ("exists_region", "forall_region") if key in x), None)
        if q is not None:
            key = len(binders)
            binders[key] = q.get("lit") if isinstance(q, dict) else None
            scopes[key] = x
            env = {**env, x.get("var"): key}
        name = x.get("atom") or x.get("measure") or x.get("quantity") or x.get("derived")
        vs = _arg_vars(x.get("args")) if isinstance(name, str) else []
        if name == "rel_occupies" and len(vs) == 2 and vs[1] in env and vs[0] and not (trail and trail[1] == "not"):
            ties.setdefault(env[vs[1]], {}).setdefault(vs[0], []).append(trail)
        if name in LANE_FIRST_READS and len(vs) > LANE_FIRST_READS[name] and vs[LANE_FIRST_READS[name]] in env:
            v = vs[LANE_FIRST_READS[name]]
            reads.append((env[v], v, name, vs[1] if name == "st_lane_enters" and len(vs) > 1 else None, None, trail))
        info = carriers_of(name) if isinstance(name, str) and name.startswith("drv_") else None
        if info:
            for pos, atom, jpos in info[0]:
                if pos < len(vs) and vs[pos] in env:
                    reads.append((env[vs[pos]], vs[pos], atom, vs[jpos] if jpos is not None and jpos < len(vs) else None, name, trail))
            for upos, cpos in info[1]:
                if max(upos, cpos) < len(vs) and vs[cpos] in env and vs[upos]:
                    ties.setdefault(env[vs[cpos]], {}).setdefault(vs[upos], []).append(trail)
        if isinstance(x.get("or"), list) and not (trail and trail[1] == "or"):
            ors.append((x, env))
        for key, y in x.items():
            if isinstance(y, list):
                stack.extend((z, env, (x, key, i, trail)) for i, z in enumerate(y))
            elif isinstance(y, dict):
                stack.append((y, env, (x, key, None, trail)))
    return {"binders": binders, "reads": reads, "ties": ties, "scopes": scopes, "ors": ors}


def _lane_first_guarded(scan: dict, read: tuple, users: set[str], lane: set[str]) -> bool:
    """Whether the formula holds the lane-first guard for one carrier read: a disjunction in the
    carrier's scope with a lane test on it beside `¬∃ lane l. rel_occupies u l [∧ st_lane_enters l j]`,
    or that negated existential as a conjunct beside the read or beside the occupancy that takes the
    carrier (so at the instant it is taken), or as the antecedent either is under. For
    `st_lane_enters` the existential reads no other intersection than the read's; an atom that narrows
    its lanes must narrow the carrier alike in the carrier's scope (`st_on_way l h` beside `st_on_way c h`).
    """
    key, v, atom, j, _concept, trail = read
    scope: set | None = None

    def narrowed(atoms: list[dict], l: str) -> bool:
        nonlocal scope
        if scope is None:
            scope, stack = set(), [scan["scopes"].get(key)]
            while stack:
                x = stack.pop()
                if isinstance(x, dict):
                    if isinstance(x.get("atom"), str):
                        scope.add(json.dumps({"atom": x["atom"], "args": x.get("args")}, sort_keys=True))
                    stack.extend(y for y in x.values() if isinstance(y, (dict, list)))
                elif isinstance(x, list):
                    stack.extend(x)
        return all(json.dumps({"atom": a["atom"], "args": [{"var": v} if isinstance(b, dict) and b.get("var") == l else b
                                                          for b in a.get("args") or []]}, sort_keys=True) in scope for a in atoms)

    def holds(f) -> bool:
        n = _no_lane_occupied(f, lane)
        return bool(n and n[0] & users and (atom != "st_lane_enters" or not n[1] or j is None or j in n[1])
                    and (not n[3] or narrowed(n[3], n[2])))
    for o, env in scan["ors"]:
        if env.get(v) != key:
            continue
        ds = _flat(o, "or")
        if any(_lane_test(d, v, lane) and any(holds(c) for e in ds if e is not d for c in _flat(e, "and")) for d in ds):
            return True
    for t in [trail] + [t for u in users for t in scan["ties"].get(key, {}).get(u, [])]:
        while t:
            parent, k, i, t = t
            if k == "and" and i is not None:
                if any(holds(c) for c in _flat(parent["and"][1 - i], "and")):
                    return True
            elif k == "implies" and i == 1:
                if any(holds(c) for c in _flat(parent["implies"][0], "and")):
                    return True
    return False


def _formal_kind(body, v: str, parent: dict[str, str]) -> str | None:
    """The kind a body's conjunct gives its formal `v` (`st_<kind> v`), or None."""
    kinds = set(parent) | set(parent.values())
    for c in _flat(body, "and"):
        if isinstance(c, dict) and isinstance(c.get("atom"), str) and c["atom"][3:] in kinds and c["atom"].startswith("st_") \
                and _arg_vars(c.get("args"))[:1] == [v]:
            return c["atom"][3:]
    return None


def lane_first_defects(tree, accepted_concepts: dict[str, dict] | None = None, formals: list[dict] | None = None) -> list[str]:
    """Every carrier read the lane-first guard of `st.lane_enters` and `st.lane_direction` holds,
    written without it: a region bound over a kind that covers a lane and a kind that is not a lane
    (`travel_region`), tied to a road user's occupancy (`rel_occupies u c` in the quantifier's body,
    now or at an instant the formula names, not negated in place), and read as the carrier of `st_lane_enters`, `st_lane_direction`, `prim_region_offset_along` or
    `prim_region_gap_along`, directly or through a concept's carrier formal. A carrier fixed by a
    device or a way, not by occupancy, is not held, nor one bound over lanes only. A concept's region
    `formals` are the caller's quantifier's, checked where the caller is gated, unless the concept
    ties one to a road-user formal's occupancy: then the guard is written inside the concept, unless
    the body's own kind test (`st_<kind> c`) keeps the formal to lanes or off them."""
    from ..lean import surface
    parent = surface.kind_refinements()
    lane = kinds_covered(parent, "lane")
    wide = lambda k: k is not None and "lane" in kinds_covered(parent, k) and bool(kinds_covered(parent, k) - lane)
    by_name = {cid.replace(".", "_"): rec for cid, rec in (accepted_concepts or {}).items()}
    memo: dict[str, tuple | None] = {}

    def carriers_of(name: str):
        """A concept's carrier formals `(position, atom, intersection position)`, those it does not
        guard itself, and its occupancy ties `(road-user position, region position)`."""
        if name in memo:
            return memo[name]
        memo[name] = None
        rec = by_name.get(name)
        if not rec:
            return None
        args = [a.get("name") for a in rec.get("args") or [] if isinstance(a, dict)]
        tracks = {a.get("name") for a in rec.get("args") or [] if isinstance(a, dict) and a.get("sort") == "track"}
        regions = [a.get("name") for a in rec.get("args") or [] if isinstance(a, dict) and a.get("sort") == "region"]
        body = rec.get("body_json")
        scan = _lane_first_scan(body, {r: ("formal", r) for r in regions}, carriers_of)
        carriers = []
        for read in scan["reads"]:
            key, v, atom, j = read[:4]
            kind = _formal_kind(body, v, parent)
            if key != ("formal", v) or not (kind is None or wide(kind)):
                continue
            users = scan["ties"].get(key, {}).keys() & tracks
            if users and _lane_first_guarded(scan, read, users, lane):
                continue
            carriers.append((args.index(v), atom, args.index(j) if j in args else None))
        ties = [(args.index(u), args.index(c[1])) for c, us in scan["ties"].items() if isinstance(c, tuple) for u in us if u in tracks]
        memo[name] = (carriers, ties) if carriers or ties else None
        return memo[name]

    roots = {a.get("name"): ("formal", a.get("name")) for a in formals or [] if isinstance(a, dict) and a.get("sort") == "region"}
    tracks = {a.get("name") for a in formals or [] if isinstance(a, dict) and a.get("sort") == "track"}
    scan = _lane_first_scan(tree, roots, carriers_of)
    out: list[str] = []
    for read in scan["reads"]:
        key, v, atom, j, concept, _trail = read
        formal = isinstance(key, tuple)
        kind = _formal_kind(tree, v, parent) if formal else scan["binders"].get(key)
        users = scan["ties"].get(key, {}).keys() & tracks if formal else set(scan["ties"].get(key, {}))
        if not users or not (wide(kind) or formal and kind is None) or _lane_first_guarded(scan, read, users, lane):
            continue
        u = sorted(users)[0]
        enters = atom == "st_lane_enters"
        guard = f"st_lane {v} ∨ ¬∃ lane l. rel_occupies {u} l" + (f" ∧ st_lane_enters l {j or 'j'}" if enters else "")
        where = f"the formal `{v}`" + (f" (`{kind}`)" if kind else "") if formal else f"`{v}`, quantified over `{kind}`"
        out.append(f"`{atom}`" + (f" (through `{concept}`)" if concept else "") + f" reads as its carrier {where}, taken from the occupancy "
                   f"of `{u}`, without the lane-first guard ({'st.lane_enters' if enters else 'st.lane_direction'}): write "
                   f"`{guard}` with it, so that where `{u}` occupies a lane{' that enters ' + (j or 'j') if enters else ''}, the lane "
                   "decides, and a roadway, shoulder or bicycle lane or path beneath it is never read")
    return sorted(set(out))


def deep_checks(run) -> list[str]:
    """The defects `run` finds on exported formulas, or the refusal `TOO_DEEP` when parsing or walking
    them exceeds Python's recursion limit."""
    try:
        return run()
    except RecursionError:
        return [TOO_DEEP]


def rule_step_defects(node_id: str, rule_json, profile: str | None, reading) -> list[str]:
    """A step bound of `heading_since` or `duration_within` is a sampling standard of the recordings,
    shared by every rule of the run: on the rule with its concept calls expanded (`RULEXJSON`), every
    one is exactly the reading parameter the run's acquisition profile names, and the reading holds
    that parameter as a value the operator reviewed. A literal, any other parameter or an expression
    is refused, as is a rule reading either operator in a run whose profile does not resolve. Empty
    for a rule that reads neither."""
    from ..model import acquisition as acq
    steps = step_bounds(rule_json)
    if not steps:
        return []
    ops = " and ".join(f"`{op}`" for op in STEP_OPERATORS if any(o == op for o, _ in steps))
    try:
        param = acq.step_parameter(profile)
    except acq.ProfileError as e:
        return [f"{node_id}: the rule reads {ops}, and {e}; until the operator names a profile with a reviewed "
                f"parameter, no rule of this run may read {ops.replace(' and ', ' or ')}"]
    want = {"param": param}
    out = [f"{node_id}: a `{op}` step bound is {json.dumps(s, sort_keys=True)}; under the run's acquisition profile "
           f"`{profile}` it is the operator-reviewed parameter `{param}`, written `.param \"{param}\"` in the rule or passed to "
           "the step formal of the concept that reads it: no literal, no other parameter, no expression"
           for op, s in steps if s != want]
    data = getattr(reading, "data", None) or {}
    return list(dict.fromkeys(out)) + [f"{node_id}: {d}" for d in acq.review_defects(param, data)]


def concept_step_defects(cid: str, body_json, formals: list[str]) -> list[str]:
    """A shared concept serves every caller, so it takes the step bound of each `heading_since` and
    `duration_within` in its expanded body from its caller, as one of its own formal parameters; the
    caller's node gate then holds the actual to the run's acquisition-profile parameter. A literal
    there, written in the body or given to a concept it calls, is refused."""
    out = [f"{cid}: a `{op}` step bound is {json.dumps(s, sort_keys=True)}; a shared concept takes it from its caller "
           f"as one of its formal parameters ({', '.join(f'`{f}`' for f in formals) or 'it declares none'}), and the caller passes "
           "the run's acquisition-profile parameter: no literal, here or given to a concept it calls"
           for op, s in step_bounds(body_json)
           if not (isinstance(s, dict) and set(s) == {"param"} and s["param"] in formals)]
    return list(dict.fromkeys(out))


def act_support_defects(act: dict | None, body_json) -> list[str]:
    """Whether a concept's body supports the act its record declares, read on the body as Core
    expands it (`Concept.expand`: every called concept inlined with its actuals substituted, so a
    formal forwarded to a callee appears where the callee reads it). A window boundary needs the
    window formal, as it stands, to be the length of a look-back: the window behind of `holds_for`,
    `once_within`, `count_within` or `at_last` over time, or a primitive's look-back parameter. An event boundary needs an
    operator that starts at an observed event. This is a capability precheck: it does not show that
    the onset the record declares is the one the body anchors to. Empty when the body supports the
    declaration, or when the record declares no act."""
    if not isinstance(act, dict):
        return []
    window = {"param": act.get("window")}
    found = {"window": False, "event": False}

    def visit(x, depth=0) -> None:
        if depth > 200:
            return
        if isinstance(x, dict):
            if any(x.get(op) == "time" for op in LOOKBACK_OPERATORS) and x.get("length") == window:
                found["window"] = True
            pos = LOOKBACK_PRIMITIVE_PARAMS.get(x.get("quantity")) if isinstance(x.get("quantity"), str) else None
            ps = x.get("params") or []
            if pos is not None and len(ps) > pos and ps[pos] == window:
                found["window"] = True
            if any(k in x for k in ONSET_OPERATORS):
                found["event"] = True
            for v in x.values():
                visit(v, depth + 1)
        elif isinstance(x, list):
            for v in x:
                visit(v, depth + 1)
    visit(body_json)
    if act.get("boundary") == "window" and not found["window"]:
        return [f"the record declares a window act over `{act.get('window')}`, but the expanded body never reads that parameter as "
                "the length of a window behind the judged observation (`holds_for`, `once_within`, `count_within` or `at_last` over time, or a primitive's "
                "look-back parameter); a window ahead, a horizon of projected motion or another use is no look-back"]
    if act.get("boundary") == "event" and not found["event"]:
        return ["the record declares an act that starts at its observed onset, but the expanded body reads no operator that "
                f"starts at an event ({', '.join(sorted(ONSET_OPERATORS))}): write the onset, or report `no_operator` on the "
                "words of the contract the language cannot state"]
    return []


def occasion_window_defects(node: Node, rule_json, concepts: dict[str, dict] | None) -> list[str]:
    """Whether a node's window occasion reads the window its acts are recognized over: every call of
    each occasion act in the rule passes, at the position of the formal the act's record declares
    as its window, the occasion's `window` parameter itself. Read on the rule as written, where each
    call's actuals stand at their formals' positions; a parameter of the right unit that is not the
    one passed is no binding. Empty for an event boundary or without an occasion."""
    occ = node.get("occasion")
    if not isinstance(occ, dict) or node.occasion_boundary() != "window":
        return []
    acts = occ.get("act") if isinstance(occ.get("act"), list) else [occ.get("act")]
    want = {"param": occ.get("window")}
    out = []
    for cid in acts:
        rec = (concepts or {}).get(cid)
        decl = rec.get("act") if isinstance(rec, dict) else None
        if not isinstance(decl, dict) or decl.get("boundary") != "window":
            out.append(f"occasion act `{cid}`: its record declares no window act, so the occasion's window cannot be bound to it")
            continue
        formals = [f.get("name") for f in rec.get("params", [])]
        if decl.get("window") not in formals:
            out.append(f"occasion act `{cid}`: its declared window `{decl.get('window')}` is not one of its formals {formals}")
            continue
        pos, lean = formals.index(decl["window"]), cid.replace(".", "_")
        calls = []

        def visit(x) -> None:
            if isinstance(x, dict):
                if lean in (x.get("derived"), x.get("quantity")):
                    calls.append(x.get("params") or [])
                for v in x.values():
                    visit(v)
            elif isinstance(x, list):
                for v in x:
                    visit(v)
        visit(rule_json)
        if not calls:
            out.append(f"occasion act `{cid}` is not called by the rule, so its window cannot be bound to the occasion's `{occ.get('window')}`")
        for ps in calls:
            got = ps[pos] if len(ps) > pos else None
            if got != want:
                out.append(f"occasion act `{cid}` is called with {got!r} for its window `{decl['window']}`, but the occasion reads the "
                           f"act over `{occ.get('window')}`: pass the occasion's window to the act, or declare the window the act is "
                           "recognized over")
    return out


def param_mismatches(formula_json, concepts: dict[str, dict] | None, literals: list[dict]) -> list[str]:
    """What a concept call passes for a parameter the concept declares, apart from its unit (which
    the Core unit check holds): a named parameter, or a figure declared in `literals` in the declared
    unit. Any other literal, zero included, stands in for a magnitude the reading should hold."""
    from fractions import Fraction
    from ..model import units
    core = lambda u: units.FACTORS[u][0] if u in units.FACTORS else None
    declared = set()
    for lit in literals:
        try:
            c, v = units.to_core(lit.get("value"), lit.get("unit", ""))
            declared.add((v, c))
        except (KeyError, ValueError):
            pass
    by_name = {cid.replace(".", "_"): rec for cid, rec in (concepts or {}).items()}
    out: list[str] = []

    def visit(x) -> None:
        if isinstance(x, dict):
            name = x.get("derived") or x.get("quantity")
            rec = by_name.get(name) if isinstance(name, str) else None
            for f, t in zip(rec.get("params", []) if rec else [], x.get("params", [])):
                want, what = core(f.get("unit", "")), f"`{name}` parameter `{f.get('name')}` ({f.get('unit')})"
                if isinstance(t, dict) and "lit" in t:
                    q = Fraction(int(t["lit"]["num"]), int(t["lit"]["den"]))
                    u = units.core_of_tag(t.get("unit")) or t.get("unit")
                    if u != want or (q, u) not in declared:
                        out.append(f"{what} is passed the literal {q} {t.get('unit')}, which no declared figure is: "
                                   f"a magnitude the text leaves open is a parameter of the reading, in {f.get('unit')}")
            for v in x.values():
                visit(v)
        elif isinstance(x, list):
            for v in x:
                visit(v)
    visit(formula_json)
    return out


def unanchored_variables(groups: list[list[str]], binders: list[str]) -> list[str]:
    """Quantifier variables (`?v` groups) not connected to a binder or a composition (`$`) through
    the occurrence groups, by union-find over shared variables."""
    parent: dict[str, str] = {}
    def find(x: str) -> str:
        parent.setdefault(x, x)
        while parent[x] != x:
            parent[x] = parent[parent[x]]; x = parent[x]
        return x
    def union(a: str, b: str) -> None:
        parent[find(a)] = find(b)
    quantified: list[str] = []
    for g in groups:
        vs = [v for v in g if v]
        if len(vs) == 1 and vs[0].startswith("?"):
            quantified.append(vs[0][1:]); continue
        for v in vs[1:]:
            union(vs[0], v)
    anchored = {find(b) for b in binders} | {find("$")}
    seen: list[str] = []
    for v in quantified:
        if v not in seen and find(v) not in anchored:
            seen.append(v)
    return seen


def rule_unanchored(binders: list[str], occ_rows: list[list[str]]) -> list[str]:
    """The anchoring defects of a rule, from its `OCC` rows (a group, then the key of its formula):
    the groups of each formula (a binder's class, the applicability, the obligation, a case's `when`
    or `shown`) in a union-find of their own, the binders and the compositions (`$`) the only roots
    the formulas share."""
    by_formula: dict[str, list[list[str]]] = {}
    for row in occ_rows:
        by_formula.setdefault(row[1] if len(row) > 1 else "", []).append(row[0].split(",") if row and row[0] else [])
    def where(key: str) -> str:
        if key.startswith("class "):
            return f"the class of binder `{key[6:]}`"
        if key.startswith("case "):
            case, _, part = key[5:].rpartition(" ")
            return f"the `{part}` of case `{case}`"
        return f"the {key or 'formula'}"
    return [f"in {where(key)}, the quantified variable `{v}` shares no atom with a binder, nor with a variable of that formula "
            "that does: the region, device or user it ranges over is any in the scene, not the subject's — tie it in that "
            "formula through `rel_occupies`, `st_region_geometry_distance`, `dev_governs` or a relation to a binder; a negated "
            "`same` ties nothing, and a relation in another formula of the rule does not anchor it (the record's claims are "
            "already checked)" for key, groups in by_formula.items() for v in unanchored_variables(groups, binders)]


# =============================================================================================
# Concepts: the gate for a concept node — two files, the same
# steps as a rule, plus the cycle, supersession and duplicate checks.
# =============================================================================================
CONCEPT_VERDICTS = ["SCOPE_VIOLATION", "TEST_ADD_ONLY", "BUILD_FAIL", "UNSOUND", "CONCEPT_CYCLE", "CHECK_FAIL",
                    "UNANCHORED_VARIABLE", "DECLARATION_MISMATCH", "UNCLAIMED_ATOM", "UNUSED_CLAIM", "BARE_LITERAL",
                    "WITNESS_FAIL", "SUPERSESSION_NO_DIFF", "DUPLICATE_CONCEPT", "VACUOUS", "UNEXPRESSED", "PARAM_MISMATCH",
                    "GATE_TIMEOUT", "OK"]
ALLOWED_CONCEPT_IMPORTS = {"TrafficSpec.Core.Language.Concept"}


def _concept_harness_source(cid: str, reading_json_path: Path, registry: tuple[str, str]) -> str:
    """The concept's gate harness; `registry` as for a node's."""
    ns, wns = nodeid.concept_namespace(cid), nodeid.concept_witness_namespace(cid)
    head = _harness_head(registry, (nodeid.concept_module(cid), nodeid.concept_witness_module(cid)),
                         (f"{ns}.concept", f"{wns}.instances", f"{wns}.scenarios"), (), ())
    return head + f'''  let c := {ns}.concept
  let cs := (allConcepts.filter (·.id != c.id)) ++ [c]
  let insts := {wns}.instances
  let scs := {wns}.scenarios
{_read_reading(reading_json_path)}
  let instRules := insts.filterMap (Concept.asRule cs)
  let rules := allRules ++ instRules
  let scs' := scs.map fun sc => {{ sc with reading := ρ }}
  if args == ["adequacy"] then
    for r in instRules do
      IO.println s!"ADEQ_SIZE\\t{{r.id}}\\t{{r.applicability.leafCount + r.obligation.leafCount}}\\t{{(scs'.filter fun sc => sc.rule == r.id && sc.expected.tag != "unknown").length}}"
    let tAdq ← IO.monoMsNow
    IO.println s!"TIME\\tadequacy_start\\t{{tAdq - tMain}}"
    out.flush
    for r in instRules do
      for u in Adequacy.unexercised rules r (scs'.filter (·.rule == r.id)) cs do IO.println s!"ADEQ\\t{{r.id}}: {{u}}"; out.flush
    IO.println s!"TIME\\tadequacy\\t{{(← IO.monoMsNow) - tAdq}}"
    out.flush
    IO.println "DONE"
    return
  IO.println s!"DECL\\t{{(Concept.toJson c).compress}}"
  IO.println s!"ATOMS\\t{{String.intercalate "," c.atoms}}"
  IO.println s!"READS\\t{{String.intercalate "," (Formula.atoms (Concept.expand cs c.bodyFormula)).eraseDups}}"
  IO.println s!"AGGREGATES\\t{{String.intercalate "\\t" (Concept.aggregateIds cs c)}}"
  IO.println s!"HARDAGG\\t{{String.intercalate "\\t" (Formula.aggregateIds (Concept.expand cs c.bodyFormula)).eraseDups}}"
  let bodyJson := match c.body with
    | .formula φ => (Formula.toJson (Concept.expand cs φ)).compress
    | .quantity t => (Term.toJson (Concept.expandTerm cs t)).compress
  IO.println s!"BODY\\t{{bodyJson}}"
  let rawBody := match c.body with
    | .formula φ => Formula.toJson φ
    | .quantity t => Term.toJson t
  IO.println s!"RAWBODY\\t{{rawBody.compress}}"
  for ((n, i), ks) in TraceLint.regionArgKinds do
    if let some ks := ks then IO.println s!"REGIONKINDS\\t{{n}}\\t{{i}}\\t{{String.intercalate "," (ks.map (·.toString))}}"
  for sc in scs do IO.println s!"WITNESS\\t{{sc.name}}\\t{{sc.rule}}"
  out.flush
  let tChk ← IO.monoMsNow
  for g in occF c.bodyFormula do IO.println s!"OCC\\t{{String.intercalate "," g}}"
  for (q, u) in Formula.literals c.bodyFormula do IO.println s!"LITERAL\\t{{q.num}}/{{q.den}}\\t{{repr u}}"
  for id in Concept.onCycle cs do IO.println s!"CYCLE\\t{{id}}"
  for e in Concept.check cs c do IO.println s!"CHECK\\t{{e}}"
  for e in Concept.checkReading cs c ρ do IO.println s!"READING\\t{{e}}"
  for e in DimCheck.concept (DimCheck.envOf ρ cs c.params) c do IO.println s!"DIM\\t{{e.tag}}\\t{{e.render}}"
  for i in insts do
    for e in Concept.Instance.defects cs i do IO.println s!"CHECK\\t{{e}}"
    let regionFormals := ((cs.find? (·.id == i.concept)).map (·.regionFormals)).getD []
    match Concept.asRule cs i with
    | none => IO.println s!"INST\\t{{i.name}}\\tunfilled"
    | some r =>
      IO.println s!"INST\\t{{i.name}}\\tok"
      for e in Rule.check (rules.map (Concept.expandRule cs)) (Concept.expandRule cs r) regionFormals do IO.println s!"CHECK\\t{{e}}"
    if let some ci := cs.find? (·.id == i.concept) then
      for sc in scs.filter (·.rule == i.name) do
        for e in Concept.regionDefects ci sc.name sc.regions do IO.println s!"CHECK\\t{{e}}"
  IO.println s!"TIME\\tchecks\\t{{(← IO.monoMsNow) - tChk}}"
  out.flush
  let tLint ← IO.monoMsNow
  for sc in scs' do
    let τ := TraceLint.completeOccupancy sc.trace
    for e in TraceLint.checkTrace τ do IO.println s!"REF\\t{{sc.name}}\\t{{sc.rule}}\\t{{e}}"
    RelCheck.run sc.name τ
    if let some (a, b) := sc.window then
      if !(sc.trace.any fun s => decide (a ≤ s.t) && decide (s.t ≤ b)) then IO.println s!"NOWINDOW\\t{{sc.name}}"
  IO.println s!"TIME\\tlint\\t{{(← IO.monoMsNow) - tLint}}"
  out.flush
  let tWit ← IO.monoMsNow
  for sc in scs' do
    let tSc ← IO.monoMsNow
    match witnessRun rules sc cs with
    | .ok v => IO.println s!"SCEN\\t{{sc.name}}\\t{{sc.rule}}\\t{{sc.expected.tag}}\\t{{v.tag}}\\tok"
    | .error e => IO.println s!"SCEN\\t{{sc.name}}\\t{{sc.rule}}\\t{{sc.expected.tag}}\\t?\\t{{e}}"
    out.flush
    IO.println s!"TIME\\tscenario:{{sc.rule}}/{{sc.name}}\\t{{(← IO.monoMsNow) - tSc}}"
    out.flush
  IO.println s!"TIME\\twitnesses\\t{{(← IO.monoMsNow) - tWit}}"
  out.flush
  match c.supersedes with
  | none => pure ()
  | some old =>
    let csOld := allConcepts.filter (·.id != c.id)
    if !(csOld.any (·.id == old)) then IO.println s!"OLD\\tmissing {{old}}"
    for i in insts do
      let iOld : Concept.Instance := {{ i with concept := old, name := i.name ++ "#old" }}
      match Concept.asRule csOld iOld with
      | none => IO.println s!"DIFF\\t{{i.name}}\\tunfilled"
      | some rOld =>
        for sc in scs'.filter (fun sc => sc.rule == i.name && sc.name == "counterexample") do
          let scOld : Scenario := {{ sc with rule := rOld.id }}
          let status := match scOld.run (allRules ++ [rOld]) csOld with | .ok _ => "same" | .error _ => "differs"
          IO.println s!"DIFF\\t{{i.name}}\\t{{status}}"
  IO.println "DONE_WITNESSES"
'''


def hard_coded_aggregates(cid: str, ids: list[str]) -> list[str]:
    """A shared concept names no definition-scoped aggregate in its body. `ids` are the aggregate ids its
    body names as written, its calls expanded with its own formals left unfilled (`HARDAGG`): whether
    a road user is a member depends on the definition that governs each calling law, which no check of
    the concept alone can verify. A concept whose contract fixes the full range of a quantifier keeps
    it; where the contract leaves a member's class to the calling law, the road user is an exposed
    track formal, and that law states its class with its own admitted aggregate, which the calling
    law's gate holds against its reading and claims."""
    return [f"{cid}: the body names the definition-scoped aggregate `{a}` itself (here or in a concept it calls with that id); "
            "a shared concept names no aggregate, since membership depends on the definitions that govern each calling law: "
            "where the contract leaves a member's class to the calling law, expose that road user as a track formal, and the "
            "calling law states its class with its own admitted aggregate" for a in ids]


def _lean_concept_id(lean_name: str) -> str:
    """`drv_motion_halted` ↦ `drv.motion.halted` (the first two separators)."""
    parts = lean_name.split("_", 2)
    return ".".join(parts) if len(parts) == 3 else lean_name


def run_concept_gate(rec, reading: Reading, baseline: dict[str, str], work: Path, budget_used: int, budget: int,
                     mode: str = "train", accepted: dict[str, dict] | None = None) -> Verdict:
    """The gate for one concept record. `accepted` is the catalogue (for duplicates); `mode` `test` refuses a supersession."""
    from ..model.blueprint import CONCEPT_SCENARIOS
    from ..lean import surface, render_formula
    from ..model import units
    accepted = accepted or {}
    work.mkdir(parents=True, exist_ok=True)
    cid = rec.id
    rels = (nodeid.concept_path(cid), nodeid.concept_witness_path(cid))
    modules = (nodeid.concept_module(cid), nodeid.concept_witness_module(cid))
    namespaces = (nodeid.concept_namespace(cid), nodeid.concept_witness_namespace(cid))

    # 1. scope
    texts = _admitted(budget_used, budget, reading, baseline, work, "concept", rels, ALLOWED_CONCEPT_IMPORTS, modules[0], namespaces)
    if isinstance(texts, Verdict):
        return texts
    ctext, wtext = texts
    if rec.get("supersedes") and mode == "test":
        return Verdict("TEST_ADD_ONLY", [f"a test run adds concepts and supersedes none; `{rec.get('supersedes')}` keeps its body, the defect is recorded"])

    # 2. build, and 3. the harness run, as for a node
    only_nodes, only_concepts = task_registry(work)
    reg = dict(only_nodes=only_nodes, only_concepts=None if only_concepts is None else sorted(set(only_concepts) | {cid}),
               keep=task_keep(work) | {cid})
    toolchain = _harness_toolchain(work, reading, (("concept", ctext), ("witness", wtext)),
                                   lambda reading_json: _concept_harness_source(cid, reading_json, index_sync.registry_source(**reg)),
                                   modules, rels, namespaces)
    if isinstance(toolchain, Verdict):
        return toolchain
    ran = _witness_rows(work, toolchain, lambda: index_sync.write_index(**reg))
    if isinstance(ran, Verdict):
        return ran
    hout, cut = ran
    col = cut.col

    # 4. cycle, static check
    cyc = [r[0] for r in col("CYCLE")]
    if cyc:
        return Verdict("CONCEPT_CYCLE", cyc + cut.note())
    checks = [r[0] for r in col("CHECK")] + [r[0] for r in col("READING")] + [f"units: {r[1]}" for r in col("DIM")]
    checks += hard_coded_aggregates(cid, [a for row in col("HARDAGG") for a in row if a])
    checks += deep_checks(lambda: (divisions_by_measure(json.loads(col("BODY")[0][0]))
                                   + region_kind_defects(json.loads(col("BODY")[0][0]), region_kinds_of(col("REGIONKINDS")))
                                   + lane_first_defects(json.loads(col("BODY")[0][0]), accepted, rec.args())
                                   + concept_step_defects(cid, json.loads(col("BODY")[0][0]), [p.get("name") for p in rec.params()]))
                          if col("BODY") else [])
    if checks:
        return Verdict("CHECK_FAIL", checks + cut.note())
    if cut.stopped and not cut.reached("checks"):
        return harness_failure(hout)

    # 4b. anchoring within the body: quantified variables reach a track or region formal (the caller supplies both)
    roots = [a["name"] for a in rec.args() if a.get("sort") in ("track", "region")]
    if roots:
        unanchored = unanchored_variables([row[0].split(",") if row and row[0] else [] for row in col("OCC")], roots)
        if unanchored:
            return Verdict("UNANCHORED_VARIABLE", [f"in the body, the quantified variable `{v}` shares no atom with a track or region "
                                                   "formal of the concept, nor with a variable that does" for v in unanchored])

    # 5. declarations
    decl = json.loads(col("DECL")[0][0])
    mism = []
    ws = lambda s: " ".join(str(s or "").split())
    if decl["id"] != cid: mism.append(f"id {decl['id']} ≠ {cid}")
    if ws(decl["contract"]) != ws(rec.get("contract")): mism.append("contract differs from the record")
    if (decl.get("definition") or None) != (rec.get("definition") or None): mism.append("definition differs from the record")
    if decl["kind"] != rec.get("kind"): mism.append(f"kind {decl['kind']} ≠ {rec.get('kind')}")
    exp_args = [(a["name"], a["sort"], list(a.get("values", [])) if a.get("sort") == "literal" else []) for a in rec.args()]
    got_args = [(a["name"], a["sort"]["sort"], list(a["sort"].get("values", []))) for a in decl["args"]]
    if got_args != exp_args: mism.append(f"args {got_args} ≠ {exp_args}")
    exp_params = [(p["name"], units.json_tag(units.FACTORS[p["unit"]][0])) for p in rec.params()]
    got_params = [(p["name"], p["unit"]) for p in decl["params"]]
    if got_params != exp_params: mism.append(f"params {got_params} ≠ {exp_params}")
    rec_res = [ws(r.get("why", "")) for r in rec.get("residues", [])]
    decl_res = [ws(w) for w in decl["residues"]]
    missing_res = [w for w in rec_res if w not in decl_res]
    if missing_res: mism.append(f"residues of the record missing from the concept: {missing_res[:3]}")
    added_res = [w for w in decl_res if w not in rec_res]
    if added_res: mism.append(f"residues added to the concept: {added_res[:3]}; a residue is the record's — a reading you chose that the contract leaves open is a narrowing ⟨words of the contract, why⟩")
    contract_ws = ws(rec.get("contract"))
    narrowings = [n for n in decl.get("narrowings", []) if isinstance(n, dict)]
    for n in narrowings:
        if not ws(n.get("span")) or ws(n.get("span")) not in contract_ws: mism.append(f"narrowing on `{str(n.get('span', ''))[:60]}`, which is not a run of the contract's words")
        elif not str(n.get("why", "")).strip(): mism.append(f"narrowing on `{str(n.get('span'))[:60]}` states no why")
        elif n.get("kind", "reading") not in CONCEPT_NARROWING_KINDS:
            mism.append(f"narrowing on `{str(n.get('span'))[:60]}` has kind {n.get('kind')!r}; one of {sorted(CONCEPT_NARROWING_KINDS)}")
    if (decl.get("supersedes") or None) != (rec.get("supersedes") or None): mism.append("supersedes differs from the record")
    on_record = {narrowing_key(x) for x in rec.get("narrowings", []) if isinstance(x, dict)}
    narrowings = [n for n in narrowings if narrowing_key(n) not in on_record]
    if mism:
        return Verdict("DECLARATION_MISMATCH", mism)
    unexpressed = [n for n in narrowings if n.get("kind") in ("no_atom", "no_operator")]
    if unexpressed:
        return Verdict("UNEXPRESSED", [f"`{str(n.get('span'))[:80]}` ({n['kind']}): {str(n.get('why', ''))[:200]}" for n in unexpressed]
                       + ["the vocabulary or the language cannot state these words: the repair session retypes a formal the body "
                          "cannot honour, or withdraws the concept naming what is missing"],
                       extras={"unexpressed": unexpressed})

    # 6. claims and literals
    used = {a for a in col("ATOMS")[0][0].split(",") if a}
    claims = _claim_verdict(used, rec.claimed_names() | {r.replace(".", "_") for r in rec.refs()}, accepted, col("AGGREGATES"),
                            rec.claimed_atoms)
    if claims is not None:
        return claims
    lits = _literals(col("LITERAL"), rec.literals())       # the body or its rendering as a formula
    if isinstance(lits, Verdict):
        return lits
    used_lits, declared = lits
    if used_lits != declared:
        return Verdict("BARE_LITERAL", [f"body literals {[(str(q), u) for q, u in used_lits]} ≠ the record's declared literals {[(str(q), u) for q, u in declared]}; a magnitude is a formal parameter unless the record declares it"])
    mism = param_mismatches(json.loads(col("BODY")[0][0]), accepted, rec.get("literals", []))
    if mism:
        return Verdict("PARAM_MISMATCH", mism)
    mism = act_support_defects(rec.get("act"), json.loads(col("BODY")[0][0]))
    if mism:
        return Verdict("DECLARATION_MISMATCH", mism)

    # 7. witnesses
    fails = [f"instance {name}: a formal is unfilled" for name, status in col("INST") if status != "ok"]
    scen = col("SCEN")
    wanted = dict(CONCEPT_SCENARIOS)
    if rec.get("supersedes") and rec.get("counterexample"):
        wanted["counterexample"] = normalize_verdict((rec.get("counterexample") or {}).get("expected", "violated"))
    refs = {}
    for name, rule, msg in col("REF"):
        refs.setdefault((name, rule), []).append(msg)
    for name, _rule, expected, got, status in scen:
        if (name, _rule) in refs:         # a trace no adapter can write: its verdict is not considered
            fails.append(f"{name} ({_rule}): its trace is not one the adapter can produce: {'; '.join(refs[(name, _rule)][:3])}")
        elif status != "ok":
            fails.append(witness_failure(name, status))
        elif expected != got:
            fails.append(f"{name}: expected {expected}, got {got}")
        elif name in wanted and expected != wanted[name]:
            fails.append(f"{name}: the witness declares {expected}, the record requires {wanted[name]}")
    for name in wanted:
        if name not in {s[0] for s in scen} and not cut.stopped:
            fails.append(f"{name}: no witness of that name")
    fails += witness_trace_defects(col)
    if fails:
        return Verdict("WITNESS_FAIL", fails + cut.note())
    if cut.stopped:
        return harness_failure(hout)

    # 7b. a supersession differs from the old body on its counterexample; a fenced version is
    # superseded on its fence, whose evidence stands for a counterexample
    if rec.get("supersedes") and not (accepted.get(rec.get("supersedes")) or {}).get("fenced"):
        diffs = col("DIFF")
        if col("OLD") or not diffs or any(d[1] != "differs" for d in diffs):
            return Verdict("SUPERSESSION_NO_DIFF", [f"the old body gives the same verdict on the counterexample ({diffs})" if diffs else "no counterexample ran against the old body"])

    # 8. duplicates of the catalogue, by alpha-equivalence of the expanded body
    body_json = json.loads(col("BODY")[0][0])
    canonical = render_formula.canonical(body_json, [a["name"] for a in rec.args()], [p["name"] for p in rec.params()])
    for oid, orec in accepted.items():
        if oid != rec.get("supersedes") and not orec.get("fenced") and orec.get("canonical_body") == canonical:
            return Verdict("DUPLICATE_CONCEPT", [f"the body is alpha-equivalent to accepted `{oid}`: call it instead"])

    # Inspect raw syntax only: expanding a legitimate call would look like a copy.
    # Whole-body twins retain the existing DUPLICATE_CONCEPT routing above.
    if col("RAWBODY"):
        defects = deep_checks(lambda: reuse.inline_defects(json.loads(col("RAWBODY")[0][0]), accepted,
                              exclude={cid, rec.get("supersedes")}))
        if defects:
            return Verdict("CHECK_FAIL", defects)

    # 9. adequacy: the harness's second phase
    vacuous = _vacuous(work, toolchain, hout)
    if vacuous is not None:
        return vacuous
    atom_ids = set(surface.core_atom_ids())
    prim_reads = surface.primitive_reads()
    read_names = [n for n in col("READS")[0][0].split(",") if n]
    read_names += [a for n in read_names if n.startswith("prim_") for a in prim_reads.get(n, [])]
    reads = sorted({a for n in read_names for a in [surface.atom_id_of(n, atom_ids)] if a})
    refs = sorted({_lean_concept_id(n) for n in used if n.startswith("drv_") and nodeid.is_concept_id(_lean_concept_id(n))})
    return Verdict("OK", [f"{len(scen)} witnesses, {len(used)} names, reads {len(reads)} atom(s)"]
                   + ([f"narrowings declared by the coder: {len(narrowings)}"] if narrowings else []),
                   extras={"reads": reads, "refs": refs, "canonical_body": canonical, "body_json": body_json,
                           **({"narrowings_added": narrowings} if narrowings else {})})
