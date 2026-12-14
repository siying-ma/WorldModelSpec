/-
  LVMC_11_52_130_A2 — LVMC-11-52-130-A2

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
    s9 (condition): (2) At any place or in any space adjacent to a curb which has been designated and posted as a fire lane pursuant to the City's Fire Code
    s10 (condition): whether the vehicle is attended or unattended and whether the location is on public or private property

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'dev.governs', 'rel.occupies', 'st.lane', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    s9: atoms ['rel.occupies', 'st.curb_zone'], derived []

  How each span is written:
    s1: `ru_subject s` in the applicability: the judged road user is the vehicle s.
    s3: the class of s, `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    s9: applicability — s's footprint overlaps (`rel_occupies`) a `curb_zone` of kind fire_lane.
    s10: residue (no restriction).
    s2: obligation — not `drv_motion_at_rest s` (p.halt_speed_tolerance); every exception below
        is joined beside it (`meets_duty`).
    s4: some road user t (traffic aggregate, not s) in s's path ahead
        (`drv_interaction_in_path_ahead s t`) with `rel_surface_gap s t` ≤ p.queue_standstill_gap,
        or `prim_closest_approach_within s t` (p.conflict_horizon) and its
        `prim_closest_approach_distance` < p.conflict_clearance.
    s5: `requiredBy .halt "s"` (rule_sets: required_by, halt, s).
    s6: a `human_direction` device of role police_officer, indication stop, governing a
        `travel_region` s overlaps.
    s7: carrier c — a `lane` (kinds refining it included) s overlaps; or, where s overlaps no
        lane, a `travel_region` s overlaps that is no intersection (written as: c is none of the
        intersections s overlaps, `same`). Then (a) a stop sign, or a traffic signal showing
        circular_red, circular_yellow, flashing_red, red_arrow(any dir) or yellow_arrow(any dir),
        governs c, and s's body is within p.stop_point_tolerance (`st_region_geometry_distance`)
        of a stop line or crosswalk recorded as marking c's entrance (`st_entrance_of`), or, where
        every stop line and crosswalk of the scene is decidedly not marking it, of the
        intersection c enters (`st_lane_enters`); or (b) a railway signal or gate with lights
        flashing or gate lowering/down governs c, and s is within p.crossing_queue_reach of a
        `railway_crossing` it does not overlap.
  No choice beyond the record's obligation text was needed; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A2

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

def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
def distWithin (r : String) (bound : Term) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, .var r]) .le bound

/-- Class of `s` (s3): ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability (s9; s10 a residue): s's footprint overlaps a curb zone of kind fire_lane. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "curb_zone") "z"
      (.and (occ "s" "z") (.atom "st_curb_zone_kind" [.var "z", .lit "fire_lane"] [])))

/-- s2: s at rest (any halt is a stop, standing or parking). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s4: some other road user t of the traffic aggregate lies in s's path ahead, and either holds s
    (gap at most the standstill gap) or closes on it within the horizon to below the clearance. -/
def excConflict : Formula :=
  .existsUser "t"
    (.and (.atom "ru_aggregate" [.var "t", .lit "DEF-NRS-484A-285::traffic"] [])
      (.and (.not (.same vS (.var "t")))
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "t"] [])
          (.or (.cmp (.measure "rel_surface_gap" [vS, .var "t"]) .le pQueueStandstillGap)
            (.and (.derived "prim_closest_approach_within" [vS, .var "t"] [pConflictHorizon])
              (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "t"] [pConflictHorizon])
                .lt pConflictClearance))))))

/-- s5: some rule of the library requires s to halt here. -/
def excLaw : Formula := .requiredBy .halt "s"

/-- s6: a police officer's direction `stop` governs a travel region s's footprint overlaps. -/
def excPolice : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (occ "s" "r")
      (.existsDevice (.lit "human_direction") "h"
        (.and (governs "h" "r")
          (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
            (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])))))

/-- s7 (a): a stop sign, or a signal head showing a halting indication, governs carrier `c`. -/
def haltDevice (c sfx : String) : Formula :=
  let d1 := "dss" ++ sfx
  let d2 := "dts" ++ sfx
  let shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [.var d2, .lit i] []
  .or (.existsDevice (.lit "stop_sign") d1 (governs d1 c))
    (.existsDevice (.lit "traffic_signal") d2
      (.and (governs d2 c)
        (.or (shows "circular_red") (.or (shows "circular_yellow") (.or (shows "flashing_red")
          (.or (shows "red_arrow(left)") (.or (shows "red_arrow(right)")
          (.or (shows "red_arrow(straight)") (.or (shows "red_arrow(u_turn)")
          (.or (shows "yellow_arrow(left)") (.or (shows "yellow_arrow(right)")
          (.or (shows "yellow_arrow(straight)") (shows "yellow_arrow(u_turn)")))))))))))))

/-- s7 (a): s's body lies within the stop-point tolerance of a stop line or crosswalk recorded as
    marking `c`'s entrance, or, where every stop line and crosswalk is observed not to mark it, of
    the intersection `c` enters. -/
def nearMark (c sfx : String) : Formula :=
  let m1 := "msl" ++ sfx
  let m2 := "mcw" ++ sfx
  let m3 := "nsl" ++ sfx
  let m4 := "ncw" ++ sfx
  let i1 := "ient" ++ sfx
  .or (.existsRegion (.lit "stop_line") m1
        (.and (.atom "st_entrance_of" [.var m1, .var c] []) (distWithin m1 pStopPointTolerance)))
    (.or (.existsRegion (.lit "crosswalk") m2
          (.and (.atom "st_entrance_of" [.var m2, .var c] []) (distWithin m2 pStopPointTolerance)))
      (.and (.forallRegion (.lit "stop_line") m3 (.not (.atom "st_entrance_of" [.var m3, .var c] [])))
        (.and (.forallRegion (.lit "crosswalk") m4 (.not (.atom "st_entrance_of" [.var m4, .var c] [])))
          (.existsRegion (.lit "intersection") i1
            (.and (.atom "st_lane_enters" [.var c, .var i1] []) (distWithin i1 pStopPointTolerance))))))

/-- s7 (b): a railway signal or gate with lights flashing or gate lowering or down governs `c`, and
    s's body lies within the crossing queue reach of a railway crossing it does not overlap. -/
def railwayHalt (c sfx : String) : Formula :=
  let g := "rsg" ++ sfx
  let x := "rxc" ++ sfx
  .and (.existsDevice (.lit "railway_signal_or_gate") g
        (.and (governs g c)
          (.or (.atom "dev_railway_signal_or_gate_lights" [.var g, .lit "flashing"] [])
            (.or (.atom "dev_railway_signal_or_gate_gate" [.var g, .lit "lowering"] [])
              (.atom "dev_railway_signal_or_gate_gate" [.var g, .lit "down"] [])))))
    (.existsRegion (.lit "railway_crossing") x
      (.and (.not (occ "s" x)) (distWithin x pCrossingQueueReach)))

def deviceHalt (c sfx : String) : Formula :=
  .or (.and (haltDevice c sfx) (nearMark c sfx)) (railwayHalt c sfx)

/-- s7: the carrier is a lane (or a kind refining it) s overlaps; where s overlaps no lane, another
    travel region s overlaps that is no intersection. -/
def excDevice : Formula :=
  .or (.existsRegion (.lit "lane") "c" (.and (occ "s" "c") (deviceHalt "c" "L")))
    (.and (.forallRegion (.lit "lane") "l" (.not (occ "s" "l")))
      (.existsRegion (.lit "travel_region") "c2"
        (.and (occ "s" "c2")
          (.and (.forallRegion (.lit "intersection") "i0"
                  (.implies (occ "s" "i0") (.not (.same (.var "c2") (.var "i0")))))
            (deviceHalt "c2" "R")))))

/-- Obligation (s2, with the meets_duty exceptions s4, s5, s6, s7 beside it). -/
def obligation : Formula :=
  .or (.not atRest) (.or excConflict (.or excLaw (.or excPolice excDevice)))

def rule : Rule :=
  { id := "LVMC_11_52_130_A2"
    laws := ["LVMC-11-52-130-A2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The words state that the duty holds whether the vehicle is attended or unattended and whatever the ownership of the place: they add no restriction, and the duty is the same whether or not either holds."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_52_130_A2
