/-
  NRS_484B_627_1a — NRS-484B-627-1a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (subject): 1. If any driver or operator of a motor vehicle
    b2 (trigger): drives or operates a motor vehicle
    b3 (standard): at a speed so slow as to impede the forward movement
    b4 (trigger): of traffic proceeding immediately behind the driver or operator,
    b5 (subject): the driver or operator shall:
    b6 (condition): (a) If the highway has one lane for traveling in each direction
    b7 (standard): and the width of the paved portion permits,
    b8 (obligation): drive to the extreme right side of the highway
    b9 (reference): and, if applicable, comply with the provisions of NRS 484B.630;

  Elements (span → atoms, derived):
    b1: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    b2: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived ['drv.motion.at_rest']
    b4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.follows', 'drv.motion.at_rest']
    b5: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    b6: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency', 'st.lane_direction', 'st.on_way', 'st.highway'], derived []

  How each span is written:
    b1, b5: the class of `s`, ru_aggregate with DEF-NRS-484A-130::motor_vehicle.
    b2: `s` not at rest (drv.motion.at_rest at p.halt_speed_tolerance fails), at the observation.
    b6: some lane `l` that `s` occupies (rel.occupies) has no neighbouring lane of its direction on
        either side (st.lane_adjacency, left and right, over every lane) — the count of lanes in its
        direction is one; it lies on (st.on_way) a highway `h` that carries a lane `o` whose designated
        direction has a negative dot product with `l`'s (st.lane_direction, read normalised), itself
        with no neighbour of its direction. Choice: the count of one is written through the neighbour
        relation of the same atom (st.lane_adjacency), whose contract makes the pair false exactly
        where ordinal and count leave no lane beside it; the node declares no literal one to compare
        the count with. The record's "and no other" is carried by the two counts of one.
    b7: inside the same lane/highway selection (it reads `l` and `h`): lane width less kin.extent
        width at least p.free_passage_width, or a paved shoulder on `h` within p.offroad_refuge_reach
        (st.region_geometry_distance) of the body with a negative lateral offset (on its right;
        prim.region_lateral_offset, a name the node claims, carries "on its right").
    b4 with b3: some road user `b` other than `s`, of DEF-NRS-484A-285::traffic, not at rest, follows
        `s` (drv.interaction.follows b s), with rel.surface_gap b s at most kin.speed b times
        p.following_time_headway_dry; and `s`'s speed plus p.impeding_speed_margin is below the value
        of a maximum speed limit sign governing a travel region `s` occupies, its limit in effect
        (every beacon governing that region flashing — narrowing on b3, declared below). Where no
        in-effect maximum governs a region of `s`, the slowness is undefined (definedWhen): unknown.
        The impeding condition is required at every observation of the window
        p.slow_vehicle_pull_right_time behind (holdsFor .time).
    b8: a paved shoulder `s` occupies with a negative lateral offset, or a roadway edge with a
        negative lateral offset of magnitude at most p.pull_over_edge_offset.
    b9: residue.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_627_1a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pFollowingTimeHeadwayDry : Term := .param "p.following_time_headway_dry"
def pFreePassageWidth : Term := .param "p.free_passage_width"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pImpedingSpeedMargin : Term := .param "p.impeding_speed_margin"
def pOffroadRefugeReach : Term := .param "p.offroad_refuge_reach"
def pPullOverEdgeOffset : Term := .param "p.pull_over_edge_offset"
def pSlowVehiclePullRightTime : Term := .param "p.slow_vehicle_pull_right_time"

def zeroMetres : Term := .lit Q.zero .metre
def zeroRatio : Term := .lit Q.zero .ratio

/-- Quantifier variables: the follower `b`, the subject's lane `l`, its highway `h`, the lane of the
    opposite direction `o`, a shoulder `sh`, a speed limit sign `d`, the region it governs `r`, a
    beacon `e`, a roadway edge `edge`. -/
def vB : Arg := .var "b"
def vL : Arg := .var "l"
def vH : Arg := .var "h"
def vO : Arg := .var "o"
def vSh : Arg := .var "sh"
def vD : Arg := .var "d"
def vR : Arg := .var "r"
def vE : Arg := .var "e"
def vEdge : Arg := .var "edge"

def aggMotorVehicle : String := "DEF-NRS-484A-130::motor_vehicle"
def aggTraffic : String := "DEF-NRS-484A-285::traffic"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle (b1, b5) -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit aggMotorVehicle] []

/-- drv.motion.at_rest of a road user, at the reading's standstill tolerance. -/
def atRest (x : Arg) : Formula := .derived "drv_motion_at_rest" [x] [pHaltSpeedTolerance]

/-- prim.region_lateral_offset of region `r` from road user `x` (left positive). -/
def lateralOffset (x r : Arg) : Term := .quantity "prim_region_lateral_offset" [x, r] []

/-- b6: lane `l` is the only lane of its direction — no lane is its neighbour of the same direction
    on its left or on its right (st.lane_adjacency). -/
def soleInDirection (l : Arg) (x : String) : Formula :=
  .forallRegion (.lit "lane") x
    (.and (.not (.atom "st_lane_adjacency" [l, .lit "left", .var x] []))
          (.not (.atom "st_lane_adjacency" [l, .lit "right", .var x] [])))

/-- b6: the dot product of the designated directions of lanes `l` and `o` (st.lane_direction). -/
def dirDot (l o : Arg) : Term :=
  .add (.mul (.measure "st_lane_direction" [l, .lit "x"]) (.measure "st_lane_direction" [o, .lit "x"]))
       (.mul (.measure "st_lane_direction" [l, .lit "y"]) (.measure "st_lane_direction" [o, .lit "y"]))

/-- b7: the width of the paved portion permits — the subject's lane `l` less its own width leaves
    p.free_passage_width, or a paved shoulder of the same highway `h` lies within
    p.offroad_refuge_reach of its body, on its right. -/
def widthPermits : Formula :=
  .or (.cmp (.sub (.measure "st_lane_width" [vL]) (.measure "kin_extent" [vS, .lit "width"]))
            .ge pFreePassageWidth)
      (.existsRegion (.lit "shoulder") "sh"
        (.and (.atom "st_shoulder_paved" [vSh] [])
        (.and (.atom "st_on_way" [vSh, vH] [])
        (.and (.cmp (.measure "st_region_geometry_distance" [vS, vSh]) .le pOffroadRefugeReach)
              (.cmp (lateralOffset vS vSh) .lt zeroMetres)))))

/-- b6 with b7: `s` occupies a lane `l` alone in its direction, on a highway `h` that carries a lane
    `o` of the opposite designated direction, alone in its direction; and the width permits (b7). -/
def oneLaneEachWay : Formula :=
  .existsRegion (.lit "lane") "l"
    (.and (.atom "rel_occupies" [vS, vL] [])
    (.and (soleInDirection vL "lx")
          (.existsRegion (.lit "highway") "h"
            (.and (.atom "st_on_way" [vL, vH] [])
            (.and (.existsRegion (.lit "lane") "o"
                    (.and (.atom "st_on_way" [vO, vH] [])
                    (.and (.cmp (dirDot vL vO) .lt zeroRatio)
                          (soleInDirection vO "ox"))))
                  widthPermits)))))

/-- b4 with b3: a road user of traffic, not at rest, follows `s` (it is immediately behind) with its
    body gap at most its speed times p.following_time_headway_dry. -/
def heldBehind : Formula :=
  .existsUser "b"
    (.and (.not (.same vB vS))
    (.and (.atom "ru_aggregate" [vB, .lit aggTraffic] [])
    (.and (.not (atRest vB))
    (.and (.derived "drv_interaction_follows" [vB, vS] [pFollowingHeadingTolerance])
          (.cmp (.measure "rel_surface_gap" [vB, vS]) .le
                (.mul (.measure "kin_speed" [vB]) pFollowingTimeHeadwayDry))))))

/-- b3: speed limit sign `d` states a maximum, governs a travel region `s` occupies, and is in
    effect there: every speed limit beacon governing that region is flashing. -/
def maxInEffect (d : Arg) : Formula :=
  .and (.atom "dev_speed_limit_sign_kind" [d, .lit "maximum"] [])
       (.existsRegion (.lit "travel_region") "r"
         (.and (.atom "rel_occupies" [vS, vR] [])
         (.and (.atom "dev_governs" [d, vR] [])
               (.forallDevice (.lit "speed_limit_beacon") "e"
                 (.implies (.atom "dev_governs" [vE, vR] [])
                           (.atom "dev_speed_limit_beacon_flashing" [vE] []))))))

/-- b3: `s`'s speed is below an in-effect posted maximum of its region by more than
    p.impeding_speed_margin; undecided (unknown) where no posted maximum is in effect there. -/
def tooSlow : Formula :=
  .definedWhen (.existsDevice (.lit "speed_limit_sign") "d" (maxInEffect vD))
    (.existsDevice (.lit "speed_limit_sign") "d"
      (.and (maxInEffect vD)
            (.cmp (.add (.measure "kin_speed" [vS]) pImpedingSpeedMargin) .lt
                  (.measure "dev_speed_limit_sign_value" [vD]))))

/-- b3 with b4: the impeding condition at one observation. -/
def impeding : Formula := .and heldBehind tooSlow

/-- Applicability: b2 (s drives, not at rest); b6 with b7 (one lane each way, width permits); b3 with
    b4 held throughout p.slow_vehicle_pull_right_time behind the observation. -/
def applicability : Formula :=
  .and (.not (atRest vS))
  (.and oneLaneEachWay
        (.holdsFor .time pSlowVehiclePullRightTime "s" impeding))

/-- b8: `s`'s footprint overlaps a paved shoulder lying on its right. -/
def onPavedShoulderRight : Formula :=
  .existsRegion (.lit "shoulder") "sh"
    (.and (.atom "st_shoulder_paved" [vSh] [])
    (.and (.atom "rel_occupies" [vS, vSh] [])
          (.cmp (lateralOffset vS vSh) .lt zeroMetres)))

/-- b8: `s`'s reference point lies within p.pull_over_edge_offset of a roadway edge on its right. -/
def nearRightEdge : Formula :=
  .existsRegion (.lit "road_edge") "edge"
    (.and (.cmp (lateralOffset vS vEdge) .lt zeroMetres)
          (.cmp (.abs (lateralOffset vS vEdge)) .le pPullOverEdgeOffset))

/-- Obligation: b8 (standard and obligation): at the extreme right side of the highway. -/
def obligation : Formula := .or onPavedShoulderRight nearRightEdge

def rule : Rule :=
  { id := "NRS_484B_627_1a"
    laws := ["NRS-484B-627-1a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "a speed so slow as to impede the forward movement"
          concepts := ["dev.governs", "dev.speed_limit_beacon", "dev.speed_limit_sign", "kin.speed", "rel.occupies", "rel.surface_gap", "st.travel_region"]
          params := ["p.impeding_speed_margin", "p.following_time_headway_dry", "p.following_heading_tolerance"]
          convention := "Platooning behind a slow vehicle on two-lane highways: the subject impedes the traffic behind it where a road user of traffic follows it, proceeding, with the gap between their bodies (rel.surface_gap) at most the follower's speed times p.following_time_headway_dry (the follower is held within its following headway), while the subject's speed (kin.speed) is below the value of a speed limit sign of a maximum kind governing (dev.governs) the travel region it occupies, its limit in effect under the beacon reading, by more than p.impeding_speed_margin. Where no posted maximum governs the subject's region, the slowness is not decided (unknown)."
          surrogate := false }
      , { standard := "the width of the paved portion permits"
          concepts := ["kin.extent", "rel.occupies", "st.lane_width", "st.on_way", "st.region_geometry", "st.shoulder"]
          params := ["p.free_passage_width", "p.offroad_refuge_reach"]
          convention := "Room to move right and let traffic by: the width permits where the subject's lane width (st.lane_width) less its own width (kin.extent) is at least p.free_passage_width (the clear width a passing vehicle needs), or where a shoulder whose paved attribute is true lies on the same highway (st.on_way) within p.offroad_refuge_reach of the subject's body (st.region_geometry) on its right."
          surrogate := false }
      , { standard := "drive to the extreme right side of the highway"
          concepts := ["prim.region_lateral_offset", "rel.occupies", "st.road_edge", "st.shoulder"]
          params := ["p.pull_over_edge_offset", "p.slow_vehicle_pull_right_time"]
          convention := "Pull-over position: the vehicle is at the extreme right side where its footprint overlaps (rel.occupies) a shoulder whose paved attribute is true lying on its right (prim.region_lateral_offset negative), or where its reference point lies within p.pull_over_edge_offset (half a car's width plus edge shy distance) of the roadway edge on its right (st.road_edge, magnitude of prim.region_lateral_offset). It is judged once the impeding condition has held throughout p.slow_vehicle_pull_right_time, the time to perceive the traffic held behind and move right."
          surrogate := false } ]
    residues := ["NRS 484B.630 (turnouts for slow-moving vehicles) is not a line of this corpus: compliance with it is not read."]  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "b3"
          why := "The posted maximum's limit is read as in effect under the beacon reading where every speed limit beacon governing the same travel region is flashing (none governing it leaves the limit in effect); the record does not say which beacon belongs to which sign, so a beacon is tied to the sign through the region both govern."
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_627_1a
