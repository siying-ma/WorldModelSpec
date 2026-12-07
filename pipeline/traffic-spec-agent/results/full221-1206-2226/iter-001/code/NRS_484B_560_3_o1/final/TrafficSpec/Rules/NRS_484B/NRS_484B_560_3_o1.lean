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
    y5: atoms ['rel.occupies', 'st.travel_region', 'st.highway', 'st.on_way', 'kin.heading'], derived []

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

-- TODO(code): class formulas, applicability and obligation — from the node's elements,
-- operationalizations and compositions, using only the claimed names. `.tt` is the placeholder.

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- y3: s is at railroad crossing `r`: its footprint overlaps `r`, or `r` lies ahead of s along a
    carrier s occupies, within the crossing's queue reach of s's body. -/
def atCrossing : Formula :=
  .and (.atom "st_railway_crossing_kind" [.var "r", .lit "railroad"] [])
    (.or (.atom "rel_occupies" [vS, .var "r"] [])
      (.and
        (.existsRegion (.lit "travel_region") "l"
          (.and (.atom "rel_occupies" [vS, .var "l"] [])
            (.cmp (.quantity "prim_region_offset_along" [vS, .var "r", .var "l"] []) .gt zeroMetres)))
        (.cmp (.measure "st_region_geometry_distance" [vS, .var "r"]) .le pCrossingQueueReach)))

/-- Applicability: y2 (trigger): When stopping is required; y3 (trigger): at a railroad crossing -/
def applicability : Formula :=
  .and (.requiredBy .halt "s")
    (.existsRegion (.lit "railway_crossing") "r" atCrossing)

/-- Obligation: y5 (obligation): shall keep as far to the right of the highway; y6 (standard): as possible.
    NOT WRITTEN: the record's obligation needs the lane's designated direction (st.lane_direction)
    and its rightmost-of-direction position (st.lane_adjacency), neither of which the node claims;
    see task_result.md. -/
def obligation : Formula := .tt  -- blocked: node mapping defect on y5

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
          convention := "keeping right is possible unless a road user of traffic stands or travels abreast of s on its right in the adjacent line (drv.interaction.abreast with heading tolerance p.following_heading_tolerance and lateral gap p.adjacent_line_lateral_gap, rel.bearing of it from s to the right); where one does, s is as far right as it can be"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_560_3_o1
