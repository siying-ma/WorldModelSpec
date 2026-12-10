/-
  NRS_484B_450_1e — NRS-484B-450-1e

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): A person
    s3 (obligation): shall not stop, stand or park
    s4 (subject): a vehicle
    s5 (exception): except when necessary to avoid conflict with other traffic
    s6 (exception): or in compliance with law
    s7 (exception): or the directions of a police officer
    s8 (exception): or official traffic-control device
    s9 (boilerplate): in any of the following places:
    s10 (boilerplate): (e)
    s11 (condition): On a crosswalk

  Elements (span → atoms, derived):
    s2: atoms ['ru.subject'], derived []
    s3: atoms [], derived ['drv.motion.at_rest']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.interaction.in_path_ahead']
    s7: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s8: atoms ['dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry', 'st.intersection', 'st.lane_enters'], derived []
    s11: atoms ['rel.occupies', 'st.crosswalk'], derived []

  How each span is written:
    s2, s11 → applicability: ru_subject s, and some region of kind crosswalk (marked or not) that
      s's footprint overlaps (rel_occupies).
    s4 → class of s: ru_aggregate s "DEF-NRS-484A-320::vehicle".
    s3 → the duty `not (drv_motion_at_rest s p.halt_speed_tolerance)`; the four exceptions are
      meets_duty, so each is disjoined beside it.
    s5 → some road user o, not s, of DEF-NRS-484A-285::traffic, with either
      drv_interaction_in_path_ahead s o and rel_surface_gap (distance) ≤ p.queue_standstill_gap,
      or prim_closest_approach_within s o p.conflict_horizon and its closest-approach centre
      distance < p.conflict_clearance.
    s6 → `requiredBy .halt "s"` (the record's rule_sets entry).
    s7 → some human_direction device, role police_officer, indication stop, governing a
      travel_region s occupies.
    s8 → some travel_region c s occupies, governed by a stop sign or a traffic signal showing
      circular_red, flashing_red or red_arrow (each direction spelled), with s occupying neither an
      intersection c enters (st_lane_enters) nor a crosswalk marking c's entrance (st_entrance_of),
      and s's body within p.stop_point_tolerance (st_region_geometry_distance) of a stop line or
      crosswalk marking c's entrance, or of the intersection c enters.
    Purpose (s3): standingOrParking.
  No choice beyond the record's words was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1e

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s` (s4): ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s2 (the judged road user, ru.subject) and s11 (condition): On a crosswalk —
    s's footprint overlaps some crosswalk region, marked or not (rel.occupies, st.crosswalk). -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "crosswalk") "cw" (.atom "rel_occupies" [vS, .var "cw"] []))

/-- s3: the halt the clause forbids — s at rest (drv.motion.at_rest). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s5: conflict with other traffic — some road user o other than s, of the traffic aggregate,
    lies in s's path ahead with the body gap at most p.queue_standstill_gap, or approaches s within
    p.conflict_horizon to a closest-approach centre distance below p.conflict_clearance. -/
def conflictException : Formula :=
  .existsUser "o"
    (.and (.not (.same vS (.var "o")))
      (.and (.atom "ru_aggregate" [.var "o", .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
              .lt pConflictClearance)))))

/-- s6: in compliance with law — some rule of the library requires s to halt here. -/
def lawException : Formula := .requiredBy .halt "s"

/-- s7: the directions of a police officer — a human direction of role police_officer and
    indication stop governs a travel region s's footprint overlaps. -/
def policeException : Formula :=
  .existsDevice (.lit "human_direction") "pd"
    (.and (.atom "dev_human_direction_role" [.var "pd", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "pd", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "pr"
          (.and (.atom "rel_occupies" [vS, .var "pr"] [])
            (.atom "dev_governs" [.var "pd", .var "pr"] [])))))

/-- s8: a signal head displaying a red indication (circular_red, red_arrow of any direction,
    flashing_red). -/
def showsRed (h : Arg) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [h, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [h, .lit "flashing_red"] [])
      (.or (.atom "dev_traffic_signal_shows" [h, .lit "red_arrow(left)"] [])
        (.or (.atom "dev_traffic_signal_shows" [h, .lit "red_arrow(right)"] [])
          (.or (.atom "dev_traffic_signal_shows" [h, .lit "red_arrow(straight)"] [])
            (.atom "dev_traffic_signal_shows" [h, .lit "red_arrow(u_turn)"] [])))))

/-- s8: a device directing a halt governs carrier `c`: a stop sign, or a red signal head. -/
def deviceDirectsHalt (c : Arg) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "ss" (.atom "dev_governs" [.var "ss", c] []))
    (.existsDevice (.lit "traffic_signal") "ts"
      (.and (.atom "dev_governs" [.var "ts", c] []) (showsRed (.var "ts"))))

/-- s8: s overlaps neither the intersection `c` enters nor a crosswalk marking `c`'s entrance. -/
def clearOfMarks (c : Arg) : Formula :=
  .and
    (.not (.existsRegion (.lit "intersection") "xi"
      (.and (.atom "st_lane_enters" [c, .var "xi"] []) (.atom "rel_occupies" [vS, .var "xi"] []))))
    (.not (.existsRegion (.lit "crosswalk") "xw"
      (.and (.atom "st_entrance_of" [.var "xw", c] []) (.atom "rel_occupies" [vS, .var "xw"] []))))

/-- s8: s's body lies within p.stop_point_tolerance of a stop line or a crosswalk marking `c`'s
    entrance, or of the intersection `c` enters (st.region_geometry distance). -/
def atPlaceFixed (c : Arg) : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "ml"
      (.and (.atom "st_entrance_of" [.var "ml", c] [])
        (.cmp (.measure "st_region_geometry_distance" [vS, .var "ml"]) .le pStopPointTolerance)))
    (.or
      (.existsRegion (.lit "crosswalk") "mw"
        (.and (.atom "st_entrance_of" [.var "mw", c] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, .var "mw"]) .le pStopPointTolerance)))
      (.existsRegion (.lit "intersection") "mi"
        (.and (.atom "st_lane_enters" [c, .var "mi"] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, .var "mi"]) .le pStopPointTolerance))))

/-- s8: an official traffic-control device directs this halt: a stop sign or a red signal head
    governs a travel region c s's footprint overlaps, s is clear of the marks of c's entrance and
    within the stop-point tolerance of the place the device fixes. -/
def deviceException : Formula :=
  .existsRegion (.lit "travel_region") "dc"
    (.and (.atom "rel_occupies" [vS, .var "dc"] [])
      (.and (deviceDirectsHalt (.var "dc"))
        (.and (clearOfMarks (.var "dc")) (atPlaceFixed (.var "dc")))))

/-- Obligation: s3 (obligation): shall not stop, stand or park; s5 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s6 (exception, meets_duty: beside the duty): or in compliance with law; s7 (exception, meets_duty: beside the duty): or the directions of a police officer; s8 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or conflictException
      (.or lawException
        (.or policeException deviceException)))

def rule : Rule :=
  { id := "NRS_484B_450_1e"
    laws := ["NRS-484B-450-1e"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    purposes := [.standingOrParking]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_450_1e
