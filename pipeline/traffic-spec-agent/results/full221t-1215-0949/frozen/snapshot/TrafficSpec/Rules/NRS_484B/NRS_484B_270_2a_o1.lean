/-
  NRS_484B_270_2a_o1 — NRS-484B-270-2a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    A1 (trigger): 2. When overtaking or passing
    A2 (trigger): a bicycle, an electric bicycle or an electric scooter
    A3 (trigger): proceeding in the same direction
    A4 (subject): the driver of a motor vehicle
    A5 (obligation): shall exercise
    A5b (standard): due care
    A6 (boilerplate): and
    A7 (condition): (a) If there is more than one lane for traffic proceeding in the same direction
    A8 (sibling): move the vehicle to the lane to the immediate left
    A9 (sibling): if the lane is available
    A10 (sibling): and moving into the lane is reasonably safe
    A11 (boilerplate): or

  Elements (span → atoms, derived):
    A1: atoms [], derived ['drv.interaction.passes_alongside']
    A2: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    A3: atoms ['rel.same_direction'], derived ['drv.motion.at_rest']
    A4: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    A5: atoms ['rel.contact'], derived []
    A7: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency'], derived []

  Literals the text states (each written through its Units constructor):
    A7: 1 count — one

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    A4: binder s, class ru_aggregate s "DEF-NRS-484A-130::motor_vehicle".
    A2: a road user b of the scene (existsUser in the applicability, forallUser in the
        obligation), not s, of one of the three admitted aggregates (disjunction).
    A3: not drv_motion_at_rest b (p.halt_speed_tolerance) and rel_same_direction s b
        (p.following_heading_tolerance).
    A1: drv_interaction_passes_alongside s b (p.following_heading_tolerance, p.halt_speed_tolerance).
    A7: a lane L (quantifier kind "lane", st.lane) with rel_occupies b L and
        st_lane_adjacency_count L > 1 (the literal one, unit count); or, where b occupies no lane,
        a lane L with rel_occupies s L and the same count.
    A5/A5b: obligation, for every b selected as in the applicability (the whole selection restated):
        not rel_contact s b, and kin_accel_longitudinal b > -p.conflict_response_deceleration.
  No choice beyond the record: "for every such b" is the record's obligation.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_270_2a_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The literal "one" of A7 (unit count). -/
def oneLane : Term := .lit (Units.ratio 1 1) .count

/-- The road user passed (quantifier variable) and the lane read for A7. -/
def vB : Arg := .var "b"
def vL : Arg := .var "L"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- A2: b is a bicycle, an electric bicycle or an electric scooter (the three admitted aggregates). -/
def riderClass : Formula :=
  .or (.atom "ru_aggregate" [vB, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [vB, .lit "DEF-NRS-484B-017::electric_bicycle"] [])
      (.atom "ru_aggregate" [vB, .lit "DEF-NRS-484B-018::electric_scooter"] []))

/-- A3: b proceeding (not at rest) in the same direction as s. -/
def proceedingSameDirection : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vB] [pHaltSpeedTolerance]))
    (.atom "rel_same_direction" [vS, vB] [pFollowingHeadingTolerance])

/-- A1: s overtaking or passing b. -/
def passing : Formula :=
  .derived "drv_interaction_passes_alongside" [vS, vB] [pFollowingHeadingTolerance, pHaltSpeedTolerance]

/-- A lane `L` the road user `x` occupies whose count of lanes in its direction exceeds one. -/
def multiLaneOccupiedBy (x : Arg) : Formula :=
  .existsRegion (.lit "lane") "L"
    (.and (.atom "rel_occupies" [x, vL] [])
      (.cmp (.measure "st_lane_adjacency_count" [vL]) .gt oneLane))

/-- A7: the lane b occupies has more than one lane in its direction; where b occupies no lane,
    the lane s occupies does. -/
def moreThanOneLane : Formula :=
  .or (multiLaneOccupiedBy vB)
    (.and (.not (.existsRegion (.lit "lane") "L" (.atom "rel_occupies" [vB, vL] [])))
      (multiLaneOccupiedBy vS))

/-- The whole selection of the road user b passed: A1, A2, A3, A7. -/
def passedRider : Formula :=
  .and (.not (.same vS vB))
    (.and riderClass
      (.and proceedingSameDirection
        (.and passing moreThanOneLane)))

/-- A5/A5b (surrogate of due care): no contact with b, and b's longitudinal acceleration above
    minus the conflict-response deceleration. -/
def dueCare : Formula :=
  .and (.not (.atom "rel_contact" [vS, vB] []))
    (.cmp (.measure "kin_accel_longitudinal" [vB]) .gt (.neg pConflictResponseDeceleration))

/-- Applicability: A1 (trigger): 2. When overtaking or passing; A2 (trigger): a bicycle, an electric bicycle or an electric scooter; A3 (trigger): proceeding in the same direction; A7 (condition): (a) If there is more than one lane for traffic proceeding in the same direction -/
def applicability : Formula := .existsUser "b" passedRider

/-- Obligation: A5 (obligation): shall exercise; A5b (standard): due care — for every such b. -/
def obligation : Formula := .forallUser "b" (.implies passedRider dueCare)

def rule : Rule :=
  { id := "NRS_484B_270_2a_o1"
    laws := ["NRS-484B-270-2a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "due care"
          concepts := ["kin.accel_longitudinal"]
          params := ["p.conflict_response_deceleration"]
          convention := "evasive-action criterion of the traffic-conflict technique: a pass made with due care neither touches the rider nor makes the rider brake; the rider's longitudinal acceleration (kin.accel_longitudinal b) at or below minus the conflict-response deceleration while being passed shows a conflict the pass forced"
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_270_2a_o1
