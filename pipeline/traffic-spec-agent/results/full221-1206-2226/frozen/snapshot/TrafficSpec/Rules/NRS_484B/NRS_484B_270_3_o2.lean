/-
  NRS_484B_270_3_o2 — NRS-484B-270-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (boilerplate): 3.
    b2 (sibling): The driver of a motor vehicle shall yield the right-of-way to any person riding a bicycle, an electric bicycle or an electric scooter or a pedestrian as provided in subsection 6 of NRS 484B.297 [NRS-484B-297-6] on the pathway or lane
    b3 (subject): The driver of a motor vehicle
    b4 (obligation): shall not enter, stop, stand, park or drive within
    b5 (trigger): a pathway or lane provided for bicycles, electric bicycles or electric scooters
    b6 (boilerplate): except:
    b7 (exception): (a) When entering or exiting an alley or driveway
    b8 (exception): (b) When operating or parking a disabled vehicle
    b9 (exception): (c) To avoid conflict with other traffic
    b10 (exception): (d) In the performance of official duties
    b11 (exception): (e) In compliance with the directions of a police officer
    b12 (boilerplate): or
    b13 (exception): (f) In an emergency

  Elements (span → atoms, derived):
    b3: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    b4: atoms ['rel.occupies', 'dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'st.travel_region'], derived ['drv.motion.at_rest']
    b5: atoms ['rel.occupies', 'st.bicycle_lane_or_path'], derived []
    b7: atoms ['st.driveway_or_alley_entrance', 'rel.occupies'], derived []
    b8: atoms ['ru.disabled', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b9: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived []
    b11: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived ['drv.motion.at_rest']

  How each span is written:
    b3  the class of `s`: `ru_aggregate s DEF-NRS-484A-130::motor_vehicle`.
    b5  applicability: some region of kind bicycle_lane_or_path that `s`'s footprint overlaps.
    b4  the duty: `s` overlaps no bicycle lane or path (any presence is prohibited, the record's
        reading). Beside it, the stop exception DEF-NRS-484A-260 carries: `s` at rest
        (drv.motion.at_rest, p.halt_speed_tolerance) and a stop sign, or a traffic signal head
        showing circular_red, red_arrow (any of the four directions) or flashing_red, governs a
        travel region `s` overlaps.
    b7  (a) within or onceWithin p.driveway_access_time: `s` overlaps an entrance of kind alley or
        whose private attribute is true.
    b8  (b) `s` of DEF-NRS-484A-320::vehicle and ru_disabled.
    b9  (c) onceWithin p.conflict_avoidance_time: some road user `o` other than `s`, of
        DEF-NRS-484A-285::traffic, whose centre and `s`'s approach within p.conflict_horizon to a
        closest distance below p.conflict_clearance.
    b10 (d) fact.on_official_business of `s`.
    b11 (e) a human direction of role police_officer governing a travel region `s` overlaps, and
        `s` complies: at rest under stop; not at rest under proceed, slow or turn (any direction).
    b13 (f) fact.emergency_at_hand of `s`.
  Every exception is meets_duty: joined to the duty by `or` in the obligation.
  Cases: the record's seven; each permits case's `shown` is `s` overlapping a bicycle lane or path
  (the act permitted), its `when` the exception's formula; the requires-halt case's `when` is the
  device situation with every exception (a)–(f) negated, its `shown` drv.motion.at_rest.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_270_3_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictAvoidanceTime : Term := .param "p.conflict_avoidance_time"
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pDrivewayAccessTime : Term := .param "p.driveway_access_time"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def arrowDirs : List String := ["left", "right", "straight", "u_turn"]

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- `s` at rest (drv.motion.at_rest). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- `s`'s footprint overlaps a bicycle lane or path. -/
def inBicycleLane : Formula :=
  .existsRegion (.lit "bicycle_lane_or_path") "b" (.atom "rel_occupies" [vS, .var "b"] [])

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- Applicability: b5 (trigger): a pathway or lane provided for bicycles, electric bicycles or electric scooters -/
def applicability : Formula := inBicycleLane

/-- b4: the duty — no presence of `s`'s footprint in a bicycle lane or path. -/
def duty : Formula := .not inBicycleLane

/-- A traffic signal head `d` displaying circular_red, red_arrow (any direction) or flashing_red. -/
def signalShowsRed (d : String) : Formula :=
  anyOf
    ([ .atom "dev_traffic_signal_shows" [.var d, .lit "circular_red"] [] ]
      ++ arrowDirs.map (fun a => .atom "dev_traffic_signal_shows" [.var d, .lit s!"red_arrow({a})"] [])
      ++ [ .atom "dev_traffic_signal_shows" [.var d, .lit "flashing_red"] [] ])

/-- A stop sign, or a traffic signal head displaying a red indication, governs a travel region
    `s`'s footprint overlaps. -/
def haltDeviceGoverns : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.or
        (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", .var "r"] []))
        (.existsDevice (.lit "traffic_signal") "d"
          (.and (.atom "dev_governs" [.var "d", .var "r"] []) (signalShowsRed "d")))))

/-- b4 stop exception of DEF-NRS-484A-260: a halt in compliance with an official traffic-control device. -/
def excDevice : Formula := .and atRest haltDeviceGoverns

/-- b7 (a): `s` overlaps an alley entrance or a private entrance. -/
def overlapsAlleyOrDriveway : Formula :=
  .existsRegion (.lit "driveway_or_alley_entrance") "e"
    (.and (.atom "rel_occupies" [vS, .var "e"] [])
      (.or (.atom "st_driveway_or_alley_entrance_kind" [.var "e", .lit "alley"] [])
           (.atom "st_driveway_or_alley_entrance_private" [.var "e"] [])))

def excA : Formula :=
  .or (.within .time pDrivewayAccessTime "s" overlapsAlleyOrDriveway)
      (.onceWithin .time pDrivewayAccessTime "s" overlapsAlleyOrDriveway)

/-- b8 (b): a disabled vehicle. -/
def excB : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])
       (.atom "ru_disabled" [vS] [])

/-- b9 (c): conflict with other traffic, at the observation or within the window behind. -/
def excC : Formula :=
  .onceWithin .time pConflictAvoidanceTime "s"
    (.existsUser "o"
      (.and (.not (.same vS (.var "o")))
        (.and (.atom "ru_aggregate" [.var "o", .lit "DEF-NRS-484A-285::traffic"] [])
          (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
              .lt pConflictClearance)))))

/-- b10 (d): official duties. -/
def excD : Formula := .fact "fact.on_official_business" [vS]

/-- b11 (e): compliance with a police officer's direction governing a travel region `s` overlaps. -/
def excE : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_governs" [.var "h", .var "r"] [])
          (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
            (.or
              (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] []) atRest)
              (.and
                (anyOf
                  ([ .atom "dev_human_direction_indication" [.var "h", .lit "proceed"] []
                   , .atom "dev_human_direction_indication" [.var "h", .lit "slow"] [] ]
                    ++ arrowDirs.map (fun a =>
                      .atom "dev_human_direction_indication" [.var "h", .lit s!"turn({a})"] [])))
                (.not atRest)))))))

/-- b13 (f): an emergency. -/
def excF : Formula := .fact "fact.emergency_at_hand" [vS]

/-- Obligation: b4 (obligation): shall not enter, stop, stand, park or drive within; b7 (exception, meets_duty: beside the duty): (a) When entering or exiting an alley or driveway; b8 (exception, meets_duty: beside the duty): (b) When operating or parking a disabled vehicle; b9 (exception, meets_duty: beside the duty): (c) To avoid conflict with other traffic; b10 (exception, meets_duty: beside the duty): (d) In the performance of official duties; b11 (exception, meets_duty: beside the duty): (e) In compliance with the directions of a police officer; b13 (exception, meets_duty: beside the duty): (f) In an emergency -/
def obligation : Formula :=
  anyOf [duty, excDevice, excA, excB, excC, excD, excE, excF]

def noException : Formula :=
  .and (.not excA) (.and (.not excB) (.and (.not excC)
    (.and (.not excD) (.and (.not excE) (.not excF)))))

def cases : List RuleCase :=
  [ { name := "halted_for_device_in_bicycle_lane", kind := .requires .halt
      shown := atRest, when := .and haltDeviceGoverns noException }
  , { name := "entering_or_exiting_alley_or_driveway", kind := .permits
      shown := inBicycleLane, when := excA }
  , { name := "disabled_vehicle", kind := .permits, shown := inBicycleLane, when := excB }
  , { name := "avoiding_conflict", kind := .permits, shown := inBicycleLane, when := excC }
  , { name := "official_duties", kind := .permits, shown := inBicycleLane, when := excD }
  , { name := "police_direction", kind := .permits, shown := inBicycleLane, when := excE }
  , { name := "emergency", kind := .permits, shown := inBicycleLane, when := excF } ]

def rule : Rule :=
  { id := "NRS_484B_270_3_o2"
    laws := ["NRS-484B-270-3"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases := cases
    assumptions := []
    intentions := []
    facts := ["fact.on_official_business", "fact.emergency_at_hand"]
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_270_3_o2
