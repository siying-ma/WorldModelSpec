/-
  NRS_484B_560_3_o1 — NRS-484B-560-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (boilerplate): 3.
    f2 (trigger): When stopping is required
    f3 (trigger): at a railroad crossing
    f4 (subject): the driver
    f5 (obligation): shall keep as far to the right of the highway
    f6 (standard): as possible
    f7 (sibling): and shall not form two lanes of traffic
    f8 (sibling): unless the highway is marked for four or more lanes of traffic.

  Elements (span → atoms, derived):
    f3: atoms ['rel.occupies', 'st.railway_crossing', 'st.region_geometry'], derived []
    f4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f5: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency', 'st.highway', 'st.on_way'], derived []

  How each span is written:
    f4 — the class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the driver read through
         the vehicle, the record's observable reading).
    f2 — the rule set `required_by halt s`: `.requiredBy .halt "s"`.
    f3 — some region `c` of kind `railway_crossing` whose kind is `railroad`
         (`st_railway_crossing_kind`), which s's footprint overlaps (`rel_occupies s c`) or whose
         ground distance from s's body is at most `p.crossing_queue_reach`
         (`st_region_geometry_distance s c`). Conjoined with f2 in the applicability.
    f5 — some lane `l` (quantifier of kind `lane`) that s occupies (`rel_occupies s l`) and that
         lies (`st_on_way l h`) on a highway `h` (quantifier of kind `highway`) s occupies (the
         highway "on which it is"). Existential over the occupied lanes: "met only where met for
         one it keeps to".
    f6 — the operationalization, for that lane `l`, as a disjunction:
         (a) `l` has no right neighbour of the same direction (no lane `r` with
             `st_lane_adjacency l right r`) and, for every lane `ll` that is `l`'s left neighbour
             (`st_lane_adjacency l left ll`), `drv_position_lateral_intrusion s ll` is at most
             `p.lane_intrusion_tolerance`;
         (b) some lane `rr`, `l`'s right neighbour, is occupied by some other road user `o`
             (`rel_occupies o rr`, `o` not `s`) lying abreast of s
             (`rel_longitudinal_overlap s o > 0`).
  Choices: none beyond the record's own readings.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_560_3_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCrossingQueueReach : Term := .param "p.crossing_queue_reach"
def pLaneIntrusionTolerance : Term := .param "p.lane_intrusion_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- f3: s is at a railroad crossing: it overlaps one, or its body lies within the queue reach of one. -/
def atRailroadCrossing : Formula :=
  .existsRegion (.lit "railway_crossing") "c"
    (.and (.atom "st_railway_crossing_kind" [.var "c", .lit "railroad"] [])
      (.or (.atom "rel_occupies" [vS, .var "c"] [])
        (.cmp (.measure "st_region_geometry_distance" [vS, .var "c"]) .le pCrossingQueueReach)))

/-- Applicability: f2 (trigger): When stopping is required; f3 (trigger): at a railroad crossing -/
def applicability : Formula :=
  .and (.requiredBy .halt "s") atRailroadCrossing

/-- f6 (a): lane `l` is the rightmost of its direction, and s reaches into the lane on its left by
    no more than the tolerance. -/
def rightmostKept : Formula :=
  .and
    (.forallRegion (.lit "lane") "r"
      (.not (.atom "st_lane_adjacency" [.var "l", .lit "right", .var "r"] [])))
    (.forallRegion (.lit "lane") "ll"
      (.implies (.atom "st_lane_adjacency" [.var "l", .lit "left", .var "ll"] [])
        (.cmp (.quantity "drv_position_lateral_intrusion" [vS, .var "ll"] []) .le
          pLaneIntrusionTolerance)))

/-- f6 (b): the right neighbour of lane `l` is taken by another road user abreast of s. -/
def rightNeighbourTaken : Formula :=
  .existsRegion (.lit "lane") "rr"
    (.and (.atom "st_lane_adjacency" [.var "l", .lit "right", .var "rr"] [])
      (.existsUser "o"
        (.and (.not (.same (.var "o") vS))
          (.and (.atom "rel_occupies" [.var "o", .var "rr"] [])
            (.cmp (.measure "rel_longitudinal_overlap" [vS, .var "o"]) .gt zeroMetres)))))

/-- Obligation: f5 (obligation): shall keep as far to the right of the highway; f6 (standard): as possible -/
def obligation : Formula :=
  .existsRegion (.lit "lane") "l"
    (.and (.atom "rel_occupies" [vS, .var "l"] [])
      (.and
        (.existsRegion (.lit "highway") "h"
          (.and (.atom "rel_occupies" [vS, .var "h"] [])
            (.atom "st_on_way" [.var "l", .var "h"] [])))
        (.or rightmostKept rightNeighbourTaken)))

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
          concepts := ["drv.position.lateral_intrusion", "rel.longitudinal_overlap", "rel.occupies", "st.lane", "st.lane_adjacency"]
          params := ["p.lane_intrusion_tolerance"]
          convention := "lane-keeping: s keeps as far right as possible where it occupies the rightmost lane of its direction and its body reaches into the lane on its left by no more than p.lane_intrusion_tolerance (drv.position.lateral_intrusion), or where the right neighbour lane of the lane it occupies is taken by another road user abreast of s (rel.longitudinal_overlap above zero, rel.occupies), leaving it no room further right"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_560_3_o1
