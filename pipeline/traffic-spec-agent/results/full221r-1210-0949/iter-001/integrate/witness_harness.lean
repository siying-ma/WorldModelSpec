import TrafficSpec.Core
import TrafficSpec.Rules.LVMC_11.LVMC_11_12_070_A_o1
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A1
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A3
import TrafficSpec.Concepts.interaction.in_path_ahead
import TrafficSpec.Concepts.motion.at_rest
import TrafficSpec.Concepts.motion.standing
import TrafficSpec.Concepts.road.priority_way_at
import TrafficSpec.Concepts.road.yield_controlled_carrier
import TrafficSpec.Core.Evidence.Builders
import TrafficSpec.Core.Runtime.Decode
import TrafficSpecWitness.LVMC_11.LVMC_11_12_070_A_o1
import TrafficSpecWitness.LVMC_11.LVMC_11_52_130_A1
import TrafficSpecWitness.Concepts.interaction.in_path_ahead
import TrafficSpecWitness.Concepts.motion.at_rest
import TrafficSpecWitness.Concepts.motion.standing
import TrafficSpecWitness.Concepts.road.priority_way_at
import TrafficSpecWitness.Concepts.road.yield_controlled_carrier
namespace TrafficSpec
def allRules : List Rule := [
  TrafficSpec.Rules.LVMC_11_12_070_A_o1.rule,
  TrafficSpec.Rules.LVMC_11_52_130_A1.rule,
  TrafficSpec.Rules.LVMC_11_52_130_A3.rule
]
def allConcepts : List Concept := [
  TrafficSpec.Concepts.interaction.in_path_ahead.concept,
  TrafficSpec.Concepts.motion.at_rest.concept,
  TrafficSpec.Concepts.motion.standing.concept,
  TrafficSpec.Concepts.road.priority_way_at.concept,
  TrafficSpec.Concepts.road.yield_controlled_carrier.concept
]
end TrafficSpec
open TrafficSpec
/-- A witness held as the gate holds it: Core's `Scenario.run`. -/
def witnessRun (rules : List TrafficSpec.Rule) (sc : TrafficSpec.Scenario) (cs : List TrafficSpec.Concept) :
    Except String TrafficSpec.Verdict :=
  sc.run rules cs
def concepts0 : List Concept := [TrafficSpec.Concepts.motion.at_rest.concept, TrafficSpec.Concepts.road.priority_way_at.concept, TrafficSpec.Concepts.road.yield_controlled_carrier.concept]
def rules0 : List Rule := [TrafficSpec.Rules.LVMC_11_12_070_A_o1.rule] ++
  ((TrafficSpecWitness.Concepts.motion.at_rest.instances ++ TrafficSpecWitness.Concepts.road.priority_way_at.instances ++ TrafficSpecWitness.Concepts.road.yield_controlled_carrier.instances) : List Concept.Instance).filterMap (Concept.asRule concepts0)
def concepts1 : List Concept := [TrafficSpec.Concepts.interaction.in_path_ahead.concept, TrafficSpec.Concepts.motion.at_rest.concept, TrafficSpec.Concepts.motion.standing.concept]
def rules1 : List Rule := [TrafficSpec.Rules.LVMC_11_52_130_A1.rule, TrafficSpec.Rules.LVMC_11_52_130_A3.rule] ++
  ((TrafficSpecWitness.Concepts.interaction.in_path_ahead.instances ++ TrafficSpecWitness.Concepts.motion.at_rest.instances ++ TrafficSpecWitness.Concepts.motion.standing.instances) : List Concept.Instance).filterMap (Concept.asRule concepts1)
def ownedScenarios : List (String × List Rule × List Concept × List Scenario) :=
  [("LVMC_11_12_070_A_o1", rules0, concepts0, TrafficSpecWitness.LVMC_11_12_070_A_o1.scenarios),
  ("LVMC_11_52_130_A1", rules1, concepts1, TrafficSpecWitness.LVMC_11_52_130_A1.scenarios)]
def main : IO Unit := do
  let text ← IO.FS.readFile "/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221r/pipeline/traffic-spec-agent/results/full221r-1210-0949/iter-001/integrate/reading.json"
  match Decode.parse Decode.reading text with
  | .error e => IO.println s!"READING_DECODE\t{e}"
  | .ok ρ => do
    for (owner, rules, cs, scs) in ownedScenarios do
      for sc in scs do
        if let .error e := witnessRun rules ({ sc with reading := ρ } : Scenario) cs then
          IO.println s!"FAIL\t{owner}\t{e}"
        let mine := sc.setMembers.map (·.id)
        for x in (sc.setMembers.flatMap Rule.composes).eraseDups do
          if !mine.contains x && !(rules.any (·.id == x)) then IO.println s!"SETREF\t{owner}\t{x}"
    IO.println s!"OWNERS\t{ownedScenarios.length}\tSCENARIOS\t{(ownedScenarios.flatMap (·.2.2.2)).length}"
    IO.println "DONE"
