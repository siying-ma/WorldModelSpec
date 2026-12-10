/-
  NRS_484B_560_3_o1 — NRS-484B-560-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    y1 (boilerplate): 3.
    y2 (trigger): When stopping is required
    y3 (trigger): at a railroad crossing
    y4 (subject): the driver
    y5 (obligation): shall keep as far to the right of the highway
    y6 (standard): as possible
    y7 (boilerplate): and
    y8 (sibling): shall not form two lanes of traffic
    y9 (sibling): unless the highway is marked for four or more lanes of traffic

  Elements (span → atoms, derived):
    y3: atoms ['st.railway_crossing', 'st.region_geometry', 'rel.occupies', 'st.travel_region', 'prim.region_offset_along'], derived []
    y4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    y5: atoms ['rel.occupies', 'st.lane', 'st.lane_direction', 'st.lane_adjacency', 'kin.heading'], derived []

  How each span is written:
    y4  `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the driver read through the vehicle, the
        record's observable reading).
    y2  `.requiredBy .halt "s"` (rule set required_by, conduct halt, who s).
    y3  some region r of kind `railway_crossing` whose kind is `railroad`
        (`st_railway_crossing_kind r railroad`), and either s's footprint overlaps r
        (`rel_occupies s r`), or some region l of kind `travel_region` that s's footprint overlaps
        has r ahead of s along l (`prim_region_offset_along s r l > 0`) with r within
        `p.crossing_queue_reach` of s's body (`st_region_geometry_distance s r`).
    y5  every region l of kind `lane` that s overlaps (`rel_occupies s l`) has its designated
        direction agreeing with s's heading — the dot product of the normalised
        `st_lane_direction l` and `kin_heading s` components at least
        `p.following_heading_tolerance` — and is the rightmost lane of its direction
        (`st_lane_adjacency l ordinal` = `st_lane_adjacency l count`).
    y6  or some road user u other than s (`.not (.same u s)`) is abreast of s
        (`drv_interaction_abreast s u` with p.following_heading_tolerance and
        p.adjacent_line_lateral_gap) and on s's right (`rel_bearing s u right`: the lateral
        component of u's bearing in s's frame below zero, left positive).
  No choice beyond the record's was needed: no narrowing of mine.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_560_3_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pAdjacentLineLateralGap : Term := .param "p.adjacent_line_lateral_gap"
def pCrossingQueueReach : Term := .param "p.crossing_queue_reach"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

def vR : Arg := .var "r"
def vL : Arg := .var "l"

/-- y3: r lies ahead of s along a travel region l s overlaps, within the crossing's queue reach. -/
def approaching : Formula :=
  .existsRegion (.lit "travel_region") "l"
    (.and (.atom "rel_occupies" [vS, vL] [])
      (.and (.cmp (.quantity "prim_region_offset_along" [vS, vR, vL] []) .gt zeroMetres)
            (.cmp (.measure "st_region_geometry_distance" [vS, vR]) .le pCrossingQueueReach)))

/-- y3: s is at a railroad crossing. -/
def atRailroadCrossing : Formula :=
  .existsRegion (.lit "railway_crossing") "r"
    (.and (.atom "st_railway_crossing_kind" [vR, .lit "railroad"] [])
      (.or (.atom "rel_occupies" [vS, vR] []) approaching))

/-- Applicability: y2 (trigger): When stopping is required; y3 (trigger): at a railroad crossing -/
def applicability : Formula :=
  .and (.requiredBy .halt "s") atRailroadCrossing

/-- y5: the dot product of lane l's designated direction and s's heading, both normalised. -/
def laneHeadingDot : Term :=
  .add (.mul (.measure "st_lane_direction" [vL, .lit "x"]) (.measure "kin_heading" [vS, .lit "x"]))
       (.mul (.measure "st_lane_direction" [vL, .lit "y"]) (.measure "kin_heading" [vS, .lit "y"]))

/-- y5: every lane s overlaps is a lane of s's direction and the rightmost lane of it. -/
def keepsRight : Formula :=
  .forallRegion (.lit "lane") "l"
    (.implies (.atom "rel_occupies" [vS, vL] [])
      (.and (.cmp laneHeadingDot .ge pFollowingHeadingTolerance)
            (.cmp (.measure "st_lane_adjacency" [vL, .lit "ordinal"]) .eq
                  (.measure "st_lane_adjacency" [vL, .lit "count"]))))

/-- y6: a road user other than s stands or travels abreast of s on its right. -/
def abreastOnRight : Formula :=
  .existsUser "u"
    (.and (.not (.same (.var "u") vS))
      (.and (.derived "drv_interaction_abreast" [vS, .var "u"]
               [pFollowingHeadingTolerance, pAdjacentLineLateralGap])
            (.atom "rel_bearing" [vS, .var "u", .lit "right"] [])))

/-- Obligation: y5 (obligation): shall keep as far to the right of the highway; y6 (standard): as possible -/
def obligation : Formula := .or keepsRight abreastOnRight

def rule : Rule :=
  { id := "NRS_484B_560_3_o1"
    laws := ["NRS-484B-560-3"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "as possible"
          concepts := ["drv.interaction.abreast", "rel.bearing"]
          params := ["p.following_heading_tolerance", "p.adjacent_line_lateral_gap"]
          convention := "keeping right is possible unless a road user stands or travels abreast of s on its right in the adjacent line (drv.interaction.abreast with heading tolerance p.following_heading_tolerance and lateral gap p.adjacent_line_lateral_gap, rel.bearing of it from s with a negative lateral component, left positive); where one does, s is as far right as it can be"
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_560_3_o1
