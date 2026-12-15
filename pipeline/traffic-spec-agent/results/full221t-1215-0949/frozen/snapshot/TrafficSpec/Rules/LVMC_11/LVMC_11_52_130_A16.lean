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
    s6 (exception): or the directions of a police officer
    s7 (exception): or a traffic control device
    s8 (boilerplate): in any of the following places:
    s9 (condition): (16) Upon any bridge or other elevated structure or within any tunnel or underpass

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'dev.governs', 'rel.occupies', 'st.lane', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    s9: atoms ['rel.occupies', 'st.elevated_structure'], derived []

  How each span is written:
    s1, s3  class of s: s is the judged road user (`ru_subject`) and a member of the vehicle
            aggregate (`ru_aggregate` DEF-NRS-484A-320::vehicle).
    s9      applicability: some elevated-structure region s's footprint overlaps (`rel_occupies`).
    s2      duty: s is not at rest (`drv_motion_at_rest` with p.halt_speed_tolerance).
    s4      meets_duty, beside the duty: some road user t, not s, of the traffic aggregate, in s's
            path ahead (`drv_interaction_in_path_ahead s t`), and either the body gap
            (`rel_surface_gap`, read without a component: the distance) is at most
            p.queue_standstill_gap, or the centres approach within p.conflict_horizon
            (`prim_closest_approach_within`) to a closest-approach distance
            (`prim_closest_approach_distance`) below p.conflict_clearance.
    s5      meets_duty: `requiredBy .halt "s"` (rule_sets: required_by, conduct halt, who s).
    s6      meets_duty: some human-direction device of role police_officer with indication stop
            governs (`dev_governs`) a travel region s occupies.
    s7      meets_duty: s occupies a travel region c that is a carrier — the same region as some
            region of kind lane (which covers the kinds refining it), or, where s occupies no
            lane, no intersection — and either (a) a stop sign, or a traffic signal showing circular_red,
            circular_yellow, flashing_red, or a red or yellow arrow of any of the four directions,
            governs c, and s's body is within p.stop_point_tolerance (`st_region_geometry_distance`)
            of a stop line or crosswalk recorded as marking c's entrance (`st_entrance_of`), or,
            where every stop line and every crosswalk of the scene is observed not to mark c's
            entrance, of the intersection c enters (`st_lane_enters`); or (b) a railway signal or
            gate with lights flashing or gate lowering or down governs c and s's body is within
            p.crossing_queue_reach of a railway crossing whose region s does not occupy.
  Choices: none beyond the record; "is no intersection" is written as no intersection region of
  the scene being the same region as c. No narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A16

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

/-- Road user `x`'s footprint overlaps region `r`. -/
def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []

/-- Ground distance from s's body to region `r`. -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- Class of `s`: ru.subject; ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: s9 (condition): (16) Upon any bridge or other elevated structure or within any tunnel or underpass -/
def applicability : Formula :=
  .existsRegion (.lit "elevated_structure") "e" (occ "s" "e")

/-- s2: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s4: necessary to avoid conflict with other traffic. -/
def exConflict : Formula :=
  .existsUser "t"
    (.and (.not (.same (.var "t") vS))
      (.and (.atom "ru_aggregate" [.var "t", .lit "DEF-NRS-484A-285::traffic"] [])
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "t"] [])
          (.or (.cmp (.measure "rel_surface_gap" [vS, .var "t"]) .le pQueueStandstillGap)
               (.and (.derived "prim_closest_approach_within" [vS, .var "t"] [pConflictHorizon])
                     (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "t"] [pConflictHorizon])
                       .lt pConflictClearance))))))

/-- s5: in compliance with law — some rule of the library requires s to halt here. -/
def exLaw : Formula := .requiredBy .halt "s"

/-- s6: the directions of a police officer. -/
def exPolice : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (occ "s" "r") (.atom "dev_governs" [.var "h", .var "r"] [])))))

/-- A signal head's display that directs a halt: circular red, circular yellow, flashing red, or a
    red or yellow arrow of any direction. -/
def showsHalt (d : String) : Formula :=
  let sh := fun (i : String) => Formula.atom "dev_traffic_signal_shows" [.var d, .lit i] []
  [ "circular_yellow", "flashing_red",
    "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)",
    "yellow_arrow(left)", "yellow_arrow(right)", "yellow_arrow(straight)", "yellow_arrow(u_turn)" ].foldl
    (fun acc i => Formula.or acc (sh i)) (sh "circular_red")

/-- s7 (a): a stop sign or a halt-directing signal head governs carrier `c`. -/
def haltDeviceGoverns (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", .var c] []))
      (.existsDevice (.lit "traffic_signal") "d"
        (.and (showsHalt "d") (.atom "dev_governs" [.var "d", .var c] [])))

/-- s7 (a): s's body is at the place of the halt for carrier `c`: within the stop-point tolerance of
    a stop line or crosswalk marking c's entrance, or, where every stop line and crosswalk is
    observed not to mark it, of the intersection c enters. -/
def atStopPlace (c : String) : Formula :=
  .or (.existsRegion (.lit "stop_line") "ln"
        (.and (.atom "st_entrance_of" [.var "ln", .var c] []) (.cmp (distTo "ln") .le pStopPointTolerance)))
    (.or (.existsRegion (.lit "crosswalk") "cw"
          (.and (.atom "st_entrance_of" [.var "cw", .var c] []) (.cmp (distTo "cw") .le pStopPointTolerance)))
      (.and (.forallRegion (.lit "stop_line") "ln2" (.not (.atom "st_entrance_of" [.var "ln2", .var c] [])))
        (.and (.forallRegion (.lit "crosswalk") "cw2" (.not (.atom "st_entrance_of" [.var "cw2", .var c] [])))
          (.existsRegion (.lit "intersection") "i"
            (.and (.atom "st_lane_enters" [.var c, .var "i"] [])
                  (.cmp (distTo "i") .le pStopPointTolerance))))))

/-- s7 (b): a railway signal or gate directing a halt governs `c`, and s is within the crossing
    queue reach of a railway crossing it does not occupy. -/
def railHalt (c : String) : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "g"
    (.and (.or (.atom "dev_railway_signal_or_gate_lights" [.var "g", .lit "flashing"] [])
               (.or (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "lowering"] [])
                    (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "down"] [])))
      (.and (.atom "dev_governs" [.var "g", .var c] [])
        (.existsRegion (.lit "railway_crossing") "x"
          (.and (.cmp (distTo "x") .le pCrossingQueueReach) (.not (occ "s" "x"))))))

/-- s7 on carrier `c`. -/
def deviceLimbs (c : String) : Formula :=
  .or (.and (haltDeviceGoverns c) (atStopPlace c)) (railHalt c)

/-- s7: travel region `c` s occupies is a carrier: a lane (or a kind refining it), or, where s
    occupies no lane, a region that is no intersection. -/
def isCarrier (c : String) : Formula :=
  .or (.existsRegion (.lit "lane") "k" (.same (.var "k") (.var c)))
      (.and (.not (.existsRegion (.lit "lane") "k2" (occ "s" "k2")))
            (.not (.existsRegion (.lit "intersection") "j" (.same (.var "j") (.var c)))))

/-- s7: a traffic control device, through the carrier s occupies. -/
def exDevice : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occ "s" "c") (.and (isCarrier "c") (deviceLimbs "c")))

/-- Obligation: s2 (obligation): shall stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or a traffic control device -/
def obligation : Formula :=
  .or (.not atRest) (.or exConflict (.or exLaw (.or exPolice exDevice)))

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
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_130_A16
