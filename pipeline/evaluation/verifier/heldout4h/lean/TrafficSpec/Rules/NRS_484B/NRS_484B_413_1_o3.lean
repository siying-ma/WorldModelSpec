/-
  NRS_484B_413_1_o3 — NRS-484B-413-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    h1 (boilerplate): 1.
    h2 (subject): A driver
    h3 (trigger): shall not turn a vehicle from a direct course
    h4 (condition): upon a highway
    h5 (sibling): unless and until such movement can be made with reasonable safety
    h6 (sibling): and then only after giving a clearly audible signal by sounding the horn
    h7 (sibling): if any pedestrian may be affected by such movement
    h8 (obligation): and after giving an appropriate signal
    h9 (standard): if any other vehicle may be affected by such movement

  Elements (span → atoms, derived):
    h2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    h3: atoms ['kin.yaw_rate', 'st.lane', 'rel.occupies'], derived ['drv.motion.turns_from_course', 'drv.lane.enters_neighbour_lane']
    h4: atoms ['rel.occupies', 'st.highway'], derived []
    h8: atoms ['sig.turn_indicator', 'sig.hand_signal', 'prim.heading_change', 'kin.yaw_rate', 'rel.occupies', 'st.lane', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.turns_from_course']

  How each span is written:
    h2: the class of s is ru_aggregate DEF-NRS-484A-320::vehicle.
    h3: two cases. (T) the turn, drv.motion.turns_from_course of s over p.turn_completion_time with
        p.turn_heading_min, judged once at its recognition (`rises`, the occasion's at_recognition).
        (L) the lane change, drv.lane.enters_neighbour_lane of s from the lane o it occupies into the
        lane t on side left or right (p.following_heading_tolerance), both lanes quantified over
        `lane` and anchored by rel_occupies of s.
    occasion under_way: an observation inside the turn is one not before the turn's onset, the last
        observation within p.turn_completion_time behind at which |kin.yaw_rate| of s is at most
        p.yaw_rate_resolution. "φ at some observation while the turn is under way" is written as
        `onceWithin W s calm ∧ since (¬calm) φ`: a calm observation exists within the window, and φ
        held at an observation after which s was never calm again up to recognition (that is, at
        or after the last calm one).
    h4 (some_moment): in case (T), s's footprint overlapped a highway (rel_occupies, st_highway) at
        some observation while the turn was under way; in case (L), at the observation.
    h9 (operationalization): some other road user v (not s, ru_aggregate vehicle) whose centre, under
        constant velocities, approaches s within p.conflict_horizon
        (prim_closest_approach_within) to a closest-approach distance below p.conflict_clearance
        (prim_closest_approach_distance); in case (T) at some observation while the turn is under
        way (read apart from h4, as the record's applicability states them), in case (L) at the
        observation.
    h8: the obligation repeats each case's whole selection as antecedent. (T): where the heading
        change of s over p.turn_completion_time (prim_heading_change) is positive, at the onset
        (`atLast` the calm observation) the indicator shows left or the hand signal means left;
        where negative, right. (L): at the last observation within p.lane_change_time behind at
        which s did not occupy t, the indicator or the hand signal of side d. An indicator state
        `both` is no side.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_413_1_o3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pLaneChangeTime : Term := .param "p.lane_change_time"
def pTurnCompletionTime : Term := .param "p.turn_completion_time"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre
def zeroDegrees : Term := .lit Q.zero .degree

def vehicleAgg : Arg := .lit "DEF-NRS-484A-320::vehicle"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, vehicleAgg] []

/-- h3: the turn of s (drv.motion.turns_from_course over the turn window). -/
def turns : Formula := .derived "drv_motion_turns_from_course" [vS] [pTurnCompletionTime, pTurnHeadingMin]

/-- Occasion under_way: s's yaw rate magnitude at most the resolution ("calm"); the turn's onset is
    the last calm observation within the turn window behind recognition. -/
def calm : Formula := .cmp (.abs (.measure "kin_yaw_rate" [vS])) .le pYawRateResolution

/-- φ at some observation while the turn is under way: since the onset (the last calm observation,
    which lies within the turn window behind recognition). -/
def underWay (φ : Formula) : Formula :=
  .and (.onceWithin .time pTurnCompletionTime "s" calm) (.since (.not calm) φ)

/-- h4: s's footprint overlaps a highway region. -/
def onHighway : Formula := .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- h9 (operationalized): some other vehicle approaches s within the conflict horizon to a
    closest-approach centre distance below the conflict clearance. -/
def conflict : Formula :=
  .existsUser "v"
    (.and (.not (.same vS (.var "v")))
      (.and (.atom "ru_aggregate" [.var "v", vehicleAgg] [])
        (.and (.derived "prim_closest_approach_within" [vS, .var "v"] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "v"] [pConflictHorizon]) .lt pConflictClearance))))

/-- Case (T): the turn is recognized here (h3 at_recognition), s was on a highway at some
    observation while it was under way (h4 some_moment), and another vehicle was in conflict with s
    at some observation while it was under way (h9). -/
def tCase : Formula :=
  .and (.rises turns) (.and (underWay onHighway) (underWay conflict))

/-- Case (L), for lanes `o` (origin) and `t` (target) and side `d`: s enters the neighbouring lane t
    on side d of the lane o it occupies, on a highway, with another vehicle in conflict here. -/
def lSel (o t d : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var o] [])
    (.and (.atom "rel_occupies" [vS, .var t] [])
      (.and (.derived "drv_lane_enters_neighbour_lane" [vS, .var o, .var t, .lit d] [pFollowingHeadingTolerance])
        (.and onHighway conflict)))

/-- h8: s's signal of side d: its turn indicator lit on that side or an arm signal of that meaning. -/
def signalOf (d : String) : Formula :=
  .or (.atom "sig_turn_indicator" [vS, .lit d] []) (.atom "sig_hand_signal" [vS, .lit d] [])

/-- The heading change of s over the turn window (left positive): the side of the turn. -/
def turnHeading : Term := .quantity "prim_heading_change" [vS] [pTurnCompletionTime]

/-- h8, case (T): at the turn's onset (the last calm observation within the turn window), the signal
    of the turn's side. -/
def tDuty : Formula :=
  .or (.and (.cmp turnHeading .gt zeroDegrees) (.atLast .time pTurnCompletionTime "s" calm (signalOf "left")))
      (.and (.cmp turnHeading .lt zeroDegrees) (.atLast .time pTurnCompletionTime "s" calm (signalOf "right")))

/-- h8, case (L): at the last observation within the lane-change time behind at which s's footprint
    did not overlap the target lane t, the signal of side d. -/
def lDuty (t d : String) : Formula :=
  .atLast .time pLaneChangeTime "s" (.not (.atom "rel_occupies" [vS, .var t] [])) (signalOf d)

/-- Applicability: h3 (trigger): shall not turn a vehicle from a direct course; h4 (condition): upon a highway;
    h9 (standard): if any other vehicle may be affected by such movement -/
def applicability : Formula :=
  .or tCase
    (.existsRegion (.lit "lane") "o"
      (.existsRegion (.lit "lane") "t"
        (.or (lSel "o" "t" "left") (lSel "o" "t" "right"))))

/-- Obligation: h8 (obligation): and after giving an appropriate signal, per case. -/
def obligation : Formula :=
  .and (.implies tCase tDuty)
    (.forallRegion (.lit "lane") "o"
      (.forallRegion (.lit "lane") "t"
        (.and (.implies (lSel "o" "t" "left") (lDuty "t" "left"))
              (.implies (lSel "o" "t" "right") (lDuty "t" "right")))))

def rule : Rule :=
  { id := "NRS_484B_413_1_o3"
    laws := ["NRS-484B-413-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "if any other vehicle may be affected by such movement"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance"]
          convention := "traffic-conflict technique: another vehicle (admitted aggregate DEF-NRS-484A-320::vehicle) may be affected by the movement where it approaches the turning vehicle, at some observation while the movement is under way, within the time-to-collision threshold of a serious conflict to a closest-approach centre distance below the clearance at which bodies would touch or nearly touch"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_413_1_o3
