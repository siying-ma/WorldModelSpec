/-
  NRS_484B_450_1j — NRS-484B-450-1j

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
    s9 (condition): (j) Within 20 feet of a driveway entrance to any fire station
    s10 (condition): and, on the side of a highway opposite the entrance to any fire station
    s11 (condition): within 75 feet of that entrance

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    s9: atoms ['st.fire_station_entrance', 'st.region_geometry'], derived []
    s10: atoms ['prim.region_lateral_offset', 'rel.occupies', 'st.centre_line', 'st.fire_station_entrance', 'st.highway', 'st.on_way'], derived []
    s11: atoms ['st.fire_station_entrance', 'st.region_geometry'], derived []

  Literals the text states (each written through its Units constructor):
    s9: 20 ft — 20 feet
    s11: 75 ft — 75 feet

  How each span is written:
    s1, s3 — the class of `s`: the subject (`ru_subject`) and a member of the vehicle aggregate
      (`ru_aggregate` with `DEF-NRS-484A-320::vehicle`).
    s9 — some region `e` of kind `fire_station_entrance` whose ground distance from s's body
      (`st_region_geometry_distance`) is at most the literal 20 ft.
    s10, s11 — some region `h` of kind `highway` s occupies (`rel_occupies`), some
      `fire_station_entrance` `e` lying on `h` (`st_on_way e h`), some `centre_line` `c` lying on `h`
      between s and e: the lateral offsets of `c` and of `e` from s (`prim_region_lateral_offset`)
      have one sign (their product above zero) and `c`'s magnitude is below `e`'s; and `e` within
      the literal 75 ft of s's body. s9 and (s10 ∧ s11) are joined by `or`, as the record's
      applicability states two places.
    s2 — the duty: s is not at rest (`drv_motion_at_rest` with p.halt_speed_tolerance).
    s4 (meets_duty, beside the duty) — some road user `u` of the traffic aggregate, not s, either in
      s's path ahead (`drv_interaction_in_path_ahead s u`) with the body gap (`rel_surface_gap`, the
      distance read) at most p.queue_standstill_gap, or approaching s within p.conflict_horizon
      (`prim_closest_approach_within`) to a closest-approach centre distance below
      p.conflict_clearance (`prim_closest_approach_distance`).
    s5 (meets_duty) — `requiredBy .halt "s"`.
    s6 (meets_duty) — some `human_direction` device of role police_officer and indication stop
      governing a `travel_region` s occupies.
    s7 (meets_duty) — some `travel_region` `c` s occupies entering an `intersection` `x`
      (`st_lane_enters c x`), governed by a `stop_sign` or by a `traffic_signal` showing
      circular_red, a red_arrow of any of the four directions, or flashing_red; s's body within
      p.stop_point_tolerance of a `stop_line` or `crosswalk` recorded as marking c's entrance
      (`st_entrance_of l c`), or of `x`; s not occupying `x`. Or some `railway_signal_or_gate` with
      lights flashing or gate lowering or down governing a `travel_region` s occupies.
      The carrier `c` carries the lane-first guard Core's st.lane_enters contract prescribes for a
      carrier ranged over `travel_region` (the gate requires it): `c` is a lane, or s occupies no
      lane entering `x`.
  No choice beyond the record's was made: `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1j

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's literals: 20 feet (s9) and 75 feet (s11). -/
def twentyFeet : Term := .lit (Units.feet 20) .metre
def seventyFiveFeet : Term := .lit (Units.feet 75) .metre

def conj : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (conj rest)

def disj : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (disj rest)

/-- Ground distance from s's body to region `r` (st.region_geometry). -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- Class of `s`: ru.subject (s1) and ru.aggregate=DEF-NRS-484A-320::vehicle (s3). -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- s9: some fire station entrance within 20 ft of s's body. -/
def withinTwentyFeet : Formula :=
  .existsRegion (.lit "fire_station_entrance") "e"
    (.cmp (distTo "e") .le twentyFeet)

/-- s10–s11: on a highway s occupies, opposite an entrance lying on it across a centre line of it,
    within 75 ft of that entrance. -/
def oppositeWithin75 : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "rel_occupies" [vS, .var "h"] [])
      (.existsRegion (.lit "fire_station_entrance") "e"
        (conj
          [ .atom "st_on_way" [.var "e", .var "h"] []
          , .existsRegion (.lit "centre_line") "c"
              (conj
                [ .atom "st_on_way" [.var "c", .var "h"] []
                , .cmp (.mul (.quantity "prim_region_lateral_offset" [vS, .var "c"] [])
                             (.quantity "prim_region_lateral_offset" [vS, .var "e"] []))
                       .gt (.mul zeroMetres zeroMetres)
                , .cmp (.abs (.quantity "prim_region_lateral_offset" [vS, .var "c"] []))
                       .lt (.abs (.quantity "prim_region_lateral_offset" [vS, .var "e"] [])) ])
          , .cmp (distTo "e") .le seventyFiveFeet ])))

/-- Applicability: s9 (condition): (j) Within 20 feet of a driveway entrance to any fire station; s10 (condition): and, on the side of a highway opposite the entrance to any fire station; s11 (condition): within 75 feet of that entrance -/
def applicability : Formula := .or withinTwentyFeet oppositeWithin75

/-- s2: the halt the duty forbids. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s4: necessary to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "u"
    (conj
      [ .not (.same vS (.var "u"))
      , .atom "ru_aggregate" [.var "u", .lit "DEF-NRS-484A-285::traffic"] []
      , .or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
                (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
                      .lt pConflictClearance)) ])

/-- s5: in compliance with law. -/
def requiredByLaw : Formula := .requiredBy .halt "s"

/-- s6: the directions of a police officer. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (conj
      [ .atom "dev_human_direction_role" [.var "d", .lit "police_officer"] []
      , .atom "dev_human_direction_indication" [.var "d", .lit "stop"] []
      , .existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                (.atom "rel_occupies" [vS, .var "r"] [])) ])

/-- s7, signal leg: a traffic signal head governing carrier `c` displays a red indication. -/
def redShown (g : String) : Formula :=
  disj
    [ .atom "dev_traffic_signal_shows" [.var g, .lit "circular_red"] []
    , .atom "dev_traffic_signal_shows" [.var g, .lit "red_arrow(left)"] []
    , .atom "dev_traffic_signal_shows" [.var g, .lit "red_arrow(right)"] []
    , .atom "dev_traffic_signal_shows" [.var g, .lit "red_arrow(straight)"] []
    , .atom "dev_traffic_signal_shows" [.var g, .lit "red_arrow(u_turn)"] []
    , .atom "dev_traffic_signal_shows" [.var g, .lit "flashing_red"] [] ]

/-- s7: s halted at the marked place of its approach for a stop sign or a red signal. -/
def deviceStop : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.existsRegion (.lit "intersection") "x"
        (conj
          [ .atom "st_lane_enters" [.var "c", .var "x"] []
          , .or (.atom "st_lane" [.var "c"] [])
              (.not (.existsRegion (.lit "lane") "l"
                (.and (.atom "rel_occupies" [vS, .var "l"] [])
                      (.atom "st_lane_enters" [.var "l", .var "x"] []))))
          , .or
              (.existsDevice (.lit "stop_sign") "g" (.atom "dev_governs" [.var "g", .var "c"] []))
              (.existsDevice (.lit "traffic_signal") "g"
                (.and (.atom "dev_governs" [.var "g", .var "c"] []) (redShown "g")))
          , disj
              [ .existsRegion (.lit "stop_line") "l"
                  (.and (.atom "st_entrance_of" [.var "l", .var "c"] [])
                        (.cmp (distTo "l") .le pStopPointTolerance))
              , .existsRegion (.lit "crosswalk") "l"
                  (.and (.atom "st_entrance_of" [.var "l", .var "c"] [])
                        (.cmp (distTo "l") .le pStopPointTolerance))
              , .cmp (distTo "x") .le pStopPointTolerance ]
          , .not (.atom "rel_occupies" [vS, .var "x"] []) ])))

/-- s7: an active railway signal or gate governing a travel region s occupies. -/
def railwayStop : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "g"
    (.and
      (disj
        [ .atom "dev_railway_signal_or_gate_lights" [.var "g", .lit "flashing"] []
        , .atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "lowering"] []
        , .atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "down"] [] ])
      (.existsRegion (.lit "travel_region") "r"
        (.and (.atom "dev_governs" [.var "g", .var "r"] [])
              (.atom "rel_occupies" [vS, .var "r"] []))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  disj
    [ .not atRest
    , avoidConflict
    , requiredByLaw
    , policeDirection
    , .or deviceStop railwayStop ]

def rule : Rule :=
  { id := "NRS_484B_450_1j"
    laws := ["NRS-484B-450-1j"]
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

end TrafficSpec.Rules.NRS_484B_450_1j
