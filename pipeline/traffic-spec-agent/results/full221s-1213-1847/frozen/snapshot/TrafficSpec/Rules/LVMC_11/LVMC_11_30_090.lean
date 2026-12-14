/-
  LVMC_11_30_090 — LVMC-11-30-090

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (condition): Where sidewalks are provided
    f2 (subject): it shall be unlawful for any pedestrian
    f3 (obligation): to walk along and upon an adjacent roadway

  Elements (span → atoms, derived):
    f1: atoms ['st.sidewalk', 'st.highway', 'st.on_way', 'st.region_geometry'], derived []
    f2: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    f3: atoms ['rel.occupies', 'st.roadway', 'st.lane'], derived ['drv.motion.moves_along_carrier']

  How each is written:
    f2: the class of `s` is `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
    f1 + "upon an adjacent roadway" (f3), the applicability as the record states it: some roadway
      `r` that `s` occupies (rel_occupies) lies on some highway `h` (st_on_way r h), and some
      sidewalk `w` lies on the same `h` (st_on_way w h) at a ground distance from s's body of at
      most p.sidewalk_reach (st_region_geometry_distance s w ≤ p.sidewalk_reach).
    f3 "walk along": for every lane `l` that `s` occupies, drv.motion.moves_along_carrier(s, l)
      with p.halt_speed_tolerance and p.pedestrian_along_way_tolerance is false; the concept is
      called, not re-implemented. The obligation ranges over every occupied lane, as the record's
      obligation states it.

  No choice beyond the record's own narrowing was needed; no narrowing is added here.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_30_090

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianAlongWayTolerance : Term := .param "p.pedestrian_along_way_tolerance"
def pSidewalkReach : Term := .param "p.sidewalk_reach"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- f1: a sidewalk `w` on way `h` within the sidewalk reach of the body of `s`. -/
def sidewalkProvided : Formula :=
  .existsRegion (.lit "sidewalk") "w"
    (.and (.atom "st_on_way" [.var "w", .var "h"] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, .var "w"]) .le pSidewalkReach))

/-- Applicability: s is upon a roadway `r` of way `h` (f3, "upon an adjacent roadway") where a
    sidewalk of `h` is provided within reach (f1). -/
def applicability : Formula :=
  .existsRegion (.lit "roadway") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsRegion (.lit "highway") "h"
        (.and (.atom "st_on_way" [.var "r", .var "h"] [])
              sidewalkProvided)))

/-- Obligation: f3 "walk along": s moves along no lane it occupies. -/
def obligation : Formula :=
  .forallRegion (.lit "lane") "l"
    (.implies (.atom "rel_occupies" [vS, .var "l"] [])
      (.not (.derived "drv_motion_moves_along_carrier" [vS, .var "l"]
        [pHaltSpeedTolerance, pPedestrianAlongWayTolerance])))

def rule : Rule :=
  { id := "LVMC_11_30_090"
    laws := ["LVMC-11-30-090"]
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

end TrafficSpec.Rules.LVMC_11_30_090
