/-
  drv.interaction.abreast — Road user a rides abreast of road user b at the observation: the two are side by side in one rank, travelling the same way. Observed as: the projections of the two bodies on a's heading share a length (rel.longitudinal_overlap of a and b above zero); their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned); and the gap between their bodies across a's heading (rel.surface_gap, lateral component, m) is at most lateral_gap, the largest spacing at which two bodies side by side still form one rank. It is a state at the observation: false where the projections share no length, where the headings are not aligned or where the lateral gap exceeds lateral_gap; unknown where the overlap, the alignment or the gap is unobserved. Not denoted: whether either road user moves or how fast, the lane or region either occupies, the class of either, or how many road users ride in the same rank.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the projections of the two bodies on a's heading share a length: atoms ['rel.longitudinal_overlap'], concepts []
    their headings are aligned: atoms ['rel.same_direction'], concepts []
    the gap between their bodies across a's heading: atoms ['rel.surface_gap'], concepts []

  Written as the conjunction, at the observation, of
    rel_longitudinal_overlap(a, b) > 0            ("share a length": strictly above zero, as the contract says);
    rel_same_direction(a, b; heading_tolerance)   (the atom's own "cosine above its tolerance");
    rel_surface_gap(a, b, lateral) ≤ lateral_gap  ("at most", a as the subject of the gap's frame).
  Three-valued `and`: false where any conjunct is false, unknown where one is unobserved and none is
  false. No choice was left open by the contract; no narrowing is declared.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.interaction.abreast

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aA : Arg := .var "a"
def aB : Arg := .var "b"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pHeadingTolerance : Term := .param "heading_tolerance"
def pLateralGap : Term := .param "lateral_gap"

/-- "the projections of the two bodies on a's heading share a length": the signed overlap of the
    footprints along a's heading strictly above zero (zero or negative shares no length). -/
def overlapping : Formula :=
  .cmp (.measure "rel_longitudinal_overlap" [aA, aB]) .gt (.lit Q.zero .metre)

/-- "their headings are aligned": the cosine of the angle between the headings above
    heading_tolerance. -/
def aligned : Formula :=
  .atom "rel_same_direction" [aA, aB] [pHeadingTolerance]

/-- "the gap between their bodies across a's heading ... is at most lateral_gap": the lateral
    component of the nearest-point gap, with a as subject. -/
def lateralClose : Formula :=
  .cmp (.measure "rel_surface_gap" [aA, aB, .lit "lateral"]) .le pLateralGap

/-- A state at the observation: the three conditions together. -/
def body : Formula :=
  .and overlapping (.and aligned lateralClose)

def concept : Concept :=
  { id := "drv.interaction.abreast"
    contract := "Road user a rides abreast of road user b at the observation: the two are side by side in one rank, travelling the same way. Observed as: the projections of the two bodies on a's heading share a length (rel.longitudinal_overlap of a and b above zero); their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned); and the gap between their bodies across a's heading (rel.surface_gap, lateral component, m) is at most lateral_gap, the largest spacing at which two bodies side by side still form one rank. It is a state at the observation: false where the projections share no length, where the headings are not aligned or where the lateral gap exceeds lateral_gap; unknown where the overlap, the alignment or the gap is unobserved. Not denoted: whether either road user moves or how fast, the lane or region either occupies, the class of either, or how many road users ride in the same rank."
    definition := none
    args := [("a", .track), ("b", .track)]
    params := [⟨"heading_tolerance", .ratio⟩, ⟨"lateral_gap", .metre⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.interaction.abreast
