import TrafficSpec.Core
import TrafficSpec.Rules.NRS_484A.NRS_484A_450_2
import TrafficSpec.Rules.NRS_484B.NRS_484B_113_2
import TrafficSpec.Rules.NRS_484B.NRS_484B_127_1
import TrafficSpec.Rules.NRS_484B.NRS_484B_127_2
import TrafficSpec.Rules.NRS_484B.NRS_484B_127_3
import TrafficSpec.Rules.NRS_484B.NRS_484B_220_1
import TrafficSpec.Rules.NRS_484B.NRS_484B_227_1_o1
import TrafficSpec.Rules.NRS_484B.NRS_484B_227_1_o2
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_1
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_2
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_4_o1
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_4_o2
import TrafficSpec.Rules.NRS_484B.NRS_484B_253_o1
import TrafficSpec.Rules.NRS_484B.NRS_484B_253_o2
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_1_o1
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_1_o2
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_2_o1
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_2_o2
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_6a
import TrafficSpec.Rules.NRS_484B.NRS_484B_400_2a
import TrafficSpec.Rules.NRS_484B.NRS_484B_400_2b
import TrafficSpec.Rules.NRS_484B.NRS_484B_407
import TrafficSpec.Rules.NRS_484B.NRS_484B_413_2
import TrafficSpec.Rules.NRS_484B.NRS_484B_600_1a
import TrafficSpec.Rules.NRS_484B.NRS_484B_600_1c
import TrafficSpec.Rules.NRS_484B.NRS_484B_600_1e
import TrafficSpec.Concepts.interaction.following
import TrafficSpec.Concepts.interaction.overtaking
import TrafficSpec.Concepts.motion.backing
import TrafficSpec.Concepts.motion.halted
import TrafficSpec.Concepts.motion.heading_across_carrier
import TrafficSpec.Concepts.motion.heading_against_carrier
import TrafficSpec.Concepts.motion.speed_along_carrier
import TrafficSpec.Concepts.motion.stopping_distance
import TrafficSpec.Concepts.motion.turned_left_since_entering
import TrafficSpec.Concepts.motion.turning
import TrafficSpec.Concepts.motion.turning_to_reverse
import TrafficSpec.Concepts.motion.yawing_left
import TrafficSpec.Core.Runtime.Decode
import TrafficSpec.Core.Evidence.Builders
import TrafficSpec.Concepts.motion.backing
namespace TrafficSpec
def allRules : List Rule := [
  TrafficSpec.Rules.NRS_484A_450_2.rule,
  TrafficSpec.Rules.NRS_484B_113_2.rule,
  TrafficSpec.Rules.NRS_484B_127_1.rule,
  TrafficSpec.Rules.NRS_484B_127_2.rule,
  TrafficSpec.Rules.NRS_484B_127_3.rule,
  TrafficSpec.Rules.NRS_484B_220_1.rule,
  TrafficSpec.Rules.NRS_484B_227_1_o1.rule,
  TrafficSpec.Rules.NRS_484B_227_1_o2.rule,
  TrafficSpec.Rules.NRS_484B_250_1.rule,
  TrafficSpec.Rules.NRS_484B_250_2.rule,
  TrafficSpec.Rules.NRS_484B_250_4_o1.rule,
  TrafficSpec.Rules.NRS_484B_250_4_o2.rule,
  TrafficSpec.Rules.NRS_484B_253_o1.rule,
  TrafficSpec.Rules.NRS_484B_253_o2.rule,
  TrafficSpec.Rules.NRS_484B_257_1_o1.rule,
  TrafficSpec.Rules.NRS_484B_257_1_o2.rule,
  TrafficSpec.Rules.NRS_484B_257_2_o1.rule,
  TrafficSpec.Rules.NRS_484B_257_2_o2.rule,
  TrafficSpec.Rules.NRS_484B_307_6a.rule,
  TrafficSpec.Rules.NRS_484B_400_2a.rule,
  TrafficSpec.Rules.NRS_484B_400_2b.rule,
  TrafficSpec.Rules.NRS_484B_407.rule,
  TrafficSpec.Rules.NRS_484B_413_2.rule,
  TrafficSpec.Rules.NRS_484B_600_1a.rule,
  TrafficSpec.Rules.NRS_484B_600_1c.rule,
  TrafficSpec.Rules.NRS_484B_600_1e.rule
]
def allConcepts : List Concept := [
  TrafficSpec.Concepts.interaction.following.concept,
  TrafficSpec.Concepts.interaction.overtaking.concept,
  TrafficSpec.Concepts.motion.backing.concept,
  TrafficSpec.Concepts.motion.halted.concept,
  TrafficSpec.Concepts.motion.heading_across_carrier.concept,
  TrafficSpec.Concepts.motion.heading_against_carrier.concept,
  TrafficSpec.Concepts.motion.speed_along_carrier.concept,
  TrafficSpec.Concepts.motion.stopping_distance.concept,
  TrafficSpec.Concepts.motion.turned_left_since_entering.concept,
  TrafficSpec.Concepts.motion.turning.concept,
  TrafficSpec.Concepts.motion.turning_to_reverse.concept,
  TrafficSpec.Concepts.motion.yawing_left.concept
]
end TrafficSpec
open TrafficSpec Lean
namespace RelCheck
open TrafficSpec
def run (name : String) (τ : Trace) : IO Unit := do
  for s in τ do
    for m in s.relations do
      let cleared (f : MeasuredRelation → MeasuredRelation) : Scene :=
        { s with relations := s.relations.map fun x => if x.a == m.a && x.b == m.b then f x else x }
      if m.centreDistance.isSome && (rel_centre_distance (cleared fun x => { x with centreDistance := none }) m.a m.b).isSome then
        IO.println s!"RELCHECK\t{name}\t{s.t}\t{m.a}-{m.b}\trel_centre_distance: supplied, but Core computes it from the scene; remove it from the trace"
      if m.surfaceGap.isSome && (rel_surface_gap (cleared fun x => { x with surfaceGap := none }) m.a m.b).isSome then
        IO.println s!"RELCHECK\t{name}\t{s.t}\t{m.a}-{m.b}\trel_surface_gap: supplied, but Core computes it from the scene; remove it from the trace"
      if m.aAheadOfB.isSome && (rel_ahead_behind_in_lane (cleared fun x => { x with aAheadOfB := none }) m.a m.b).isSome then
        IO.println s!"RELCHECK\t{name}\t{s.t}\t{m.a}-{m.b}\trel_ahead_behind_in_lane: supplied, but Core computes it from the scene; remove it from the trace"
      if m.longitudinalOverlap.isSome && (rel_longitudinal_overlap (cleared fun x => { x with longitudinalOverlap := none }) m.a m.b).isSome then
        IO.println s!"RELCHECK\t{name}\t{s.t}\t{m.a}-{m.b}\trel_longitudinal_overlap: supplied, but Core computes it from the scene; remove it from the trace"
      if m.oncoming.isSome && (rel_oncoming (cleared fun x => { x with oncoming := none }) m.a m.b Q.zero).isSome then
        IO.println s!"RELCHECK\t{name}\t{s.t}\t{m.a}-{m.b}\trel_oncoming: supplied, but Core computes it from the scene; remove it from the trace"
      if m.sameDirection.isSome && (rel_same_direction (cleared fun x => { x with sameDirection := none }) m.a m.b Q.zero).isSome then
        IO.println s!"RELCHECK\t{name}\t{s.t}\t{m.a}-{m.b}\trel_same_direction: supplied, but Core computes it from the scene; remove it from the trace"
      if m.bearing.isSome && (rel_bearing (cleared fun x => { x with bearing := none }) m.a m.b).isSome then
        IO.println s!"RELCHECK\t{name}\t{s.t}\t{m.a}-{m.b}\trel_bearing: supplied, but Core computes it from the scene; remove it from the trace"
      if m.contact.isSome && (rel_contact (cleared fun x => { x with contact := none }) m.a m.b).isSome then
        IO.println s!"RELCHECK\t{name}\t{s.t}\t{m.a}-{m.b}\trel_contact: supplied, but Core computes it from the scene; remove it from the trace"
end RelCheck

def main : IO Unit := do
  let c := TrafficSpec.Concepts.motion.backing.concept
  let cs := (allConcepts.filter (·.id != c.id)) ++ [c]
  let ρ : Reading ← match Decode.parse Decode.reading (← IO.FS.readFile "/local-scratch2/sma407/demo43d-local/pipeline/traffic-spec-agent/results/demo43d-1206-1005/iter-000/recheck/drv.motion.backing/reading.json") with | .ok v => pure v | .error e => throw (IO.userError s!"reading: {e}")
  let items : List (Nat × String × List (String × Nat) × List (String × Nat) × List (String × String) × List (String × Nat) × List (String × TrafficSpec.Term) × Option (TrafficSpec.Term × TrafficSpec.Term) × Int) := [(1, "/local-scratch2/sma407/demo43d-local/pipeline/traffic-spec-agent/results/demo43d-1206-1005/iter-000/recheck/drv.motion.backing/disagreement_1.json", [("x", 1)], [], [], [], [("speed_tolerance", (.lit (Q.mk' (13) 1) .metrePerSecond : TrafficSpec.Term))], none, (0 : Int))]
  for (k, path, grounding, regs, lits, nats, ps, bd, atT) in items do
    let inst : Concept.Instance := { name := s!"review_{k}", concept := c.id, literals := lits, nats := nats, params := ps, bounds := bd }
    match Concept.asRule cs inst with
    | none => IO.println s!"DIS\t{k}\tunfilled\t"
    | some r =>
      let r' := Concept.expandRule cs r
      let text ← IO.FS.readFile path
      match Decode.parse Decode.trace text with
      | .error e => IO.println s!"DIS\t{k}\tdecode\t{e}"
      | .ok τ0 =>
        let τ := TraceLint.completeOccupancy τ0
        let m := Manifest.full "review"
        let admitted := Grounding.Setup.admit [r'] (maskTrace m τ) ρ m.reidGap
        let refused := (match admitted with | .error ds => ds | .ok _ => []) ++
          regs.filterMap fun (n, reg) => if τ.any (fun s => (s.structure? reg).isSome) then none
            else some s!"region formal `{n}` is region {reg}, which is no structure of the trace"
        IO.println s!"LINT\t{k}\t{(Json.arr ((TraceLint.checkTrace τ ++ refused).map Json.str).toArray).compress}"
        RelCheck.run (toString k) τ
        for s in τ do
          IO.println s!"OCCD\t{k}\t{s.t}\t{String.intercalate "," (s.occupies.map fun p => s!"{p.1}-{p.2}")}"
        match admitted, refused with
        | .error _, _ | _, _ :: _ => IO.println s!"DIS\t{k}\tlint\t"
        | .ok S, [] =>
          let g : Grounding.Grounding := { assign := grounding.map (fun (n, t) => (n, Grounding.canon S.cm t)), regions := regs }
          let tl := Grounding.evaluate S r' g
          let mut found : Option (Nat × Verdict) := none
          for j in [0:tl.verdicts.size] do
            if tl.verdicts[j]!.1 == atT then found := some (j, tl.verdicts[j]!.2)
          match found with
          | none => IO.println s!"DIS\t{k}\tat_missing\t"
          | some (j, v) =>
            IO.println s!"DIS\t{k}\t{v.tag}\t{String.intercalate "," (v.reasons.map UnknownReason.tag)}"
            match r'.obligation with
            | .and (.cmp _ _ value) _ =>
              match (Semantics.evalTAll (S.ctx g.binding) value)[j]? with
              | some (.ok q) => IO.println s!"VAL\t{k}\t{q.num}/{q.den}"
              | some (.error e) => IO.println s!"VAL\t{k}\tunknown:{e.tag}"
              | none => IO.println s!"VAL\t{k}\tmissing"
            | _ => pure ()
