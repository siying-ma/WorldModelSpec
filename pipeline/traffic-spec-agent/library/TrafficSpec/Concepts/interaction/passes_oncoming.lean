/-
  drv.interaction.passes_oncoming — Road users a and b pass each other travelling opposite ways at the observation: their bodies are abreast, the projections of the two bodies on a's heading sharing a length (rel.longitudinal_overlap of a and b above zero), and their headings are opposed (rel.oncoming, with heading_tolerance the cosine of the largest angle off exactly opposed still counted as opposed). It is a state at the observation: false where the projections share no length or where the headings are not opposed; unknown where the overlap or the relation of the headings is unobserved. Not denoted: on which side of a the road user b lies, the lateral gap between them, whether either moves or how fast, the lane or region either occupies, or the class of either.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    their bodies are abreast, the projections of the two bodies on a's heading sharing a length: atoms ['rel.longitudinal_overlap'], concepts []
    their headings are opposed: atoms ['rel.oncoming'], concepts []

  Written: `rel_longitudinal_overlap a b > 0` (`.cmp … .gt` zero, in metres) and
  `rel_oncoming a b [heading_tolerance]`, joined by `.and`. "above zero" is `gt`; the conjunction is
  false where either element is false and unknown where one is unknown and the other not false. No
  choice was left open: no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.interaction.passes_oncoming

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aA : Arg := .var "a"
def aB : Arg := .var "b"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pHeadingTolerance : Term := .param "heading_tolerance"

/-- "their bodies are abreast, the projections of the two bodies on a's heading sharing a length":
    the signed longitudinal overlap of `a` and `b` above zero (`gt`); unknown where it is unobserved. -/
def abreast : Formula :=
  .cmp (.measure "rel_longitudinal_overlap" [aA, aB]) .gt (.lit Q.zero .metre)

/-- "their headings are opposed": `rel_oncoming` of `a` and `b` with the formal tolerance. -/
def opposed : Formula := .atom "rel_oncoming" [aA, aB] [pHeadingTolerance]

/-- Both at the observation: a state, the conjunction of the two elements. -/
def body : Formula := .and abreast opposed

def concept : Concept :=
  { id := "drv.interaction.passes_oncoming"
    contract := "Road users a and b pass each other travelling opposite ways at the observation: their bodies are abreast, the projections of the two bodies on a's heading sharing a length (rel.longitudinal_overlap of a and b above zero), and their headings are opposed (rel.oncoming, with heading_tolerance the cosine of the largest angle off exactly opposed still counted as opposed). It is a state at the observation: false where the projections share no length or where the headings are not opposed; unknown where the overlap or the relation of the headings is unobserved. Not denoted: on which side of a the road user b lies, the lateral gap between them, whether either moves or how fast, the lane or region either occupies, or the class of either."
    definition := none
    args := [("a", .track), ("b", .track)]
    params := [⟨"heading_tolerance", .ratio⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.interaction.passes_oncoming
