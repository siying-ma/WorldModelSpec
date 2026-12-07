/-
  NRS_484B_297_2 — NRS-484B-297-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    r1 (reference): 2. Except as otherwise provided in subsection 6 [NRS-484B-297-6]
    s1 (subject): pedestrians
    t1 (trigger): walking along highways
    c1 (condition): where sidewalks are not provided
    o1 (obligation): shall walk on the left side of those highways facing the approaching traffic.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    t1: atoms ['rel.occupies', 'st.lane', 'st.shoulder', 'st.bicycle_lane_or_path', 'st.highway', 'st.on_way'], derived ['drv.motion.moves_along_carrier']
    c1: atoms ['st.sidewalk', 'st.highway', 'st.on_way', 'st.region_geometry'], derived []
    o1: atoms ['rel.occupies', 'st.lane', 'st.shoulder', 'st.bicycle_lane_or_path'], derived ['drv.motion.moves_against_carrier']

  Compositions (span → node, as, map):
    r1: NRS_484B_297_6_o1 as exception map {'s': 's'}
    r1: NRS_484B_297_6_o2 as exception map {'s': 's'}

  How each span is written:
    s1: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
    t1: some highway h (region quantifier over `highway`) and some carrier c on it — one region
        quantifier per carrier kind the record names (`lane`, `shoulder`, `bicycle_lane_or_path`),
        joined by `or` — with `st_on_way c h`, `rel_occupies s c` and
        `drv_motion_moves_along_carrier s c` (p.halt_speed_tolerance,
        p.pedestrian_along_way_tolerance).
    c1: every sidewalk w lying on h (`st_on_way w h`) has a ground distance from s's body
        (`st_region_geometry_distance s w`) that is not at most p.sidewalk_reach.
    r1: `.not (.ruleApplies …)` for each of NRS_484B_297_6_o1 and NRS_484B_297_6_o2, s ↦ s.
    o1: for every highway h and every carrier c of each kind, the whole selection of the
        applicability (c on h, s overlaps c, s moves along c, no sidewalk on h within reach)
        implies `drv_motion_moves_against_carrier s c` with the same parameters.

  No choice beyond the record's own reading was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_297_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianAlongWayTolerance : Term := .param "p.pedestrian_along_way_tolerance"
def pSidewalkReach : Term := .param "p.sidewalk_reach"

def zeroMetres : Term := .lit Q.zero .metre

def vH : Arg := .var "h"
def vC : Arg := .var "c"
def vW : Arg := .var "w"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- c1: no sidewalk lying on h is within p.sidewalk_reach of s's body. -/
def noSidewalk : Formula :=
  .forallRegion (.lit "sidewalk") "w"
    (.implies (.atom "st_on_way" [vW, vH] [])
      (.not (.cmp (.measure "st_region_geometry_distance" [vS, vW]) .le pSidewalkReach)))

/-- t1 for one carrier c on highway h: c lies on h, s overlaps c and moves along c. -/
def walksAlong : Formula :=
  .and (.atom "st_on_way" [vC, vH] [])
    (.and (.atom "rel_occupies" [vS, vC] [])
      (.derived "drv_motion_moves_along_carrier" [vS, vC]
        [pHaltSpeedTolerance, pPedestrianAlongWayTolerance]))

/-- t1: some carrier of a named kind on h that s walks along. -/
def walksAlongSome : Formula :=
  .or (.existsRegion (.lit "lane") "c" walksAlong)
    (.or (.existsRegion (.lit "shoulder") "c" walksAlong)
      (.existsRegion (.lit "bicycle_lane_or_path") "c" walksAlong))

/-- Applicability: t1 (trigger): walking along highways; c1 (condition): where sidewalks are not provided -/
def applicability : Formula :=
  .and (.existsRegion (.lit "highway") "h" (.and walksAlongSome noSidewalk))
    (.and (.not (.ruleApplies "NRS_484B_297_6_o1" [("s", "s")]))
      (.not (.ruleApplies "NRS_484B_297_6_o2" [("s", "s")])))

/-- o1 for one carrier kind: on every carrier so selected, s moves against its direction. -/
def facesTraffic (kind : String) : Formula :=
  .forallRegion (.lit kind) "c"
    (.implies (.and walksAlong noSidewalk)
      (.derived "drv_motion_moves_against_carrier" [vS, vC]
        [pHaltSpeedTolerance, pPedestrianAlongWayTolerance]))

/-- Obligation: o1 (obligation): shall walk on the left side of those highways facing the approaching traffic. -/
def obligation : Formula :=
  .forallRegion (.lit "highway") "h"
    (.and (facesTraffic "lane")
      (.and (facesTraffic "shoulder") (facesTraffic "bicycle_lane_or_path")))

def rule : Rule :=
  { id := "NRS_484B_297_2"
    laws := ["NRS-484B-297-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_297_2
