/-
  NRS_484B_297_1 — NRS-484B-297-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    S1 (boilerplate): 1.
    S2 (reference): Except as otherwise provided in subsection 6 [NRS-484B-297-6]
    S3 (condition): where sidewalks are provided
    S4 (subject): it is unlawful for any pedestrian
    S5 (obligation): to walk along and upon an adjacent highway

  Elements (span → atoms, derived):
    S3: atoms ['st.sidewalk', 'st.on_way', 'st.highway', 'st.region_geometry'], derived []
    S4: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    S5: atoms ['rel.occupies', 'st.lane', 'st.roadway', 'st.shoulder', 'st.travel_region', 'st.highway', 'st.on_way', 'st.sidewalk'], derived ['drv.motion.moves_along_carrier']

  Compositions (span → node, as, map):
    S2: NRS_484B_297_6_o1 as exception map {'s': 's'}
    S2: NRS_484B_297_6_o2 as exception map {'s': 's'}

  How each span is written:
    S4: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"` as the class of `s`.
    S5 (where): a carrier `c` is a travel region (quantifier over `travel_region`) that `s` occupies
        (`rel_occupies`) and that lies on the highway `h` (`st_on_way c h`), and that is a lane
        (some `lane` region is `c`), or, where `s` occupies no lane at all, a roadway or a shoulder
        (some `roadway` / `shoulder` region is `c`): the record's "the lanes it overlaps, and the
        roadways and shoulders only where it overlaps no lane". `s` occupies no `sidewalk`.
    S3: some `sidewalk` lying on the same `h` (`st_on_way w h`) is within `p.sidewalk_reach` of
        `s`'s body (`st_region_geometry_distance s w`).
    S5 (duty): for every highway `h` and carrier `c` so selected (the whole selection of `h`,
        sidewalk within reach included, is written again in the obligation), `s` does not move
        along `c` (`drv_motion_moves_along_carrier s c` with `p.halt_speed_tolerance`,
        `p.pedestrian_along_way_tolerance` is false).
    S2: `.not (.ruleApplies …)` of each of NRS_484B_297_6_o1 and NRS_484B_297_6_o2, map s ↦ s, in
        the applicability.
  No choice beyond the record's was made: no narrowing of this file's own.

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
def vC : Arg := .var "c"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- `s` overlaps no lane at all. -/
def occupiesNoLane : Formula :=
  .not (.existsRegion (.lit "lane") "nl" (.atom "rel_occupies" [vS, .var "nl"] []))

/-- The travel region `c` is a lane, or, where `s` overlaps no lane, a roadway or a shoulder. -/
def carrierKind : Formula :=
  .or (.existsRegion (.lit "lane") "kl" (.same (.var "kl") vC))
      (.and occupiesNoLane
        (.or (.existsRegion (.lit "roadway") "kr" (.same (.var "kr") vC))
             (.existsRegion (.lit "shoulder") "ks" (.same (.var "ks") vC))))

/-- `c` is a carrier `s` overlaps on the highway `h` (S5). -/
def carrierOn : Formula :=
  .and (.atom "rel_occupies" [vS, vC] [])
    (.and (.atom "st_on_way" [vC, vH] []) carrierKind)

/-- Some sidewalk lying on `h` is within the reach of `s`'s body (S3). -/
def sidewalkProvided : Formula :=
  .existsRegion (.lit "sidewalk") "w"
    (.and (.atom "st_on_way" [.var "w", vH] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, .var "w"]) .le pSidewalkReach))

/-- `s` overlaps no sidewalk. -/
def offSidewalk : Formula :=
  .not (.existsRegion (.lit "sidewalk") "ow" (.atom "rel_occupies" [vS, .var "ow"] []))

/-- Applicability: S3 (condition): where sidewalks are provided; S5's place; S2's exceptions. -/
def applicability : Formula :=
  .and
    (.existsRegion (.lit "highway") "h"
      (.and (.existsRegion (.lit "travel_region") "c" carrierOn) sidewalkProvided))
    (.and offSidewalk
      (.and (.not (.ruleApplies "NRS_484B_297_6_o1" [("s", "s")]))
            (.not (.ruleApplies "NRS_484B_297_6_o2" [("s", "s")]))))

/-- Obligation: S5 (obligation): to walk along and upon an adjacent highway -/
def obligation : Formula :=
  .forallRegion (.lit "highway") "h"
    (.forallRegion (.lit "travel_region") "c"
      (.implies (.and carrierOn sidewalkProvided)
        (.not (.derived "drv_motion_moves_along_carrier" [vS, vC]
                 [pHaltSpeedTolerance, pPedestrianAlongWayTolerance]))))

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
