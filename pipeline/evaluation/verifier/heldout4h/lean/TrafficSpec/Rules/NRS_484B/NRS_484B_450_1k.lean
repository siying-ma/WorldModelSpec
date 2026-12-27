/-
  NRS_484B_450_1k — NRS-484B-450-1k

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
    s9 (condition): (k) Alongside or opposite any highway excavation or obstruction
    s10 (standard): when stopping, standing or parking would obstruct traffic

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    s9: atoms ['prim.region_gap_along', 'rel.occupies', 'st.highway', 'st.lane', 'st.obstruction', 'st.on_way', 'st.travel_region'], derived []

  How each span is written:
    s1/s3: the binder's class is `ru_aggregate s DEF-NRS-484A-320::vehicle`; `ru_subject s` is
      conjoined into the applicability, so the duty binds the judged road user alone.
    s9: some highway h that s occupies, some obstruction o (any kind) lying on h (`st_on_way`);
      s abreast of o: `prim_region_gap_along s o l = 0` for a lane l lying on h that s occupies,
      or, where s occupies no lane lying on h, for a travel region r lying on h that s occupies.
    s10: `rel_occupies s l3` for a lane l3 lying on h, or `st_region_geometry_distance s o` below
      p.free_passage_width (the operationalization).
    s2: the duty is `¬ drv_motion_at_rest s` (p.halt_speed_tolerance); each meets_duty exception
      is joined beside it by `.or`.
    s4: some road user u of DEF-NRS-484A-285::traffic, not s, in s's path ahead
      (`drv_interaction_in_path_ahead s u`) with `rel_surface_gap` ≤ p.queue_standstill_gap, or
      approaching s within p.conflict_horizon to a closest-approach centre distance below
      p.conflict_clearance.
    s5: `requiredBy .halt "s"`.
    s6: a human_direction device of role police_officer, indication stop, governing a travel
      region s occupies.
    s7: a travel region c s occupies entering (`st_lane_enters`) an intersection x; a stop sign or a
      traffic signal head showing circular_red, red_arrow(any) or flashing_red governs c; s's body
      within p.stop_point_tolerance (ground distance) of a stop line or crosswalk recorded as
      marking c's entrance (`st_entrance_of`), or of x; s not occupying x (read, as the record
      states it, of every one of the three marks). Or a railway signal or gate with lights
      flashing, or gate lowering or down, governing a travel region s occupies.
    The carrier c of s7 is taken as `st.lane_enters` prescribes: a lane s occupies entering x, or
      a travel region of another kind entering x where no lane s occupies enters x (the lane-first
      guard, `st_lane c ∨ ¬∃ lane lx. rel_occupies s lx ∧ st_lane_enters lx x`).
    Choices the record did not dictate: none beyond the helper layout.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1k

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pFreePassageWidth : Term := .param "p.free_passage_width"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-! ## Helpers (each a leaf or a small fixed shape; no magnitude) -/

/-- `rel.occupies`: road user `x`'s footprint overlaps region `r`. -/
def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []
/-- `st.on_way`: region `r` lies on highway `w`. -/
def onWay (r w : String) : Formula := .atom "st_on_way" [.var r, .var w] []
/-- Region `r` lies on highway `h` and `s` occupies it. -/
def occupiedOn (h r : String) : Formula := .and (onWay r h) (occ "s" r)
/-- `prim.region_gap_along`: the gap along carrier `c`'s direction between `s`'s body and region
    `o` is zero (`s` abreast of `o`, on its side or across the way). -/
def abreastAlong (o c : String) : Formula :=
  .cmp (.quantity "prim_region_gap_along" [vS, .var o, .var c] []) .eq zeroMetres
/-- `st.region_geometry`: ground distance between `s`'s body and region `r`. -/
def groundDist (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]
/-- `dev.governs`. -/
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s9: `s` is abreast of obstruction `o` lying on highway `h`: the gap along a lane lying on `h`
    that `s` occupies is zero; or, where `s` occupies no lane lying on `h`, the gap along another
    travel region lying on `h` that `s` occupies is zero. -/
def abreast (h o : String) : Formula :=
  .or (.existsRegion (.lit "lane") "l" (.and (occupiedOn h "l") (abreastAlong o "l")))
      (.and (.not (.existsRegion (.lit "lane") "l2" (occupiedOn h "l2")))
            (.existsRegion (.lit "travel_region") "r" (.and (occupiedOn h "r") (abreastAlong o "r"))))

/-- s10 (operationalization): a halt there would obstruct traffic: `s`'s footprint overlaps a lane
    lying on `h`, or the ground distance between `s`'s body and `o` is below p.free_passage_width. -/
def wouldObstruct (h o : String) : Formula :=
  .or (.existsRegion (.lit "lane") "l3" (occupiedOn h "l3"))
      (.cmp (groundDist o) .lt pFreePassageWidth)

/-- Applicability: s1 (the subject), s9 (condition): (k) Alongside or opposite any highway
    excavation or obstruction, s10 (standard): when stopping, standing or parking would obstruct
    traffic. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "highway") "h"
      (.and (occ "s" "h")
        (.existsRegion (.lit "obstruction") "o"
          (.and (onWay "o" "h") (.and (abreast "h" "o") (wouldObstruct "h" "o"))))))

/-- s2: `s` at rest (`drv.motion.at_rest`). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s4: some member `u` of the traffic aggregate other than `s` lies in `s`'s path ahead with the
    gap between their bodies at most p.queue_standstill_gap, or `s` and `u` approach each other
    within p.conflict_horizon to a closest-approach centre distance below p.conflict_clearance. -/
def avoidConflict : Formula :=
  .existsUser "u"
    (.and (.atom "ru_aggregate" [.var "u", .lit "DEF-NRS-484A-285::traffic"] [])
      (.and (.not (.same (.var "u") vS))
        (.or (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
                   (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap))
             (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
                   (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
                     .lt pConflictClearance)))))

/-- s5: some rule of the library requires `s` to halt here. -/
def requiredHalt : Formula := .requiredBy .halt "s"

/-- s6: a direction of role police_officer with indication stop governs a travel region `s`'s
    footprint overlaps. -/
def officerDirects : Formula :=
  .existsDevice (.lit "human_direction") "dh"
    (.and (.atom "dev_human_direction_role" [.var "dh", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "dh", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "rh" (.and (governs "dh" "rh") (occ "s" "rh")))))

/-- A traffic signal head `d` displays circular_red, a red arrow of any direction, or flashing_red. -/
def showsRed (d : String) : Formula :=
  let sh (i : String) : Formula := .atom "dev_traffic_signal_shows" [.var d, .lit i] []
  .or (sh "circular_red")
    (.or (sh "red_arrow(left)")
      (.or (sh "red_arrow(right)")
        (.or (sh "red_arrow(straight)")
          (.or (sh "red_arrow(u_turn)") (sh "flashing_red")))))

/-- s7: a stop sign, or a red or flashing red signal head, governs carrier `c`. -/
def haltDeviceOn (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "ds" (governs "ds" c))
      (.existsDevice (.lit "traffic_signal") "dt" (.and (governs "dt" c) (showsRed "dt")))

/-- s7: `s`'s body within p.stop_point_tolerance of a stop line or crosswalk recorded as marking
    `c`'s entrance, or of the intersection `x` itself. -/
def atMarkedPlace (c x : String) : Formula :=
  .or (.existsRegion (.lit "stop_line") "ml"
        (.and (.atom "st_entrance_of" [.var "ml", .var c] [])
              (.cmp (groundDist "ml") .le pStopPointTolerance)))
    (.or (.existsRegion (.lit "crosswalk") "mc"
          (.and (.atom "st_entrance_of" [.var "mc", .var c] [])
                (.cmp (groundDist "mc") .le pStopPointTolerance)))
         (.cmp (groundDist x) .le pStopPointTolerance))

/-- s7: `s` occupies a carrier `c` entering an intersection `x`, a halt device governs `c`, `s` is at
    the marked place and its footprint does not overlap `x`; or an active railway signal or gate
    governs a travel region `s` occupies. -/
def deviceDirects : Formula :=
  .or (.existsRegion (.lit "travel_region") "c"
        (.and (occ "s" "c")
          (.existsRegion (.lit "intersection") "x"
            (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
              (.and (.or (.atom "st_lane" [.var "c"] [])
                         (.not (.existsRegion (.lit "lane") "lx"
                           (.and (occ "s" "lx") (.atom "st_lane_enters" [.var "lx", .var "x"] [])))))
              (.and (haltDeviceOn "c")
                (.and (atMarkedPlace "c" "x") (.not (occ "s" "x")))))))))
      (.existsDevice (.lit "railway_signal_or_gate") "dr"
        (.and (.or (.atom "dev_railway_signal_or_gate_lights" [.var "dr", .lit "flashing"] [])
                (.or (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "lowering"] [])
                     (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "down"] [])))
              (.existsRegion (.lit "travel_region") "rr" (.and (governs "dr" "rr") (occ "s" "rr")))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device; s10 (standard): when stopping, standing or parking would obstruct traffic -/
def obligation : Formula :=
  .or (.not atRest)
    (.or avoidConflict
      (.or requiredHalt
        (.or officerDirects deviceDirects)))

def rule : Rule :=
  { id := "NRS_484B_450_1k"
    laws := ["NRS-484B-450-1k"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "stopping, standing or parking would obstruct traffic"
          concepts := ["rel.occupies", "st.lane", "st.region_geometry"]
          params := ["p.free_passage_width"]
          convention := "A halt beside or opposite an obstruction obstructs traffic where it takes away the passage traffic needs past the obstruction: s's footprint overlaps a lane (st.lane: 'a longitudinal strip of roadway for one line of vehicles') lying on that highway, so that the line of vehicles in it is blocked, or the ground distance between s's body and the obstruction (st.region_geometry) is below p.free_passage_width, the clear width a passing vehicle needs (a design passenger vehicle's width plus lateral clearances), so that no vehicle can pass between them."
          surrogate := false } ]
    purposes := [.standingOrParking]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_450_1k
