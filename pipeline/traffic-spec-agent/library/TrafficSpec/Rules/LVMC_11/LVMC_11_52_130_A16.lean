/-
  LVMC_11_52_130_A16 — LVMC-11-52-130-A16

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
    s8 (condition): (16) Upon any bridge or other elevated structure
    s9 (condition): or within any tunnel or underpass

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    s8: atoms ['st.elevated_structure', 'rel.occupies', 'st.region_geometry'], derived []
    s9: atoms ['st.elevated_structure', 'rel.occupies', 'st.region_geometry'], derived []

  How each span is written:
    s1, s3  the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`; `ru_subject s` is
            conjoined into the applicability (the judged road user is the ego). The agency
            narrowing (the vehicle's halting, whoever controls it) is the record's.
    s2      obligation: neither `drv_motion_at_rest s` nor `drv_motion_standing s`, both with
            `p.halt_speed_tolerance` ("stop, stand or park" joined by "or": any halt).
    s8, s9  some region `z` of kind `elevated_structure` (bridge, viaduct, tunnel) that `s` occupies
            (`rel_occupies`) or whose ground distance from `s`'s body (`st_region_geometry_distance`)
            is at most zero (zero: upon it, within it, or beneath it in an underpass).
    s4      lifts_duty, negated in the applicability: some road user `b`, not `s`, of
            `DEF-NRS-484A-285::traffic`, in `s`'s path ahead (`drv_interaction_in_path_ahead s b`),
            the gap between the bodies (`rel_surface_gap s b`, the distance) at most
            `p.queue_standstill_gap`.
    s5      lifts_duty, negated: `requiredBy .halt "s"`.
    s6      lifts_duty, negated: (a) a `human_direction` device of role `police_officer` with
            indication `stop` governing a `travel_region` `s` occupies; or (b) a `travel_region` `c`
            `s` occupies, governed by a `stop_sign`, by a `traffic_signal` showing `circular_red`,
            `red_arrow(<any dir>)` or `flashing_red`, with `s` within `p.stop_point_tolerance` of a
            `stop_line` or `crosswalk` recorded as marking `c`'s entrance (`st_entrance_of l c`) or
            of the `intersection` `c` enters (`st_lane_enters c i`); or governed by a
            `railway_signal_or_gate` whose lights are `flashing` or gate `lowering` or `down`, with
            `s` within that tolerance of one of those marks or of a `railway_crossing`.
  No choice beyond the record's was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A16

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Ground distance from `s`'s body to region `r`. -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- `s`'s body within the stop-point tolerance of region `r`. -/
def nearS (r : String) : Formula := .cmp (distTo r) .le pStopPointTolerance

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s8, s9: upon / within / beneath an elevated structure (bridge, viaduct, tunnel). -/
def onStructure : Formula :=
  .existsRegion (.lit "elevated_structure") "z"
    (.or (.atom "rel_occupies" [vS, .var "z"] [])
         (.cmp (distTo "z") .le zeroMetres))

/-- s4: necessary to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "b"
    (.and (.not (.same vS (.var "b")))
      (.and (.atom "ru_aggregate" [.var "b", .lit "DEF-NRS-484A-285::traffic"] [])
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "b"] [])
              (.cmp (.measure "rel_surface_gap" [vS, .var "b"]) .le pQueueStandstillGap))))

/-- s5: in compliance with law. -/
def complianceWithLaw : Formula := .requiredBy .halt "s"

/-- s6 (a): a police officer directing a stop governs a travel region `s` occupies. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "h", .var "r"] [])
                (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- The marks of carrier `c`'s halting place: a stop line or crosswalk recorded as marking its
    entrance, or the intersection it enters, with `s`'s body within the stop-point tolerance. -/
def nearEntranceMark : Formula :=
  .or (.existsRegion (.lit "stop_line") "l"
        (.and (.atom "st_entrance_of" [.var "l", .var "c"] []) (nearS "l")))
    (.or (.existsRegion (.lit "crosswalk") "w"
          (.and (.atom "st_entrance_of" [.var "w", .var "c"] []) (nearS "w")))
         (.existsRegion (.lit "intersection") "i"
          (.and (.atom "st_lane_enters" [.var "c", .var "i"] []) (nearS "i"))))

/-- A stop sign or a traffic signal head directing a halt governs `c`. -/
def haltDeviceGoverns : Formula :=
  .or (.existsDevice (.lit "stop_sign") "g" (.atom "dev_governs" [.var "g", .var "c"] []))
    (.existsDevice (.lit "traffic_signal") "k"
      (.and (.atom "dev_governs" [.var "k", .var "c"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var "k", .lit "circular_red"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var "k", .lit "red_arrow(left)"] [])
            (.or (.atom "dev_traffic_signal_shows" [.var "k", .lit "red_arrow(right)"] [])
              (.or (.atom "dev_traffic_signal_shows" [.var "k", .lit "red_arrow(straight)"] [])
                (.or (.atom "dev_traffic_signal_shows" [.var "k", .lit "red_arrow(u_turn)"] [])
                     (.atom "dev_traffic_signal_shows" [.var "k", .lit "flashing_red"] []))))))))

/-- A railway signal or gate with lights flashing or gate lowering or down governs `c`. -/
def railwayDeviceGoverns : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "d"
    (.and (.atom "dev_governs" [.var "d", .var "c"] [])
      (.or (.atom "dev_railway_signal_or_gate_lights" [.var "d", .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "lowering"] [])
             (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "down"] []))))

/-- s6 (b): the directions of a traffic control device at the place of the directed halt. -/
def deviceDirection : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.or (.and haltDeviceGoverns nearEntranceMark)
           (.and railwayDeviceGoverns
             (.or nearEntranceMark
                  (.existsRegion (.lit "railway_crossing") "x" (nearS "x"))))))

/-- s6: the directions of a police officer or a traffic control device. -/
def directed : Formula := .or policeDirection deviceDirection

/-- Applicability: s4 (exception, lifts_duty: negated): except when necessary to avoid conflict with other traffic; s5 (exception, lifts_duty: negated): in compliance with law; s6 (exception, lifts_duty: negated): or the directions of a police officer or a traffic control device; s8 (condition): (16) Upon any bridge or other elevated structure; s9 (condition): or within any tunnel or underpass -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and onStructure
      (.and (.not avoidConflict)
        (.and (.not complianceWithLaw)
              (.not directed))))

/-- Obligation: s2 (obligation): shall stop, stand or park -/
def obligation : Formula :=
  .not (.or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
            (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]))

def rule : Rule :=
  { id := "LVMC_11_52_130_A16"
    laws := ["LVMC-11-52-130-A16"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_130_A16
