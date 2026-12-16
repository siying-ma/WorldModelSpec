/-
  NRS_484B_113_2 — NRS-484B-113-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (subject): The driver of a vehicle:
    g2 (boilerplate): 2.
    g3 (obligation): Shall not back
    g4 (condition): into an intersection
    g5 (condition): on or over a crosswalk
    g6 (condition): or around a
    g7 (condition): street
    g8 (condition): corner
    g9 (boilerplate): and

  Elements (span → atoms, derived):
    g1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    g3: atoms [], derived ['drv.motion.backing']
    g4: atoms ['rel.occupies', 'st.intersection'], derived []
    g5: atoms ['rel.occupies', 'st.crosswalk'], derived []
    g6: atoms ['rel.occupies', 'st.on_way', 'st.highway', 'st.roadway', 'st.lane'], derived ['drv.motion.backing_around_corner']
    g8: atoms ['st.intersection', 'rel.occupies'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_113_2

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pSpeedResolution : Term := .param "p.speed_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    g1: ru_aggregate(x, DEF-NRS-484A-320::vehicle), the binder's class ('driver' read through the
        vehicle's controlled motion: the record's observable reading).
    g3: drv_motion_backing(x; p.speed_resolution), negated in each branch of the obligation.
    g4: for some intersection region i, rises(rel_occupies(x, i)) — x's footprint begins to
        overlap i at this observation; obligation (1) repeats that selection for every i.
    g5: for some crosswalk region c, rel_occupies(x, c); obligation (2) repeats it for every c.
    g6/g8: for some intersection region j, rel_occupies(x, j) or
        drv_motion_backing_around_corner(x, j; p.speed_resolution); obligation (3): for every
        intersection region j, not drv_motion_backing_around_corner(x, j; p.speed_resolution).
    g7: 'street' is the assumption asm.inside_city_limits, conjoined with branch (c) in the
        applicability and guarding obligation (3).
  The applicability is the disjunction (a) ∨ (b) ∨ (c); the obligation the conjunction
  (1) ∧ (2) ∧ (3), each read at the judged observation, as the record states.
  No choice beyond the record's was made: no narrowing of this session's own.
-/

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] []

/-- g3: x is backing. -/
def backing : Formula := .derived "drv_motion_backing" [vX] [pSpeedResolution]

/-- g6/g8: x is backing around a corner of intersection region `j`. -/
def backingAroundCorner (j : String) : Formula :=
  .derived "drv_motion_backing_around_corner" [vX, .var j] [pSpeedResolution]

/-- g7: the ways lie inside city limits (a street). -/
def insideCity : Formula := .asm "asm.inside_city_limits"

/-- g4: x's footprint begins to overlap intersection region `i` here. -/
def entersIntersection (i : String) : Formula := .rises (.atom "rel_occupies" [vX, .var i] [])

/-- g5: x's footprint overlaps crosswalk region `c`. -/
def onCrosswalk (c : String) : Formula := .atom "rel_occupies" [vX, .var c] []

/-- Applicability: g4 (condition): into an intersection; g5 (condition): on or over a crosswalk; g6 (condition): or around a; g7 (condition): street; g8 (condition): corner -/
def applicability : Formula :=
  .or (.existsRegion (.lit "intersection") "i" (entersIntersection "i"))
    (.or (.existsRegion (.lit "crosswalk") "c" (onCrosswalk "c"))
      (.and insideCity
        (.existsRegion (.lit "intersection") "j"
          (.or (.atom "rel_occupies" [vX, .var "j"] []) (backingAroundCorner "j")))))

/-- Obligation: g3 (obligation): Shall not back -/
def obligation : Formula :=
  .and (.forallRegion (.lit "intersection") "i"
          (.implies (entersIntersection "i") (.not backing)))
    (.and (.forallRegion (.lit "crosswalk") "c"
            (.implies (onCrosswalk "c") (.not backing)))
      (.implies insideCity
        (.forallRegion (.lit "intersection") "j" (.not (backingAroundCorner "j")))))

def rule : Rule :=
  { id := "NRS_484B_113_2"
    laws := ["NRS-484B-113-2"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.inside_city_limits"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_113_2
