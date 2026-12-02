/-
  NRS_484B_413_2_o2 — NRS-484B-413-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 2.
    s2 (sibling): A signal of intention to turn right or left, or otherwise turn a vehicle from a direct course, shall be given continuously during not less than the last 100 feet traveled
    s3 (sibling): in a business or residential district
    s4 (obligation): and not less than the last 300 feet traveled
    s5 (condition): in any other area
    s6 (trigger): prior to changing the course of a vehicle
    s7 (condition): This rule shall be observed, regardless of the weather

  Elements (span → atoms, derived):
    s4: atoms ['sig.turn_indicator', 'sig.hand_signal', 'kin.path_length', 'prim.heading_change', 'st.lane', 'st.lane_adjacency', 'rel.occupies', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.left_turn', 'drv.motion.right_turn', 'drv.motion.u_turn', 'drv.lane.lane_departure_onset']
    s6: atoms ['kin.yaw_rate', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.left_turn', 'drv.motion.right_turn', 'drv.motion.u_turn', 'drv.lane.lane_departure_onset']

  Literals the text states (each written through its Units constructor):
    s4: 300 ft — 300 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    class (ego): ru_aggregate ego "DEF-NRS-484A-320::vehicle".
    s5: `not (asm asm.business_or_residential_district)` in the applicability.
    s6 (occasion, at_recognition): the rise of drv_motion_left_turn / right_turn / u_turn (each with
        p.turn_window and its band), or a lane change: for lanes `from`, `to` (existsRegion "lane"),
        ego occupies both, drv_lane_lane_departure_onset(ego, from, to) holds, and `to` is from's
        left or right neighbour (st_lane_adjacency with the side literal).
    s4: per side, SIG(side) = holdsFor .path (300 ft) ego (sig_turn_indicator side ∨
        sig_hand_signal side). For a left / right turn, SIG is read at the onset:
        atLast .time p.turn_window ego (rises of kin_yaw_rate > tol, resp. < −tol) SIG. For a
        U-turn, the side is the sign of prim_heading_change(ego, p.turn_window). For a lane change,
        SIG of the neighbour's side at the judged observation (the onset), with the record's whole
        selection of `from`/`to` written again in the obligation.
    s7: residue (no condition).
  No reading beyond the record's was chosen: `narrowings` is empty.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_413_2_o2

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

/-- s4: the literal "300 feet", through its Units constructor. -/
def lastDistance : Term := .lit (Units.feet 300) .metre

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s6: the turns (drv.motion.*), each with the turn window and its own band. -/
def leftTurn : Formula :=
  .derived "drv_motion_left_turn" [vEgo] [pTurnWindow, pLeftTurnMinAngle, pLeftTurnMaxAngle]
def rightTurn : Formula :=
  .derived "drv_motion_right_turn" [vEgo] [pTurnWindow, pRightTurnMinAngle, pRightTurnMaxAngle]
def uTurn : Formula :=
  .derived "drv_motion_u_turn" [vEgo] [pTurnWindow, pUTurnMinAngle, pUTurnMaxAngle]

/-- s4/s6: a lane change of ego from lane `from` into lane `to` begins here, `to` being `from`'s
    neighbour on `side` (st.lane_adjacency); the footprint overlaps both (rel.occupies). -/
def laneChangeTo (side : String) : Formula :=
  .and (.atom "rel_occupies" [vEgo, .var "from"] [])
    (.and (.atom "rel_occupies" [vEgo, .var "to"] [])
      (.and (.derived "drv_lane_lane_departure_onset" [vEgo, .var "from", .var "to"] [])
        (.atom "st_lane_adjacency" [.var "from", .lit side, .var "to"] [])))

/-- s4: the signal of `side`: the turn indicator shows it or the arm signal means it. -/
def signalOf (side : String) : Formula :=
  .or (.atom "sig_turn_indicator" [vEgo, .lit side] [])
      (.atom "sig_hand_signal" [vEgo, .lit side] [])

/-- s4: "given continuously during not less than the last 300 feet traveled": at every observation
    of the last literal 300 ft of ego's path behind the judged observation. -/
def signalled (side : String) : Formula :=
  .holdsFor .path lastDistance "ego" (signalOf side)

/-- s6 (occasion's under_way): the yaw rate toward `side` rises beyond the tolerance. -/
def yawRise (side : String) : Formula :=
  if side == "left" then
    .rises (.cmp (.measure "kin_yaw_rate" [vEgo]) .gt pTurnYawRateTolerance)
  else
    .rises (.cmp (.measure "kin_yaw_rate" [vEgo]) .lt (.neg pTurnYawRateTolerance))

/-- s4 + s6: for a turn, the signal over the last 300 ft before the turn's onset: the last rise of
    the yaw rate toward the side within the turn window behind the recognition. -/
def turnSignalled (side : String) : Formula :=
  .atLast .time pTurnWindow "ego" (yawRise side) (signalled side)

/-- prim.heading_change over the turn window: the side of a U-turn. -/
def headingChange : Term := .quantity "prim_heading_change" [vEgo] [pTurnWindow]

/-- s6: a lane change recognized here, toward either neighbour. -/
def laneChange : Formula :=
  .existsRegion (.lit "lane") "from" (.existsRegion (.lit "lane") "to"
    (.or (laneChangeTo "left") (laneChangeTo "right")))

/-- Applicability: s5 (condition): in any other area; s6 (trigger): prior to changing the course of a vehicle; s7 (condition): This rule shall be observed, regardless of the weather -/
def applicability : Formula :=
  .and (.not (.asm "asm.business_or_residential_district"))
    (.or (.rises leftTurn) (.or (.rises rightTurn) (.or (.rises uTurn) laneChange)))

/-- Obligation: s4 (obligation): and not less than the last 300 feet traveled -/
def obligation : Formula :=
  .and (.implies (.rises leftTurn) (turnSignalled "left"))
    (.and (.implies (.rises rightTurn) (turnSignalled "right"))
      (.and (.implies (.rises uTurn)
              (.and (.implies (.cmp headingChange .gt zeroDegrees) (turnSignalled "left"))
                    (.implies (.cmp headingChange .lt zeroDegrees) (turnSignalled "right"))))
        (.forallRegion (.lit "lane") "from" (.forallRegion (.lit "lane") "to"
          (.and (.implies (laneChangeTo "left") (signalled "left"))
                (.implies (laneChangeTo "right") (signalled "right")))))))

def rule : Rule :=
  { id := "NRS_484B_413_2_o2"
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

end TrafficSpec.Rules.NRS_484B_413_2_o2
