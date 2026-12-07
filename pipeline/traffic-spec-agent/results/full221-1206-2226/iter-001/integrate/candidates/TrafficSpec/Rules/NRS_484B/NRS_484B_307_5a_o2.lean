/-
  NRS_484B_307_5a_o2 — NRS-484B-307-5a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (trigger): 5. Where the signal is a green straight-through arrow alone:
    b2 (subject): (a) Vehicular traffic
    b3 (condition): facing the signal
    b4 (sibling): may proceed straight through, but must not turn right or left.
    b5 (subject): Such vehicular traffic
    b6 (obligation): must yield the right-of-way
    b7 (condition): to other vehicles
    b8 (condition): and to pedestrians
    b9 (condition): lawfully
    b10 (condition): within the intersection or an adjacent crosswalk
    b11 (condition): at the time the signal is exhibited.

  Elements (span → atoms, derived):
    b1: atoms ['dev.traffic_signal'], derived []
    b2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b3: atoms ['dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    b5: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b6: atoms ['kin.accel_longitudinal', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    b7: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b8: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    b10: atoms ['rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived []
    b11: atoms ['dev.traffic_signal'], derived []

  How each span is written:
    b2/b5 (subject): the class of `s` is both admitted aggregates, `ru_aggregate s traffic` and
      `ru_aggregate s vehicle`.
    b1/b11 (trigger, "at the time the signal is exhibited"): a traffic signal head `h` (quantifier
      over devices of kind traffic_signal) that, at the judged observation, shows
      green_arrow(straight) and none of the other states the dev.traffic_signal contract lists
      ("alone": every other spelling negated, `greenStraightAlone`).
    b3 ("facing the signal"): `h` governs a travel region `c` (dev_governs) whose entrance end is the
      intersection `x` (st_lane_enters), and the subject occupies `c`, or occupies `x` having entered
      it from `c`: `since (rel_occupies s x) (rel_occupies s c)` (true where `s` occupies `c` now, or
      has occupied `x` at every observation since one at which it occupied `c`).
    b7/b8 ("other vehicles", "pedestrians"): a road user `o` of the scene, not the subject
      (`not (same o s)`), of the vehicle aggregate or of the pedestrian aggregate; each with its own
      approach standard (b6).
    b10 ("within the intersection or an adjacent crosswalk"): `o` occupies `x`, or occupies a
      crosswalk `w` the source records as marking the entrance (st_entrance_of) of a travel region
      `a` whose entrance end is `x` (st_lane_enters).
    b9 ("lawfully"): `lawful (purpose deviceInstruction) o`, as the record's rule_sets entry states.
    b6 ("must yield the right-of-way"): the precedence is owed to such an `o` approaching the
      subject: prim_closest_approach_within with the horizon and prim_closest_approach_distance below
      the clearance (p.conflict_* for a vehicle, p.pedestrian_crossing_conflict_* for a pedestrian);
      it is granted where the subject is at rest (drv.motion.at_rest with p.halt_speed_tolerance) or
      decelerates (kin_accel_longitudinal at most minus p.conflict_response_deceleration).
  The applicability and the obligation are separate formulas, so the obligation writes the whole
  selection of `h`, `x` and `c` again (`selected`, `greenStraightAlone`, `facing`) and states the
  duty as: granted precedence, or no such `o` exists for any such selection.
  No reading was chosen beyond the record: no narrowings.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_5a_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Quantifier variables: the signal head, the intersection, the subject's carrier, the other road
    user, the crosswalk and the carrier whose entrance it marks. -/
def vH : Arg := .var "h"
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vO : Arg := .var "o"
def vW : Arg := .var "w"
def vA : Arg := .var "a"

def aggTraffic : String := "DEF-NRS-484A-285::traffic"
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggPedestrian : String := "DEF-NRS-484A-165::pedestrian"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit aggTraffic] [])
       (.atom "ru_aggregate" [vS, .lit aggVehicle] [])

/-- b1/b11: head `h` displays the given state. -/
def shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [vH, .lit i] []

/-- Every state of dev.traffic_signal other than the green straight-through arrow. -/
def otherStates : List String :=
  [ "circular_green", "circular_yellow", "circular_red", "flashing_red", "flashing_yellow", "dark", "unknown"
  , "green_arrow(left)", "green_arrow(right)", "green_arrow(u_turn)"
  , "yellow_arrow(left)", "yellow_arrow(right)", "yellow_arrow(straight)", "yellow_arrow(u_turn)"
  , "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)"
  , "flashing_yellow_arrow(left)", "flashing_yellow_arrow(right)", "flashing_yellow_arrow(straight)"
  , "flashing_yellow_arrow(u_turn)" ]

/-- b1: "a green straight-through arrow alone": green_arrow(straight) and no other state. -/
def greenStraightAlone : Formula :=
  otherStates.foldl (fun acc i => .and acc (.not (shows i))) (shows "green_arrow(straight)")

/-- b3: `h` governs carrier `c`, `c` enters intersection `x`, and the subject occupies `c` or has
    occupied `x` continuously since it occupied `c`. -/
def facing : Formula :=
  .and (.atom "dev_governs" [vH, vC] [])
    (.and (.atom "st_lane_enters" [vC, vX] [])
      (.since (.atom "rel_occupies" [vS, vX] []) (.atom "rel_occupies" [vS, vC] [])))

/-- The selection of the head, the intersection and the carrier, around `body`. -/
def selected (body : Formula) : Formula :=
  .existsDevice (.lit "traffic_signal") "h"
    (.existsRegion (.lit "intersection") "x"
      (.existsRegion (.lit "travel_region") "c" body))

/-- b10: `o` within the intersection `x`, or within a crosswalk recorded as marking the entrance of
    a carrier whose entrance end is `x`. -/
def withinXOrCrosswalk : Formula :=
  .or (.atom "rel_occupies" [vO, vX] [])
    (.existsRegion (.lit "crosswalk") "w"
      (.and (.atom "rel_occupies" [vO, vW] [])
        (.existsRegion (.lit "travel_region") "a"
          (.and (.atom "st_entrance_of" [vW, vA] []) (.atom "st_lane_enters" [vA, vX] [])))))

/-- b7 with b6: a vehicle approaching the subject under the vehicle conflict standard. -/
def conflictVehicle : Formula :=
  .and (.atom "ru_aggregate" [vO, .lit aggVehicle] [])
    (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
      (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon]) .lt pConflictClearance))

/-- b8 with b6: a pedestrian approaching the subject under the pedestrian conflict standard. -/
def conflictPedestrian : Formula :=
  .and (.atom "ru_aggregate" [vO, .lit aggPedestrian] [])
    (.and (.derived "prim_closest_approach_within" [vS, vO] [pPedestrianCrossingConflictHorizon])
      (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pPedestrianCrossingConflictHorizon])
        .lt pPedestrianCrossingConflictClearance))

/-- b7–b10: some other road user to whom precedence is owed at this observation. -/
def precedenceOwed : Formula :=
  .existsUser "o"
    (.and (.not (.same vO vS))
      (.and (.or conflictVehicle conflictPedestrian)
        (.and withinXOrCrosswalk (.lawful (.purpose .deviceInstruction) "o"))))

/-- b6: precedence granted: the subject at rest or decelerating. -/
def precedenceGranted : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Applicability: b1 (trigger): 5. Where the signal is a green straight-through arrow alone:; b3 (condition): facing the signal; b11 (condition): at the time the signal is exhibited. -/
def applicability : Formula :=
  selected (.and greenStraightAlone facing)

/-- Obligation: b6 (obligation): must yield the right-of-way — to the road users of b7–b10, for the
    selection of the applicability written again. -/
def obligation : Formula :=
  .or precedenceGranted
    (.not (selected (.and greenStraightAlone (.and facing precedenceOwed))))

def rule : Rule :=
  { id := "NRS_484B_307_5a_o2"
    laws := ["NRS-484B-307-5a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_307_5a_o2
