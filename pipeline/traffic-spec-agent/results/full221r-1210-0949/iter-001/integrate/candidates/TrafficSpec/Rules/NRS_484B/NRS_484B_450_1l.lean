/-
  NRS_484B_450_1l — NRS-484B-450-1l

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): A person
    s3 (obligation): shall not stop, stand or park
    s4 (subject): a vehicle
    s5 (exception): except when necessary to avoid conflict with other traffic
    s6 (exception): or in compliance with law
    s7 (exception): or the directions of a police officer
    s8 (exception): or official traffic-control device
    s9 (boilerplate): in any of the following places:
    s10 (boilerplate): (l)
    s11 (condition): On the highway side of any vehicle
    s12 (condition): stopped or parked
    s13 (condition): at the edge of or curb of a highway

  Elements (span → atoms, derived):
    s2: atoms ['ru.subject'], derived []
    s3: atoms [], derived ['drv.motion.at_rest']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s7: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s8: atoms ['dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    s11: atoms ['rel.bearing', 'rel.longitudinal_overlap', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s12: atoms [], derived ['drv.motion.at_rest']
    s13: atoms ['prim.region_lateral_offset', 'rel.occupies', 'st.highway', 'st.on_way', 'st.region_geometry', 'st.road_edge'], derived []

  How each span is written:
    s2/s4: the binder s with class `ru_aggregate s DEF-NRS-484A-320::vehicle`; s2's ru.subject is
      the first conjunct of the applicability (`ru_subject s`: s is the road user judged).
    s11–s13 (applicability): some road user v ≠ s of the vehicle aggregate, at rest
      (drv.motion.at_rest, p.halt_speed_tolerance), whose footprint overlaps a highway h, with a road
      edge e on h (st_on_way) whose signed lateral offset from v (prim.region_lateral_offset, which
      reads e's outline, st.region_geometry) has magnitude at most p.pull_over_edge_offset; s abreast
      v (rel_longitudinal_overlap v s > 0), on the side of v opposite e (the lateral component of
      rel_bearing v s times e's offset from v is below zero, written as zero metres squared so the
      comparison's units agree: opposite signs, either side of v), and the lateral
      component of rel_surface_gap v s below p.free_passage_width.
    s3 (duty): s not at rest (drv.motion.at_rest, p.halt_speed_tolerance), or one of the
      meets_duty exceptions, each beside the duty:
    s5: some u ≠ s of the traffic aggregate, either in s's path ahead (drv.interaction.in_path_ahead
      s u) with rel_surface_gap s u (the distance) at most p.queue_standstill_gap, or with
      prim.closest_approach_within s u p.conflict_horizon and the closest-approach centre distance
      below p.conflict_clearance.
    s6: `.requiredBy .halt "s"`.
    s7: a human_direction device of role police_officer and indication stop governing a
      travel region s occupies.
    s8: a travel region c s occupies, governed by a stop sign or by a traffic signal showing
      circular_red, flashing_red or red_arrow (any direction), that enters an intersection x
      (st_lane_enters c x), s not occupying x, and s's body within p.stop_point_tolerance
      (st_region_geometry_distance) of a stop line or crosswalk recorded as marking c's entrance
      (st_entrance_of), or of x itself.
  No reading of my own is chosen beyond the record: `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1l

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pFreePassageWidth : Term := .param "p.free_passage_width"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPullOverEdgeOffset : Term := .param "p.pull_over_edge_offset"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleAgg : String := "DEF-NRS-484A-320::vehicle"
def trafficAgg : String := "DEF-NRS-484A-285::traffic"

/-- Conjunction and disjunction of a list. -/
def allOf : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (allOf rest)
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- drv.motion.at_rest of road user `x`. -/
def atRest (x : String) : Formula := .derived "drv_motion_at_rest" [.var x] [pHaltSpeedTolerance]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit vehicleAgg] []

/-- s13: the lateral offset of edge e from v. -/
def edgeOffset : Term := .quantity "prim_region_lateral_offset" [.var "v", .var "e"] []

/-- s13 + s11 inside the edge quantifier: e on h, within the pull-over offset of v; s abreast v on
    the side away from e, closer than a free passage. -/
def besideAtEdge : Formula :=
  allOf
    [ .atom "st_on_way" [.var "e", .var "h"] []
    , .cmp (.abs edgeOffset) .le pPullOverEdgeOffset
    , .cmp (.measure "rel_longitudinal_overlap" [.var "v", vS]) .gt zeroMetres
    , .cmp (.mul (.measure "rel_bearing" [.var "v", vS, .lit "y"]) edgeOffset) .lt
        (.mul zeroMetres zeroMetres)
    , .cmp (.measure "rel_surface_gap" [.var "v", vS, .lit "lateral"]) .lt pFreePassageWidth ]

/-- Applicability: s11 (condition): On the highway side of any vehicle; s12 (condition): stopped or parked; s13 (condition): at the edge of or curb of a highway -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] []) <| .existsUser "v" (allOf
    [ .not (.same (.var "v") vS)
    , .atom "ru_aggregate" [.var "v", .lit vehicleAgg] []
    , atRest "v"
    , .existsRegion (.lit "highway") "h" (allOf
        [ .atom "rel_occupies" [.var "v", .var "h"] []
        , .existsRegion (.lit "road_edge") "e" besideAtEdge ]) ])

/-- s5: avoiding conflict with other traffic. -/
def excConflict : Formula :=
  .existsUser "u" (allOf
    [ .not (.same (.var "u") vS)
    , .atom "ru_aggregate" [.var "u", .lit trafficAgg] []
    , .or
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
              (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap))
        (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
              (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
                .lt pConflictClearance)) ])

/-- s6: in compliance with law. -/
def excLaw : Formula := .requiredBy .halt "s"

/-- s7: the directions of a police officer. -/
def excOfficer : Formula :=
  .existsDevice (.lit "human_direction") "d" (allOf
    [ .atom "dev_human_direction_role" [.var "d", .lit "police_officer"] []
    , .atom "dev_human_direction_indication" [.var "d", .lit "stop"] []
    , .existsRegion (.lit "travel_region") "r" (.and
        (.atom "dev_governs" [.var "d", .var "r"] [])
        (.atom "rel_occupies" [vS, .var "r"] [])) ])

/-- s8: a red signal indication. -/
def showsRed : Formula :=
  anyOf ([ "circular_red", "flashing_red", "red_arrow(left)", "red_arrow(right)",
           "red_arrow(straight)", "red_arrow(u_turn)" ].map fun i =>
    .atom "dev_traffic_signal_shows" [.var "d", .lit i] [])

/-- s8: the mark at c's entrance, or x itself, within the stop-point tolerance of s's body. -/
def nearMark : Formula :=
  anyOf
    [ .existsRegion (.lit "stop_line") "l" (.and
        (.atom "st_entrance_of" [.var "l", .var "c"] [])
        (.cmp (.measure "st_region_geometry_distance" [vS, .var "l"]) .le pStopPointTolerance))
    , .existsRegion (.lit "crosswalk") "w" (.and
        (.atom "st_entrance_of" [.var "w", .var "c"] [])
        (.cmp (.measure "st_region_geometry_distance" [vS, .var "w"]) .le pStopPointTolerance))
    , .cmp (.measure "st_region_geometry_distance" [vS, .var "x"]) .le pStopPointTolerance ]

/-- s8: an official traffic-control device. -/
def excDevice : Formula :=
  .existsRegion (.lit "travel_region") "c" (allOf
    [ .atom "rel_occupies" [vS, .var "c"] []
    , .or
        (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", .var "c"] []))
        (.existsDevice (.lit "traffic_signal") "d" (.and
          (.atom "dev_governs" [.var "d", .var "c"] []) showsRed))
    , .existsRegion (.lit "intersection") "x" (allOf
        [ .atom "st_lane_enters" [.var "c", .var "x"] []
        , .not (.atom "rel_occupies" [vS, .var "x"] [])
        , nearMark ]) ])

/-- Obligation: s3 (obligation): shall not stop, stand or park; s5 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s6 (exception, meets_duty: beside the duty): or in compliance with law; s7 (exception, meets_duty: beside the duty): or the directions of a police officer; s8 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  anyOf [ .not (atRest "s"), excConflict, excLaw, excOfficer, excDevice ]

def rule : Rule :=
  { id := "NRS_484B_450_1l"
    laws := ["NRS-484B-450-1l"]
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

end TrafficSpec.Rules.NRS_484B_450_1l
