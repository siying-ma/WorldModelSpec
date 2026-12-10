/-
  LVMC_11_52_130_A9 — LVMC-11-52-130-A9

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (subject): (A) No person
    a2 (obligation): shall stop, stand or park
    a3 (subject): a vehicle
    a4 (exception): except when necessary to avoid conflict with other traffic
    a5 (exception): in compliance with law
    a6 (exception): or the directions of a police officer or a traffic control device
    a7 (boilerplate): in any of the following places
    p1 (condition): (9) Within twenty feet of a driveway entrance to any fire station
    p2 (condition): and, on the side of a public street or thoroughfare opposite the entrance to any fire station
    p3 (condition): within seventy-five feet of such station

  Elements (span → atoms, derived):
    a1: atoms ['ru.subject'], derived []
    a2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    a3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.occupies', 'st.highway', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    a6: atoms ['dev.human_direction', 'dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'rel.occupies', 'st.travel_region', 'st.entrance_of', 'st.stop_line', 'st.crosswalk', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    p1: atoms ['st.fire_station_entrance', 'st.region_geometry'], derived []
    p2: atoms ['st.highway', 'st.on_way', 'st.fire_station_entrance', 'rel.occupies', 'st.road_edge', 'prim.region_lateral_offset', 'st.region_geometry'], derived []
    p3: atoms ['st.region_geometry'], derived []

  Literals the text states (each written through its Units constructor):
    p1: 20 ft — twenty feet
    p3: 75 ft — seventy-five feet

  How each span is written:
    a1, a3 (class of s): ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle".
    p1: some fire station entrance e (region quantifier) with st_region_geometry_distance s e ≤ 20 ft.
    p2, p3: the same e; some highway h the subject occupies (rel_occupies) on which e lies
      (st_on_way e h); some road edge r lying on h (st_on_way r h) nearest the subject's body
      (its distance at most that of every road edge lying on h); the lateral offsets of r and of e
      from the subject (prim_region_lateral_offset) of opposite sign, written as their product below
      zero; and st_region_geometry_distance s e ≤ 75 ft. p1 and (p2 ∧ p3) are alternatives under
      the one quantifier over e.
    a4 (lifts_duty, negated in the applicability): some road user o other than s, of the aggregate
      DEF-NRS-484A-285::traffic, occupying some highway, in s's path ahead
      (drv_interaction_in_path_ahead s o), with rel_surface_gap s o (the distance between the
      bodies) at most p.queue_standstill_gap.
    a5 (lifts_duty, negated): requiredBy .halt "s", the record's rule-set operator.
    a6 (lifts_duty, negated): three limbs, as the element reads them:
      (i) a human_direction device of role police_officer with indication stop governing a travel
          region the subject occupies;
      (ii) a travel region (carrier) c the subject occupies, governed by a stop sign or by a traffic
          signal showing circular_red, a red arrow (any direction) or flashing_red; c enters an
          intersection i (st_lane_enters c i) the subject does not occupy; the subject's body within
          p.stop_point_tolerance of a stop line or a crosswalk marking c's entrance (st_entrance_of),
          or, where neither a stop line nor a crosswalk marks it, of i;
      (iii) a railway signal or gate with lights flashing, or gate lowering or down, governing a
          travel region the subject occupies, the subject occupying no railway crossing.
    a2 (obligation): not (drv_motion_at_rest s ∨ drv_motion_standing s), both with
      p.halt_speed_tolerance: violated at every observation at which the subject is at rest.
  Choices the record left open: none beyond the writing above (the record's "opposite sign" is
  written as a product of the two offsets below zero square metres; the four arrow directions are the record's
  "a red_arrow").

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A9

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's literals (p1, p3). -/
def twentyFeet : Term := .lit (Units.feet 20) .metre
def seventyFiveFeet : Term := .lit (Units.feet 75) .metre

/-- Ground distance from the subject's body to a region bound to `r`. -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- Signed lateral offset (left positive) of region `r` from the subject. -/
def latOf (r : String) : Term := .quantity "prim_region_lateral_offset" [vS, .var r] []

def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle (a3), the ego judged (a1). -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- p2: the road edge lying on highway `h` nearest the subject's body and entrance `e` lie on
    opposite sides of the subject across its heading. -/
def oppositeSide (h e : String) : Formula :=
  .existsRegion (.lit "road_edge") "r"
    (.and (.atom "st_on_way" [.var "r", .var h] [])
      (.and
        (.forallRegion (.lit "road_edge") "r2"
          (.implies (.atom "st_on_way" [.var "r2", .var h] [])
            (.cmp (distTo "r") .le (distTo "r2"))))
        (.cmp (.mul (latOf "r") (latOf e)) .lt (.mul zeroMetres zeroMetres))))

/-- p1 ∨ (p2 ∧ p3), for one fire station entrance `e`. -/
def place : Formula :=
  .existsRegion (.lit "fire_station_entrance") "e"
    (.or (.cmp (distTo "e") .le twentyFeet)
      (.and
        (.existsRegion (.lit "highway") "h"
          (.and (occ "h")
            (.and (.atom "st_on_way" [.var "e", .var "h"] [])
              (oppositeSide "h" "e"))))
        (.cmp (distTo "e") .le seventyFiveFeet)))

/-- a4: another road user of the traffic aggregate, on a highway, in the subject's path ahead within
    the standstill gap. -/
def conflictTraffic : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.and (.atom "ru_aggregate" [.var "o", .lit "DEF-NRS-484A-285::traffic"] [])
        (.and (.existsRegion (.lit "highway") "hw" (.atom "rel_occupies" [.var "o", .var "hw"] []))
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap)))))

/-- a5: some rule of the library requires the subject to halt here. -/
def inComplianceWithLaw : Formula := .requiredBy .halt "s"

/-- a6 (i): a police officer directs the subject's travel region to stop. -/
def officerStop : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "c"
          (.and (.atom "dev_governs" [.var "d", .var "c"] []) (occ "c")))))

/-- A traffic signal head `d` shows a halting indication. -/
def redShown (d : String) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [.var d, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "flashing_red"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(left)"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(right)"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(straight)"] [])
            (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(u_turn)"] [])))))

/-- The subject's body is at the stopping point of carrier `c` entering intersection `i`: within the
    stop-point tolerance of a stop line or crosswalk marking c's entrance, or, with no such mark, of i. -/
def atStopPoint (c i : String) : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "l"
      (.and (.atom "st_entrance_of" [.var "l", .var c] [])
        (.cmp (distTo "l") .le pStopPointTolerance)))
    (.or
      (.existsRegion (.lit "crosswalk") "w"
        (.and (.atom "st_entrance_of" [.var "w", .var c] [])
          (.cmp (distTo "w") .le pStopPointTolerance)))
      (.and (.not (.existsRegion (.lit "stop_line") "l2" (.atom "st_entrance_of" [.var "l2", .var c] [])))
        (.and (.not (.existsRegion (.lit "crosswalk") "w2" (.atom "st_entrance_of" [.var "w2", .var c] [])))
          (.cmp (distTo i) .le pStopPointTolerance))))

/-- a6 (ii): a stop sign or a red / flashing-red signal governing a carrier the subject occupies,
    the subject at its stopping point and not in the intersection it enters. -/
def deviceStop : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occ "c")
      (.and
        (.or (.existsDevice (.lit "stop_sign") "d1" (.atom "dev_governs" [.var "d1", .var "c"] []))
          (.existsDevice (.lit "traffic_signal") "d2"
            (.and (.atom "dev_governs" [.var "d2", .var "c"] []) (redShown "d2"))))
        (.existsRegion (.lit "intersection") "i"
          (.and (.atom "st_lane_enters" [.var "c", .var "i"] [])
            (.and (.not (occ "i")) (atStopPoint "c" "i"))))))

/-- a6 (iii): an active railway signal or gate governing a travel region the subject occupies, the
    subject not on the crossing. -/
def railwayStop : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "d3"
    (.and
      (.or (.atom "dev_railway_signal_or_gate_lights" [.var "d3", .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [.var "d3", .lit "lowering"] [])
          (.atom "dev_railway_signal_or_gate_gate" [.var "d3", .lit "down"] [])))
      (.and
        (.existsRegion (.lit "travel_region") "c3"
          (.and (.atom "dev_governs" [.var "d3", .var "c3"] []) (occ "c3")))
        (.not (.existsRegion (.lit "railway_crossing") "x" (occ "x")))))

/-- a6: directed to halt by a police officer or a traffic control device. -/
def directedToHalt : Formula := .or officerStop (.or deviceStop railwayStop)

/-- Applicability: a4 (exception, lifts_duty: negated): except when necessary to avoid conflict with other traffic; a5 (exception, lifts_duty: negated): in compliance with law; a6 (exception, lifts_duty: negated): or the directions of a police officer or a traffic control device; p1 (condition): (9) Within twenty feet of a driveway entrance to any fire station; p2 (condition): and, on the side of a public street or thoroughfare opposite the entrance to any fire station; p3 (condition): within seventy-five feet of such station -/
def applicability : Formula :=
  .and place
    (.and (.not conflictTraffic)
      (.and (.not inComplianceWithLaw) (.not directedToHalt)))

/-- Obligation: a2 (obligation): shall stop, stand or park -/
def obligation : Formula :=
  .not (.or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
            (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]))

def rule : Rule :=
  { id := "LVMC_11_52_130_A9"
    laws := ["LVMC-11-52-130-A9"]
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

end TrafficSpec.Rules.LVMC_11_52_130_A9
