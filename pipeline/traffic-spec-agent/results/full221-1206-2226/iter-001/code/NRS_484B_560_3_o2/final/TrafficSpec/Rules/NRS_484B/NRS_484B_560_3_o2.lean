/-
  NRS_484B_560_3_o2 — NRS-484B-560-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    y1 (boilerplate): 3.
    y2 (trigger): When stopping is required
    y3 (trigger): at a railroad crossing
    y4 (subject): the driver
    y5 (sibling): shall keep as far to the right of the highway
    y6 (sibling): as possible
    y7 (boilerplate): and
    y8 (obligation): shall not form two lanes of traffic
    y9 (exception): unless the highway is marked for four or more lanes of traffic

  Elements (span → atoms, derived):
    y3: atoms ['st.railway_crossing', 'st.region_geometry', 'rel.occupies', 'st.travel_region', 'prim.region_offset_along'], derived []
    y4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    y8: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.bearing'], derived ['drv.interaction.abreast']
    y9: atoms ['st.travel_region', 'st.lane_marking', 'st.highway', 'st.on_way', 'rel.occupies', 'kin.heading'], derived []

  Literals the text states (each written through its Units constructor):
    y8: 2 count — two
    y9: 4 count — four

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_560_3_o2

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
def clsS : Formula := .tt  -- TODO

/-- Applicability: y2 (trigger): When stopping is required; y3 (trigger): at a railroad crossing; y9 (exception, lifts_duty: negated): unless the highway is marked for four or more lanes of traffic -/
def applicability : Formula := .tt  -- TODO

/-- Obligation: y8 (obligation): shall not form two lanes of traffic -/
def obligation : Formula := .tt  -- TODO

def rule : Rule :=
  { id := "NRS_484B_560_3_o2"
    laws := ["NRS-484B-560-3"]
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

end TrafficSpec.Rules.NRS_484B_560_3_o2
