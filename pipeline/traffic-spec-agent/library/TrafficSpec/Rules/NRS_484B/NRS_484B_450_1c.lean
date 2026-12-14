/-
  NRS_484B_450_1c — NRS-484B-450-1c

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s0 (boilerplate): 1.
    s1 (subject): A person
    s2 (obligation): shall not stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): or in compliance with law
    s6 (exception): or the directions of a police officer
    s7 (exception): or official traffic-control device
    s8 (boilerplate): in any of the following places:
    s9 (condition): (c) Within an intersection

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    s9: atoms ['rel.occupies', 'st.intersection'], derived []

  How each is written:
    s1, s3: the class of s — ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle.
    s9: applicability — some intersection x with rel_occupies s x.
    s2: the duty — ¬ drv_motion_at_rest s (p.halt_speed_tolerance); the meets_duty exceptions
        s4–s7 are disjoined beside it.
    s4: ∃ user u, ru_aggregate u DEF-NRS-484A-285::traffic ∧ u ≠ s ∧ ((drv_interaction_in_path_ahead
        s u ∧ rel_surface_gap s u ≤ p.queue_standstill_gap) ∨ (prim_closest_approach_within s u
        p.conflict_horizon ∧ prim_closest_approach_distance s u p.conflict_horizon <
        p.conflict_clearance)).
    s5: requiredBy halt s (the record's rule set).
    s6: ∃ human_direction d, role police_officer ∧ indication stop ∧ ∃ travel_region r, dev_governs
        d r ∧ rel_occupies s r.
    s7: (∃ travel_region c, rel_occupies s c ∧ ∃ intersection x, st_lane_enters c x ∧ lane-first
        guard ∧ (∃ stop_sign d governing c ∨ ∃ traffic_signal d governing c showing circular_red,
        red_arrow(left|right|straight|u_turn) or flashing_red) ∧ (∃ stop_line l, st_entrance_of l c
        ∧ distance(s,l) ≤ p.stop_point_tolerance ∨ ∃ crosswalk w, st_entrance_of w c ∧
        distance(s,w) ≤ p.stop_point_tolerance ∨ distance(s,x) ≤ p.stop_point_tolerance ∧
        ¬ rel_occupies s x)) ∨ (∃ railway_signal_or_gate d, (lights flashing ∨ gate lowering ∨ gate
        down) ∧ ∃ travel_region r, dev_governs d r ∧ rel_occupies s r).
        The lane-first guard is st.lane_enters' contract for a carrier ranged over travel_region:
        st_lane c ∨ ¬∃ lane ln, rel_occupies s ln ∧ st_lane_enters ln x (the gate requires it).
        "s's footprint not overlapping x" is attached to the "or of x" alternative only, as the
        record's comma places it; a halt at a marked stop line or crosswalk needs no such clause.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1c

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vU : Arg := .var "u"
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vD : Arg := .var "d"
def vR : Arg := .var "r"
def vL : Arg := .var "l"
def vW : Arg := .var "w"

/-- Class of `s`: the judged road user (s1, ru.subject), a member of
    ru.aggregate=DEF-NRS-484A-320::vehicle (s3). -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] []) (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: s9 (condition): (c) Within an intersection — s's footprint overlaps an
    intersection (rel.occupies, st.intersection). -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" (.atom "rel_occupies" [vS, vX] [])

/-- s2: s at rest at the observation (drv.motion.at_rest, p.halt_speed_tolerance). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s4: some member u of the traffic aggregate other than s lies in s's path ahead with the
    surface gap at most p.queue_standstill_gap, or s and u approach each other within
    p.conflict_horizon to a closest-approach centre distance below p.conflict_clearance. -/
def avoidConflict : Formula :=
  .existsUser "u"
    (.and (.atom "ru_aggregate" [vU, .lit "DEF-NRS-484A-285::traffic"] [])
      (.and (.not (.same vU vS))
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, vU] [])
            (.cmp (.measure "rel_surface_gap" [vS, vU]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, vU] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pConflictHorizon]) .lt
              pConflictClearance)))))

/-- s5: some rule of the library requires s to halt here. -/
def complianceWithLaw : Formula := .requiredBy .halt "s"

/-- s6: a direction of role police_officer with indication stop governs a travel region s's
    footprint overlaps. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [vD, .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [vD, vR] []) (.atom "rel_occupies" [vS, vR] [])))))

/-- s7: the signal head shows circular_red, a red_arrow of any direction, or flashing_red. -/
def redIndication : Formula :=
  .or (.atom "dev_traffic_signal_shows" [vD, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(u_turn)"] [])
            (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] [])))))

/-- s7: a stop sign, or a traffic signal head showing red, governs carrier c. -/
def haltDeviceGovernsC : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [vD, vC] []))
    (.existsDevice (.lit "traffic_signal") "d"
      (.and (.atom "dev_governs" [vD, vC] []) redIndication))

/-- s7: s's body within p.stop_point_tolerance of a stop line or a crosswalk recorded as marking
    c's entrance, or of the intersection x c enters, s's footprint not overlapping x. -/
def atMarkedPlace : Formula :=
  .or (.existsRegion (.lit "stop_line") "l"
        (.and (.atom "st_entrance_of" [vL, vC] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, vL]) .le pStopPointTolerance)))
    (.or (.existsRegion (.lit "crosswalk") "w"
          (.and (.atom "st_entrance_of" [vW, vC] [])
            (.cmp (.measure "st_region_geometry_distance" [vS, vW]) .le pStopPointTolerance)))
      (.and (.cmp (.measure "st_region_geometry_distance" [vS, vX]) .le pStopPointTolerance)
        (.not (.atom "rel_occupies" [vS, vX] []))))

/-- The lane-first guard of st.lane_enters: the carrier c is a lane, or no lane s occupies enters x. -/
def laneFirst : Formula :=
  .or (.atom "st_lane" [vC] [])
    (.not (.existsRegion (.lit "lane") "ln"
      (.and (.atom "rel_occupies" [vS, .var "ln"] []) (.atom "st_lane_enters" [.var "ln", vX] []))))

/-- s7, first limb: s occupies a carrier c that enters an intersection x, a halting device governs
    c, and s is at c's marked place. -/
def intersectionDevice : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, vC] [])
      (.existsRegion (.lit "intersection") "x"
        (.and (.atom "st_lane_enters" [vC, vX] [])
          (.and laneFirst
            (.and haltDeviceGovernsC atMarkedPlace)))))

/-- s7, second limb: a railway signal or gate with lights flashing or gate lowering or down
    governs a travel region s occupies. -/
def railwayDevice : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "d"
    (.and
      (.or (.atom "dev_railway_signal_or_gate_lights" [vD, .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "lowering"] [])
          (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "down"] [])))
      (.existsRegion (.lit "travel_region") "r"
        (.and (.atom "dev_governs" [vD, vR] []) (.atom "rel_occupies" [vS, vR] []))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or avoidConflict
      (.or complianceWithLaw
        (.or policeDirection
          (.or intersectionDevice railwayDevice))))

def rule : Rule :=
  { id := "NRS_484B_450_1c"
    laws := ["NRS-484B-450-1c"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    purposes := [.standingOrParking]
    narrowings := []
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_450_1c
