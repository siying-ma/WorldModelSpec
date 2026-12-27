/-
  LVMC_11_52_130_A9 — LVMC-11-52-130-A9

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (subject): (A) No person
    d2 (obligation): shall stop, stand or park
    d3 (subject): a vehicle
    d4 (exception): except when necessary to avoid conflict with other traffic
    d5 (exception): in compliance with law
    d6 (exception): or the directions of a police officer
    d7 (exception): or a traffic control device
    d8 (boilerplate): in any of the following places
    d9 (condition): (9) Within twenty feet of a driveway entrance to any fire station
    d10 (boilerplate): and
    d11 (condition): on the side of a public street or thoroughfare opposite the entrance to any fire station
    d12 (condition): within seventy-five feet of such station

  Elements (span → atoms, derived):
    d1: atoms ['ru.subject'], derived []
    d2: atoms [], derived ['drv.motion.at_rest']
    d3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    d4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    d6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    d7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.railway_crossing', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    d9: atoms ['st.fire_station_entrance', 'st.region_geometry'], derived []
    d11: atoms ['rel.occupies', 'st.highway', 'st.on_way', 'st.fire_station_entrance', 'st.centre_line', 'prim.region_lateral_offset'], derived []
    d12: atoms ['st.fire_station_entrance', 'st.region_geometry'], derived []

  Literals the text states (each written through its Units constructor):
    d9: 20 ft — twenty feet
    d12: 75 ft — seventy-five feet

  How each span is written:
    d1/d3: the subject binder `s`, class `ru_aggregate s DEF-NRS-484A-320::vehicle`; `ru.subject` is
      the grounding of `s` (the judged road user), read as `ru_subject s` in the class.
    d9: some fire station entrance e (`existsRegion fire_station_entrance`) with the ground distance
      from s's body to e (`st_region_geometry_distance s e`) at most `Units.feet 20`.
    d11/d12: or, for that e, some highway h s occupies (`rel_occupies s h`) on which e lies
      (`st_on_way e h`), s on the side of h opposite e — some centre line c lying on h has a signed
      lateral offset from s (`prim_region_lateral_offset s c`) of the same sign as e's (both strictly
      positive or both strictly negative) and no greater magnitude — and the distance from s's body
      to e at most `Units.feet 75`. The side test is wrapped in `definedWhen (some centre line lies
      on h)`, so where no centre line lies on h it is unknown, never false, as the record states.
    d2: the duty is `not (drv_motion_at_rest s p.halt_speed_tolerance)`; every exception is
      `meets_duty`, so it is joined beside the duty with `or`.
    d4: some road user u other than s, of the traffic aggregate, in s's path ahead
      (`drv_interaction_in_path_ahead s u`) with `rel_surface_gap s u` at most p.queue_standstill_gap,
      or approaching s within p.conflict_horizon (`prim_closest_approach_within`) to a closest-approach
      centre distance below p.conflict_clearance (`prim_closest_approach_distance`).
    d5: `requiredBy .halt "s"` (the node's rule_sets entry).
    d6: a human direction with role police_officer and indication stop that governs a travel region
      s occupies.
    d7: for a travel region c s occupies: a stop sign governing c, or a traffic signal governing c
      that shows circular_red, flashing_red or a red arrow (any direction), together with an
      intersection i that c enters (`st_lane_enters c i`), c taken as an approach carrier as the
      `st.lane_enters` contract states (c a lane, or no lane s occupies enters i), and s's body
      within p.stop_point_tolerance of a stop line or crosswalk marking c's entrance
      (`st_entrance_of`), or of i; or a railway signal or gate governing c with lights flashing or
      gate lowering, down or raising, and s's body within p.crossing_queue_reach of a railway
      crossing.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A9

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pCrossingQueueReach : Term := .param "p.crossing_queue_reach"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's literals (d9, d12). -/
def twentyFeet : Term := .lit (Units.feet 20) .metre
def seventyFiveFeet : Term := .lit (Units.feet 75) .metre

def vehicleAgg : String := "DEF-NRS-484A-320::vehicle"
def trafficAgg : String := "DEF-NRS-484A-285::traffic"

/-- Ground distance from s's body outline to region `r` (st.region_geometry). -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- Signed lateral offset of region `r` from s (prim.region_lateral_offset). -/
def offsetOf (r : String) : Term := .quantity "prim_region_lateral_offset" [vS, .var r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle; ru.subject: s is the judged road user. -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.atom "ru_aggregate" [vS, .lit vehicleAgg] [])

/-- d11: s on the side of h opposite e — some centre line on h lies between s and e across s's
    heading; unknown where no centre line lies on h. -/
def oppositeSide : Formula :=
  .definedWhen
    (.existsRegion (.lit "centre_line") "c" (.atom "st_on_way" [.var "c", .var "h"] []))
    (.existsRegion (.lit "centre_line") "c"
      (.and (.atom "st_on_way" [.var "c", .var "h"] [])
        (.and
          (.or
            (.and (.cmp (offsetOf "c") .gt zeroMetres) (.cmp (offsetOf "e") .gt zeroMetres))
            (.and (.cmp (offsetOf "c") .lt zeroMetres) (.cmp (offsetOf "e") .lt zeroMetres)))
          (.cmp (.abs (offsetOf "c")) .le (.abs (offsetOf "e"))))))

/-- Applicability: d9 (condition): (9) Within twenty feet of a driveway entrance to any fire station; d11 (condition): on the side of a public street or thoroughfare opposite the entrance to any fire station; d12 (condition): within seventy-five feet of such station -/
def applicability : Formula :=
  .existsRegion (.lit "fire_station_entrance") "e"
    (.or
      (.cmp (distTo "e") .le twentyFeet)
      (.existsRegion (.lit "highway") "h"
        (.and (.atom "rel_occupies" [vS, .var "h"] [])
          (.and (.atom "st_on_way" [.var "e", .var "h"] [])
            (.and oppositeSide
              (.cmp (distTo "e") .le seventyFiveFeet))))))

/-- d2: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- d4: a conflict with other traffic. -/
def excConflict : Formula :=
  .existsUser "u"
    (.and (.not (.same (.var "u") vS))
      (.and (.atom "ru_aggregate" [.var "u", .lit trafficAgg] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
              .lt pConflictClearance)))))

/-- d5: a halt some rule of the library requires of s. -/
def excLaw : Formula := .requiredBy .halt "s"

/-- d6: a police officer's direction to stop governing a travel region s occupies. -/
def excPolice : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
            (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- A traffic signal head `d` showing a red indication. -/
def redShown : Formula :=
  let shows (k : String) : Formula := .atom "dev_traffic_signal_shows" [.var "d", .lit k] []
  .or (shows "circular_red")
    (.or (shows "flashing_red")
      (.or (shows "red_arrow(left)")
        (.or (shows "red_arrow(right)")
          (.or (shows "red_arrow(straight)") (shows "red_arrow(u_turn)")))))

/-- A railway signal or gate `d` in its warning state. -/
def railWarn : Formula :=
  let gate (k : String) : Formula := .atom "dev_railway_signal_or_gate_gate" [.var "d", .lit k] []
  .or (.atom "dev_railway_signal_or_gate_lights" [.var "d", .lit "flashing"] [])
    (.or (gate "lowering") (.or (gate "down") (gate "raising")))

/-- c taken as an approach carrier to i (st.lane_enters contract): a lane, or a carrier of another
    kind while no lane s occupies enters i. -/
def approachGuard : Formula :=
  .or (.atom "st_lane" [.var "c"] [])
    (.not (.existsRegion (.lit "lane") "k"
      (.and (.atom "rel_occupies" [vS, .var "k"] [])
        (.atom "st_lane_enters" [.var "k", .var "i"] []))))

/-- s's body within the stop-point tolerance of the stop line or crosswalk marking c's entrance,
    or of the intersection c enters. -/
def atEntrance : Formula :=
  .existsRegion (.lit "intersection") "i"
    (.and (.atom "st_lane_enters" [.var "c", .var "i"] [])
      (.and approachGuard
        (.or
          (.existsRegion (.lit "stop_line") "l"
            (.and (.atom "st_entrance_of" [.var "l", .var "c"] [])
              (.cmp (distTo "l") .le pStopPointTolerance)))
          (.or
            (.existsRegion (.lit "crosswalk") "w"
              (.and (.atom "st_entrance_of" [.var "w", .var "c"] [])
                (.cmp (distTo "w") .le pStopPointTolerance)))
            (.cmp (distTo "i") .le pStopPointTolerance)))))

/-- d7: a traffic control device directing s's halt where it stands. -/
def excDevice : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.or
        (.and
          (.or
            (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", .var "c"] []))
            (.existsDevice (.lit "traffic_signal") "d"
              (.and (.atom "dev_governs" [.var "d", .var "c"] []) redShown)))
          atEntrance)
        (.and
          (.existsDevice (.lit "railway_signal_or_gate") "d"
            (.and (.atom "dev_governs" [.var "d", .var "c"] []) railWarn))
          (.existsRegion (.lit "railway_crossing") "x"
            (.cmp (distTo "x") .le pCrossingQueueReach)))))

/-- Obligation: d2 (obligation): shall stop, stand or park; d4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; d5 (exception, meets_duty: beside the duty): in compliance with law; d6 (exception, meets_duty: beside the duty): or the directions of a police officer; d7 (exception, meets_duty: beside the duty): or a traffic control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or excConflict
      (.or excLaw
        (.or excPolice excDevice)))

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
