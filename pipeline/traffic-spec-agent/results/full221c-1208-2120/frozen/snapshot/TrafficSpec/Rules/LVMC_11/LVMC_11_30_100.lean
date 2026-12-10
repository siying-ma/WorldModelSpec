/-
  LVMC_11_30_100 — LVMC-11-30-100

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (condition): Where sidewalks are not provided
    g2 (subject): any pedestrian
    g3 (condition): walking along and upon
    g4 (condition): a street
    g5 (standard): shall, when practicable
    g7 (obligation): walk only on the left side of the roadway or its shoulder facing traffic which may approach from the opposite direction

  Elements (span → atoms, derived):
    g1: atoms ['st.sidewalk', 'st.highway', 'st.on_way', 'st.region_geometry'], derived []
    g2: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    g3: atoms ['rel.occupies', 'st.lane', 'st.shoulder'], derived ['drv.motion.moves_along_carrier']
    g7: atoms ['rel.occupies', 'st.lane', 'st.shoulder'], derived ['drv.motion.moves_against_carrier']

  How each is written:
    g2: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
    g4: the declared assumption `asm.within_city_limits`.
    g3 + g1: some region c of kind `lane` (st.lane), or of kind `shoulder` (st.shoulder), that s
        occupies (rel_occupies s c) and along which s moves (drv_motion_moves_along_carrier s c,
        with p.halt_speed_tolerance and p.pedestrian_along_way_tolerance); and for every highway h
        (st.highway) that c lies on (st_on_way c h), every sidewalk w (st.sidewalk) lying on h
        (st_on_way w h) is farther than p.sidewalk_reach from s's body
        (st_region_geometry_distance s w > reach). The sidewalk test is stated per carrier c,
        inside c's quantifier, since the way h is the way of the carrier s walks on.
    g7: for every lane, and every shoulder, c that s occupies, s moves against c's designated
        direction (drv_motion_moves_against_carrier s c, same parameters).
    g5: or some impassable section z (st.impassable_section) lies on s's left
        (prim_region_lateral_offset s z > 0) at a ground distance of at most
        p.walkway_practicability_reach (st_region_geometry_distance s z ≤ reach).
  No choice beyond the record's own narrowings was made.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_30_100

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianAlongWayTolerance : Term := .param "p.pedestrian_along_way_tolerance"
def pSidewalkReach : Term := .param "p.sidewalk_reach"
def pWalkwayPracticabilityReach : Term := .param "p.walkway_practicability_reach"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- g3: s moves along carrier `c`, in either sense. -/
def movesAlong (c : String) : Formula :=
  .derived "drv_motion_moves_along_carrier" [vS, .var c]
    [pHaltSpeedTolerance, pPedestrianAlongWayTolerance]

/-- g7: s moves against carrier `c`'s designated direction. -/
def movesAgainst (c : String) : Formula :=
  .derived "drv_motion_moves_against_carrier" [vS, .var c]
    [pHaltSpeedTolerance, pPedestrianAlongWayTolerance]

/-- g1: no sidewalk on a way `c` lies on is within the sidewalk reach of s's body. -/
def noSidewalkOnWayOf (c : String) : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (.atom "st_on_way" [.var c, .var "h"] [])
      (.forallRegion (.lit "sidewalk") "w"
        (.implies (.atom "st_on_way" [.var "w", .var "h"] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, .var "w"]) .gt pSidewalkReach))))

/-- g3 + g1 on a carrier of kind `kind`. -/
def walkingAlongUpon (kind : String) : Formula :=
  .existsRegion (.lit kind) "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.and (movesAlong "c") (noSidewalkOnWayOf "c")))

/-- Applicability: g1 (condition): Where sidewalks are not provided; g3 (condition): walking along and upon; g4 (condition): a street -/
def applicability : Formula :=
  .and (.asm "asm.within_city_limits")
    (.or (walkingAlongUpon "lane") (walkingAlongUpon "shoulder"))

/-- g7 on every carrier of kind `kind` s occupies. -/
def facingTrafficOn (kind : String) : Formula :=
  .forallRegion (.lit kind) "c"
    (.implies (.atom "rel_occupies" [vS, .var "c"] []) (movesAgainst "c"))

/-- g5: an impassable section on s's left within the practicability reach. -/
def leftSideImpracticable : Formula :=
  .existsRegion (.lit "impassable_section") "z"
    (.and (.cmp (.quantity "prim_region_lateral_offset" [vS, .var "z"] []) .gt zeroMetres)
      (.cmp (.measure "st_region_geometry_distance" [vS, .var "z"]) .le pWalkwayPracticabilityReach))

/-- Obligation: g5 (standard): shall, when practicable; g7 (obligation): walk only on the left side of the roadway or its shoulder facing traffic which may approach from the opposite direction -/
def obligation : Formula :=
  .or (.and (facingTrafficOn "lane") (facingTrafficOn "shoulder")) leftSideImpracticable

def rule : Rule :=
  { id := "LVMC_11_30_100"
    laws := ["LVMC-11-30-100"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "when practicable"
          concepts := ["prim.region_lateral_offset", "st.impassable_section", "st.region_geometry"]
          params := ["p.walkway_practicability_reach"]
          convention := "Walking on the left side is impracticable where the ground there cannot be traversed: an impassable section (missing, broken, closed or too narrow ground beside the roadway) lies on the pedestrian's left (prim.region_lateral_offset positive) within the practicability reach, the width of a two-lane roadway with shoulders (AASHTO cross-section widths)."
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_30_100
