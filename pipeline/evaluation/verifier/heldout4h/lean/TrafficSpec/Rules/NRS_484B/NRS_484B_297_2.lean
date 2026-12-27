/-
  NRS_484B_297_2 — NRS-484B-297-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    S1 (boilerplate): 2.
    S2 (reference): Except as otherwise provided in subsection 6 [NRS-484B-297-6]
    S3 (subject): pedestrians
    S4 (trigger): walking along highways
    S5 (condition): where sidewalks are not provided
    S6 (obligation): shall walk on the left side of those highways facing the approaching traffic

  Elements (span → atoms, derived):
    S3: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    S4: atoms ['rel.occupies', 'st.lane', 'st.roadway', 'st.shoulder', 'st.travel_region', 'st.highway', 'st.on_way', 'st.sidewalk'], derived ['drv.motion.moves_along_carrier']
    S5: atoms ['st.sidewalk', 'st.on_way', 'st.highway', 'st.region_geometry'], derived []
    S6: atoms ['rel.occupies', 'st.lane', 'st.roadway', 'st.shoulder', 'st.travel_region'], derived ['drv.motion.moves_against_carrier']

  Compositions (span → node, as, map):
    S2: NRS_484B_297_6_o1 as exception map {'s': 's'}
    S2: NRS_484B_297_6_o2 as exception map {'s': 's'}

  Written:
    S3: the binder class is `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
    S4: for some highway h (quantifier over `highway`), some travel region c that s overlaps
        (rel_occupies), lying on h (st_on_way), and that is a carrier as st.lane_direction
        prescribes — a lane s overlaps, or, where s overlaps no lane, a roadway or shoulder s
        overlaps (kind quantifiers with `same`) — and s moves along c
        (drv_motion_moves_along_carrier with p.halt_speed_tolerance,
        p.pedestrian_along_way_tolerance); s overlaps no sidewalk.
    S5: every sidewalk lying on h is farther than p.sidewalk_reach from s's body
        (st_region_geometry_distance > p.sidewalk_reach).
    S2: `.not (.ruleApplies …)` of NRS_484B_297_6_o1 and NRS_484B_297_6_o2, s ↦ s.
    S6: for every highway h of the whole S4/S5 selection, rewritten in the obligation, every carrier
        k of s on h (same carrier selection) satisfies drv_motion_moves_against_carrier.
  Choices: "overlaps no lane" is read of every lane, as the record writes it (not only lanes on h).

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

/-- s's footprint overlaps region `r` (rel.occupies). -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

/-- Region `r` lies on the highway `h` (st.on_way). -/
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []

/-- `c` is a carrier of s in the sense of st.lane_direction: a lane s overlaps, or, where s overlaps
    no lane, a roadway or shoulder s overlaps. -/
def isCarrier (c : String) : Formula :=
  .or (.existsRegion (.lit "lane") "l" (.and (occ "l") (.same (.var c) (.var "l"))))
      (.and (.forallRegion (.lit "lane") "l" (.not (occ "l")))
            (.or (.existsRegion (.lit "roadway") "r" (.and (occ "r") (.same (.var c) (.var "r"))))
                 (.existsRegion (.lit "shoulder") "r" (.and (occ "r") (.same (.var c) (.var "r"))))))

/-- `c` is a carrier of s lying on highway `h` that s's footprint overlaps. -/
def carrierOn (c h : String) : Formula :=
  .and (occ c) (.and (onWay c h) (isCarrier c))

/-- S4: s moves along carrier `c`, in either sense. -/
def alongCarrier (c : String) : Formula :=
  .derived "drv_motion_moves_along_carrier" [vS, .var c] [pHaltSpeedTolerance, pPedestrianAlongWayTolerance]

/-- S6: s moves along carrier `c` against its designated direction. -/
def againstCarrier (c : String) : Formula :=
  .derived "drv_motion_moves_against_carrier" [vS, .var c] [pHaltSpeedTolerance, pPedestrianAlongWayTolerance]

/-- S4: s overlaps no sidewalk. -/
def noSidewalkOverlap : Formula :=
  .forallRegion (.lit "sidewalk") "w" (.not (occ "w"))

/-- S5: every sidewalk lying on `h` is farther than p.sidewalk_reach from s's body. -/
def noSidewalkProvided (h : String) : Formula :=
  .forallRegion (.lit "sidewalk") "w"
    (.implies (onWay "w" h)
      (.cmp (.measure "st_region_geometry_distance" [vS, .var "w"]) .gt pSidewalkReach))

/-- The record's whole selection of the highway `h`: s walks along a carrier lying on `h`, overlaps
    no sidewalk, and no sidewalk of `h` lies within reach. -/
def highwaySelected (h : String) : Formula :=
  .and (.existsRegion (.lit "travel_region") "c" (.and (carrierOn "c" h) (alongCarrier "c")))
    (.and noSidewalkOverlap (noSidewalkProvided h))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- Applicability: S4 (trigger): walking along highways; S5 (condition): where sidewalks are not provided;
    S2: except as subsection 6 provides. -/
def applicability : Formula :=
  .and (.existsRegion (.lit "highway") "h" (highwaySelected "h"))
    (.and (.not (.ruleApplies "NRS_484B_297_6_o1" [("s", "s")]))
          (.not (.ruleApplies "NRS_484B_297_6_o2" [("s", "s")])))

/-- Obligation: S6 (obligation): shall walk on the left side of those highways facing the approaching traffic -/
def obligation : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (highwaySelected "h")
      (.forallRegion (.lit "travel_region") "k"
        (.implies (carrierOn "k" "h") (againstCarrier "k"))))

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
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_297_2
