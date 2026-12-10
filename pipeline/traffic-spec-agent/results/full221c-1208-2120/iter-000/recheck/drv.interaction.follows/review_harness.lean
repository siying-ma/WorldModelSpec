import TrafficSpec.Core
import TrafficSpec.Rules.LVMC_11.LVMC_11_16_060
import TrafficSpec.Rules.LVMC_11.LVMC_11_60_090
import TrafficSpec.Concepts.control.stop_go_signal_operating
import TrafficSpec.Concepts.interaction.abreast
import TrafficSpec.Concepts.interaction.follows
import TrafficSpec.Concepts.interaction.in_path_ahead
import TrafficSpec.Concepts.interaction.passes_alongside
import TrafficSpec.Concepts.interaction.passes_oncoming
import TrafficSpec.Concepts.interaction.wholly_behind
import TrafficSpec.Concepts.lane.enters_neighbour_lane
import TrafficSpec.Concepts.motion.at_rest
import TrafficSpec.Concepts.motion.circulates_clockwise_about
import TrafficSpec.Concepts.motion.heading_change_since_entry
import TrafficSpec.Concepts.motion.heading_change_since_entry_into_kind
import TrafficSpec.Concepts.motion.moves_across_carrier
import TrafficSpec.Concepts.motion.moves_against_carrier
import TrafficSpec.Concepts.motion.moves_along_carrier
import TrafficSpec.Concepts.motion.reversing
import TrafficSpec.Concepts.motion.standing
import TrafficSpec.Concepts.motion.turns_to_opposite_direction
import TrafficSpec.Concepts.position.enters_region
import TrafficSpec.Concepts.position.halted_short_of_entrance_mark
import TrafficSpec.Concepts.position.lateral_intrusion
import TrafficSpec.Concepts.position.leaves_region
import TrafficSpec.Concepts.road.priority_way_at
import TrafficSpec.Concepts.road.yield_controlled_carrier
import TrafficSpec.Core.Runtime.Decode
import TrafficSpec.Core.Evidence.Builders
import TrafficSpec.Concepts.interaction.follows
namespace TrafficSpec
def allRules : List Rule := [
  TrafficSpec.Rules.LVMC_11_16_060.rule,
  TrafficSpec.Rules.LVMC_11_60_090.rule
]
def allConcepts : List Concept := [
  TrafficSpec.Concepts.control.stop_go_signal_operating.concept,
  TrafficSpec.Concepts.interaction.abreast.concept,
  TrafficSpec.Concepts.interaction.follows.concept,
  TrafficSpec.Concepts.interaction.in_path_ahead.concept,
  TrafficSpec.Concepts.interaction.passes_alongside.concept,
  TrafficSpec.Concepts.interaction.passes_oncoming.concept,
  TrafficSpec.Concepts.interaction.wholly_behind.concept,
  TrafficSpec.Concepts.lane.enters_neighbour_lane.concept,
  TrafficSpec.Concepts.motion.at_rest.concept,
  TrafficSpec.Concepts.motion.circulates_clockwise_about.concept,
  TrafficSpec.Concepts.motion.heading_change_since_entry.concept,
  TrafficSpec.Concepts.motion.heading_change_since_entry_into_kind.concept,
  TrafficSpec.Concepts.motion.moves_across_carrier.concept,
  TrafficSpec.Concepts.motion.moves_against_carrier.concept,
  TrafficSpec.Concepts.motion.moves_along_carrier.concept,
  TrafficSpec.Concepts.motion.reversing.concept,
  TrafficSpec.Concepts.motion.standing.concept,
  TrafficSpec.Concepts.motion.turns_to_opposite_direction.concept,
  TrafficSpec.Concepts.position.enters_region.concept,
  TrafficSpec.Concepts.position.halted_short_of_entrance_mark.concept,
  TrafficSpec.Concepts.position.lateral_intrusion.concept,
  TrafficSpec.Concepts.position.leaves_region.concept,
  TrafficSpec.Concepts.road.priority_way_at.concept,
  TrafficSpec.Concepts.road.yield_controlled_carrier.concept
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
  let c := TrafficSpec.Concepts.interaction.follows.concept
  let cs := (allConcepts.filter (·.id != c.id)) ++ [c]
  let ρ : Reading ← match Decode.parse Decode.reading (← IO.FS.readFile "/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221c/pipeline/traffic-spec-agent/results/full221c-1208-2120/iter-000/recheck/drv.interaction.follows/reading.json") with | .ok v => pure v | .error e => throw (IO.userError s!"reading: {e}")
  let items : List (Nat × String × List (String × Nat) × List (String × Nat) × List (String × String) × List (String × Nat) × List (String × TrafficSpec.Term) × Option (TrafficSpec.Term × TrafficSpec.Term) × Int) := [(1, "/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221c/pipeline/traffic-spec-agent/results/full221c-1208-2120/iter-000/recheck/drv.interaction.follows/disagreement_1.json", [("a", 1), ("b", 2)], [], [], [], [("heading_tolerance", (.lit (Q.mk' (9) 10) .ratio : TrafficSpec.Term))], none, (0 : Int))]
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
