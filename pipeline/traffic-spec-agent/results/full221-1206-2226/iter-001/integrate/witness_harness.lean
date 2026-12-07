import TrafficSpec.Core
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_4a_o2
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_5a_o2
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_7a_o2
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_7a_o3
import TrafficSpec.Concepts.motion.at_rest
import TrafficSpec.Core.Evidence.Builders
import TrafficSpec.Core.Runtime.Decode
import TrafficSpecWitness.NRS_484B.NRS_484B_307_4a_o2
import TrafficSpecWitness.NRS_484B.NRS_484B_307_5a_o2
import TrafficSpecWitness.NRS_484B.NRS_484B_307_7a_o2
import TrafficSpecWitness.NRS_484B.NRS_484B_307_7a_o3
import TrafficSpecWitness.Concepts.motion.at_rest
namespace TrafficSpec
def allRules : List Rule := [
  TrafficSpec.Rules.NRS_484B_307_4a_o2.rule,
  TrafficSpec.Rules.NRS_484B_307_5a_o2.rule,
  TrafficSpec.Rules.NRS_484B_307_7a_o2.rule,
  TrafficSpec.Rules.NRS_484B_307_7a_o3.rule
]
def allConcepts : List Concept := [
  TrafficSpec.Concepts.motion.at_rest.concept
]
end TrafficSpec
open TrafficSpec
/-- A witness held as the gate holds it: Core's `Scenario.run`. -/
def witnessRun (rules : List TrafficSpec.Rule) (sc : TrafficSpec.Scenario) (cs : List TrafficSpec.Concept) :
    Except String TrafficSpec.Verdict :=
  sc.run rules cs
def concepts0 : List Concept := [TrafficSpec.Concepts.motion.at_rest.concept]
def rules0 : List Rule := [TrafficSpec.Rules.NRS_484B_307_4a_o2.rule] ++
  ((TrafficSpecWitness.Concepts.motion.at_rest.instances) : List Concept.Instance).filterMap (Concept.asRule concepts0)
def concepts1 : List Concept := [TrafficSpec.Concepts.motion.at_rest.concept]
def rules1 : List Rule := [TrafficSpec.Rules.NRS_484B_307_5a_o2.rule] ++
  ((TrafficSpecWitness.Concepts.motion.at_rest.instances) : List Concept.Instance).filterMap (Concept.asRule concepts1)
def concepts2 : List Concept := [TrafficSpec.Concepts.motion.at_rest.concept]
def rules2 : List Rule := [TrafficSpec.Rules.NRS_484B_307_7a_o2.rule] ++
  ((TrafficSpecWitness.Concepts.motion.at_rest.instances) : List Concept.Instance).filterMap (Concept.asRule concepts2)
def concepts3 : List Concept := [TrafficSpec.Concepts.motion.at_rest.concept]
def rules3 : List Rule := [TrafficSpec.Rules.NRS_484B_307_7a_o3.rule] ++
  ((TrafficSpecWitness.Concepts.motion.at_rest.instances) : List Concept.Instance).filterMap (Concept.asRule concepts3)
def ownedScenarios : List (String × List Rule × List Concept × List Scenario) :=
  [("NRS_484B_307_4a_o2", rules0, concepts0, TrafficSpecWitness.NRS_484B_307_4a_o2.scenarios),
  ("NRS_484B_307_5a_o2", rules1, concepts1, TrafficSpecWitness.NRS_484B_307_5a_o2.scenarios),
  ("NRS_484B_307_7a_o2", rules2, concepts2, TrafficSpecWitness.NRS_484B_307_7a_o2.scenarios),
  ("NRS_484B_307_7a_o3", rules3, concepts3, TrafficSpecWitness.NRS_484B_307_7a_o3.scenarios)]
def main : IO Unit := do
  let text ← IO.FS.readFile "/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/results/full221-1206-2226/iter-001/integrate/reading.json"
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
