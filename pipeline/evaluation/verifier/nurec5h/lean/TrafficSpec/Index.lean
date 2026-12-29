import TrafficSpec.Core
import TrafficSpec.Rules.NRS_484B.NRS_484B_220_1
import TrafficSpec.Rules.NRS_484B.NRS_484B_127_1
import TrafficSpec.Rules.NRS_484B.NRS_484B_127_3
import TrafficSpec.Rules.NRS_484B.NRS_484B_600_1a
import TrafficSpec.Rules.NRS_484B.NRS_484B_600_1c
import TrafficSpec.Rules.NRS_484B.NRS_484B_600_1e
import TrafficSpec.Rules.NRS_484B.NRS_484B_113_2
import TrafficSpec.Rules.NRS_484B.NRS_484B_223_1b
import TrafficSpec.Rules.NRS_484B.NRS_484B_400_2b
import TrafficSpec.Rules.NRS_484B.NRS_484B_413_2
import TrafficSpec.Rules.NRS_484B.NRS_484B_407
import TrafficSpec.Rules.NRS_484B.NRS_484B_227_1_o2
import TrafficSpec.Rules.NRS_484B.NRS_484B_227_1_o1
import TrafficSpec.Rules.NRS_484A.NRS_484A_450_2
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_4_o2
import TrafficSpec.Rules.NRS_484B.NRS_484B_400_2a
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_4_o1
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_6a
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_1_o1
import TrafficSpec.Rules.NRS_484B.NRS_484B_253_o1
import TrafficSpec.Rules.NRS_484B.NRS_484B_253_o2
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_2_o2
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_1
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_2
import TrafficSpec.Rules.NRS_484B.NRS_484B_227_1_o3
import TrafficSpec.Rules.NRS_484B.NRS_484B_127_2
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_1_o2
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_2_o1
import TrafficSpec.Concepts.motion.halted
import TrafficSpec.Concepts.motion.speed_along_carrier
import TrafficSpec.Concepts.interaction.following
import TrafficSpec.Concepts.motion.turning
import TrafficSpec.Concepts.motion.stopping_distance
import TrafficSpec.Concepts.motion.yawing_left
import TrafficSpec.Concepts.interaction.overtaking
import TrafficSpec.Concepts.motion.turned_left_since_entering
import TrafficSpec.Concepts.motion.backing
import TrafficSpec.Concepts.lane.entering_adjacent_lane
import TrafficSpec.Concepts.motion.slowing
import TrafficSpec.Concepts.motion.turned_right_since_entering
import TrafficSpec.Concepts.motion.backing_around_corner
import TrafficSpec.Concepts.interaction.following_along_lane_line
import TrafficSpec.Concepts.lane.leaving_into_adjacent_lane
import TrafficSpec.Concepts.motion.heading_departs_carrier
import TrafficSpec.Concepts.motion.course_reversal
import TrafficSpec.Concepts.position.halted_at_region
import TrafficSpec.Concepts.position.halted_short_of_region
import TrafficSpec.Concepts.motion.turned_left_off_carrier
import TrafficSpec.Concepts.interaction.passing_from_behind
import TrafficSpec.Concepts.interaction.following_in_line_of_traffic
import TrafficSpec.Concepts.interaction.passing_from_line_of_traffic
namespace TrafficSpec
def allRules : List Rule := [
  TrafficSpec.Rules.NRS_484B_220_1.rule,
  TrafficSpec.Rules.NRS_484B_127_1.rule,
  TrafficSpec.Rules.NRS_484B_127_3.rule,
  TrafficSpec.Rules.NRS_484B_600_1a.rule,
  TrafficSpec.Rules.NRS_484B_600_1c.rule,
  TrafficSpec.Rules.NRS_484B_600_1e.rule,
  TrafficSpec.Rules.NRS_484B_113_2.rule,
  TrafficSpec.Rules.NRS_484B_223_1b.rule,
  TrafficSpec.Rules.NRS_484B_400_2b.rule,
  TrafficSpec.Rules.NRS_484B_413_2.rule,
  TrafficSpec.Rules.NRS_484B_407.rule,
  TrafficSpec.Rules.NRS_484B_227_1_o2.rule,
  TrafficSpec.Rules.NRS_484B_227_1_o1.rule,
  TrafficSpec.Rules.NRS_484A_450_2.rule,
  TrafficSpec.Rules.NRS_484B_250_4_o2.rule,
  TrafficSpec.Rules.NRS_484B_400_2a.rule,
  TrafficSpec.Rules.NRS_484B_250_4_o1.rule,
  TrafficSpec.Rules.NRS_484B_307_6a.rule,
  TrafficSpec.Rules.NRS_484B_257_1_o1.rule,
  TrafficSpec.Rules.NRS_484B_253_o1.rule,
  TrafficSpec.Rules.NRS_484B_253_o2.rule,
  TrafficSpec.Rules.NRS_484B_257_2_o2.rule,
  TrafficSpec.Rules.NRS_484B_250_1.rule,
  TrafficSpec.Rules.NRS_484B_250_2.rule,
  TrafficSpec.Rules.NRS_484B_227_1_o3.rule,
  TrafficSpec.Rules.NRS_484B_127_2.rule,
  TrafficSpec.Rules.NRS_484B_257_1_o2.rule,
  TrafficSpec.Rules.NRS_484B_257_2_o1.rule
]
def allConcepts : List Concept := [
  TrafficSpec.Concepts.motion.halted.concept,
  TrafficSpec.Concepts.motion.speed_along_carrier.concept,
  TrafficSpec.Concepts.interaction.following.concept,
  TrafficSpec.Concepts.motion.turning.concept,
  TrafficSpec.Concepts.motion.stopping_distance.concept,
  TrafficSpec.Concepts.motion.yawing_left.concept,
  TrafficSpec.Concepts.interaction.overtaking.concept,
  TrafficSpec.Concepts.motion.turned_left_since_entering.concept,
  TrafficSpec.Concepts.motion.backing.concept,
  TrafficSpec.Concepts.lane.entering_adjacent_lane.concept,
  TrafficSpec.Concepts.motion.slowing.concept,
  TrafficSpec.Concepts.motion.turned_right_since_entering.concept,
  TrafficSpec.Concepts.motion.backing_around_corner.concept,
  TrafficSpec.Concepts.interaction.following_along_lane_line.concept,
  TrafficSpec.Concepts.lane.leaving_into_adjacent_lane.concept,
  TrafficSpec.Concepts.motion.heading_departs_carrier.concept,
  TrafficSpec.Concepts.motion.course_reversal.concept,
  TrafficSpec.Concepts.position.halted_at_region.concept,
  TrafficSpec.Concepts.position.halted_short_of_region.concept,
  TrafficSpec.Concepts.motion.turned_left_off_carrier.concept,
  TrafficSpec.Concepts.interaction.passing_from_behind.concept,
  TrafficSpec.Concepts.interaction.following_in_line_of_traffic.concept,
  TrafficSpec.Concepts.interaction.passing_from_line_of_traffic.concept
]
end TrafficSpec
