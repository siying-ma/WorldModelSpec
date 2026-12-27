/-
  NRS_484B_270_2b_o1 — NRS-484B-270-2b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    B1 (trigger): 2. When overtaking or passing
    B2 (trigger): a bicycle, an electric bicycle or an electric scooter
    B3 (trigger): proceeding in the same direction
    B4 (subject): the driver of a motor vehicle
    B5 (obligation): shall exercise
    B5b (standard): due care
    B6 (boilerplate): and
    B7 (condition): (b) If there is only one lane for traffic proceeding in the same direction
    B8 (sibling): pass to the left of the bicycle, electric bicycle or electric scooter at a safe distance, which must be not less than 3 feet between any portion of the vehicle and the bicycle, electric bicycle or electric scooter
    B10 (sibling): and shall not move again to the right side of the highway until the vehicle is safely clear of the overtaken bicycle, electric bicycle or electric scooter.
    B12 (sibling): Except as otherwise provided in NRS 484B.213 and 484B.217 [NRS-484B-213-1, NRS-484B-213-2a, NRS-484B-213-2b, NRS-484B-213-2c, NRS-484B-217-2], when passing to the left of a bicycle, electric bicycle or electric scooter at a safe distance of not less than 3 feet between any portion of the vehicle and the bicycle, electric bicycle or electric scooter, this paragraph authorizes the driver, if it is safe, to pass: (1) To the left of the center of the highway. (2) In a no-passing zone.

  Elements (span → atoms, derived):
    B1: atoms [], derived ['drv.interaction.passes_alongside']
    B2: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    B3: atoms ['rel.same_direction'], derived ['drv.motion.at_rest']
    B4: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    B5: atoms ['rel.contact'], derived []
    B7: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency'], derived []

  Literals the text states (each written through its Units constructor):
    B7: 1 count — one

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    B4: the class of `s` is `ru_aggregate s DEF-NRS-484A-130::motor_vehicle`.
    B1–B3, B7 (applicability): some road user `b`, not `s`, of one of the three B2 aggregates,
      not `drv_motion_at_rest b` (p.halt_speed_tolerance), `rel_same_direction s b`
      (p.following_heading_tolerance), `drv_interaction_passes_alongside s b`
      (p.following_heading_tolerance, p.halt_speed_tolerance), and some region `L` of kind lane
      (st.lane) that `b` occupies — or, where `b` occupies no lane, that `s` occupies — whose
      `st_lane_adjacency_count` equals the literal one (count).
    B5/B5b (obligation): for every road user `b` the applicability selects (the whole selection
      restated, so it denotes the same road users), not `rel_contact s b` and
      `kin_accel_longitudinal b` > −p.conflict_response_deceleration.
  No reading beyond the record's was chosen; no narrowing is declared.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_270_2b_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- B7's literal "one" (count). -/
def oneLane : Term := .lit (Q.ofInt 1) .count

def vB : Arg := .var "b"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle (B4). -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- B2: road user `b` is a bicycle, an electric bicycle or an electric scooter (admitted aggregates). -/
def riderB : Formula :=
  .or (.atom "ru_aggregate" [vB, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [vB, .lit "DEF-NRS-484B-017::electric_bicycle"] [])
         (.atom "ru_aggregate" [vB, .lit "DEF-NRS-484B-018::electric_scooter"] []))

/-- B3: `b` proceeding (not at rest) in the same direction as `s`. -/
def proceedingSameWay : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vB] [pHaltSpeedTolerance]))
    (.atom "rel_same_direction" [vS, vB] [pFollowingHeadingTolerance])

/-- B1: `s` overtaking or passing `b`. -/
def passing : Formula :=
  .derived "drv_interaction_passes_alongside" [vS, vB] [pFollowingHeadingTolerance, pHaltSpeedTolerance]

/-- B7: the lane `b` occupies (or, where `b` occupies no lane, a lane `s` occupies) counts exactly
    one lane in its direction. -/
def onlyOneLane : Formula :=
  .existsRegion (.lit "lane") "L"
    (.and
      (.or (.atom "rel_occupies" [vB, .var "L"] [])
           (.and (.not (.existsRegion (.lit "lane") "L2" (.atom "rel_occupies" [vB, .var "L2"] [])))
                 (.atom "rel_occupies" [vS, .var "L"] [])))
      (.cmp (.measure "st_lane_adjacency_count" [.var "L"]) .eq oneLane))

/-- The road user `b` the applicability selects: another road user, a rider of B2, proceeding the
    same way (B3), passed by `s` (B1), on a road with only one lane in that direction (B7). -/
def selected : Formula :=
  .and (.not (.same vB vS))
    (.and riderB (.and proceedingSameWay (.and passing onlyOneLane)))

/-- Applicability: B1 (trigger): 2. When overtaking or passing; B2 (trigger): a bicycle, an electric bicycle or an electric scooter; B3 (trigger): proceeding in the same direction; B7 (condition): (b) If there is only one lane for traffic proceeding in the same direction -/
def applicability : Formula := .existsUser "b" selected

/-- Obligation: B5 (obligation): shall exercise; B5b (standard): due care — for every road user the
    applicability selects (its whole selection restated), no contact (B5) and no evasive braking of
    the rider at or beyond the conflict-response deceleration (B5b's surrogate). -/
def obligation : Formula :=
  .forallUser "b"
    (.implies selected
      (.and (.not (.atom "rel_contact" [vS, vB] []))
            (.cmp (.measure "kin_accel_longitudinal" [vB]) .gt (.neg pConflictResponseDeceleration))))

def rule : Rule :=
  { id := "NRS_484B_270_2b_o1"
    laws := ["NRS-484B-270-2b"]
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

end TrafficSpec.Rules.NRS_484B_270_2b_o1
