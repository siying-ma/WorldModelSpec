/-
  NRS_484B_450_1m — NRS-484B-450-1m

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
    s10 (boilerplate): (m)
    s11 (condition): Upon any bridge or other elevated structure
    s12 (condition): or within a highway tunnel

  Elements (span → atoms, derived):
    s2: atoms ['ru.subject'], derived []
    s3: atoms [], derived ['drv.motion.at_rest']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s7: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s8: atoms ['dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    s11: atoms ['rel.occupies', 'st.elevated_structure'], derived []
    s12: atoms ['rel.occupies', 'st.elevated_structure'], derived []

  How each span is written:
    s2, s4: class of s = ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle".
    s11, s12: applicability = some elevated_structure region e with rel_occupies s e (one kind
      covers bridge, viaduct and tunnel).
    s3: the duty is ¬ drv_motion_at_rest s (p.halt_speed_tolerance); every exception below is
      meets_duty, joined to it by `or`.
    s5: some road user u, not s, of the traffic aggregate, with either
      drv_interaction_in_path_ahead s u ∧ rel_surface_gap s u (the distance) ≤ p.queue_standstill_gap,
      or prim_closest_approach_within s u (p.conflict_horizon) ∧
      prim_closest_approach_distance s u (p.conflict_horizon) < p.conflict_clearance.
    s6: requiredBy halt s.
    s7: some human_direction device d with role police_officer and indication stop, governing a
      travel_region r that s occupies.
    s8: some travel_region c that s occupies, governed by a stop_sign, or by a traffic_signal
      showing circular_red, flashing_red or red_arrow (any direction); c enters (st_lane_enters)
      an intersection x that s does not occupy; and st_region_geometry_distance from s to a
      stop_line or crosswalk recorded as marking c's entrance (st_entrance_of), or to x, is at
      most p.stop_point_tolerance.
  Choices the record left open: "a red arrow" is written as the four red_arrow(dir) spellings;
  the carrier c is taken existentially over the travel regions s occupies (the record claims no
  st.lane atom, so the lane-first guard of st.lane_enters is not written). No narrowing declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1m

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []

/-- Class of `s` (s2, s4): the judged road user (ru.subject), a member of the vehicle aggregate. -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability (s11, s12): s's footprint overlaps some elevated structure (bridge, viaduct or
    tunnel carrying the roadway). -/
def applicability : Formula :=
  .existsRegion (.lit "elevated_structure") "e" (occ "s" "e")

/-- s3: s at rest at the observation (stop, stand or park: every halt). -/
def halted : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s5: another road user of the traffic aggregate holds s in place directly ahead, or is on a
    conflicting course with it. -/
def avoidConflict : Formula :=
  .existsUser "u"
    (.and (.not (.same vS (.var "u")))
      (.and (.atom "ru_aggregate" [.var "u", .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
                (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
                      .lt pConflictClearance)))))

/-- s6: some rule of the library requires s to halt here. -/
def complianceWithLaw : Formula := .requiredBy .halt "s"

/-- s7: a police officer directing stop governs a travel region s occupies. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "d", .var "r"] []) (occ "s" "r")))))

def showsRed (d : String) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [.var d, .lit "circular_red"] [])
   (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "flashing_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(left)"] [])
     (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(right)"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(straight)"] [])
           (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(u_turn)"] [])))))

def nearMark (kind v : String) : Formula :=
  .existsRegion (.lit kind) v
    (.and (.atom "st_entrance_of" [.var v, .var "c"] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, .var v]) .le pStopPointTolerance))

/-- s8: a stop sign, or a signal head showing a red indication, governs a carrier c s occupies that
    enters an intersection x; s is outside x and within the stop-point tolerance of a stop line or
    crosswalk marking c's entrance, or of x. -/
def deviceHalt : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occ "s" "c")
      (.and
        (.or (.existsDevice (.lit "stop_sign") "g" (.atom "dev_governs" [.var "g", .var "c"] []))
             (.existsDevice (.lit "traffic_signal") "h"
               (.and (.atom "dev_governs" [.var "h", .var "c"] []) (showsRed "h"))))
        (.existsRegion (.lit "intersection") "x"
          (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
            (.and (.not (occ "s" "x"))
              (.or (nearMark "stop_line" "l")
                (.or (nearMark "crosswalk" "w")
                     (.cmp (.measure "st_region_geometry_distance" [vS, .var "x"]) .le
                           pStopPointTolerance))))))))

/-- Obligation: s3 not at rest, unless s5, s6, s7 or s8 (all meets_duty, beside the duty). -/
def obligation : Formula :=
  .or (.not halted)
    (.or avoidConflict (.or complianceWithLaw (.or policeDirection deviceHalt)))

def rule : Rule :=
  { id := "NRS_484B_450_1m"
    laws := ["NRS-484B-450-1m"]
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

end TrafficSpec.Rules.NRS_484B_450_1m
