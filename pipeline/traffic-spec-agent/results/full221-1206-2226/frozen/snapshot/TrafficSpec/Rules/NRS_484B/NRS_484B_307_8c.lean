/-
  NRS_484B_307_8c — NRS-484B-307-8c

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    k1 (trigger): 8. Where the signal is a steady red signal alone:
    k2 (condition): (c) After complying with the requirement to stop,
    k3 (subject): vehicular traffic
    k4 (condition): facing such a signal
    k5 (condition): and situated on the extreme right of the highway
    k6 (condition): may proceed into the intersection
    k7 (condition): for a right turn
    k8 (condition): only when the intersecting highway is two-directional or one-way to the right,
    k9 (subject): or vehicular traffic
    k10 (condition): facing such a signal
    k11 (condition): and situated on the extreme left of a one-way highway
    k12 (condition): may proceed into the intersection
    k13 (condition): for a left turn
    k14 (condition): only when the intersecting highway is one-way to the left,
    k15 (obligation): but must yield the right-of-way
    k16 (condition): to pedestrians
    k17 (condition): and other traffic
    k18 (condition): proceeding as directed by the signal at the intersection.

  Elements (span → atoms, derived):
    k1: atoms ['dev.traffic_signal'], derived []
    k2: atoms ['rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived ['drv.position.halted_short_of_entrance_mark']
    k3: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    k4: atoms ['dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region'], derived []
    k5: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency'], derived []
    k6: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region', 'drv.motion.at_rest']
    k7: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.heading_change_since_entry', 'drv.position.leaves_region']
    k8: atoms ['st.highway', 'st.on_way', 'st.lane_direction', 'st.median_or_divider', 'st.one_way_roadway', 'st.travel_region', 'st.intersection'], derived []
    k9: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    k10: atoms ['dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region'], derived []
    k11: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency', 'st.one_way_roadway'], derived []
    k12: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region', 'drv.motion.at_rest']
    k13: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.heading_change_since_entry', 'drv.position.leaves_region']
    k14: atoms ['st.highway', 'st.on_way', 'st.lane_direction', 'st.one_way_roadway', 'st.intersection'], derived []
    k15: atoms ['kin.accel_longitudinal', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    k16: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    k17: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    k18: atoms ['dev.governs', 'dev.governs_crossing', 'dev.pedestrian_signal', 'dev.traffic_signal', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.travel_region', 'st.intersection', 'rel.occupies'], derived ['drv.motion.at_rest']

  How each span is written.
    k3/k9  The class of `s`: member of both admitted aggregates (traffic, vehicle).
    k1     `redAlone h`: the head shows circular_red and none of the other spellings of
           dev.traffic_signal's state (every other circular, flashing, dark, unknown and arrow state).
    k4/k10 `sel c x`: the carrier c (∃ over st.travel_region) enters the intersection x (∃ over
           st.intersection; st_lane_enters c x); a traffic signal head h (∃ device of kind
           traffic_signal) governs c (dev_governs h c) and shows the red alone now.
    k6/k12 `position c x`: either the subject's footprint is on c and not on x and it will enter x
           moving (eventually: drv.position.enters_region ∧ ¬ drv.motion.at_rest), or its footprint is
           on x, has stayed on x since it was last on c, and has stayed on x since it entered x moving.
    k2     `since (redAlone h) (redAlone h ∧ halted_short_of_entrance_mark s c x ∧ <lane>)`: at some
           observation since the onset of the steady red (the red held at every observation after it)
           the subject was at rest at the stopping place of its approach through c into x.
    k5     The lane it occupied on c, read at that halt observation (inside the `since`): some
           st.lane l the subject occupies with st.lane_adjacency ordinal equal to its count.
    k11    At that halt observation the subject's footprint overlaps a one-way roadway and a lane l
           whose ordinal is 1. "Ordinal 1" is written through the same atom's side relation: no lane
           l2 is l's left neighbour (st_lane_adjacency l left l2 false for every lane l2), which
           Core decides false for every l2 exactly where l has no recorded left neighbour and its
           ordinal is 1 (`st_lane_left_of`). Written so because the node declares no literal and a
           count `1` would be a bare literal; it states the contract's "ordinal 1 is the leftmost lane".
    k7/k13 strong until from the judged observation: the subject does not leave x until it leaves x
           with drv.motion.heading_change_since_entry (step: the run's reviewed step parameter) at most
           −p.turn_heading_min (right) / at least p.turn_heading_min (left).
    k8/k14 For every highway w (st.highway) on which x lies and c does not (st_on_way): (A) w is
           two-directional — no st.median_or_divider lies on w, and two travel regions on w have
           opposed designated directions (dot product of their st.lane_direction below zero) — or a
           one-way roadway on w has a designated direction to the right of c's (cross product
           c × r below zero); (B) a one-way roadway on w has a direction to the left of c's (cross
           product above zero). "Opposed", "to the right" and "to the left" are the signs of these
           products: the words fix no angle beyond the side.
    k15    For every road user o other than the subject that proceeds as directed by the signal at x
           and approaches it in conflict, the subject is at rest (drv.motion.at_rest) or decelerating
           (kin.accel_longitudinal at most −p.conflict_response_deceleration).
    k16/k17 The conflict: a pedestrian (DEF-NRS-484A-165::pedestrian) within the pedestrian horizon
           and below the pedestrian clearance, or another member of DEF-NRS-484A-285::traffic that is
           not a pedestrian within p.conflict_horizon and below p.conflict_clearance
           (prim.closest_approach_within, then prim.closest_approach_distance).
    k18    o moves (¬ at_rest) and either occupies a carrier c4 entering x, or x having stayed on it
           since it was last on c4, where a traffic signal head governing c4 shows circular_green or a
           green arrow; or occupies a crosswalk recorded as marking the entrance of a carrier entering
           x, directed (dev.governs_crossing) by a pedestrian head showing walk, or dont_walk_flashing
           with its countdown, or by a traffic signal head showing circular_green.
    Obligation: the applicability's whole selection of (c, x) is written again (rule 3c) and the
    duty is owed at every selected (c, x).
    Case `turn_on_red_after_stop` (permits, span k6): `when` is the yield condition (the obligation
    formula) under the applicability; `shown` is the subject moving (¬ at_rest).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_8c

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre
def zeroRatio : Term := .lit Q.zero .ratio

-- ---------------------------------------------------------------------------------------------
-- Leaves
-- ---------------------------------------------------------------------------------------------
def v (n : String) : Arg := .var n

def occ (u r : String) : Formula := .atom "rel_occupies" [v u, v r] []
def entersAt (c x : String) : Formula := .atom "st_lane_enters" [v c, v x] []
def onWay (r w : String) : Formula := .atom "st_on_way" [v r, v w] []
def governs (d r : String) : Formula := .atom "dev_governs" [v d, v r] []
def shows (d i : String) : Formula := .atom "dev_traffic_signal_shows" [v d, .lit i] []

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

def arrowDirs : List String := ["left", "right", "straight", "u_turn"]

/-- Every state of dev.traffic_signal other than circular_red. -/
def otherStates : List String :=
  ["circular_green", "circular_yellow", "flashing_red", "flashing_yellow", "dark", "unknown"] ++
  (arrowDirs.map fun d => s!"green_arrow({d})") ++ (arrowDirs.map fun d => s!"yellow_arrow({d})") ++
  (arrowDirs.map fun d => s!"red_arrow({d})") ++ (arrowDirs.map fun d => s!"flashing_yellow_arrow({d})")

/-- k1: the head displays a steady red signal alone. -/
def redAlone (h : String) : Formula :=
  .and (shows h "circular_red") (.not (anyOf (otherStates.map (shows h))))

/-- k18: the head displays circular_green or a green arrow. -/
def greenOrArrow (g : String) : Formula :=
  anyOf (shows g "circular_green" :: arrowDirs.map fun d => shows g s!"green_arrow({d})")

def atRest (u : String) : Formula := .derived "drv_motion_at_rest" [v u] [pHaltSpeedTolerance]
def entersX : Formula := .derived "drv_position_enters_region" [vS, v "x"] []
def leavesX : Formula := .derived "drv_position_leaves_region" [vS, v "x"] []
def headingSinceEntry : Term :=
  .quantity "drv_motion_heading_change_since_entry" [vS, v "x"] [pHeadingSinceStepCarlaSceneGraph]
def halted : Formula :=
  .derived "drv_position_halted_short_of_entrance_mark" [vS, v "c", v "x"]
    [pHaltSpeedTolerance, pStopPointTolerance]

def dirX (r : String) : Term := .measure "st_lane_direction" [v r, .lit "x"]
def dirY (r : String) : Term := .measure "st_lane_direction" [v r, .lit "y"]
/-- The 2-D cross product of the designated directions of `a` and `b`: positive where `b` points
    to the left of `a`, negative where it points to the right. -/
def dirCross (a b : String) : Term := .sub (.mul (dirX a) (dirY b)) (.mul (dirY a) (dirX b))
/-- The dot product of the designated directions of `a` and `b`: negative where they are opposed. -/
def dirDot (a b : String) : Term := .add (.mul (dirX a) (dirX b)) (.mul (dirY a) (dirY b))

-- ---------------------------------------------------------------------------------------------
-- The selection of the carrier c and the intersection x (applicability; written again in the
-- obligation)
-- ---------------------------------------------------------------------------------------------
/-- k6/k12 with k4/k10's position: on the approach c and about to proceed into x, or on x having
    last entered it from c, moving. -/
def position : Formula :=
  let proceed : Formula := .and entersX (.not (atRest "s"))
  .or (.and (occ "s" "c") (.and (.not (occ "s" "x")) (.eventually proceed)))
      (.and (occ "s" "x") (.and (.since (occ "s" "x") (occ "s" "c")) (.since (occ "s" "x") proceed)))

/-- k5: the lane it occupies is the rightmost of its direction. -/
def rightmostLane : Formula :=
  .existsRegion (.lit "lane") "l"
    (.and (occ "s" "l")
      (.cmp (.measure "st_lane_adjacency_ordinal" [v "l"]) .eq (.measure "st_lane_adjacency_count" [v "l"])))

/-- k11: on a one-way roadway, in the lane of ordinal 1 (no lane is its left neighbour). -/
def leftmostLaneOfOneWay : Formula :=
  .and (.existsRegion (.lit "one_way_roadway") "rw" (occ "s" "rw"))
    (.existsRegion (.lit "lane") "l"
      (.and (occ "s" "l")
        (.forallRegion (.lit "lane") "l2" (.not (.atom "st_lane_adjacency" [v "l", .lit "left", v "l2"] [])))))

/-- k2: since the onset of the red alone, the subject halted at the stopping place of its approach
    through c into x, situated as `lanePos` states. -/
def haltedSinceRed (lanePos : Formula) : Formula :=
  .since (redAlone "h") (.and (redAlone "h") (.and halted lanePos))

/-- k7 / k13: the turn made at x, recognised at the observation the subject next leaves x. -/
def turnRight : Formula :=
  .until (.not leavesX) (.and leavesX (.cmp headingSinceEntry .le (.neg pTurnHeadingMin)))
def turnLeft : Formula :=
  .until (.not leavesX) (.and leavesX (.cmp headingSinceEntry .ge pTurnHeadingMin))

/-- k8/k14: every highway w on which x lies and c does not satisfies `body`. -/
def intersecting (body : Formula) : Formula :=
  .forallRegion (.lit "highway") "w" (.implies (.and (onWay "x" "w") (.not (onWay "c" "w"))) body)

/-- k8: two-directional (DEF-NRS-484B-073): undivided, and vehicles allowed in opposite directions. -/
def twoDirectional : Formula :=
  .and (.forallRegion (.lit "median_or_divider") "md" (.not (onWay "md" "w")))
    (.existsRegion (.lit "travel_region") "c1"
      (.existsRegion (.lit "travel_region") "c2"
        (.and (onWay "c1" "w") (.and (onWay "c2" "w") (.cmp (dirDot "c1" "c2") .lt zeroRatio)))))

/-- k8 / k14: a one-way roadway on w whose designated direction points to the right (`.lt`) or to
    the left (`.gt`) of c's. -/
def oneWayToSide (op : CmpOp) : Formula :=
  .existsRegion (.lit "one_way_roadway") "ow"
    (.and (onWay "ow" "w") (.cmp (dirCross "c" "ow") op zeroRatio))

def alternativeA : Formula :=
  .and (haltedSinceRed rightmostLane)
    (.and turnRight (intersecting (.or twoDirectional (oneWayToSide .lt))))

def alternativeB : Formula :=
  .and (haltedSinceRed leftmostLaneOfOneWay)
    (.and turnLeft (intersecting (oneWayToSide .gt)))

/-- The selection of the carrier `c` and the intersection `x`. -/
def sel : Formula :=
  .and (entersAt "c" "x")
    (.and position
      (.existsDevice (.lit "traffic_signal") "h"
        (.and (governs "h" "c") (.and (redAlone "h") (.or alternativeA alternativeB)))))

-- ---------------------------------------------------------------------------------------------
-- The duty
-- ---------------------------------------------------------------------------------------------
def isPedestrian (u : String) : Formula := .atom "ru_aggregate" [v u, .lit "DEF-NRS-484A-165::pedestrian"] []
def isTraffic (u : String) : Formula := .atom "ru_aggregate" [v u, .lit "DEF-NRS-484A-285::traffic"] []
def isVehicle (u : String) : Formula := .atom "ru_aggregate" [v u, .lit "DEF-NRS-484A-320::vehicle"] []

/-- k18: o proceeds as directed by the signal at x. -/
def proceedsAsDirected : Formula :=
  let carrier : Formula :=
    .existsRegion (.lit "travel_region") "c4"
      (.and (entersAt "c4" "x")
        (.and (.or (occ "o" "c4") (.and (occ "o" "x") (.since (occ "o" "x") (occ "o" "c4"))))
          (.existsDevice (.lit "traffic_signal") "g" (.and (governs "g" "c4") (greenOrArrow "g")))))
  let crossing : Formula :=
    .existsRegion (.lit "crosswalk") "cw"
      (.and (occ "o" "cw")
        (.and (.existsRegion (.lit "travel_region") "c5"
                (.and (.atom "st_entrance_of" [v "cw", v "c5"] []) (entersAt "c5" "x")))
          (.or
            (.existsDevice (.lit "pedestrian_signal") "p"
              (.and (.atom "dev_governs_crossing" [v "p", v "cw"] [])
                (.or (.atom "dev_pedestrian_signal_state" [v "p", .lit "walk"] [])
                  (.and (.atom "dev_pedestrian_signal_state" [v "p", .lit "dont_walk_flashing"] [])
                    (.atom "dev_pedestrian_signal_countdown" [v "p"] [])))))
            (.existsDevice (.lit "traffic_signal") "g2"
              (.and (.atom "dev_governs_crossing" [v "g2", v "cw"] []) (shows "g2" "circular_green"))))))
  .and (.not (atRest "o")) (.or carrier crossing)

/-- k15–k17: o approaches the subject so that precedence is owed. -/
def conflict : Formula :=
  .or
    (.and (isPedestrian "o")
      (.and (.derived "prim_closest_approach_within" [vS, v "o"] [pPedestrianCrossingConflictHorizon])
        (.cmp (.quantity "prim_closest_approach_distance" [vS, v "o"] [pPedestrianCrossingConflictHorizon])
          .lt pPedestrianCrossingConflictClearance)))
    (.and (.not (isPedestrian "o"))
      (.and (isTraffic "o")
        (.and (.derived "prim_closest_approach_within" [vS, v "o"] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, v "o"] [pConflictHorizon])
            .lt pConflictClearance))))

/-- k15: precedence granted — at rest or decelerating. -/
def yields : Formula :=
  .or (atRest "s") (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

def yieldDuty : Formula :=
  .forallUser "o"
    (.implies (.and (.not (.same (v "o") vS)) (.and proceedsAsDirected conflict)) yields)

-- ---------------------------------------------------------------------------------------------

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .and (isTraffic "s") (isVehicle "s")

/-- Applicability: k1, k2, k4–k8, k10–k14 (see the header). -/
def applicability : Formula :=
  .existsRegion (.lit "travel_region") "c" (.existsRegion (.lit "intersection") "x" sel)

/-- Obligation: k15–k18, at every selected carrier and intersection. -/
def obligation : Formula :=
  .forallRegion (.lit "travel_region") "c"
    (.forallRegion (.lit "intersection") "x" (.implies sel yieldDuty))

def rule : Rule :=
  { id := "NRS_484B_307_8c"
    laws := ["NRS-484B-307-8c"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "turn_on_red_after_stop"
          kind := .permits
          shown := .not (atRest "s")
          when := obligation } ]
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_307_8c
