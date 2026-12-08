/-
  TrafficSpecWitness — generated registry of witnesses (harness index_sync); do not edit. Nothing
  that runs the library imports this.
-/
import TrafficSpec
import TrafficSpec.Core.Evidence.Builders
import TrafficSpecWitness.NRS_484A.NRS_484A_450_2
import TrafficSpecWitness.NRS_484B.NRS_484B_113_2
import TrafficSpecWitness.NRS_484B.NRS_484B_127_1
import TrafficSpecWitness.NRS_484B.NRS_484B_127_2
import TrafficSpecWitness.NRS_484B.NRS_484B_127_3
import TrafficSpecWitness.NRS_484B.NRS_484B_220_1
import TrafficSpecWitness.NRS_484B.NRS_484B_223_1b
import TrafficSpecWitness.NRS_484B.NRS_484B_227_1_o1
import TrafficSpecWitness.NRS_484B.NRS_484B_227_1_o2
import TrafficSpecWitness.NRS_484B.NRS_484B_227_1_o3
import TrafficSpecWitness.NRS_484B.NRS_484B_250_1
import TrafficSpecWitness.NRS_484B.NRS_484B_250_2
import TrafficSpecWitness.NRS_484B.NRS_484B_250_4_o1
import TrafficSpecWitness.NRS_484B.NRS_484B_250_4_o2
import TrafficSpecWitness.NRS_484B.NRS_484B_253_o1
import TrafficSpecWitness.NRS_484B.NRS_484B_253_o2
import TrafficSpecWitness.NRS_484B.NRS_484B_257_1_o1
import TrafficSpecWitness.NRS_484B.NRS_484B_257_1_o2
import TrafficSpecWitness.NRS_484B.NRS_484B_257_2_o1
import TrafficSpecWitness.NRS_484B.NRS_484B_257_2_o2
import TrafficSpecWitness.NRS_484B.NRS_484B_307_6a
import TrafficSpecWitness.NRS_484B.NRS_484B_400_2a
import TrafficSpecWitness.NRS_484B.NRS_484B_400_2b
import TrafficSpecWitness.NRS_484B.NRS_484B_407
import TrafficSpecWitness.NRS_484B.NRS_484B_413_2
import TrafficSpecWitness.NRS_484B.NRS_484B_600_1a
import TrafficSpecWitness.NRS_484B.NRS_484B_600_1c
import TrafficSpecWitness.NRS_484B.NRS_484B_600_1e
import TrafficSpecWitness.Concepts.interaction.following
import TrafficSpecWitness.Concepts.interaction.overtaking
import TrafficSpecWitness.Concepts.lane.entering_adjacent_lane
import TrafficSpecWitness.Concepts.motion.backing
import TrafficSpecWitness.Concepts.motion.halted
import TrafficSpecWitness.Concepts.motion.heading_across_carrier
import TrafficSpecWitness.Concepts.motion.heading_against_carrier
import TrafficSpecWitness.Concepts.motion.speed_along_carrier
import TrafficSpecWitness.Concepts.motion.stopping_distance
import TrafficSpecWitness.Concepts.motion.turned_left_since_entering
import TrafficSpecWitness.Concepts.motion.turning
import TrafficSpecWitness.Concepts.motion.turning_to_reverse
import TrafficSpecWitness.Concepts.motion.yawing_left
namespace TrafficSpecWitness
open TrafficSpec
/-- A witness held as the gate holds it: Core's `Scenario.run`. -/
def witnessRun (rules : List TrafficSpec.Rule) (sc : TrafficSpec.Scenario) (cs : List TrafficSpec.Concept) :
    Except String TrafficSpec.Verdict :=
  sc.run rules cs
/-- Every registered node scenario, in file order. -/
def allScenarios : List Scenario := TrafficSpecWitness.NRS_484A_450_2.scenarios ++
  TrafficSpecWitness.NRS_484B_113_2.scenarios ++
  TrafficSpecWitness.NRS_484B_127_1.scenarios ++
  TrafficSpecWitness.NRS_484B_127_2.scenarios ++
  TrafficSpecWitness.NRS_484B_127_3.scenarios ++
  TrafficSpecWitness.NRS_484B_220_1.scenarios ++
  TrafficSpecWitness.NRS_484B_223_1b.scenarios ++
  TrafficSpecWitness.NRS_484B_227_1_o1.scenarios ++
  TrafficSpecWitness.NRS_484B_227_1_o2.scenarios ++
  TrafficSpecWitness.NRS_484B_227_1_o3.scenarios ++
  TrafficSpecWitness.NRS_484B_250_1.scenarios ++
  TrafficSpecWitness.NRS_484B_250_2.scenarios ++
  TrafficSpecWitness.NRS_484B_250_4_o1.scenarios ++
  TrafficSpecWitness.NRS_484B_250_4_o2.scenarios ++
  TrafficSpecWitness.NRS_484B_253_o1.scenarios ++
  TrafficSpecWitness.NRS_484B_253_o2.scenarios ++
  TrafficSpecWitness.NRS_484B_257_1_o1.scenarios ++
  TrafficSpecWitness.NRS_484B_257_1_o2.scenarios ++
  TrafficSpecWitness.NRS_484B_257_2_o1.scenarios ++
  TrafficSpecWitness.NRS_484B_257_2_o2.scenarios ++
  TrafficSpecWitness.NRS_484B_307_6a.scenarios ++
  TrafficSpecWitness.NRS_484B_400_2a.scenarios ++
  TrafficSpecWitness.NRS_484B_400_2b.scenarios ++
  TrafficSpecWitness.NRS_484B_407.scenarios ++
  TrafficSpecWitness.NRS_484B_413_2.scenarios ++
  TrafficSpecWitness.NRS_484B_600_1a.scenarios ++
  TrafficSpecWitness.NRS_484B_600_1c.scenarios ++
  TrafficSpecWitness.NRS_484B_600_1e.scenarios
/-- Every registered concept instance and its scenarios, in file order. -/
def allInstances : List Concept.Instance := TrafficSpecWitness.Concepts.interaction.following.instances ++
  TrafficSpecWitness.Concepts.interaction.overtaking.instances ++
  TrafficSpecWitness.Concepts.lane.entering_adjacent_lane.instances ++
  TrafficSpecWitness.Concepts.motion.backing.instances ++
  TrafficSpecWitness.Concepts.motion.halted.instances ++
  TrafficSpecWitness.Concepts.motion.heading_across_carrier.instances ++
  TrafficSpecWitness.Concepts.motion.heading_against_carrier.instances ++
  TrafficSpecWitness.Concepts.motion.speed_along_carrier.instances ++
  TrafficSpecWitness.Concepts.motion.stopping_distance.instances ++
  TrafficSpecWitness.Concepts.motion.turned_left_since_entering.instances ++
  TrafficSpecWitness.Concepts.motion.turning.instances ++
  TrafficSpecWitness.Concepts.motion.turning_to_reverse.instances ++
  TrafficSpecWitness.Concepts.motion.yawing_left.instances
def allConceptScenarios : List Scenario := TrafficSpecWitness.Concepts.interaction.following.scenarios ++
  TrafficSpecWitness.Concepts.interaction.overtaking.scenarios ++
  TrafficSpecWitness.Concepts.lane.entering_adjacent_lane.scenarios ++
  TrafficSpecWitness.Concepts.motion.backing.scenarios ++
  TrafficSpecWitness.Concepts.motion.halted.scenarios ++
  TrafficSpecWitness.Concepts.motion.heading_across_carrier.scenarios ++
  TrafficSpecWitness.Concepts.motion.heading_against_carrier.scenarios ++
  TrafficSpecWitness.Concepts.motion.speed_along_carrier.scenarios ++
  TrafficSpecWitness.Concepts.motion.stopping_distance.scenarios ++
  TrafficSpecWitness.Concepts.motion.turned_left_since_entering.scenarios ++
  TrafficSpecWitness.Concepts.motion.turning.scenarios ++
  TrafficSpecWitness.Concepts.motion.turning_to_reverse.scenarios ++
  TrafficSpecWitness.Concepts.motion.yawing_left.scenarios
/-- The rules every witness runs against: the registered rules and the concept instances. -/
def witnessRules : List Rule := allRules ++ allInstances.filterMap (Concept.asRule allConcepts)
/-- Every registered witness list, under the id of the node or concept that owns it. -/
def taggedScenarios : List (String × List Scenario) := [
  ("NRS_484A_450_2", TrafficSpecWitness.NRS_484A_450_2.scenarios),
  ("NRS_484B_113_2", TrafficSpecWitness.NRS_484B_113_2.scenarios),
  ("NRS_484B_127_1", TrafficSpecWitness.NRS_484B_127_1.scenarios),
  ("NRS_484B_127_2", TrafficSpecWitness.NRS_484B_127_2.scenarios),
  ("NRS_484B_127_3", TrafficSpecWitness.NRS_484B_127_3.scenarios),
  ("NRS_484B_220_1", TrafficSpecWitness.NRS_484B_220_1.scenarios),
  ("NRS_484B_223_1b", TrafficSpecWitness.NRS_484B_223_1b.scenarios),
  ("NRS_484B_227_1_o1", TrafficSpecWitness.NRS_484B_227_1_o1.scenarios),
  ("NRS_484B_227_1_o2", TrafficSpecWitness.NRS_484B_227_1_o2.scenarios),
  ("NRS_484B_227_1_o3", TrafficSpecWitness.NRS_484B_227_1_o3.scenarios),
  ("NRS_484B_250_1", TrafficSpecWitness.NRS_484B_250_1.scenarios),
  ("NRS_484B_250_2", TrafficSpecWitness.NRS_484B_250_2.scenarios),
  ("NRS_484B_250_4_o1", TrafficSpecWitness.NRS_484B_250_4_o1.scenarios),
  ("NRS_484B_250_4_o2", TrafficSpecWitness.NRS_484B_250_4_o2.scenarios),
  ("NRS_484B_253_o1", TrafficSpecWitness.NRS_484B_253_o1.scenarios),
  ("NRS_484B_253_o2", TrafficSpecWitness.NRS_484B_253_o2.scenarios),
  ("NRS_484B_257_1_o1", TrafficSpecWitness.NRS_484B_257_1_o1.scenarios),
  ("NRS_484B_257_1_o2", TrafficSpecWitness.NRS_484B_257_1_o2.scenarios),
  ("NRS_484B_257_2_o1", TrafficSpecWitness.NRS_484B_257_2_o1.scenarios),
  ("NRS_484B_257_2_o2", TrafficSpecWitness.NRS_484B_257_2_o2.scenarios),
  ("NRS_484B_307_6a", TrafficSpecWitness.NRS_484B_307_6a.scenarios),
  ("NRS_484B_400_2a", TrafficSpecWitness.NRS_484B_400_2a.scenarios),
  ("NRS_484B_400_2b", TrafficSpecWitness.NRS_484B_400_2b.scenarios),
  ("NRS_484B_407", TrafficSpecWitness.NRS_484B_407.scenarios),
  ("NRS_484B_413_2", TrafficSpecWitness.NRS_484B_413_2.scenarios),
  ("NRS_484B_600_1a", TrafficSpecWitness.NRS_484B_600_1a.scenarios),
  ("NRS_484B_600_1c", TrafficSpecWitness.NRS_484B_600_1c.scenarios),
  ("NRS_484B_600_1e", TrafficSpecWitness.NRS_484B_600_1e.scenarios),
  ("drv.interaction.following", TrafficSpecWitness.Concepts.interaction.following.scenarios),
  ("drv.interaction.overtaking", TrafficSpecWitness.Concepts.interaction.overtaking.scenarios),
  ("drv.lane.entering_adjacent_lane", TrafficSpecWitness.Concepts.lane.entering_adjacent_lane.scenarios),
  ("drv.motion.backing", TrafficSpecWitness.Concepts.motion.backing.scenarios),
  ("drv.motion.halted", TrafficSpecWitness.Concepts.motion.halted.scenarios),
  ("drv.motion.heading_across_carrier", TrafficSpecWitness.Concepts.motion.heading_across_carrier.scenarios),
  ("drv.motion.heading_against_carrier", TrafficSpecWitness.Concepts.motion.heading_against_carrier.scenarios),
  ("drv.motion.speed_along_carrier", TrafficSpecWitness.Concepts.motion.speed_along_carrier.scenarios),
  ("drv.motion.stopping_distance", TrafficSpecWitness.Concepts.motion.stopping_distance.scenarios),
  ("drv.motion.turned_left_since_entering", TrafficSpecWitness.Concepts.motion.turned_left_since_entering.scenarios),
  ("drv.motion.turning", TrafficSpecWitness.Concepts.motion.turning.scenarios),
  ("drv.motion.turning_to_reverse", TrafficSpecWitness.Concepts.motion.turning_to_reverse.scenarios),
  ("drv.motion.yawing_left", TrafficSpecWitness.Concepts.motion.yawing_left.scenarios)
]
/-- Run every witness against the registered rules and concepts with a reading; each failure as
    `<owner id>\t<scenario>: <why>`, so a failure names the node or concept it belongs to. -/
def failures (ρ : Reading) : List String :=
  taggedScenarios.flatMap fun (owner, scs) => scs.filterMap fun sc =>
    match witnessRun witnessRules ({ sc with reading := ρ } : Scenario) allConcepts with
    | .ok _ => none
    | .error e => some s!"{owner}\t{e}"
end TrafficSpecWitness
