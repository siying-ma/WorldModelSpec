/-
  NRS_484B_450_1f — NRS-484B-450-1f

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
    s10 (boilerplate): (f)
    s11 (condition): Within 20 feet of a crosswalk

  Elements (span → atoms, derived):
    s2: atoms ['ru.subject'], derived []
    s3: atoms [], derived ['drv.motion.at_rest']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.interaction.in_path_ahead']
    s7: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s8: atoms ['dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry', 'st.intersection', 'st.lane_enters'], derived []
    s11: atoms ['st.crosswalk', 'st.region_geometry'], derived []

  Literals the text states (each written through its Units constructor):
    s11: 20 ft — 20 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    s2, s4 (class of s): ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle".
    s11 (applicability): some region of kind crosswalk (marked or not) with
      st_region_geometry_distance s cw ≤ 20 ft (Units.feet 20).
    s3 (duty): ¬ drv_motion_at_rest s (p.halt_speed_tolerance); the meets_duty exceptions s5–s8 are
      disjuncts beside it.
    s5: some road user o, not s, of DEF-NRS-484A-285::traffic, with either
      drv_interaction_in_path_ahead s o ∧ rel_surface_gap s o (the distance, no component) ≤
      p.queue_standstill_gap, or prim_closest_approach_within s o (p.conflict_horizon) ∧
      prim_closest_approach_distance s o (p.conflict_horizon) < p.conflict_clearance.
    s6: requiredBy halt s.
    s7: some human_direction device of role police_officer, indication stop, governing a
      travel_region s occupies.
    s8: some travel_region c s occupies, governed by a stop sign or by a traffic signal showing
      circular_red, flashing_red or red_arrow(left|right|straight|u_turn) (the record says
      "red_arrow" without a direction: every direction is taken); every intersection c enters is not
      occupied by s; every crosswalk marking c's entrance is not occupied by s; and s's body lies
      within p.stop_point_tolerance of a stop line marking c's entrance, of a crosswalk marking c's
      entrance, or of the intersection c enters.
  No narrowing is declared: every span is written as the record maps it.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1f

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Quantifier variables. -/
def vO : Arg := .var "o"
def vH : Arg := .var "h"
def vR : Arg := .var "r"
def vC : Arg := .var "c"
def vD : Arg := .var "d"
def vI : Arg := .var "i"
def vX : Arg := .var "x"
def vL : Arg := .var "l"

def at' (name : String) (args : List Arg) : Formula := .atom name args []

/-- s11's literal: 20 feet, through its Units constructor. -/
def twentyFeet : Term := .lit (Units.feet 20) .metre

/-- s2, s4: the subject, a member of the aggregate DEF-NRS-484A-320::vehicle. -/
def clsS : Formula :=
  .and (at' "ru_subject" [vS]) (at' "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"])

/-- s11: some crosswalk (marked or not) whose outline lies within 20 feet of s's body. -/
def applicability : Formula :=
  .existsRegion (.lit "crosswalk") "cw"
    (.cmp (.measure "st_region_geometry_distance" [vS, .var "cw"]) .le twentyFeet)

/-- s3: the halt (stop, stand or park) is s at rest. -/
def halted : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s5: some other road user of the traffic aggregate in s's path ahead within the standstill gap,
    or approaching s within the conflict horizon below the conflict clearance. -/
def conflict : Formula :=
  .existsUser "o"
    (.and (.not (.same vO vS))
      (.and (at' "ru_aggregate" [vO, .lit "DEF-NRS-484A-285::traffic"])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, vO] [])
                (.cmp (.measure "rel_surface_gap" [vS, vO]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon])
                  .lt pConflictClearance)))))

/-- s6: some rule of the library requires s to halt here. -/
def law : Formula := .requiredBy .halt "s"

/-- s7: a police officer's stop direction governs a travel region s occupies. -/
def police : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (at' "dev_human_direction_role" [vH, .lit "police_officer"])
      (.and (at' "dev_human_direction_indication" [vH, .lit "stop"])
        (.existsRegion (.lit "travel_region") "r"
          (.and (at' "dev_governs" [vH, vR]) (at' "rel_occupies" [vS, vR])))))

/-- s8: the indications of a signal head that direct a halt. -/
def haltIndication : Formula :=
  .or (at' "dev_traffic_signal_shows" [vD, .lit "circular_red"])
    (.or (at' "dev_traffic_signal_shows" [vD, .lit "flashing_red"])
      (.or (at' "dev_traffic_signal_shows" [vD, .lit "red_arrow(left)"])
        (.or (at' "dev_traffic_signal_shows" [vD, .lit "red_arrow(right)"])
          (.or (at' "dev_traffic_signal_shows" [vD, .lit "red_arrow(straight)"])
            (at' "dev_traffic_signal_shows" [vD, .lit "red_arrow(u_turn)"])))))

/-- s8: the place the device fixes for carrier c: s's body within the stop-point tolerance of a stop
    line or crosswalk marking c's entrance, or of the intersection c enters. -/
def stopPoint : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "l"
      (.and (at' "st_entrance_of" [vL, vC])
        (.cmp (.measure "st_region_geometry_distance" [vS, vL]) .le pStopPointTolerance)))
    (.or
      (.existsRegion (.lit "crosswalk") "x"
        (.and (at' "st_entrance_of" [vX, vC])
          (.cmp (.measure "st_region_geometry_distance" [vS, vX]) .le pStopPointTolerance)))
      (.existsRegion (.lit "intersection") "i"
        (.and (at' "st_lane_enters" [vC, vI])
          (.cmp (.measure "st_region_geometry_distance" [vS, vI]) .le pStopPointTolerance))))

/-- s8: a stop sign, or a signal head showing a halt indication, governs a travel region c s
    occupies; s overlaps neither the intersection c enters nor a crosswalk marking c's entrance; and
    s is at the place fixed for c. -/
def device : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (at' "rel_occupies" [vS, vC])
      (.and
        (.or (.existsDevice (.lit "stop_sign") "d" (at' "dev_governs" [vD, vC]))
             (.existsDevice (.lit "traffic_signal") "d"
               (.and (at' "dev_governs" [vD, vC]) haltIndication)))
        (.and
          (.forallRegion (.lit "intersection") "i"
            (.implies (at' "st_lane_enters" [vC, vI]) (.not (at' "rel_occupies" [vS, vI]))))
          (.and
            (.forallRegion (.lit "crosswalk") "x"
              (.implies (at' "st_entrance_of" [vX, vC]) (.not (at' "rel_occupies" [vS, vX]))))
            stopPoint))))

/-- Obligation: s3 (obligation): shall not stop, stand or park; s5 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s6 (exception, meets_duty: beside the duty): or in compliance with law; s7 (exception, meets_duty: beside the duty): or the directions of a police officer; s8 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not halted) (.or conflict (.or law (.or police device)))

def rule : Rule :=
  { id := "NRS_484B_450_1f"
    laws := ["NRS-484B-450-1f"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_450_1f
