/-
  LVMC_11_52_130_A4 — LVMC-11-52-130-A4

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
    s8 (boilerplate): in any of the following places:
    s9 (condition): (4) Within the following distances of any fire hydrant
    s10 (condition): whether or not the location is posted with a sign, whether or not the adjacent curb or roadway surface is painted red, and whether the location is on public or private property
    s11 (condition): (a) At a location where parallel parking is permitted
    s12 (condition): fifteen feet
    s13 (condition): (b) At a location where angle parking is permitted
    s14 (condition): or no parking is permitted
    s15 (condition): twenty feet

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'dev.governs', 'rel.occupies', 'st.lane', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    s9: atoms ['st.fire_hydrant', 'st.region_geometry'], derived []
    s12: atoms ['st.region_geometry', 'st.fire_hydrant'], derived []
    s13: atoms ['dev.regulatory_sign', 'dev.governs_parking_space', 'st.parking_space', 'rel.occupies', 'prim.conditions_hold'], derived []
    s14: atoms ['dev.regulatory_sign', 'dev.governs', 'st.travel_region', 'rel.occupies', 'st.curb_zone', 'prim.conditions_hold'], derived []
    s15: atoms ['st.region_geometry', 'st.fire_hydrant'], derived []

  Literals the text states (each written through its Units constructor):
    s12: 15 ft — fifteen feet
    s15: 20 ft — twenty feet

  How each span is written:
    s1/s3: the subject binder `s`, of the vehicle aggregate (ru_aggregate DEF-NRS-484A-320::vehicle);
      ru.subject is the binder itself (the witness grounds the subject track to `s`).
    s9/s12/s15: some fire hydrant h (a quantifier of kind fire_hydrant) with the ground distance from
      s's body to h (st_region_geometry_distance) at most 15 ft; or at most 20 ft where s13 or s14
      holds at s's location.
    s13: an angle_parking regulatory sign g whose conditions hold for s governs
      (dev_governs_parking_space) a parking space s's footprint overlaps.
    s14: a no_parking / no_standing / no_stopping regulatory sign whose conditions hold for s governs
      (dev_governs) a travel region s overlaps; or s overlaps a curb zone of kind no_parking,
      no_stopping or fire_lane, or of colour red.
    s10/s11: residues (the record's).
    s2: the duty is `not (drv_motion_at_rest s halt_speed_tolerance)`; s4–s7 are meets_duty
      exceptions, joined to it by `or`.
    s4: some other road user t of the traffic aggregate in s's path ahead
      (drv_interaction_in_path_ahead s t) with the body gap at most queue_standstill_gap, or closing on
      s within conflict_horizon to a closest-approach centre distance below conflict_clearance.
    s5: requiredBy halt of s (the record's rule-set operator).
    s6: a human direction of role police_officer and indication stop governing a travel region s
      overlaps.
    s7: a carrier c that s overlaps — a lane (st_lane c), or, where s overlaps no lane, a travel region
      that is no intersection (st_intersection c false) — and either (a) a stop sign, or a signal head
      showing circular_red, circular_yellow, flashing_red, or a red or yellow arrow of any direction,
      governs c, and s's body lies within stop_point_tolerance of a stop line or crosswalk marking c's
      entrance, or, where every stop line and every crosswalk is observed not to mark it, of the
      intersection c enters; or (b) a railway signal or gate with lights flashing or gate lowering or
      down governs c, and s's body lies within crossing_queue_reach of a railway crossing it does not
      overlap.
    The kind tests on the carrier (st_lane, st_intersection) are the claimed kind atoms read on the
    occupied region c; no choice beyond the record's obligation text was made.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A4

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

/-- The text's figures (s12, s15). -/
def fifteenFeet : Term := .lit (Units.feet 15) .metre
def twentyFeet : Term := .lit (Units.feet 20) .metre

/-- Helpers. -/
def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
def distWithin (r : String) (bound : Term) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, .var r]) .le bound
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)
def allOf : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (allOf rest)

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] []) (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- s13: at s's location angle parking is permitted. -/
def angleParkingPermitted : Formula :=
  .existsDevice (.lit "regulatory_sign") "g"
    (.existsRegion (.lit "parking_space") "p"
      (allOf
        [ occ "s" "p"
        , .atom "dev_governs_parking_space" [.var "g", .var "p"] []
        , .atom "dev_regulatory_sign_code" [.var "g", .lit "angle_parking"] []
        , .derived "prim_conditions_hold" [.var "g", vS] [] ]))

/-- s14: at s's location no parking is permitted. -/
def noParkingPermitted : Formula :=
  .or
    (.existsDevice (.lit "regulatory_sign") "g"
      (.existsRegion (.lit "travel_region") "r"
        (allOf
          [ occ "s" "r"
          , governs "g" "r"
          , anyOf
              [ .atom "dev_regulatory_sign_code" [.var "g", .lit "no_parking"] []
              , .atom "dev_regulatory_sign_code" [.var "g", .lit "no_standing"] []
              , .atom "dev_regulatory_sign_code" [.var "g", .lit "no_stopping"] [] ]
          , .derived "prim_conditions_hold" [.var "g", vS] [] ])))
    (.existsRegion (.lit "curb_zone") "z"
      (.and (occ "s" "z")
        (anyOf
          [ .atom "st_curb_zone_kind" [.var "z", .lit "no_parking"] []
          , .atom "st_curb_zone_kind" [.var "z", .lit "no_stopping"] []
          , .atom "st_curb_zone_kind" [.var "z", .lit "fire_lane"] []
          , .atom "st_curb_zone_colour" [.var "z", .lit "red"] [] ])))

/-- Applicability: s9 (condition): (4) Within the following distances of any fire hydrant; s10 (condition): whether or not the location is posted with a sign, whether or not the adjacent curb or roadway surface is painted red, and whether the location is on public or private property; s11 (condition): (a) At a location where parallel parking is permitted; s12 (condition): fifteen feet; s13 (condition): (b) At a location where angle parking is permitted; s14 (condition): or no parking is permitted; s15 (condition): twenty feet -/
def applicability : Formula :=
  .existsRegion (.lit "fire_hydrant") "h"
    (.or (distWithin "h" fifteenFeet)
      (.and (distWithin "h" twentyFeet)
        (.or angleParkingPermitted noParkingPermitted)))

/-- s2: s halts. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s4: to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "t"
    (allOf
      [ .not (.same vS (.var "t"))
      , .atom "ru_aggregate" [.var "t", .lit "DEF-NRS-484A-285::traffic"] []
      , .derived "drv_interaction_in_path_ahead" [vS, .var "t"] []
      , .or
          (.cmp (.measure "rel_surface_gap" [vS, .var "t"]) .le pQueueStandstillGap)
          (.and
            (.derived "prim_closest_approach_within" [vS, .var "t"] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "t"] [pConflictHorizon])
              .lt pConflictClearance)) ])

/-- s5: in compliance with law. -/
def requiredByLaw : Formula := .requiredBy .halt "s"

/-- s6: the directions of a police officer. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (allOf
      [ .atom "dev_human_direction_role" [.var "d", .lit "police_officer"] []
      , .atom "dev_human_direction_indication" [.var "d", .lit "stop"] []
      , .existsRegion (.lit "travel_region") "r" (.and (occ "s" "r") (governs "d" "r")) ])

/-- s7 (a): a device on c requiring a halt. -/
def haltDeviceGoverns (c : String) : Formula :=
  .or
    (.existsDevice (.lit "stop_sign") "d" (governs "d" c))
    (.existsDevice (.lit "traffic_signal") "d"
      (.and (governs "d" c)
        (anyOf
          ([ "circular_red", "circular_yellow", "flashing_red"
           , "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)"
           , "yellow_arrow(left)", "yellow_arrow(right)", "yellow_arrow(straight)", "yellow_arrow(u_turn)" ].map
            fun i => Formula.atom "dev_traffic_signal_shows" [.var "d", .lit i] []))))

/-- s7 (a): s's body at the place of the halt for carrier c. -/
def atHaltPlace (c : String) : Formula :=
  anyOf
    [ .existsRegion (.lit "stop_line") "m"
        (.and (.atom "st_entrance_of" [.var "m", .var c] []) (distWithin "m" pStopPointTolerance))
    , .existsRegion (.lit "crosswalk") "m"
        (.and (.atom "st_entrance_of" [.var "m", .var c] []) (distWithin "m" pStopPointTolerance))
    , allOf
        [ .forallRegion (.lit "stop_line") "m" (.not (.atom "st_entrance_of" [.var "m", .var c] []))
        , .forallRegion (.lit "crosswalk") "m" (.not (.atom "st_entrance_of" [.var "m", .var c] []))
        , .existsRegion (.lit "intersection") "i"
            (.and (.atom "st_lane_enters" [.var c, .var "i"] []) (distWithin "i" pStopPointTolerance)) ] ]

/-- s7 (b): a railway signal or gate active on c, s within reach of a crossing it does not overlap. -/
def railwayDevice (c : String) : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "d"
    (allOf
      [ governs "d" c
      , anyOf
          [ .atom "dev_railway_signal_or_gate_lights" [.var "d", .lit "flashing"] []
          , .atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "lowering"] []
          , .atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "down"] [] ]
      , .existsRegion (.lit "railway_crossing") "x"
          (.and (.not (occ "s" "x")) (distWithin "x" pCrossingQueueReach)) ])

/-- s7: a traffic control device. -/
def trafficControlDevice : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (allOf
      [ occ "s" "c"
      , .or (.atom "st_lane" [.var "c"] [])
          (.and (.not (.atom "st_intersection" [.var "c"] []))
            (.not (.existsRegion (.lit "lane") "l" (occ "s" "l"))))
      , .or (.and (haltDeviceGoverns "c") (atHaltPlace "c")) (railwayDevice "c") ])

/-- Obligation: s2 (obligation): shall stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or a traffic control device -/
def obligation : Formula :=
  anyOf [ .not atRest, avoidConflict, requiredByLaw, policeDirection, trafficControlDevice ]

def rule : Rule :=
  { id := "LVMC_11_52_130_A4"
    laws := ["LVMC-11-52-130-A4"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The words state that the distances apply whether or not the place is signed, whether or not the curb or the roadway surface is painted red, and whatever the ownership of the place: they add no restriction, and the duty is the same whether or not any of them holds.", "Every location is one where parallel parking, angle parking or no parking is permitted; where angle parking or no parking is permitted the twenty-foot figure of (b) covers every place within fifteen feet, so the fifteen-foot distance applies at every location and the duty is the same whether or not parallel parking is permitted there."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_130_A4
