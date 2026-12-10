/-
  drv.interaction.follows — Road user a follows road user b at the observation: b is ahead of a in the same lane along the lane direction (rel.ahead_behind_in_lane), their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned), and no third road user of the scene, of whatever class, is ahead of a and behind b in that lane, so that b is the road user immediately ahead of a. A road user lies between them in that lane where it is ahead of a and b is ahead of it (rel.ahead_behind_in_lane) and its footprint overlaps a lane (st.lane, or a kind refining it) that the footprints of a and b both overlap (rel.occupies); a road user that is ahead of a or behind b only through another lane, its footprint on no lane a and b share, does not lie between them. False where b is not ahead of a in a shared lane, where their headings are not aligned, or where another road user lies between them in that lane; unknown where one of these relations is unobserved and could change the answer. Not denoted: the distance between them or whether it is enough, a road user ahead in another lane, an oncoming road user, or one ahead outside any lane.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    b is ahead of a in the same lane along the lane direction (rel.ahead_behind_in_lane): atoms ['rel.ahead_behind_in_lane'], concepts []
    their headings are aligned (rel.same_direction: atoms ['rel.same_direction'], concepts []
    no third road user of the scene, of whatever class, is ahead of a and behind b in that lane: atoms ['rel.ahead_behind_in_lane'], concepts []
    its footprint overlaps a lane (st.lane, or a kind refining it) that the footprints of a and b both overlap (rel.occupies): atoms ['st.lane', 'rel.occupies'], concepts []

  How they are written:
  - b ahead of a: `rel_ahead_behind_in_lane b a` (the atom already requires a lane both occupy).
  - aligned: `rel_same_direction a b [heading_tolerance]`, the parameter passed through.
  - nothing between: `¬ ∃ c (a road user of the scene, any class, the bound a and b included)`
    with `rel_ahead_behind_in_lane c a`, `rel_ahead_behind_in_lane b c`, and some region l of
    kind `lane` (the quantifier ranges over lanes and kinds refining lane, and regions that may be
    lanes) with `rel_occupies a l`, `rel_occupies b l`, `rel_occupies c l`. a and b themselves
    never satisfy it (a road user is never ahead of itself), so no `same` exclusion is written.
  Kleene connectives give the unknowns the contract names.
  No choice was left open beyond these spellings.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.interaction.follows

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aA : Arg := .var "a"
def aB : Arg := .var "b"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pHeadingTolerance : Term := .param "heading_tolerance"

/-- `x` is ahead of `y` in a lane they share, along the lane direction. -/
def aheadInLane (x y : Arg) : Formula := .atom "rel_ahead_behind_in_lane" [x, y] []

/-- b is ahead of a in the same lane. -/
def bAheadOfA : Formula := aheadInLane aB aA

/-- Their headings are aligned, within heading_tolerance (a cosine). -/
def aligned : Formula := .atom "rel_same_direction" [aA, aB] [pHeadingTolerance]

/-- Road user `c` lies between a and b in that lane: ahead of a, b ahead of it, and its footprint
    overlaps a lane (st.lane or a kind refining it) that the footprints of a and b both overlap. -/
def between (c : Arg) : Formula :=
  .and (aheadInLane c aA)
    (.and (aheadInLane aB c)
      (.existsRegion (.lit "lane") "l"
        (.and (.atom "rel_occupies" [aA, .var "l"] [])
          (.and (.atom "rel_occupies" [aB, .var "l"] [])
            (.atom "rel_occupies" [c, .var "l"] [])))))

/-- No road user of the scene, of whatever class, lies between them. -/
def nothingBetween : Formula := .not (.existsUser "c" (between (.var "c")))

def body : Formula := .and bAheadOfA (.and aligned nothingBetween)

def concept : Concept :=
  { id := "drv.interaction.follows"
    contract := "Road user a follows road user b at the observation: b is ahead of a in the same lane along the lane direction (rel.ahead_behind_in_lane), their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned), and no third road user of the scene, of whatever class, is ahead of a and behind b in that lane, so that b is the road user immediately ahead of a. A road user lies between them in that lane where it is ahead of a and b is ahead of it (rel.ahead_behind_in_lane) and its footprint overlaps a lane (st.lane, or a kind refining it) that the footprints of a and b both overlap (rel.occupies); a road user that is ahead of a or behind b only through another lane, its footprint on no lane a and b share, does not lie between them. False where b is not ahead of a in a shared lane, where their headings are not aligned, or where another road user lies between them in that lane; unknown where one of these relations is unobserved and could change the answer. Not denoted: the distance between them or whether it is enough, a road user ahead in another lane, an oncoming road user, or one ahead outside any lane."
    definition := none
    args := [("a", .track), ("b", .track)]
    params := [⟨"heading_tolerance", .ratio⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.interaction.follows
