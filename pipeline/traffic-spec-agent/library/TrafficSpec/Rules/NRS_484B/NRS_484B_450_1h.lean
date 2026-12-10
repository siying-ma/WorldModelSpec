/-
  NRS_484B_450_1h — NRS-484B-450-1h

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
    p1 (condition): (h) Between a safety zone and the adjacent curb
    p2 (condition): or within 30 feet of points on the curb immediately opposite the ends of a safety zone;

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.intersection', 'st.travel_region'], derived ['drv.position.halted_short_of_entrance_mark']
    p1: atoms ['st.safety_zone', 'st.road_edge', 'prim.region_lateral_offset', 'prim.region_gap_along', 'rel.occupies', 'st.travel_region'], derived []
    p2: atoms ['st.safety_zone', 'st.road_edge', 'prim.region_lateral_offset', 'prim.region_gap_along', 'st.region_geometry', 'rel.occupies', 'st.travel_region'], derived []

  Literals the text states (each written through its Units constructor):
    p2: 30 ft — 30 feet

  How each span is written:
    s1, s3: the class of s is ru_aggregate DEF-NRS-484A-320::vehicle; ru_subject s opens the
      applicability (s is the judged road user).
    p1/p2: for some safety zone z, road edge e and travel region c that s occupies: the lateral
      offsets of z and e from s have a negative product (opposite signs, neither zero); e is the
      nearest road edge on its side (forall e2 of e's sign, |e2| ≥ |e|); e is z's adjacent curb
      (no e3 of z's sign beyond z with |e3| − |z| < |z| + |e|); and either the gap along c from s to
      z is zero (p1, abreast) or gap² + dist(s, e)² ≤ (30 ft)² (p2; st_region_geometry_distance).
    s2: not at_rest and not standing, both with p.halt_speed_tolerance.
    s4: some road user t of DEF-NRS-484A-285::traffic, not s, in s's path ahead with surface gap ≤
      p.queue_standstill_gap, or closing within p.conflict_horizon to a closest-approach distance
      below p.conflict_clearance.
    s5: requiredBy halt s.
    s6: a human_direction device of role police_officer, indication stop, governing a travel
      region s occupies.
    s7: halted_short_of_entrance_mark s c x (an intersection x, c a travel region s occupies) with
      a stop sign or a signal head showing circular_red, flashing_red or red_arrow(any) governing
      c; or a railway signal or gate with lights flashing or gate lowering or down governing a
      travel region s occupies.
    The four exceptions are meets_duty: joined by `or` beside the duty in the obligation.
  No choice beyond the record was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1h

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- p2: the text's literal, 30 feet. -/
def thirtyFeet : Term := .lit (Units.feet 30) .metre

/-- Zero in square metres, for the sign of a product of two offsets. -/
def zeroSqMetres : Term := .mul zeroMetres zeroMetres

-- Helpers over the claimed names.
def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
/-- prim.region_lateral_offset of region `r` from s (m, left positive). -/
def latOff (r : String) : Term := .quantity "prim_region_lateral_offset" [vS, .var r] []
/-- prim.region_gap_along of s and region `r` along carrier `c`. -/
def gapAlong (r c : String) : Term := .quantity "prim_region_gap_along" [vS, .var r, .var c] []
def and3 (a b c : Formula) : Formula := .and a (.and b c)
def and4 (a b c d : Formula) : Formula := .and a (.and b (.and c d))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- p1/p2: the zone `z` and the edge `e` lie on opposite sides of s across its heading (signed
    lateral offsets of opposite signs, so neither is zero). -/
def oppositeSides : Formula := .cmp (.mul (latOff "z") (latOff "e")) .lt zeroSqMetres

/-- p1: `e` is the road edge nearest s on its side: no road edge whose offset has `e`'s sign has a
    smaller magnitude. -/
def nearestOnItsSide : Formula :=
  .forallRegion (.lit "road_edge") "e2"
    (.not (.and (.cmp (.mul (latOff "e2") (latOff "e")) .gt zeroSqMetres)
                (.cmp (.abs (latOff "e2")) .lt (.abs (latOff "e")))))

/-- p1: `e` is `z`'s adjacent curb: no road edge on `z`'s side beyond `z` lies nearer `z` across s's
    heading (its magnitude less `z`'s) than `e` does (the sum of `z`'s and `e`'s magnitudes). -/
def adjacentCurb : Formula :=
  .forallRegion (.lit "road_edge") "e3"
    (.not (and3 (.cmp (.mul (latOff "e3") (latOff "z")) .gt zeroSqMetres)
                (.cmp (.abs (latOff "e3")) .gt (.abs (latOff "z")))
                (.cmp (.sub (.abs (latOff "e3")) (.abs (latOff "z"))) .lt
                      (.add (.abs (latOff "z")) (.abs (latOff "e"))))))

/-- p1 (A): s abreast of the zone along the carrier `c` it is on. -/
def abreast : Formula := .cmp (gapAlong "z" "c") .eq zeroMetres

/-- p2 (B): the square of the gap along `c` plus the square of the ground distance from s's body to
    the curb `e` (st.region_geometry) is at most the square of 30 feet. -/
def withinThirtyFeet : Formula :=
  let g := gapAlong "z" "c"
  let d : Term := .measure "st_region_geometry_distance" [vS, .var "e"]
  .cmp (.add (.mul g g) (.mul d d)) .le (.mul thirtyFeet thirtyFeet)

/-- Applicability: p1 (condition): (h) Between a safety zone and the adjacent curb; p2 (condition): or within 30 feet of points on the curb immediately opposite the ends of a safety zone; -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "safety_zone") "z"
      (.existsRegion (.lit "road_edge") "e"
        (.existsRegion (.lit "travel_region") "c"
          (.and (occ "s" "c")
            (and4 oppositeSides nearestOnItsSide adjacentCurb (.or abreast withinThirtyFeet))))))

/-- s2: neither at rest nor standing (a parked vehicle is standing, a standing one at rest). -/
def notHalted : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
       (.not (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]))

/-- s4: some other road user of the traffic aggregate holds s in place in its path ahead within
    the standstill gap, or closes on s within the conflict horizon below the conflict clearance. -/
def avoidConflict : Formula :=
  .existsUser "t"
    (and3 (.atom "ru_aggregate" [.var "t", .lit "DEF-NRS-484A-285::traffic"] [])
          (.not (.same (.var "t") vS))
          (.or (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "t"] [])
                     (.cmp (.measure "rel_surface_gap" [vS, .var "t"]) .le pQueueStandstillGap))
               (.and (.derived "prim_closest_approach_within" [vS, .var "t"] [pConflictHorizon])
                     (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "t"] [pConflictHorizon])
                           .lt pConflictClearance))))

/-- s5: some rule of the library requires s to halt here. -/
def inComplianceWithLaw : Formula := .requiredBy .halt "s"

/-- s6: a police officer's direction to stop governs a travel region s's footprint overlaps. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.existsRegion (.lit "travel_region") "c"
      (and4 (occ "s" "c") (governs "d" "c")
            (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
            (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])))

/-- s7: a signal head showing a red indication. -/
def showsRed (d : String) : Formula :=
  let sh := fun (i : String) => Formula.atom "dev_traffic_signal_shows" [.var d, .lit i] []
  .or (sh "circular_red")
    (.or (sh "flashing_red")
      (.or (sh "red_arrow(left)")
        (.or (sh "red_arrow(right)")
          (.or (sh "red_arrow(straight)") (sh "red_arrow(u_turn)")))))

/-- s7: halted at the stopping place of its approach through `c` into `x`, a stop sign or a red
    signal head governing `c`; or a railway signal or gate flashing, lowering or down governing a
    travel region s overlaps. -/
def deviceDirection : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "c"
      (.existsRegion (.lit "intersection") "x"
        (and3 (occ "s" "c")
              (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
                 [pHaltSpeedTolerance, pStopPointTolerance])
              (.or (.existsDevice (.lit "stop_sign") "d" (governs "d" "c"))
                   (.existsDevice (.lit "traffic_signal") "d" (.and (governs "d" "c") (showsRed "d")))))))
    (.existsDevice (.lit "railway_signal_or_gate") "d"
      (.existsRegion (.lit "travel_region") "c"
        (and3 (occ "s" "c") (governs "d" "c")
              (.or (.atom "dev_railway_signal_or_gate_lights" [.var "d", .lit "flashing"] [])
                (.or (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "lowering"] [])
                     (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "down"] []))))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or notHalted
    (.or avoidConflict
      (.or inComplianceWithLaw
        (.or policeDirection deviceDirection)))

def rule : Rule :=
  { id := "NRS_484B_450_1h"
    laws := ["NRS-484B-450-1h"]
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

end TrafficSpec.Rules.NRS_484B_450_1h
