/-
  LVMC_11_30_100 — LVMC-11-30-100

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    p1 (condition): Where sidewalks are not provided
    p2 (subject): any pedestrian
    p3 (trigger): walking along and upon
    p4 (trigger): a street
    p5 (standard): shall, when practicable,
    p6 (obligation): walk only on the left side of the roadway or its shoulder facing traffic which may approach from the opposite direction

  Elements (span → atoms, derived):
    p1: atoms ['st.sidewalk', 'st.on_way', 'st.highway', 'st.region_geometry'], derived []
    p2: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    p3: atoms ['rel.occupies', 'st.travel_region', 'st.lane', 'st.roadway', 'st.shoulder'], derived ['drv.motion.moves_along_carrier']
    p6: atoms ['rel.occupies', 'st.travel_region', 'st.lane', 'st.roadway', 'st.shoulder'], derived ['drv.motion.moves_against_carrier']

  How each span is written:
    p2: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
    p4: the assumption `asm.within_city_limits` (a street is a highway within a city).
    p3: a highway h (quantifier of kind `highway`) and a carrier c (quantifier of kind
        `travel_region`) that s occupies (`rel_occupies`) and that lies on h (`st_on_way c h`);
        c is a lane (some `lane` region is c), or, where s occupies no lane, a roadway or a
        shoulder (some `roadway` / `shoulder` region is c) — the `st.lane_direction` guard;
        s moves along c (`drv_motion_moves_along_carrier`).
    p1: no sidewalk region lying on h (`st_on_way w h`) is within p.sidewalk_reach of s's body
        (`st_region_geometry_distance s w`).
    p5: no impassable section lying on h is on s's left (`prim_region_lateral_offset s i > 0`)
        within p.obstruction_reach of s's body (`st_region_geometry_distance s i`).
    p6: for every highway h and every carrier c of the applicability's selection (s occupies c,
        c lies on h, c is a lane or, where s occupies no lane, a roadway or shoulder, s moves
        along c), s moves against c's designated direction (`drv_motion_moves_against_carrier`).
        The highway-level conditions (p1, p5) are not repeated in the obligation: the
        applicability already decides them, and the carrier is fixed by its own selection.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_30_100

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pObstructionReach : Term := .param "p.obstruction_reach"
def pPedestrianAlongWayTolerance : Term := .param "p.pedestrian_along_way_tolerance"
def pSidewalkReach : Term := .param "p.sidewalk_reach"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- `c` is a carrier s walks on: a lane, or, where s occupies no lane, a roadway or a shoulder. -/
def isCarrier (c : String) : Formula :=
  .or (.existsRegion (.lit "lane") "cl" (.same (.var "cl") (.var c)))
    (.and (.not (.existsRegion (.lit "lane") "ol" (.atom "rel_occupies" [vS, .var "ol"] [])))
      (.or (.existsRegion (.lit "roadway") "cr" (.same (.var "cr") (.var c)))
           (.existsRegion (.lit "shoulder") "cs" (.same (.var "cs") (.var c)))))

/-- s walks along and upon carrier `c` lying on highway `h`. -/
def walksAlong (h c : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var c] [])
    (.and (.atom "st_on_way" [.var c, .var h] [])
      (.and (isCarrier c)
        (.derived "drv_motion_moves_along_carrier" [vS, .var c]
          [pHaltSpeedTolerance, pPedestrianAlongWayTolerance])))

/-- p1: no sidewalk lying on `h` within p.sidewalk_reach of s's body. -/
def noSidewalk (h : String) : Formula :=
  .not (.existsRegion (.lit "sidewalk") "w"
    (.and (.atom "st_on_way" [.var "w", .var h] [])
      (.cmp (.measure "st_region_geometry_distance" [vS, .var "w"]) .le pSidewalkReach)))

/-- p5: walking on the left is practicable: no impassable section lying on `h` on s's left within
    p.obstruction_reach of s's body. -/
def practicable (h : String) : Formula :=
  .not (.existsRegion (.lit "impassable_section") "i"
    (.and (.atom "st_on_way" [.var "i", .var h] [])
      (.and (.cmp (.quantity "prim_region_lateral_offset" [vS, .var "i"] []) .gt zeroMetres)
        (.cmp (.measure "st_region_geometry_distance" [vS, .var "i"]) .le pObstructionReach))))

/-- Applicability: p1 (condition): Where sidewalks are not provided; p3 (trigger): walking along and upon; p4 (trigger): a street -/
def applicability : Formula :=
  .and (.asm "asm.within_city_limits")
    (.existsRegion (.lit "highway") "h"
      (.and (.existsRegion (.lit "travel_region") "c" (walksAlong "h" "c"))
        (.and (noSidewalk "h") (practicable "h"))))

/-- Obligation: p5 (standard): shall, when practicable,; p6 (obligation): walk only on the left side of the roadway or its shoulder facing traffic which may approach from the opposite direction -/
def obligation : Formula :=
  .forallRegion (.lit "highway") "h"
    (.forallRegion (.lit "travel_region") "c"
      (.implies (walksAlong "h" "c")
        (.derived "drv_motion_moves_against_carrier" [vS, .var "c"]
          [pHaltSpeedTolerance, pPedestrianAlongWayTolerance])))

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
          concepts := ["prim.region_lateral_offset", "st.impassable_section", "st.on_way", "st.region_geometry"]
          params := ["p.obstruction_reach"]
          convention := "Walking on the left is practicable unless the ground on that side cannot be walked at hand: an impassable section (st.impassable_section 'a section of a sidewalk, or of the ground beside a roadway where a pedestrian would walk, that a pedestrian cannot traverse on foot') lying on h (st.on_way) on s's left (prim.region_lateral_offset positive) within p.obstruction_reach of s's body (st.region_geometry) ('ground distance between a pedestrian's body and an impassable section ... within which the pedestrian has come up to it or walks alongside it')."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_30_100
