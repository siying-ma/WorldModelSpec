import TrafficSpec.Core
import TrafficSpec.Rules.NRS_484B.NRS_484B_227_1_o1
import TrafficSpec.Rules.NRS_484B.NRS_484B_220_1
import TrafficSpec.Rules.NRS_484B.NRS_484B_227_1_o2
import TrafficSpec.Rules.NRS_484B.NRS_484B_223_1b
import TrafficSpec.Rules.NRS_484B.NRS_484B_253_o1
import TrafficSpec.Rules.NRS_484B.NRS_484B_227_1_o3
import TrafficSpec.Rules.NRS_484B.NRS_484B_600_1a
import TrafficSpec.Rules.NRS_484A.NRS_484A_450_2
import TrafficSpec.Rules.NRS_484B.NRS_484B_413_2
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_2_o2
import TrafficSpec.Rules.NRS_484B.NRS_484B_600_1e
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_1_o2
import TrafficSpec.Rules.NRS_484B.NRS_484B_400_2a
import TrafficSpec.Rules.NRS_484B.NRS_484B_600_1c
import TrafficSpec.Rules.NRS_484B.NRS_484B_400_2b
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_6a
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_4_o1
import TrafficSpec.Rules.NRS_484B.NRS_484B_253_o2
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_4_o2
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_1_o1
import TrafficSpec.Rules.NRS_484B.NRS_484B_113_2
import TrafficSpec.Rules.NRS_484B.NRS_484B_407
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_1
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_2_o1
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_2
import TrafficSpec.Rules.NRS_484B.NRS_484B_127_3
import TrafficSpec.Rules.NRS_484B.NRS_484B_127_1
import TrafficSpec.Rules.NRS_484B.NRS_484B_127_2
import TrafficSpec.Concepts.motion.at_rest
import TrafficSpec.Concepts.motion.moving_against_direction
import TrafficSpec.Concepts.lane.enters_adjacent_lane
import TrafficSpec.Concepts.motion.stopping_distance
import TrafficSpec.Concepts.motion.yawing_left
import TrafficSpec.Concepts.position.enters_region
import TrafficSpec.Concepts.motion.right_turn
import TrafficSpec.Concepts.motion.yawing_right
import TrafficSpec.Concepts.motion.left_turn
import TrafficSpec.Concepts.motion.u_turn
import TrafficSpec.Concepts.motion.backing
import TrafficSpec.Concepts.interaction.following
import TrafficSpec.Concepts.interaction.side_by_side
namespace TrafficSpec
def allRules : List Rule := [
  TrafficSpec.Rules.NRS_484B_227_1_o1.rule,
  TrafficSpec.Rules.NRS_484B_220_1.rule,
  TrafficSpec.Rules.NRS_484B_227_1_o2.rule,
  TrafficSpec.Rules.NRS_484B_223_1b.rule,
  TrafficSpec.Rules.NRS_484B_253_o1.rule,
  TrafficSpec.Rules.NRS_484B_227_1_o3.rule,
  TrafficSpec.Rules.NRS_484B_600_1a.rule,
  TrafficSpec.Rules.NRS_484A_450_2.rule,
  TrafficSpec.Rules.NRS_484B_413_2.rule,
  TrafficSpec.Rules.NRS_484B_257_2_o2.rule,
  TrafficSpec.Rules.NRS_484B_600_1e.rule,
  TrafficSpec.Rules.NRS_484B_257_1_o2.rule,
  TrafficSpec.Rules.NRS_484B_400_2a.rule,
  TrafficSpec.Rules.NRS_484B_600_1c.rule,
  TrafficSpec.Rules.NRS_484B_400_2b.rule,
  TrafficSpec.Rules.NRS_484B_307_6a.rule,
  TrafficSpec.Rules.NRS_484B_250_4_o1.rule,
  TrafficSpec.Rules.NRS_484B_253_o2.rule,
  TrafficSpec.Rules.NRS_484B_250_4_o2.rule,
  TrafficSpec.Rules.NRS_484B_257_1_o1.rule,
  TrafficSpec.Rules.NRS_484B_113_2.rule,
  TrafficSpec.Rules.NRS_484B_407.rule,
  TrafficSpec.Rules.NRS_484B_250_1.rule,
  TrafficSpec.Rules.NRS_484B_257_2_o1.rule,
  TrafficSpec.Rules.NRS_484B_250_2.rule,
  TrafficSpec.Rules.NRS_484B_127_3.rule,
  TrafficSpec.Rules.NRS_484B_127_1.rule,
  TrafficSpec.Rules.NRS_484B_127_2.rule
]
def allConcepts : List Concept := [
  TrafficSpec.Concepts.motion.at_rest.concept,
  TrafficSpec.Concepts.motion.moving_against_direction.concept,
  TrafficSpec.Concepts.lane.enters_adjacent_lane.concept,
  TrafficSpec.Concepts.motion.stopping_distance.concept,
  TrafficSpec.Concepts.motion.yawing_left.concept,
  TrafficSpec.Concepts.position.enters_region.concept,
  TrafficSpec.Concepts.motion.right_turn.concept,
  TrafficSpec.Concepts.motion.yawing_right.concept,
  TrafficSpec.Concepts.motion.left_turn.concept,
  TrafficSpec.Concepts.motion.u_turn.concept,
  TrafficSpec.Concepts.motion.backing.concept,
  TrafficSpec.Concepts.interaction.following.concept,
  TrafficSpec.Concepts.interaction.side_by_side.concept
]
end TrafficSpec
