/-
  NRS_484B_297_1 — NRS-484B-297-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    r1 (reference): 1. Except as otherwise provided in subsection 6 [NRS-484B-297-6]
    c1 (condition): where sidewalks are provided
    s1 (subject): it is unlawful for any pedestrian
    o1 (obligation): to walk along and upon an adjacent highway.

  Elements (span → atoms, derived):
    c1: atoms ['st.sidewalk', 'st.highway', 'st.on_way', 'st.region_geometry'], derived []
    s1: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    o1: atoms ['rel.occupies', 'st.lane', 'st.shoulder', 'st.bicycle_lane_or_path', 'st.highway', 'st.on_way', 'st.sidewalk'], derived ['drv.motion.moves_along_carrier']

  Compositions (span → node, as, map):
    r1: NRS_484B_297_6_o1 as exception map {'s': 's'}
    r1: NRS_484B_297_6_o2 as exception map {'s': 's'}

  How each span is written:
    s1: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"` as the class of `s`.
    c1: some region of kind `highway` h and some region of kind `sidewalk` w with `st_on_way w h`
        and `st_region_geometry_distance s w ≤ p.sidewalk_reach` (the sidewalk is provided at the
        pedestrian's place).
    r1: both compositions as exceptions, `.not (.ruleApplies … [("s","s")])`, in the applicability.
    o1: for every (h, w) re-selected exactly as in c1 (w on h, within p.sidewalk_reach of s's
        body), not [some carrier c of kind `lane`, `shoulder` or `bicycle_lane_or_path` lying on h
        (`st_on_way c h`) with `rel_occupies s c` and `drv_motion_moves_along_carrier s c`
        (speed_tolerance p.halt_speed_tolerance, alignment_tolerance
        p.pedestrian_along_way_tolerance), while s occupies no region of kind `sidewalk`].
        The three carrier kinds are three quantifiers joined by `or`, each over its kind as named.
  No reading beyond the record's own was chosen.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_297_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianAlongWayTolerance : Term := .param "p.pedestrian_along_way_tolerance"
def pSidewalkReach : Term := .param "p.sidewalk_reach"

def zeroMetres : Term := .lit Q.zero .metre

def vH : Arg := .var "h"
def vW : Arg := .var "w"
def vC : Arg := .var "c"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- c1: sidewalk `w` lies on highway `h` and lies within p.sidewalk_reach of s's body. -/
def sidewalkProvided : Formula :=
  .and (.atom "st_on_way" [vW, vH] [])
       (.cmp (.measure "st_region_geometry_distance" [vS, vW]) .le pSidewalkReach)

/-- r1: neither node of subsection 6 applies to `s`. -/
def notSubsection6 : Formula :=
  .and (.not (.ruleApplies "NRS_484B_297_6_o1" [("s", "s")]))
       (.not (.ruleApplies "NRS_484B_297_6_o2" [("s", "s")]))

/-- Applicability: c1 (condition): where sidewalks are provided; r1 as exception. -/
def applicability : Formula :=
  .and (.existsRegion (.lit "highway") "h"
          (.existsRegion (.lit "sidewalk") "w" sidewalkProvided))
       notSubsection6

/-- o1: s walks along a carrier of kind `k` lying on `h`, its footprint overlapping it. -/
def walksAlongOn (k : String) : Formula :=
  .existsRegion (.lit k) "c"
    (.and (.atom "st_on_way" [vC, vH] [])
      (.and (.atom "rel_occupies" [vS, vC] [])
            (.derived "drv_motion_moves_along_carrier" [vS, vC]
               [pHaltSpeedTolerance, pPedestrianAlongWayTolerance])))

/-- o1: s's footprint overlaps some sidewalk. -/
def onSidewalk : Formula :=
  .existsRegion (.lit "sidewalk") "v" (.atom "rel_occupies" [vS, .var "v"] [])

/-- o1: walking along and upon the highway `h`. -/
def walksUponHighway : Formula :=
  .and (.or (walksAlongOn "lane") (.or (walksAlongOn "shoulder") (walksAlongOn "bicycle_lane_or_path")))
       (.not onSidewalk)

/-- Obligation: o1 (obligation): to walk along and upon an adjacent highway. -/
def obligation : Formula :=
  .forallRegion (.lit "highway") "h"
    (.forallRegion (.lit "sidewalk") "w"
      (.implies sidewalkProvided (.not walksUponHighway)))

def rule : Rule :=
  { id := "NRS_484B_297_1"
    laws := ["NRS-484B-297-1"]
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

end TrafficSpec.Rules.NRS_484B_297_1
