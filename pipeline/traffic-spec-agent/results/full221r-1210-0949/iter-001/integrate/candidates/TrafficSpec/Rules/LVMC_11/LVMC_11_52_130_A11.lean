/-
  LVMC_11_52_130_A11 — LVMC-11-52-130-A11

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): (A) No person
    s2 (obligation): shall stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): in compliance with law
    s6 (exception): or the directions of a police officer
    s7 (exception): or a traffic control device
    s8 (boilerplate): in any of the following places
    s9 (condition): (11) Within fifteen feet of an intersection

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry'], derived []
    s9: atoms ['st.intersection', 'st.region_geometry'], derived []

  How each span is written:
    s1, s3: the class of `s` is the admitted aggregate DEF-NRS-484A-320::vehicle; `s` is the judged
      road user (`ru_subject`), conjoined into the applicability.
    s9: some intersection region `i` (quantifier over `intersection`) whose ground distance from s's
      body (`st_region_geometry_distance s i`, zero on overlap) is at most the literal 15 ft.
    s2: the duty is `not (drv_motion_at_rest s p.halt_speed_tolerance)`; each exception is
      `meets_duty`, so it is or-ed beside the duty in the obligation.
    s4: some road user `t` of DEF-NRS-484A-285::traffic, not `s`, with either (a) the centres
      approaching within p.conflict_horizon (`prim_closest_approach_within`) to a closest-approach
      centre distance below p.conflict_clearance (`prim_closest_approach_distance`), or (b) `t`
      in s's path ahead (`drv_interaction_in_path_ahead s t`) with the body gap (`rel_surface_gap`,
      the distance read) at most p.queue_standstill_gap.
    s5: `requiredBy .halt "s"`, per the node's rule_sets.
    s6: some human_direction device of role police_officer, indication stop, governing a travel
      region `c` s's footprint overlaps (`rel_occupies s c`).
    s7: some travel region `c` s's footprint overlaps such that either (a) a stop sign, or a traffic
      signal head showing circular_red, a red_arrow (any direction: the four spellings) or
      flashing_red, governs `c`, and s's body lies within p.stop_point_tolerance of a stop line or a
      crosswalk recorded as marking c's entrance (`st_entrance_of l c`); or (b) a railway signal or
      gate governing `c` has lights flashing or gate lowering or down.

  Literals the text states (each written through its Units constructor):
    s9: 15 ft — fifteen feet

  No choice beyond the record's own reading was needed: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A11

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- s9's literal: fifteen feet. -/
def fifteenFeet : Term := .lit (Units.feet 15) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s1 (the judged road user); s9 (condition): (11) Within fifteen feet of an
    intersection. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "intersection") "i"
      (.cmp (.measure "st_region_geometry_distance" [vS, .var "i"]) .le fifteenFeet))

/-- s2: s at rest at the observation. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s4: conflict with other traffic. -/
def conflict : Formula :=
  .existsUser "t"
    (.and (.atom "ru_aggregate" [.var "t", .lit "DEF-NRS-484A-285::traffic"] [])
      (.and (.not (.same vS (.var "t")))
        (.or
          (.and (.derived "prim_closest_approach_within" [vS, .var "t"] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "t"] [pConflictHorizon])
              .lt pConflictClearance))
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "t"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "t"]) .le pQueueStandstillGap)))))

/-- s5: a halt some rule of the library requires of s here. -/
def inComplianceWithLaw : Formula := .requiredBy .halt "s"

/-- s6: a police officer's stop direction governing a travel region s overlaps. -/
def officerStop : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_governs" [.var "h", .var "c"] [])
          (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
            (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])))))

/-- s7 (a): a red display of a signal head `d`. -/
def showsRed (d : String) : Formula :=
  let shows := fun (k : String) => Formula.atom "dev_traffic_signal_shows" [.var d, .lit k] []
  .or (shows "circular_red")
    (.or (shows "red_arrow(left)")
      (.or (shows "red_arrow(right)")
        (.or (shows "red_arrow(straight)")
          (.or (shows "red_arrow(u_turn)") (shows "flashing_red")))))

/-- s7 (a): a stop sign or a red signal governs `c`. -/
def haltDeviceGoverns (c : String) : Formula :=
  .or
    (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", .var c] []))
    (.existsDevice (.lit "traffic_signal") "g"
      (.and (.atom "dev_governs" [.var "g", .var c] []) (showsRed "g")))

/-- s7 (a): s's body within the stop-point tolerance of a stop line or crosswalk marking c's
    entrance. -/
def atEntranceMark (c : String) : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "l"
      (.and (.atom "st_entrance_of" [.var "l", .var c] [])
        (.cmp (.measure "st_region_geometry_distance" [vS, .var "l"]) .le pStopPointTolerance)))
    (.existsRegion (.lit "crosswalk") "w"
      (.and (.atom "st_entrance_of" [.var "w", .var c] [])
        (.cmp (.measure "st_region_geometry_distance" [vS, .var "w"]) .le pStopPointTolerance)))

/-- s7 (b): a warning railway signal or gate governs `c`. -/
def railwayWarns (c : String) : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "r"
    (.and (.atom "dev_governs" [.var "r", .var c] [])
      (.or (.atom "dev_railway_signal_or_gate_lights" [.var "r", .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [.var "r", .lit "lowering"] [])
          (.atom "dev_railway_signal_or_gate_gate" [.var "r", .lit "down"] []))))

/-- s7: compliance with a traffic control device's directions. -/
def deviceHalt : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.or (.and (haltDeviceGoverns "c") (atEntranceMark "c"))
        (railwayWarns "c")))

/-- Obligation: s2 (obligation): shall stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or a traffic control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or conflict
      (.or inComplianceWithLaw
        (.or officerStop deviceHalt)))

def rule : Rule :=
  { id := "LVMC_11_52_130_A11"
    laws := ["LVMC-11-52-130-A11"]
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
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_130_A11
