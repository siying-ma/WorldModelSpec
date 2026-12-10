/-
  LVMC_11_52_130_A14 — LVMC-11-52-130-A14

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
    s9 (condition): (14) On any traffic lane designated and posted as a bike lane

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry'], derived []
    s9: atoms ['st.bicycle_lane_or_path', 'rel.occupies'], derived []

  How each span is written:
    s1 + s3 → the class of `s`: the judged road user (ru_subject) and a member of the vehicle
      aggregate (ru_aggregate DEF-NRS-484A-320::vehicle).
    s9 → applicability: some region of kind bicycle_lane_or_path that s's footprint overlaps.
    s2 → the duty: not drv_motion_at_rest(s) with p.halt_speed_tolerance.
    s4, s5, s6, s7 (meets_duty) → each a disjunct beside the duty, in the obligation:
      s4: some road user t of the traffic aggregate, not s, either approaching s within
          p.conflict_horizon to a closest-approach centre distance below p.conflict_clearance, or in
          s's path ahead with the body gap (rel_surface_gap, read as the distance) at most
          p.queue_standstill_gap;
      s5: requiredBy halt s;
      s6: a human_direction device with role police_officer and indication stop governing a
          travel region s overlaps;
      s7: a travel region c s overlaps, governed by a stop sign or by a traffic signal head
          showing circular_red, a red_arrow (any direction) or flashing_red, with a stop line or
          crosswalk recorded as marking c's entrance lying within p.stop_point_tolerance of s's
          body; or a railway signal or gate with lights flashing or gate lowering or down governing
          a travel region s overlaps.
      The stop-sign and signal limbs share one region quantifier and one mark test (the record's
      reading is the same mark for both devices); the order of quantifiers is immaterial.
  No choice beyond the record's own was needed; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A14

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.subject (s1) and ru.aggregate=DEF-NRS-484A-320::vehicle (s3). -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: s9 (condition): (14) On any traffic lane designated and posted as a bike lane -/
def applicability : Formula :=
  .existsRegion (.lit "bicycle_lane_or_path") "b" (.atom "rel_occupies" [vS, .var "b"] [])

/-- s2: s is at rest at the observation. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s4: a halt necessary to avoid conflict with other traffic. -/
def conflictException : Formula :=
  let t : Arg := .var "t"
  .existsUser "t"
    (.and (.not (.same vS t))
      (.and (.atom "ru_aggregate" [t, .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "prim_closest_approach_within" [vS, t] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, t] [pConflictHorizon])
                      .lt pConflictClearance))
          (.and (.derived "drv_interaction_in_path_ahead" [vS, t] [])
                (.cmp (.measure "rel_surface_gap" [vS, t]) .le pQueueStandstillGap)))))

/-- s5: a halt some rule of the library requires of s here. -/
def lawException : Formula := .requiredBy .halt "s"

/-- s6: a police officer's stop direction governing a travel region s overlaps. -/
def officerException : Formula :=
  let d : Arg := .var "d"
  let c : Arg := .var "c"
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [d, .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [d, .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "c"
          (.and (.atom "dev_governs" [d, c] [])
                (.atom "rel_occupies" [vS, c] [])))))

/-- s7: a stop line or crosswalk recorded as marking carrier `c`'s entrance, within the stop-point
    tolerance of s's body. -/
def markOf (c : Arg) : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "l"
      (.and (.atom "st_entrance_of" [.var "l", c] [])
            (.cmp (.measure "st_region_geometry_distance" [vS, .var "l"]) .le pStopPointTolerance)))
    (.existsRegion (.lit "crosswalk") "w"
      (.and (.atom "st_entrance_of" [.var "w", c] [])
            (.cmp (.measure "st_region_geometry_distance" [vS, .var "w"]) .le pStopPointTolerance)))

/-- A traffic signal head displaying a red indication that directs a halt. -/
def showsRed (d : Arg) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [d, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [d, .lit "flashing_red"] [])
      (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(left)"] [])
        (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(right)"] [])
          (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(straight)"] [])
               (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(u_turn)"] [])))))

/-- s7: a halt in compliance with a traffic control device. -/
def deviceException : Formula :=
  let c : Arg := .var "c"
  let d : Arg := .var "d"
  .or
    (.existsRegion (.lit "travel_region") "c"
      (.and (.atom "rel_occupies" [vS, c] [])
        (.and (markOf c)
          (.or
            (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [d, c] []))
            (.existsDevice (.lit "traffic_signal") "d"
              (.and (showsRed d) (.atom "dev_governs" [d, c] [])))))))
    (.existsDevice (.lit "railway_signal_or_gate") "d"
      (.and
        (.or (.atom "dev_railway_signal_or_gate_lights" [d, .lit "flashing"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [d, .lit "lowering"] [])
               (.atom "dev_railway_signal_or_gate_gate" [d, .lit "down"] [])))
        (.existsRegion (.lit "travel_region") "c"
          (.and (.atom "dev_governs" [d, c] [])
                (.atom "rel_occupies" [vS, c] [])))))

/-- Obligation: s2 (obligation): shall stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or a traffic control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or conflictException
      (.or lawException
        (.or officerException deviceException)))

def rule : Rule :=
  { id := "LVMC_11_52_130_A14"
    laws := ["LVMC-11-52-130-A14"]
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

end TrafficSpec.Rules.LVMC_11_52_130_A14
