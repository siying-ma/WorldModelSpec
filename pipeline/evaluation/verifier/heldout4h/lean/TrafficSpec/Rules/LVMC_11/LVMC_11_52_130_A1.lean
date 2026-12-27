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
    s6 (exception): or the directions of a police officer
    s7 (exception): or a traffic control device
    s8 (boilerplate): in any of the following places
    s9 (reference): (1) Except as otherwise described in Paragraph (3) below [LVMC-11-52-130-A3]
    s10 (condition): at any place where official signs or the painting of curbs or road surfaces, or any combination thereof prohibit or restrict stopping, standing or parking
    s11 (condition): for a period longer or purpose other than is permitted by such signs or painting
    s12 (boilerplate): (B) The provisions of Paragraphs (1) and (7) of Subsection (A) of this Section
    s13 (exception): do not apply to a United States Postal Service vehicle
    s14 (exception): while it is being operated on official business

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms ['kin.time'], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry'], derived []
    s10: atoms ['dev.regulatory_sign', 'dev.zone_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region', 'st.curb_zone'], derived []
    s11: atoms ['kin.time', 'dev.regulatory_sign', 'dev.zone_sign', 'st.curb_zone', 'sig.door_open', 'rel.occupies'], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s13: atoms ['ru.official_vehicle'], derived []

  Compositions (span → node, as, map):
    s9: LVMC_11_52_130_A3 as unless map {'s': 's'} scopes s10

  How each span is written:
    s1, s3: the class of `s` is the vehicle aggregate, and `s` is the road user judged (ru_subject).
    s13, s14 (lifts_duty): the applicability is negated where `s` is an official vehicle of kind
      postal and the source declares fact.on_official_business of `s`.
    s10 (+ s11, the posted places): `s`'s footprint overlaps a travel region governed by a
      regulatory sign of code no_stopping / no_standing / no_parking whose conditions hold for `s`;
      or by a regulatory sign of those codes or parking_permitted, or a parking_restricted zone sign,
      whose conditions hold for `s` and state a duration limit (the limit measure read as at least
      zero: stated); or `s`'s footprint overlaps a curb zone of kind no_stopping, no_parking,
      passenger_loading or freight_loading. s9 (unless): the whole posted place is conjoined with
      `not (ruleApplies LVMC_11_52_130_A3 {s ↦ s})`.
    s2 / s11 (the act prohibited at each posting, the obligation): (i) at rest under a no_stopping
      sign or on a no_stopping curb zone; (ii) standing under a no_standing sign; (iii) parked —
      standing, or at rest throughout the window p.commercial_loading_dwell_time behind — under a
      no_parking sign or on a no_parking curb zone; (iv) at rest and the time since at_rest last
      became true (sinceRise, the clock kin.time) above the duration limit of a governing sign of the
      four codes or a parking_restricted zone sign whose conditions hold; (v) standing on a
      passenger_loading or freight_loading curb zone. Each posting re-selects its region with the
      applicability's relations (governs, occupies, conditions hold).
    s4, s5, s6, s7 (meets_duty): beside the duty, `or`-ed with its negation: (a) a traffic road user
      other than `s` approaching within p.conflict_horizon to a closest-approach centre distance
      below p.conflict_clearance, or in `s`'s path ahead with surface gap at most
      p.queue_standstill_gap; (b) requiredBy halt s; (c) a police_officer stop direction governing a
      travel region `s` occupies; (d) a stop sign or a red / red-arrow / flashing-red signal
      governing a travel region c `s` occupies, with a stop line or crosswalk recorded as marking
      c's entrance within p.stop_point_tolerance of `s`'s body, or a railway signal or gate with
      lights flashing or gate lowering/down governing a travel region `s` occupies.
  No reading beyond the record's was chosen: `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables. -/
def vT : Arg := .var "t"
def vD : Arg := .var "d"
def vC : Arg := .var "c"
def vZ : Arg := .var "z"
def vL : Arg := .var "l"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCommercialLoadingDwellTime : Term := .param "p.commercial_loading_dwell_time"
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre
def zeroSeconds : Term := .lit Q.zero .second

/-- Disjunction of a list (false when empty). -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- Conjunction of a list (true when empty). -/
def allOf : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (allOf rest)

-- ---------------------------------------------------------------------------------------------
-- Motion (s2, s11)
-- ---------------------------------------------------------------------------------------------
/-- s at rest (drv.motion.at_rest). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
/-- s standing: at rest, no door open (drv.motion.standing). -/
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]
/-- s parked: standing, or at rest at every observation of the dwell window behind. -/
def parked : Formula :=
  .or standing (.holdsFor .time pCommercialLoadingDwellTime "s" atRest)

-- ---------------------------------------------------------------------------------------------
-- Posted places (s10, s11)
-- ---------------------------------------------------------------------------------------------
/-- Device `d` governs a travel region s's footprint overlaps. -/
def governsOccupied : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "dev_governs" [vD, vC] []) (.atom "rel_occupies" [vS, vC] []))

/-- The conditions of device `d` hold for s. -/
def condHold : Formula := .derived "prim_conditions_hold" [vD, vS] []

/-- Regulatory sign `d` has one of the codes. -/
def codeIn (codes : List String) : Formula :=
  anyOf (codes.map fun k => .atom "dev_regulatory_sign_code" [vD, .lit k] [])

/-- The duration limit of `d`'s conditions. -/
def durationLimit : Term := .measure "dev_zone_sign_duration_limit" [vD]

/-- `d`'s conditions state a duration limit. -/
def limitStated : Formula := .cmp durationLimit .ge zeroSeconds

/-- A regulatory sign of one of the codes, whose conditions hold for s, governs a travel region s
    occupies, and `extra` holds of it. -/
def regSignHere (codes : List String) (extra : List Formula := []) : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (allOf ([codeIn codes, condHold] ++ extra ++ [governsOccupied]))

/-- A parking_restricted zone sign, whose conditions hold for s, governs a travel region s
    occupies, and `extra` holds of it. -/
def zoneSignHere (extra : Formula) : Formula :=
  .existsDevice (.lit "zone_sign") "d"
    (allOf [.atom "dev_zone_sign_kind" [vD, .lit "parking_restricted"] [], condHold, extra, governsOccupied])

/-- s's footprint overlaps a curb zone of one of the kinds. -/
def curbHere (kinds : List String) : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (.atom "rel_occupies" [vS, vZ] [])
      (anyOf (kinds.map fun k => .atom "st_curb_zone_kind" [vZ, .lit k] [])))

def durationCodes : List String := ["no_stopping", "no_standing", "no_parking", "parking_permitted"]

/-- s10 with s11: the posted places, suspended where LVMC_11_52_130_A3 applies (s9, unless). -/
def postedPlace : Formula :=
  .and
    (anyOf
      [ regSignHere ["no_stopping", "no_standing", "no_parking"]
      , regSignHere durationCodes [limitStated]
      , zoneSignHere limitStated
      , curbHere ["no_stopping", "no_parking", "passenger_loading", "freight_loading"] ])
    (.not (.ruleApplies "LVMC_11_52_130_A3" [("s", "s")]))

-- ---------------------------------------------------------------------------------------------
-- Class, applicability
-- ---------------------------------------------------------------------------------------------
/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle, the road user judged. -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])
    (.atom "ru_subject" [vS] [])

/-- s13, s14 (lifts_duty): a postal official vehicle operated on official business. -/
def postalOnBusiness : Formula :=
  allOf
    [ .atom "ru_official_vehicle" [vS] []
    , .atom "ru_official_vehicle_kind" [vS, .lit "postal"] []
    , .fact "fact.on_official_business" [vS] ]

/-- Applicability: s10 (condition): at any place where official signs or the painting of curbs or road surfaces, or any combination thereof prohibit or restrict stopping, standing or parking; s11 (condition): for a period longer or purpose other than is permitted by such signs or painting; s13 (exception, lifts_duty: negated): do not apply to a United States Postal Service vehicle; s14 (exception, lifts_duty: negated): while it is being operated on official business -/
def applicability : Formula :=
  .and (.not postalOnBusiness) postedPlace

-- ---------------------------------------------------------------------------------------------
-- The act prohibited at each posting (s2, s11)
-- ---------------------------------------------------------------------------------------------
/-- The time since s came to rest exceeds `d`'s duration limit. -/
def overLimit : Formula := .cmp (.sinceRise atRest) .gt durationLimit

def prohibitedAct : Formula :=
  anyOf
    [ -- (i) a halt where stopping is prohibited
      .and atRest (.or (regSignHere ["no_stopping"]) (curbHere ["no_stopping"]))
      -- (ii) standing where standing is prohibited
    , .and standing (regSignHere ["no_standing"])
      -- (iii) parking where parking is prohibited
    , .and parked (.or (regSignHere ["no_parking"]) (curbHere ["no_parking"]))
      -- (iv) a halt longer than a posted duration limit
    , .and atRest (.or (regSignHere durationCodes [overLimit]) (zoneSignHere overLimit))
      -- (v) standing (no door open: not loading) in a loading zone
    , .and standing (curbHere ["passenger_loading", "freight_loading"]) ]

-- ---------------------------------------------------------------------------------------------
-- Exceptions that meet the duty (s4, s5, s6, s7)
-- ---------------------------------------------------------------------------------------------
/-- s4: necessary to avoid conflict with other traffic. -/
def conflict : Formula :=
  .existsUser "t"
    (allOf
      [ .atom "ru_aggregate" [vT, .lit "DEF-NRS-484A-285::traffic"] []
      , .not (.same vS vT)
      , .or
          (.and (.derived "prim_closest_approach_within" [vS, vT] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, vT] [pConflictHorizon]) .lt pConflictClearance))
          (.and (.derived "drv_interaction_in_path_ahead" [vS, vT] [])
            (.cmp (.measure "rel_surface_gap" [vS, vT]) .le pQueueStandstillGap)) ])

/-- s5: some rule of the library requires s to halt here. -/
def requiredHalt : Formula := .requiredBy .halt "s"

/-- s6: a police officer's stop direction governs a travel region s occupies. -/
def officerStop : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (allOf
      [ .atom "dev_human_direction_role" [vD, .lit "police_officer"] []
      , .atom "dev_human_direction_indication" [vD, .lit "stop"] []
      , governsOccupied ])

/-- The signal head `d` displays a red indication. -/
def showsRed : Formula :=
  anyOf
    [ .atom "dev_traffic_signal_shows" [vD, .lit "circular_red"] []
    , .atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(left)"] []
    , .atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(right)"] []
    , .atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(straight)"] []
    , .atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(u_turn)"] []
    , .atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] [] ]

/-- A mark of kind `k` records c's entrance and lies within the stop-point tolerance of s's body. -/
def markNear (k : String) : Formula :=
  .existsRegion (.lit k) "l"
    (.and (.atom "st_entrance_of" [vL, vC] [])
      (.cmp (.measure "st_region_geometry_distance" [vS, vL]) .le pStopPointTolerance))

/-- s7: a halt in compliance with a traffic control device. -/
def deviceHalt : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, vC] [])
      (.or
        (.and
          (.or
            (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [vD, vC] []))
            (.existsDevice (.lit "traffic_signal") "d" (.and (.atom "dev_governs" [vD, vC] []) showsRed)))
          (.or (markNear "stop_line") (markNear "crosswalk")))
        (.existsDevice (.lit "railway_signal_or_gate") "d"
          (.and (.atom "dev_governs" [vD, vC] [])
            (.or (.atom "dev_railway_signal_or_gate_lights" [vD, .lit "flashing"] [])
              (.or (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "lowering"] [])
                (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "down"] [])))))))

def exceptions : Formula := anyOf [conflict, requiredHalt, officerStop, deviceHalt]

/-- Obligation: s2 (obligation): shall stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or a traffic control device -/
def obligation : Formula := .or (.not prohibitedAct) exceptions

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
