/-
  NRS_484B_477_1b — NRS-484B-477-1b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (exception): 1. Unless otherwise provided by ordinance of the local authority having jurisdiction,
    e2 (subject): a person
    e3 (obligation): shall not: (b) Stop, stand or park
    e4 (subject): a vehicle
    e5 (condition): in any other
    e6 (condition): alley
    e7 (condition): in such a manner, or under such conditions as to leave available less than 10 feet of the width of the alley for the free movement of vehicular traffic.

  Elements (span → atoms, derived):
    e2: atoms ['ru.subject'], derived []
    e3: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.governs', 'dev.human_direction', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.travel_region', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    e4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e6: atoms ['rel.occupies', 'st.alley'], derived []
    e7: atoms ['prim.region_lateral_offset', 'st.road_edge', 'st.region_geometry', 'rel.bearing', 'rel.longitudinal_overlap', 'rel.surface_gap'], derived ['drv.position.lateral_intrusion', 'drv.motion.at_rest']

  Literals the text states (each written through its Units constructor):
    e7: 10 ft — 10 feet

  How each span is written:
    e4  the binder's class: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    e2  `ru_subject s` in the applicability.
    e1  lifts_duty: `not (asm asm.local_alley_ordinance)` in the applicability.
    e5  "any other alley": `not (asm asm.in_business_district)` in the applicability.
    e6  some alley region s occupies (`rel_occupies`, quantifier kind `alley`).
    e7  narrow on the left AND narrow on the right. A side is narrow where some road edge on that
        side (sign of `prim_region_lateral_offset`, left positive) has a clear distance from s's body
        side, the negated `drv_position_lateral_intrusion`, below the stated 10 ft; or where some
        other road user at rest (`drv_motion_at_rest`, p.halt_speed_tolerance) lies abreast of s
        (`rel_longitudinal_overlap` above zero) on that side (`rel_bearing` lateral component `y`,
        same sign) with a lateral `rel_surface_gap` component below 10 ft.
    e3  the obligation: s at rest implies one of DEF-NRS-484A-260's halt exceptions:
        conflict — some other road user of the traffic aggregate in s's path ahead
          (`drv_interaction_in_path_ahead`) with a body gap (`rel_surface_gap`, the distance) at most
          p.queue_standstill_gap, or whose centre approaches s's within p.conflict_horizon
          (`prim_closest_approach_within`) to a closest-approach distance below p.conflict_clearance;
        police — a human_direction device, role police_officer, indication stop, governing a
          travel region s occupies;
        device — a stop sign, or a traffic signal showing circular_red, a red arrow (any of the
          four arrow directions, since the spelling carries one) or flashing_red, governing a
          carrier c (travel region) s occupies that enters (`st_lane_enters`) an intersection x
          s does not occupy, s's body within p.stop_point_tolerance (`st_region_geometry_distance`)
          of x, or of a stop line or crosswalk marking c's entrance (`st_entrance_of`).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_477_1b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The stated width of e7: 10 feet. -/
def statedWidth : Term := .lit (Units.feet 10) .metre

def vehicleAgg : String := "DEF-NRS-484A-320::vehicle"
def trafficAgg : String := "DEF-NRS-484A-285::traffic"

/-- A road user at rest (drv.motion.at_rest). -/
def atRest (x : Arg) : Formula := .derived "drv_motion_at_rest" [x] [pHaltSpeedTolerance]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit vehicleAgg] []

/-- e6: s's footprint overlaps an alley. -/
def inAlley : Formula :=
  .existsRegion (.lit "alley") "a" (.atom "rel_occupies" [vS, .var "a"] [])

/-- e7, one side (`op` .gt: left, .lt: right): a road edge on that side whose clear distance from
    s's body side is below the stated width. -/
def edgeNarrow (op : CmpOp) : Formula :=
  .existsRegion (.lit "road_edge") "r"
    (.and (.cmp (.quantity "prim_region_lateral_offset" [vS, .var "r"] []) op zeroMetres)
          (.cmp (.neg (.quantity "drv_position_lateral_intrusion" [vS, .var "r"] [])) .lt statedWidth))

/-- e7, one side: another road user at rest abreast of s on that side, its lateral surface gap
    below the stated width. -/
def userNarrow (op : CmpOp) : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.and (atRest (.var "o"))
        (.and (.cmp (.measure "rel_longitudinal_overlap" [vS, .var "o"]) .gt zeroMetres)
          (.and (.cmp (.measure "rel_bearing" [vS, .var "o", .lit "y"]) op zeroMetres)
                (.cmp (.measure "rel_surface_gap" [vS, .var "o", .lit "lateral"]) .lt statedWidth)))))

/-- e7: less than the stated width left on that side. -/
def sideNarrow (op : CmpOp) : Formula := .or (edgeNarrow op) (userNarrow op)

/-- Applicability: e1 (exception, lifts_duty: negated): 1. Unless otherwise provided by ordinance of the local authority having jurisdiction,; e5 (condition): in any other; e6 (condition): alley; e7 (condition): in such a manner, or under such conditions as to leave available less than 10 feet of the width of the alley for the free movement of vehicular traffic. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and inAlley
      (.and (.not (.asm "asm.in_business_district"))
        (.and (.not (.asm "asm.local_alley_ordinance"))
          (.and (sideNarrow .gt) (sideNarrow .lt)))))

/-- e3 exception: a halt to avoid conflict with other traffic. -/
def conflictHalt : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.and (.atom "ru_aggregate" [.var "o", .lit trafficAgg] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
                (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
                  .lt pConflictClearance)))))

/-- e3 exception: a police officer's stop direction governing a travel region s occupies. -/
def policeHalt : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "g"
          (.and (.atom "rel_occupies" [vS, .var "g"] [])
                (.atom "dev_governs" [.var "d", .var "g"] [])))))

/-- s's body within the stop-point tolerance of a mark `m` of the carrier `c`'s entrance. -/
def nearMark (kind : String) (m : String) : Formula :=
  .existsRegion (.lit kind) m
    (.and (.atom "st_entrance_of" [.var m, .var "c"] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, .var m]) .le pStopPointTolerance))

/-- e3 exception: device `d` governs a carrier s occupies that enters an intersection s is short
    of, s halted at the stop point (a stop line or crosswalk marking that entrance, or the
    intersection). -/
def deviceStopPoint : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.and (.atom "dev_governs" [.var "d", .var "c"] [])
        (.existsRegion (.lit "intersection") "x"
          (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
            (.and (.not (.atom "rel_occupies" [vS, .var "x"] []))
              (.or (.cmp (.measure "st_region_geometry_distance" [vS, .var "x"]) .le pStopPointTolerance)
                (.or (nearMark "stop_line" "l") (nearMark "crosswalk" "w"))))))))

/-- A signal head showing a stop indication. -/
def redShown : Formula :=
  let shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [.var "d", .lit i] []
  .or (shows "circular_red")
    (.or (shows "red_arrow(left)")
      (.or (shows "red_arrow(right)")
        (.or (shows "red_arrow(straight)")
          (.or (shows "red_arrow(u_turn)") (shows "flashing_red")))))

/-- e3 exception: an official traffic-control device's direction. -/
def deviceHalt : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" deviceStopPoint)
      (.existsDevice (.lit "traffic_signal") "d" (.and redShown deviceStopPoint))

/-- Obligation: e3 (obligation): shall not: (b) Stop, stand or park -/
def obligation : Formula :=
  .implies (atRest vS) (.or conflictHalt (.or policeHalt deviceHalt))

def rule : Rule :=
  { id := "NRS_484B_477_1b"
    laws := ["NRS-484B-477-1b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.local_alley_ordinance", "asm.in_business_district"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_477_1b
