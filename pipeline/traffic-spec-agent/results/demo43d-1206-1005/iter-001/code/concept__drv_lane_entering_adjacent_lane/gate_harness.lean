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
import TrafficSpec.Concepts.lane.entering_adjacent_lane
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
import TrafficSpec.Core.Evidence.Adequacy
import TrafficSpec.Core.Runtime.Decode
import TrafficSpec.Core.Language.Export
import TrafficSpec.Core.Evidence.TraceLint
import TrafficSpec.Concepts.lane.entering_adjacent_lane
import TrafficSpecWitness.Concepts.lane.entering_adjacent_lane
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
  TrafficSpec.Concepts.lane.entering_adjacent_lane.concept,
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
#print axioms TrafficSpec.Concepts.lane.entering_adjacent_lane.concept
#print axioms TrafficSpecWitness.Concepts.lane.entering_adjacent_lane.instances
#print axioms TrafficSpecWitness.Concepts.lane.entering_adjacent_lane.scenarios
-- Variable connectivity: each atom, derived-concept or measure occurrence groups the variables it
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
  | .holdsFor _ d s φ | .within _ d s φ | .onceWithin _ d s φ => [s] :: (occTn n ρ d ++ occFn n ρ φ)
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

/-- A witness held as the gate holds it: Core's `Scenario.run`. -/
def witnessRun (rules : List TrafficSpec.Rule) (sc : TrafficSpec.Scenario) (cs : List TrafficSpec.Concept) :
    Except String TrafficSpec.Verdict :=
  sc.run rules cs

def main (args : List String) : IO Unit := do
  if !args.isEmpty && args != ["adequacy"] then throw (IO.userError s!"unknown phase {args}")
  let out ← IO.getStdout
  let tMain ← IO.monoMsNow
  let c := TrafficSpec.Concepts.lane.entering_adjacent_lane.concept
  let cs := (allConcepts.filter (·.id != c.id)) ++ [c]
  let insts := TrafficSpecWitness.Concepts.lane.entering_adjacent_lane.instances
  let scs := TrafficSpecWitness.Concepts.lane.entering_adjacent_lane.scenarios
  let text ← IO.FS.readFile "/local-scratch2/sma407/demo43d-local/pipeline/traffic-spec-agent/results/demo43d-1206-1005/iter-001/code/concept__drv_lane_entering_adjacent_lane/reading.json"
  let ρ ← match Decode.parse Decode.reading text with
    | .ok v => pure v
    | .error e => do IO.println s!"READING_DECODE\t{e}"; pure ({} : Reading)
  let instRules := insts.filterMap (Concept.asRule cs)
  let rules := allRules ++ instRules
  let scs' := scs.map fun sc => { sc with reading := ρ }
  if args == ["adequacy"] then
    for r in instRules do
      IO.println s!"ADEQ_SIZE\t{r.id}\t{r.applicability.leafCount + r.obligation.leafCount}\t{(scs'.filter fun sc => sc.rule == r.id && sc.expected.tag != "unknown").length}"
    let tAdq ← IO.monoMsNow
    IO.println s!"TIME\tadequacy_start\t{tAdq - tMain}"
    out.flush
    for r in instRules do
      for u in Adequacy.unexercised rules r (scs'.filter (·.rule == r.id)) cs do IO.println s!"ADEQ\t{r.id}: {u}"; out.flush
    IO.println s!"TIME\tadequacy\t{(← IO.monoMsNow) - tAdq}"
    out.flush
    IO.println "DONE"
    return
  IO.println s!"DECL\t{(Concept.toJson c).compress}"
  IO.println s!"ATOMS\t{String.intercalate "," c.atoms}"
  IO.println s!"READS\t{String.intercalate "," (Formula.atoms (Concept.expand cs c.bodyFormula)).eraseDups}"
  IO.println s!"AGGREGATES\t{String.intercalate "\t" (Concept.aggregateIds cs c)}"
  IO.println s!"HARDAGG\t{String.intercalate "\t" (Formula.aggregateIds (Concept.expand cs c.bodyFormula)).eraseDups}"
  let bodyJson := match c.body with
    | .formula φ => (Formula.toJson (Concept.expand cs φ)).compress
    | .quantity t => (Term.toJson (Concept.expandTerm cs t)).compress
  IO.println s!"BODY\t{bodyJson}"
  let rawBody := match c.body with
    | .formula φ => Formula.toJson φ
    | .quantity t => Term.toJson t
  IO.println s!"RAWBODY\t{rawBody.compress}"
  for ((n, i), ks) in TraceLint.regionArgKinds do
    if let some ks := ks then IO.println s!"REGIONKINDS\t{n}\t{i}\t{String.intercalate "," (ks.map (·.toString))}"
  for sc in scs do IO.println s!"WITNESS\t{sc.name}\t{sc.rule}"
  out.flush
  let tChk ← IO.monoMsNow
  for g in occF c.bodyFormula do IO.println s!"OCC\t{String.intercalate "," g}"
  for (q, u) in Formula.literals c.bodyFormula do IO.println s!"LITERAL\t{q.num}/{q.den}\t{repr u}"
  for id in Concept.onCycle cs do IO.println s!"CYCLE\t{id}"
  for e in Concept.check cs c do IO.println s!"CHECK\t{e}"
  for e in Concept.checkReading cs c ρ do IO.println s!"READING\t{e}"
  for e in DimCheck.concept (DimCheck.envOf ρ cs c.params) c do IO.println s!"DIM\t{e.tag}\t{e.render}"
  for i in insts do
    for e in Concept.Instance.defects cs i do IO.println s!"CHECK\t{e}"
    let regionFormals := ((cs.find? (·.id == i.concept)).map (·.regionFormals)).getD []
    match Concept.asRule cs i with
    | none => IO.println s!"INST\t{i.name}\tunfilled"
    | some r =>
      IO.println s!"INST\t{i.name}\tok"
      for e in Rule.check (rules.map (Concept.expandRule cs)) (Concept.expandRule cs r) regionFormals do IO.println s!"CHECK\t{e}"
    if let some ci := cs.find? (·.id == i.concept) then
      for sc in scs.filter (·.rule == i.name) do
        for e in Concept.regionDefects ci sc.name sc.regions do IO.println s!"CHECK\t{e}"
  IO.println s!"TIME\tchecks\t{(← IO.monoMsNow) - tChk}"
  out.flush
  let tLint ← IO.monoMsNow
  for sc in scs' do
    let τ := TraceLint.completeOccupancy sc.trace
    for e in TraceLint.checkTrace τ do IO.println s!"REF\t{sc.name}\t{sc.rule}\t{e}"
    RelCheck.run sc.name τ
    if let some (a, b) := sc.window then
      if !(sc.trace.any fun s => decide (a ≤ s.t) && decide (s.t ≤ b)) then IO.println s!"NOWINDOW\t{sc.name}"
  IO.println s!"TIME\tlint\t{(← IO.monoMsNow) - tLint}"
  out.flush
  let tWit ← IO.monoMsNow
  for sc in scs' do
    let tSc ← IO.monoMsNow
    match witnessRun rules sc cs with
    | .ok v => IO.println s!"SCEN\t{sc.name}\t{sc.rule}\t{sc.expected.tag}\t{v.tag}\tok"
    | .error e => IO.println s!"SCEN\t{sc.name}\t{sc.rule}\t{sc.expected.tag}\t?\t{e}"
    out.flush
    IO.println s!"TIME\tscenario:{sc.rule}/{sc.name}\t{(← IO.monoMsNow) - tSc}"
    out.flush
  IO.println s!"TIME\twitnesses\t{(← IO.monoMsNow) - tWit}"
  out.flush
  match c.supersedes with
  | none => pure ()
  | some old =>
    let csOld := allConcepts.filter (·.id != c.id)
    if !(csOld.any (·.id == old)) then IO.println s!"OLD\tmissing {old}"
    for i in insts do
      let iOld : Concept.Instance := { i with concept := old, name := i.name ++ "#old" }
      match Concept.asRule csOld iOld with
      | none => IO.println s!"DIFF\t{i.name}\tunfilled"
      | some rOld =>
        for sc in scs'.filter (fun sc => sc.rule == i.name && sc.name == "counterexample") do
          let scOld : Scenario := { sc with rule := rOld.id }
          let status := match scOld.run (allRules ++ [rOld]) csOld with | .ok _ => "same" | .error _ => "differs"
          IO.println s!"DIFF\t{i.name}\t{status}"
  IO.println "DONE_WITNESSES"
