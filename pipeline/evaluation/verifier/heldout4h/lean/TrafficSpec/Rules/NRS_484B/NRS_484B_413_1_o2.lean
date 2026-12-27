/-
  NRS_484B_413_1_o2 — NRS-484B-413-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    h1 (boilerplate): 1.
    h2 (subject): A driver
    h3 (trigger): shall not turn a vehicle from a direct course
    h4 (condition): upon a highway
    h5 (sibling): unless and until such movement can be made with reasonable safety
    h6 (obligation): and then only after giving a clearly audible signal by sounding the horn
    h7 (standard): if any pedestrian may be affected by such movement
    h8 (sibling): and after giving an appropriate signal
    h9 (sibling): if any other vehicle may be affected by such movement

  Elements (span → atoms, derived):
    h2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    h3: atoms ['kin.yaw_rate', 'st.lane', 'rel.occupies'], derived ['drv.motion.turns_from_course', 'drv.lane.enters_neighbour_lane']
    h4: atoms ['rel.occupies', 'st.highway'], derived []
    h6: atoms ['sig.horn', 'kin.yaw_rate', 'rel.occupies', 'st.lane', 'ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived ['drv.motion.turns_from_course']

  How each span is written:
    h2: the class of s, ru_aggregate DEF-NRS-484A-320::vehicle.
    h3: two cases. (T) the turn, `rises` of drv_motion_turns_from_course (window
        p.turn_completion_time, p.turn_heading_min): read at its recognition. (L) the lane change,
        drv_lane_enters_neighbour_lane from the lane o s occupies into the lane t, left or right
        (alignment p.following_heading_tolerance), read at the observation of entry.
    h4: some highway region s's footprint overlaps (rel_occupies). For (T), the occasion's
        some_moment reading: onceWithin p.turn_completion_time of (underWay ∧ upon a highway), the
        under_way element written from kin.yaw_rate as |yaw| > p.yaw_rate_resolution (an
        observation after the onset, the last one at which the yaw rate was at most the
        resolution). For (L), at the observation of entry.
    h7: the operationalization: some road user p, ru_aggregate DEF-NRS-484A-165::pedestrian, with
        prim_closest_approach_within (s, p, p.pedestrian_yield_horizon) and
        prim_closest_approach_distance below p.pedestrian_yield_clearance; for (T) at some
        observation while the turn is under way (its own onceWithin, as the applicability states
        it separately from h4), for (L) at the observation of entry.
    h6: (T) atLast p.turn_completion_time of yaw at most the resolution (the onset), the horn
        (sig_horn) at some observation of p.perception_reaction_time behind it; (L) atLast
        p.lane_change_time of s not occupying t, the horn within p.perception_reaction_time behind
        it. The obligation repeats each case's whole selection (case T's conditions; for L the
        lanes o, t with every relation that fixed them) as the antecedent of its duty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_413_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pLaneChangeTime : Term := .param "p.lane_change_time"
def pPedestrianYieldClearance : Term := .param "p.pedestrian_yield_clearance"
def pPedestrianYieldHorizon : Term := .param "p.pedestrian_yield_horizon"
def pPerceptionReactionTime : Term := .param "p.perception_reaction_time"
def pTurnCompletionTime : Term := .param "p.turn_completion_time"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s's yaw rate magnitude at most the resolution: s is not turning (kin.yaw_rate). -/
def yawSmall : Formula :=
  .cmp (.abs (.measure "kin_yaw_rate" [vS])) .le pYawRateResolution

/-- The occasion's `under_way` element: an observation inside the turn, one after its observed
    onset, at which s's yaw rate magnitude exceeds the resolution (kin.yaw_rate). -/
def underWay : Formula := .not yawSmall

/-- h3 (T): s turns from its course (drv.motion.turns_from_course). -/
def turns : Formula :=
  .derived "drv_motion_turns_from_course" [vS] [pTurnCompletionTime, pTurnHeadingMin]

/-- h4: s's footprint overlaps a highway region. -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- h7 (operationalized): some pedestrian approaches s within the horizon to a closest-approach
    centre distance below the clearance. -/
def pedestrianAffected : Formula :=
  .existsUser "p"
    (.and (.atom "ru_aggregate" [.var "p", .lit "DEF-NRS-484A-165::pedestrian"] [])
      (.and (.derived "prim_closest_approach_within" [vS, .var "p"] [pPedestrianYieldHorizon])
        (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "p"] [pPedestrianYieldHorizon])
          .lt pPedestrianYieldClearance)))

/-- Case (T): the turn recognized here (h3 at recognition), s upon a highway at some observation
    while the turn is under way (h4 some moment), a pedestrian affected at some observation while
    the turn is under way (h7). -/
def turnCase : Formula :=
  .and (.rises turns)
    (.and (.onceWithin .time pTurnCompletionTime "s" (.and underWay onHighway))
      (.onceWithin .time pTurnCompletionTime "s" (.and underWay pedestrianAffected)))

/-- h3 (L): s enters, from the lane o it occupies, the neighbouring lane t on either side. -/
def entersLane (o t : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var o] [])
    (.and (.atom "rel_occupies" [vS, .var t] [])
      (.or (.derived "drv_lane_enters_neighbour_lane" [vS, .var o, .var t, .lit "left"] [pFollowingHeadingTolerance])
        (.derived "drv_lane_enters_neighbour_lane" [vS, .var o, .var t, .lit "right"] [pFollowingHeadingTolerance])))

/-- Case (L) for the lanes o and t: the lane change here, s upon a highway, a pedestrian affected. -/
def laneCase (o t : String) : Formula :=
  .and (entersLane o t) (.and onHighway pedestrianAffected)

/-- Applicability: h3 (trigger): shall not turn a vehicle from a direct course; h4 (condition): upon a highway; h7 -/
def applicability : Formula :=
  .or turnCase
    (.existsRegion (.lit "lane") "o" (.existsRegion (.lit "lane") "t" (laneCase "o" "t")))

/-- h6: the horn sounded at some observation of the perception-reaction window behind. -/
def hornBefore : Formula :=
  .onceWithin .time pPerceptionReactionTime "s" (.atom "sig_horn" [vS] [])

/-- Obligation: h6 (obligation): and then only after giving a clearly audible signal by sounding the horn; h7 (standard): if any pedestrian may be affected by such movement -/
def obligation : Formula :=
  .and
    (.implies turnCase
      (.atLast .time pTurnCompletionTime "s" yawSmall hornBefore))
    (.forallRegion (.lit "lane") "o" (.forallRegion (.lit "lane") "t"
      (.implies (laneCase "o" "t")
        (.atLast .time pLaneChangeTime "s" (.not (.atom "rel_occupies" [vS, .var "t"] [])) hornBefore))))

def rule : Rule :=
  { id := "NRS_484B_413_1_o2"
    laws := ["NRS-484B-413-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "if any pedestrian may be affected by such movement"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.pedestrian_yield_horizon", "p.pedestrian_yield_clearance"]
          convention := "traffic-conflict technique for vehicle-pedestrian conflicts: a pedestrian (admitted aggregate DEF-NRS-484A-165::pedestrian) may be affected by the movement where it approaches the turning vehicle, at some observation while the movement is under way, within the vehicle-pedestrian time-to-collision horizon to a closest-approach centre distance below the vehicle-pedestrian conflict clearance"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_413_1_o2
