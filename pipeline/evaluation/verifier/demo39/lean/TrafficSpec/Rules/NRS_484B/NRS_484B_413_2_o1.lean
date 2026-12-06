/-
  NRS_484B_413_2_o1 — NRS-484B-413-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 2.
    s2 (obligation): A signal of intention to turn right or left, or otherwise turn a vehicle from a direct course, shall be given continuously during not less than the last 100 feet traveled
    s3 (condition): in a business or residential district
    s4 (sibling): and not less than the last 300 feet traveled
    s5 (sibling): in any other area
    s6 (trigger): prior to changing the course of a vehicle
    s7 (condition): This rule shall be observed, regardless of the weather

  Elements (span → atoms, derived):
    s2: atoms ['sig.turn_indicator', 'sig.hand_signal', 'kin.path_length', 'prim.heading_change', 'st.lane', 'st.lane_adjacency', 'rel.occupies', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.left_turn', 'drv.motion.right_turn', 'drv.motion.u_turn', 'drv.lane.lane_departure_onset']
    s6: atoms ['kin.yaw_rate', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.left_turn', 'drv.motion.right_turn', 'drv.motion.u_turn', 'drv.lane.lane_departure_onset']

  Literals the text states (each written through its Units constructor):
    s2: 100 ft — 100 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    class (s2/s6 "a vehicle"): ru_aggregate(ego, DEF-NRS-484A-320::vehicle).
    s3: the declared assumption asm.business_or_residential_district, conjoined into the
        applicability (false: not applicable; undeclared: unknown).
    s6 (trigger, occasion at_recognition): a course change recognized here — `rises` of
        drv_motion_left_turn / right_turn / u_turn (p.turn_window and each band), or a lane change:
        some st.lane `from` ego occupies (rel_occupies) and some st.lane `to` that is from's left or
        right neighbour (st_lane_adjacency from left|right to) with drv_lane_lane_departure_onset
        (ego, from, to) here.
    s2 (obligation): SIG(side) = holdsFor .path (100 ft) ego (sig_turn_indicator ego side ∨
        sig_hand_signal ego side). For a turn, SIG is read at the onset: atLast .time p.turn_window
        at the last rise of kin_yaw_rate beyond p.turn_yaw_rate_tolerance toward the side (above
        it for left, below its negative for right), wrapped in definedWhen "some such rise lies in
        the window" so that no observed onset is unknown, as the record states. Left turn → left,
        right turn → right; U-turn → left where prim_heading_change(ego, p.turn_window) > 0, right
        where < 0. Lane change: for every lane pair (from, to) at the departure onset (the concept
        itself requires ego to overlap `from`, so the obligation does not restate rel_occupies), SIG(left)
        where to is from's left neighbour, SIG(right) where it is its right one, read at the judged
        observation itself. The record fixes every one of these readings; no narrowing is added.
    s7: residue (the node's).
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_413_2_o1

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pLeftTurnMaxAngle : Term := .param "p.left_turn_max_angle"
def pLeftTurnMinAngle : Term := .param "p.left_turn_min_angle"
def pRightTurnMaxAngle : Term := .param "p.right_turn_max_angle"
def pRightTurnMinAngle : Term := .param "p.right_turn_min_angle"
def pTurnWindow : Term := .param "p.turn_window"
def pTurnYawRateTolerance : Term := .param "p.turn_yaw_rate_tolerance"
def pUTurnMaxAngle : Term := .param "p.u_turn_max_angle"
def pUTurnMinAngle : Term := .param "p.u_turn_min_angle"

def zeroMetres : Term := .lit Q.zero .metre
def zeroDegrees : Term := .lit Q.zero .degree

/-- s2's literal: "the last 100 feet traveled", a path length. -/
def signalDistance : Term := .lit (Units.feet 100) .metre

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s2/s6: the turns, each a window act recognized where the concept rises. -/
def leftTurn : Formula :=
  .derived "drv_motion_left_turn" [vEgo] [pTurnWindow, pLeftTurnMinAngle, pLeftTurnMaxAngle]
def rightTurn : Formula :=
  .derived "drv_motion_right_turn" [vEgo] [pTurnWindow, pRightTurnMinAngle, pRightTurnMaxAngle]
def uTurn : Formula :=
  .derived "drv_motion_u_turn" [vEgo] [pTurnWindow, pUTurnMinAngle, pUTurnMaxAngle]

/-- s6 (at_recognition): a turn is recognized here. -/
def turnRecognized : Formula :=
  .or (.rises leftTurn) (.or (.rises rightTurn) (.rises uTurn))

/-- s2/s6: a lane change of ego from lane `from` into its left or right neighbour `to` begins here. -/
def laneDepartureHere (fromV toV : String) : Formula :=
  .and (.atom "rel_occupies" [vEgo, .var fromV] [])
    (.and (.or (.atom "st_lane_adjacency" [.var fromV, .lit "left", .var toV] [])
               (.atom "st_lane_adjacency" [.var fromV, .lit "right", .var toV] []))
      (.derived "drv_lane_lane_departure_onset" [vEgo, .var fromV, .var toV] []))

def laneChangeRecognized : Formula :=
  .existsRegion (.lit "lane") "from" (.existsRegion (.lit "lane") "to" (laneDepartureHere "from" "to"))

/-- Applicability: s3 (condition): in a business or residential district; s6 (trigger): prior to changing the course of a vehicle; s7 (condition): This rule shall be observed, regardless of the weather -/
def applicability : Formula :=
  .and (.asm "asm.business_or_residential_district")
    (.or turnRecognized laneChangeRecognized)

/-- s2: the signal of a side ("left" / "right"): the turn indicator shows it or the arm signal means it. -/
def signalOf (side : String) : Formula :=
  .or (.atom "sig_turn_indicator" [vEgo, .lit side] [])
      (.atom "sig_hand_signal" [vEgo, .lit side] [])

/-- s2: SIG(100 ft) — the signal of the side at every observation of the last 100 ft of ego's path. -/
def sigFor (side : String) : Formula := .holdsFor .path signalDistance "ego" (signalOf side)

/-- s6: the observed beginning of a turn toward the side: ego's yaw rate rises beyond the tolerance
    toward that side (above it for left, below its negative for right). -/
def yawRise (side : String) : Formula :=
  if side == "left" then
    .rises (.cmp (.measure "kin_yaw_rate" [vEgo]) .gt pTurnYawRateTolerance)
  else
    .rises (.cmp (.measure "kin_yaw_rate" [vEgo]) .lt (.neg pTurnYawRateTolerance))

/-- s2 + s6 for a turn toward the side: SIG at the last yaw-rate rise toward that side within the
    turn window behind the recognition; unknown where no such rise lies in the window. -/
def turnSignalled (side : String) : Formula :=
  .definedWhen (.not (.holdsFor .time pTurnWindow "ego" (.not (yawRise side))))
    (.atLast .time pTurnWindow "ego" (yawRise side) (sigFor side))

/-- s2: the U-turn's side is the sign of its heading change over the turn window. -/
def uTurnHeading : Term := .quantity "prim_heading_change" [vEgo] [pTurnWindow]

/-- s2 for a lane change: from `from` into `to`, the signal of the side `to` lies on, at the onset. -/
def laneChangeSignalled : Formula :=
  .forallRegion (.lit "lane") "from" (.forallRegion (.lit "lane") "to"
    (.implies
      (.derived "drv_lane_lane_departure_onset" [vEgo, .var "from", .var "to"] [])
      (.and (.implies (.atom "st_lane_adjacency" [.var "from", .lit "left", .var "to"] []) (sigFor "left"))
            (.implies (.atom "st_lane_adjacency" [.var "from", .lit "right", .var "to"] []) (sigFor "right")))))

/-- Obligation: s2 (obligation): A signal of intention to turn right or left, or otherwise turn a vehicle from a direct course, shall be given continuously during not less than the last 100 feet traveled -/
def obligation : Formula :=
  .and (.implies (.rises leftTurn) (turnSignalled "left"))
    (.and (.implies (.rises rightTurn) (turnSignalled "right"))
      (.and (.implies (.rises uTurn)
              (.and (.implies (.cmp uTurnHeading .gt zeroDegrees) (turnSignalled "left"))
                    (.implies (.cmp uTurnHeading .lt zeroDegrees) (turnSignalled "right"))))
        laneChangeSignalled))

def rule : Rule :=
  { id := "NRS_484B_413_2_o1"
    laws := ["NRS-484B-413-2"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.business_or_residential_district"]
    intentions := []
    facts := []
    operationalizations := []
    residues := ["\"This rule shall be observed\" restates the duty and \"regardless of the weather\" says no weather relieves it; the words name no condition of the scene, so the duty is the same whether or not they hold."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_413_2_o1
