/-
  drv.interaction.follows — Road user a follows road user b at the observation: b is ahead of a in the same lane along the lane direction (rel.ahead_behind_in_lane), their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned), and no third road user of the scene, of whatever class, is ahead of a and behind b in that lane, so that b is the road user immediately ahead of a. False where b is not ahead of a in a shared lane, where their headings are not aligned, or where another road user lies between them; unknown where one of these relations is unobserved. Not denoted: the distance between them or whether it is enough, a road user ahead in another lane, an oncoming road user, or one ahead outside any lane.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    b is ahead of a in the same lane along the lane direction (rel.ahead_behind_in_lane): atoms ['rel.ahead_behind_in_lane'], concepts []
    their headings are aligned (rel.same_direction: atoms ['rel.same_direction'], concepts []
    no third road user of the scene, of whatever class, is ahead of a and behind b in that lane: atoms ['rel.ahead_behind_in_lane'], concepts []

  How they are written:
    - "b is ahead of a in the same lane": rel_ahead_behind_in_lane(b, a) — its first argument is the
      one ahead.
    - "their headings are aligned": rel_same_direction(a, b; heading_tolerance).
    - "no third road user ... ahead of a and behind b in that lane": for every road user c of the
      scene, not (c ahead of a in a shared lane and b ahead of c in a shared lane). The quantifier
      keeps its full range (every road user, whatever its class), as the contract states it. a and b
      fall in its range but can never satisfy the conjunction (no road user is ahead of itself), so
      the formula excludes them by no `same` test.
  The three are conjoined: false where one is false, unknown where one is unknown and none false.
  No choice beyond the contract's words was needed, so no narrowing is declared.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.interaction.follows

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aA : Arg := .var "a"
def aB : Arg := .var "b"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pHeadingTolerance : Term := .param "heading_tolerance"

/-- `b` ahead of `a` in a shared lane, along the lane direction. -/
def bAheadOfA : Formula := .atom "rel_ahead_behind_in_lane" [aB, aA] []

/-- Their headings aligned within `heading_tolerance` (a cosine). -/
def aligned : Formula := .atom "rel_same_direction" [aA, aB] [pHeadingTolerance]

/-- No road user of the scene, whatever its class, ahead of `a` and behind `b` in the lane. The
    quantifier ranges over every road user, `a` and `b` included: neither can be strictly ahead of
    itself (`rel_ahead_behind_in_lane` of a road user and itself is never true), so the two need no
    exclusion and only a third road user can lie between them. -/
def noneBetween : Formula :=
  .forallUser "c"
    (.not (.and (.atom "rel_ahead_behind_in_lane" [.var "c", aA] [])
                (.atom "rel_ahead_behind_in_lane" [aB, .var "c"] [])))

def body : Formula := .and bAheadOfA (.and aligned noneBetween)

def concept : Concept :=
  { id := "drv.interaction.follows"
    contract := "Road user a follows road user b at the observation: b is ahead of a in the same lane along the lane direction (rel.ahead_behind_in_lane), their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned), and no third road user of the scene, of whatever class, is ahead of a and behind b in that lane, so that b is the road user immediately ahead of a. False where b is not ahead of a in a shared lane, where their headings are not aligned, or where another road user lies between them; unknown where one of these relations is unobserved. Not denoted: the distance between them or whether it is enough, a road user ahead in another lane, an oncoming road user, or one ahead outside any lane."
    definition := none
    args := [("a", .track), ("b", .track)]
    params := [⟨"heading_tolerance", .ratio⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.interaction.follows
