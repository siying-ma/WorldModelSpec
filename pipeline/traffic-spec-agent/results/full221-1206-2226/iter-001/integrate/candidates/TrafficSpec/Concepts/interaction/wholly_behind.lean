/-
  drv.interaction.wholly_behind — Road user a lies wholly behind road user b at the observation, measured along b's heading: a is to the rear of b and no part of a's body is abreast of b's. Observed as: a lies to the rear of b in b's frame (rel.bearing of a from b, longitudinal component negative) and the projections of the two bodies on b's heading share no length (rel.longitudinal_overlap of b and a negative). It is a state at the observation: false where a lies ahead of b or where the projections share a length; unknown where the bearing or the overlap is unobserved. Not denoted: how far behind a lies, on which side or in which lane, whether either moves or in which direction, or whether a later passes b.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    a lies to the rear of b in b's frame: atoms ['rel.bearing'], concepts []
    the projections of the two bodies on b's heading share no length: atoms ['rel.longitudinal_overlap'], concepts []

  Written as: (rel_bearing b a "behind") ∧ (rel_longitudinal_overlap b a < 0). Both leaves take b
  as the subject of the relation, so both read b's frame and b's heading, as the contract says.
  The zero of the comparison is the contract's "negative"; no other figure enters. A zero overlap
  (the projections just touching) shares no positive length but is not negative: the contract
  writes "negative", and the body follows it (strict). No narrowing is declared.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.interaction.wholly_behind

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aA : Arg := .var "a"
def aB : Arg := .var "b"

/-- "a lies to the rear of b in b's frame": `rel_bearing` read from b to a (a's position in b's
    heading frame), its longitudinal component negative (the `behind` selector). -/
def toRear : Formula := .atom "rel_bearing" [aB, aA, .lit "behind"] []

/-- "the projections of the two bodies on b's heading share no length": `rel_longitudinal_overlap`
    with b as subject (the axis is b's heading), strictly negative. -/
def noSharedLength : Formula :=
  .cmp (.measure "rel_longitudinal_overlap" [aB, aA]) .lt (.lit Q.zero .metre)

def body : Formula := .and toRear noSharedLength

def concept : Concept :=
  { id := "drv.interaction.wholly_behind"
    contract := "Road user a lies wholly behind road user b at the observation, measured along b's heading: a is to the rear of b and no part of a's body is abreast of b's. Observed as: a lies to the rear of b in b's frame (rel.bearing of a from b, longitudinal component negative) and the projections of the two bodies on b's heading share no length (rel.longitudinal_overlap of b and a negative). It is a state at the observation: false where a lies ahead of b or where the projections share a length; unknown where the bearing or the overlap is unobserved. Not denoted: how far behind a lies, on which side or in which lane, whether either moves or in which direction, or whether a later passes b."
    definition := none
    args := [("a", .track), ("b", .track)]
    params := []
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.interaction.wholly_behind
