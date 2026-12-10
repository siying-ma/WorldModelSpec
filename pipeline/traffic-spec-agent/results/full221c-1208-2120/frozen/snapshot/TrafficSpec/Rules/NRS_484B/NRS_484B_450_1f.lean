/-
  NRS_484B_450_1f — NRS-484B-450-1f

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): 1. A person
    s2 (obligation): shall not stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): or in compliance with law
    s6 (exception): or the directions of a police officer
    s7 (exception): or official traffic-control device
    s8 (boilerplate): in any of the following places:
    p1 (condition): (f) Within 20 feet of a crosswalk;

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.intersection', 'st.travel_region'], derived ['drv.position.halted_short_of_entrance_mark']
    p1: atoms ['st.crosswalk', 'st.region_geometry'], derived []

  Literals the text states (each written through its Units constructor):
    p1: 20 ft — 20 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    s1/s3: the class of s is `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
    p1: some region of kind crosswalk (marked or unmarked: no attribute read) whose
        `st_region_geometry_distance` from s's body outline is ≤ 20 ft (Units.feet 20).
    s2: ¬ drv_motion_at_rest s ∧ ¬ drv_motion_standing s, both with p.halt_speed_tolerance.
    s4 (meets_duty, or-ed beside the duty): some road user t of the traffic aggregate, not s, with
        either drv_interaction_in_path_ahead s t and rel_surface_gap (distance read) ≤
        p.queue_standstill_gap, or prim_closest_approach_within s t p.conflict_horizon and
        prim_closest_approach_distance < p.conflict_clearance. One existential over t carries both
        limbs (equivalent to one existential per limb).
    s5 (meets_duty): requiredBy halt s.
    s6 (meets_duty): a human_direction device d of role police_officer, indication stop, governing
        a travel region r that s occupies.
    s7 (meets_duty): a travel region c that s occupies, governed by a stop sign or a signal head
        showing circular_red, red_arrow(left|right|straight|u_turn) or flashing_red, with
        drv_position_halted_short_of_entrance_mark s c x for some intersection x
        (p.halt_speed_tolerance, p.stop_point_tolerance); or a railway signal or gate with lights
        flashing or gate lowering or down governing a travel region s occupies.
  No choice beyond the record's own words was made; no narrowing is declared.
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

/-- p1: the text's literal, 20 feet. -/
def crosswalkReach : Term := .lit (Units.feet 20) .metre

/-- s3: Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] []) (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- p1: some crosswalk (marked or unmarked) whose ground distance from s's body outline
    (st.region_geometry) is at most 20 feet. -/
def applicability : Formula :=
  .existsRegion (.lit "crosswalk") "w"
    (.cmp (.measure "st_region_geometry_distance" [vS, .var "w"]) .le crosswalkReach)

/-- s2: s is neither at rest nor standing. -/
def duty : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
       (.not (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]))

/-- s4: other traffic t held in s's path ahead within the queue gap, or closing on s within the
    conflict horizon to a closest-approach centre distance below the conflict clearance. -/
def avoidConflict : Formula :=
  .existsUser "t"
    (.and (.atom "ru_aggregate" [.var "t", .lit "DEF-NRS-484A-285::traffic"] [])
      (.and (.not (.same (.var "t") vS))
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "t"] [])
                (.cmp (.measure "rel_surface_gap" [vS, .var "t"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "t"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "t"] [pConflictHorizon])
                  .lt pConflictClearance)))))

/-- s5: some rule of the library requires s to halt here. -/
def complianceWithLaw : Formula := .requiredBy .halt "s"

/-- s6: a police officer's direction to stop governing a travel region s's footprint overlaps. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.existsRegion (.lit "travel_region") "r"
      (.and (.atom "rel_occupies" [vS, .var "r"] [])
        (.and (.atom "dev_governs" [.var "d", .var "r"] [])
          (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
                (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])))))

/-- s7: a signal head shows a halting indication. -/
def signalShowsHalt (d : String) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [.var d, .lit "circular_red"] [])
  (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(left)"] [])
  (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(right)"] [])
  (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(straight)"] [])
  (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(u_turn)"] [])
       (.atom "dev_traffic_signal_shows" [.var d, .lit "flashing_red"] [])))))

/-- s7: s at rest at the stopping place of its approach through c into an intersection x, while a
    stop sign or a signal head showing a halting indication governs c; or a railway signal or gate
    with lights flashing or gate lowering or down governs a travel region s overlaps. -/
def deviceDirection : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "c"
      (.and (.atom "rel_occupies" [vS, .var "c"] [])
        (.and
          (.or (.existsDevice (.lit "stop_sign") "e" (.atom "dev_governs" [.var "e", .var "c"] []))
               (.existsDevice (.lit "traffic_signal") "g"
                  (.and (.atom "dev_governs" [.var "g", .var "c"] []) (signalShowsHalt "g"))))
          (.existsRegion (.lit "intersection") "x"
            (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
              [pHaltSpeedTolerance, pStopPointTolerance])))))
    (.existsDevice (.lit "railway_signal_or_gate") "k"
      (.existsRegion (.lit "travel_region") "q"
        (.and (.atom "rel_occupies" [vS, .var "q"] [])
          (.and (.atom "dev_governs" [.var "k", .var "q"] [])
            (.or (.atom "dev_railway_signal_or_gate_lights" [.var "k", .lit "flashing"] [])
              (.or (.atom "dev_railway_signal_or_gate_gate" [.var "k", .lit "lowering"] [])
                   (.atom "dev_railway_signal_or_gate_gate" [.var "k", .lit "down"] [])))))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or duty (.or avoidConflict (.or complianceWithLaw (.or policeDirection deviceDirection)))

def rule : Rule :=
  { id := "NRS_484B_450_1f"
    laws := ["NRS-484B-450-1f"]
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

end TrafficSpec.Rules.NRS_484B_450_1f
