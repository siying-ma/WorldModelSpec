/-
  drv.interaction.side_by_side — Two distinct road users travel side by side the same way at the observation: `a` and `b` are not the same road user (a track paired with itself is never side by side), their headings are aligned within the same-direction tolerance (rel.same_direction), and the projections of their footprints on the heading of `a` share a length greater than zero (rel.longitudinal_overlap above zero), so that neither is wholly ahead of or wholly behind the other along that heading. A relation at one observation; it holds at every observation at which these hold and at none at which they do not. Unknown where the headings or the overlap are not observed. Not denoted: the lateral separation of the two bodies or the lanes they occupy, contact between them (rel.contact), which of them moves faster, or an overtaking as a whole, which a caller reads by when the relation holds.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    Two distinct road users: atoms [], concepts []
    their headings are aligned within the same-direction tolerance (rel.same_direction): atoms ['rel.same_direction'], concepts []
    the projections of their footprints on the heading of `a` share a length greater than zero (rel.longitudinal_overlap above zero): atoms ['rel.longitudinal_overlap'], concepts []

  No magnitude below is this file's own: parameters are formals the caller fills.

  How the body writes it:
    distinct     ¬ same(a, b)
    aligned      rel_same_direction(a, b; same_direction_tolerance)
    overlapping  rel_longitudinal_overlap(a, b) > 0 m
    body         distinct ∧ aligned ∧ overlapping
  `a` is the first argument of rel_longitudinal_overlap, the subject on whose heading the
  footprints are projected, as the contract states. The only literal is zero (in metres, the
  atom's unit). No narrowing: every element is written as the record maps it.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.interaction.side_by_side

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aA : Arg := .var "a"
def aB : Arg := .var "b"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pSameDirectionTolerance : Term := .param "same_direction_tolerance"

/-- `a` and `b` are not the same road user. -/
def distinct : Formula := .not (.same aA aB)

/-- Their headings are aligned within the same-direction tolerance. -/
def aligned : Formula := .atom "rel_same_direction" [aA, aB] [pSameDirectionTolerance]

/-- The projections of their footprints on the heading of `a` share a length greater than zero. -/
def overlapping : Formula :=
  .cmp (.measure "rel_longitudinal_overlap" [aA, aB]) .gt (.lit Q.zero .metre)

def body : Formula := .and distinct (.and aligned overlapping)

def concept : Concept :=
  { id := "drv.interaction.side_by_side"
    contract := "Two distinct road users travel side by side the same way at the observation: `a` and `b` are not the same road user (a track paired with itself is never side by side), their headings are aligned within the same-direction tolerance (rel.same_direction), and the projections of their footprints on the heading of `a` share a length greater than zero (rel.longitudinal_overlap above zero), so that neither is wholly ahead of or wholly behind the other along that heading. A relation at one observation; it holds at every observation at which these hold and at none at which they do not. Unknown where the headings or the overlap are not observed. Not denoted: the lateral separation of the two bodies or the lanes they occupy, contact between them (rel.contact), which of them moves faster, or an overtaking as a whole, which a caller reads by when the relation holds."
    definition := none
    args := [("a", .track), ("b", .track)]
    params := [⟨"same_direction_tolerance", .ratio⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.interaction.side_by_side
