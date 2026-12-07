/-
  LVMC_11_52_130_A1 — LVMC-11-52-130-A1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): (A) No person
    s2 (obligation): shall stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): in compliance with law
    s6 (exception): or the directions of a police officer or a traffic control device
    s7 (boilerplate): in any of the following places:
    s8 (reference): (1) Except as otherwise described in Paragraph (3) below [LVMC-11-52-130-A3]
    s9 (condition): at any place where official signs
    s10 (condition): or the painting of curbs or road surfaces
    s11 (boilerplate): or any combination thereof
    s12 (condition): prohibit or restrict stopping, standing or parking
    s13 (condition): for a period longer
    s14 (condition): or purpose other than is permitted by such signs or painting
    s15 (exception): (B) The provisions of Paragraphs (1) and (7) of Subsection (A) of this Section do not apply to a United States Postal Service vehicle
    s16 (exception): while it is being operated on official business

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    s9: atoms ['dev.regulatory_sign', 'dev.zone_sign', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s10: atoms ['st.curb_zone', 'rel.occupies'], derived []
    s12: atoms ['prim.conditions_hold', 'dev.regulatory_sign', 'st.curb_zone'], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s13: atoms ['dev.zone_sign', 'dev.regulatory_sign'], derived ['drv.motion.at_rest']
    s14: atoms ['st.curb_zone', 'ru.bus', 'ru.transit_bus', 'ru.taxicab', 'ru.tour_or_shuttle_bus'], derived ['drv.motion.standing', 'drv.motion.at_rest']
    s15: atoms ['ru.official_vehicle'], derived []

  Compositions (span → node, as, map):
    s8: LVMC_11_52_130_A3 as exception map {'s': 's'}

  How each is written.
    s3: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s1: `ru_subject s` in the applicability (the judged road user).
    s9/s12: a posting in force at s's place is a device of the kind and code/kind the record names,
      whose conditions hold for s (`prim_conditions_hold d s`) and which governs a travel region
      (`existsRegion travel_region c`) whose footprint s overlaps (`dev_governs d c`, `rel_occupies s c`).
    s10/s12/s14: a curb zone s overlaps (`existsRegion curb_zone z`, `rel_occupies s z`) of the kind
      the record names (`st_curb_zone_kind`).
    s8: `.not (.ruleApplies "LVMC_11_52_130_A3" [("s","s")])` in the applicability.
    s15/s16: `.not (ru_official_vehicle s ∧ ru_official_vehicle_kind s postal ∧ fact.on_official_business s)`.
    s4: `.not (existsUser b: b ≠ s ∧ traffic(b) ∧ in_path_ahead(s,b) ∧ rel_surface_gap(s,b) ≤ p.queue_standstill_gap)`.
    s5: `.not (.requiredBy .halt "s")`.
    s6: `.not` of: a human direction of role police_officer, indication stop, governing a travel region
      s occupies; or a travel region c s occupies governed by a device directing a halt (a stop sign,
      a signal head showing circular_red / red_arrow(any) / flashing_red, or a railway signal or gate
      with lights flashing or gate lowering/down) where s's body is within p.stop_point_tolerance
      (`st_region_geometry_distance`) of a stop line or crosswalk marking c's entrance
      (`st_entrance_of`) or of the intersection c enters (`st_lane_enters`), or, where the device is a
      railway signal or gate, of a railway crossing.
    s2/s12/s13/s14 (obligation): the conjunction of the record's four restrictions, each an
      implication from the posting in force (selected again exactly as in the applicability) to the
      conduct it forbids: (1) not at rest; (2) not standing; (3) where at rest, the time since at rest
      last became true (`Term.sinceRise`) is at most the sign's `dev_zone_sign_duration_limit`;
      (4) passenger/freight loading: not standing; bus stop / taxicab stand / tour bus loading: not at
      rest unless of the class the zone serves; restricted_parking with no parking_restricted zone sign
      governing a region s overlaps: `.definedWhen (.not standing) .tt` — met where s is not standing,
      unknown (undefined) where it is.
  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- An atom with no parameters. -/
def at' (n : String) (args : List Arg) : Formula := .atom n args []
def v (n : String) : Arg := .var n
def l (n : String) : Arg := .lit n

/-- Disjunction and conjunction of a list. -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)
def allOf : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (allOf rest)

/-- s2: drv.motion.at_rest and drv.motion.standing of s. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

/-- s9/s6: device `d` governs a travel region whose footprint s overlaps. -/
def governsOccupied (d : String) : Formula :=
  .existsRegion (l "travel_region") "c"
    (.and (at' "dev_governs" [v d, v "c"]) (at' "rel_occupies" [vS, v "c"]))

/-- s9/s12: a regulatory sign of one of `codes` in force for s at its place. -/
def regSignInForce (codes : List String) : Formula :=
  .existsDevice (l "regulatory_sign") "d"
    (allOf [ anyOf (codes.map fun k => at' "dev_regulatory_sign_code" [v "d", l k])
           , .derived "prim_conditions_hold" [v "d", vS] []
           , governsOccupied "d" ])

/-- s9/s13: a zone sign of kind parking_restricted in force for s at its place. -/
def zoneSignInForce : Formula :=
  .existsDevice (l "zone_sign") "d"
    (allOf [ at' "dev_zone_sign_kind" [v "d", l "parking_restricted"]
           , .derived "prim_conditions_hold" [v "d", vS] []
           , governsOccupied "d" ])

/-- s10/s14: a curb zone of one of `kinds` that s overlaps. -/
def curbIn (kinds : List String) : Formula :=
  .existsRegion (l "curb_zone") "z"
    (.and (at' "rel_occupies" [vS, v "z"])
          (anyOf (kinds.map fun k => at' "st_curb_zone_kind" [v "z", l k])))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := at' "ru_aggregate" [vS, l "DEF-NRS-484A-320::vehicle"]

/-- s9–s14: a posted restriction is in force at s's place. -/
def placeRestricted : Formula :=
  anyOf
    [ regSignInForce ["no_stopping", "no_standing", "no_parking", "parking_permitted"]
    , zoneSignInForce
    , curbIn ["no_stopping", "fire_lane", "no_parking", "passenger_loading", "freight_loading",
              "tour_bus_loading", "bus_stop", "taxicab_stand", "restricted_parking"] ]

/-- s15/s16: a United States Postal Service vehicle on official business. -/
def postalOnBusiness : Formula :=
  allOf [ at' "ru_official_vehicle" [vS]
        , at' "ru_official_vehicle_kind" [vS, l "postal"]
        , .fact "fact.on_official_business" [vS] ]

/-- s4: a road user of traffic, other than s, in s's path ahead within the standstill gap. -/
def conflictAhead : Formula :=
  .existsUser "b"
    (allOf [ .not (.same vS (v "b"))
           , at' "ru_aggregate" [v "b", l "DEF-NRS-484A-285::traffic"]
           , .derived "drv_interaction_in_path_ahead" [vS, v "b"] []
           , .cmp (.measure "rel_surface_gap" [vS, v "b"]) .le pQueueStandstillGap ])

/-- s6: a police officer directing s to stop. -/
def policeStop : Formula :=
  .existsDevice (l "human_direction") "h"
    (allOf [ at' "dev_human_direction_role" [v "h", l "police_officer"]
           , at' "dev_human_direction_indication" [v "h", l "stop"]
           , governsOccupied "h" ])

/-- s's body within the stop-point tolerance of region `r`. -/
def near (r : String) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, v r]) .le pStopPointTolerance

/-- A railway signal or gate `d` governing region `c` and directing a halt. -/
def railHalting (c : String) : Formula :=
  .existsDevice (l "railway_signal_or_gate") "d"
    (.and (at' "dev_governs" [v "d", v c])
          (.or (at' "dev_railway_signal_or_gate_lights" [v "d", l "flashing"])
               (anyOf [ at' "dev_railway_signal_or_gate_gate" [v "d", l "lowering"]
                      , at' "dev_railway_signal_or_gate_gate" [v "d", l "down"] ])))

/-- s6: a traffic control device directing a halt governs a travel region `c`. -/
def deviceHalting (c : String) : Formula :=
  anyOf
    [ .existsDevice (l "stop_sign") "d" (at' "dev_governs" [v "d", v c])
    , .existsDevice (l "traffic_signal") "d"
        (.and (at' "dev_governs" [v "d", v c])
              (anyOf (["circular_red", "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)",
                       "red_arrow(u_turn)", "flashing_red"].map fun i =>
                        at' "dev_traffic_signal_shows" [v "d", l i])))
    , railHalting c ]

/-- s6: s's body at the place of the directed halt for region `c`. -/
def atHaltPlace (c : String) : Formula :=
  anyOf
    [ .existsRegion (l "stop_line") "k" (.and (at' "st_entrance_of" [v "k", v c]) (near "k"))
    , .existsRegion (l "crosswalk") "w" (.and (at' "st_entrance_of" [v "w", v c]) (near "w"))
    , .existsRegion (l "intersection") "i" (.and (at' "st_lane_enters" [v c, v "i"]) (near "i"))
    , .and (railHalting c) (.existsRegion (l "railway_crossing") "x" (near "x")) ]

/-- s6: the directions of a police officer or a traffic control device. -/
def directed : Formula :=
  .or policeStop
    (.existsRegion (l "travel_region") "c"
      (allOf [ at' "rel_occupies" [vS, v "c"], deviceHalting "c", atHaltPlace "c" ]))

/-- Applicability: s4 (exception, lifts_duty: negated): except when necessary to avoid conflict with other traffic; s5 (exception, lifts_duty: negated): in compliance with law; s6 (exception, lifts_duty: negated): or the directions of a police officer or a traffic control device; s9 (condition): at any place where official signs; s10 (condition): or the painting of curbs or road surfaces; s12 (condition): prohibit or restrict stopping, standing or parking; s13 (condition): for a period longer; s14 (condition): or purpose other than is permitted by such signs or painting; s15 (exception, lifts_duty: negated): (B) The provisions of Paragraphs (1) and (7) of Subsection (A) of this Section do not apply to a United States Postal Service vehicle; s16 (exception, lifts_duty: negated): while it is being operated on official business -/
def applicability : Formula :=
  allOf
    [ at' "ru_subject" [vS]
    , placeRestricted
    , .not (.ruleApplies "LVMC_11_52_130_A3" [("s", "s")])
    , .not postalOnBusiness
    , .not conflictAhead
    , .not (.requiredBy .halt "s")
    , .not directed ]

/-- (3) the period a sign `d` (already selected) permits: wherever s is at rest, the time since it
    last came to rest is at most the sign's duration limit. -/
def withinPeriod (d : String) : Formula :=
  .implies atRest
    (.cmp (.sinceRise atRest) .le (.measure "dev_zone_sign_duration_limit" [v d]))

/-- A parking_restricted zone sign governs a travel region s overlaps (s14, restricted_parking). -/
def restrictedZoneSigned : Formula :=
  .existsDevice (l "zone_sign") "e"
    (.and (at' "dev_zone_sign_kind" [v "e", l "parking_restricted"]) (governsOccupied "e"))

/-- Obligation: s2 (obligation): shall stop, stand or park -/
def obligation : Formula :=
  allOf
    [ -- (1) no stopping
      .implies (.or (regSignInForce ["no_stopping"]) (curbIn ["no_stopping", "fire_lane"]))
        (.not atRest)
      -- (2) no standing / no parking
    , .implies (.or (regSignInForce ["no_standing", "no_parking"]) (curbIn ["no_parking"]))
        (.not standing)
      -- (3) a period: zone sign parking_restricted, regulatory sign parking_permitted
    , .forallDevice (l "zone_sign") "d"
        (.implies
          (allOf [ at' "dev_zone_sign_kind" [v "d", l "parking_restricted"]
                 , .derived "prim_conditions_hold" [v "d", vS] []
                 , governsOccupied "d" ])
          (withinPeriod "d"))
    , .forallDevice (l "regulatory_sign") "d"
        (.implies
          (allOf [ at' "dev_regulatory_sign_code" [v "d", l "parking_permitted"]
                 , .derived "prim_conditions_hold" [v "d", vS] []
                 , governsOccupied "d" ])
          (withinPeriod "d"))
      -- (4) a purpose
    , .implies (curbIn ["passenger_loading", "freight_loading"]) (.not standing)
    , .implies (curbIn ["bus_stop"])
        (anyOf [ .not atRest, at' "ru_bus" [vS], at' "ru_transit_bus" [vS] ])
    , .implies (curbIn ["taxicab_stand"]) (.or (.not atRest) (at' "ru_taxicab" [vS]))
    , .implies (curbIn ["tour_bus_loading"]) (.or (.not atRest) (at' "ru_tour_or_shuttle_bus" [vS]))
    , .implies (.and (curbIn ["restricted_parking"]) (.not restrictedZoneSigned))
        (.definedWhen (.not standing) .tt) ]

def rule : Rule :=
  { id := "LVMC_11_52_130_A1"
    laws := ["LVMC-11-52-130-A1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := ["fact.on_official_business"]
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_130_A1
