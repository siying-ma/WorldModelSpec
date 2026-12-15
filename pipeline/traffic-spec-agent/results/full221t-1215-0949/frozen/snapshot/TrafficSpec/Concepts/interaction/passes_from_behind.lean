/-
  drv.interaction.passes_from_behind — Road user a passes road user b from behind at the observation: a draws wholly ahead of b, measured along b's heading, having come up from wholly behind b. It is an event, true at the observation at which a lies wholly ahead of b along b's heading and did not at the observation before, where a lay wholly behind b at some earlier observation and was not wholly behind it at any observation since, and where the headings of a and b are aligned at the observation (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned). Wholly ahead: a lies in front of b in b's frame (rel.bearing of a from b, longitudinal component positive) and the projections of the two bodies on b's heading share no length (rel.longitudinal_overlap of b and a, negative); wholly behind: the longitudinal component negative and no shared length. False at every other observation; unknown where the bearing, the overlap or the alignment, at the observation or at an observation the history depends on, is unobserved. Not denoted: on which side or in which lane a passes, how close it passes, whether b is moving or at rest, a road user moving the other way, or a road user never wholly behind b in the recording.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    rel.bearing of a from b, longitudinal component positive: atoms ['rel.bearing'], concepts []
    rel.longitudinal_overlap of b and a, negative: atoms ['rel.longitudinal_overlap'], concepts []
    rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned: atoms ['rel.same_direction'], concepts []

  No magnitude below is this file's own: parameters are formals the caller fills.

  How the words are written:
    - "rel.bearing of a from b, longitudinal component positive" / "negative": the Boolean
      accessor `rel_bearing b a "ahead"` / `"behind"` (b as the frame, a the other), which is the
      longitudinal component of the bearing compared with zero.
    - "rel.longitudinal_overlap of b and a, negative": `rel_longitudinal_overlap b a < 0` (b's
      heading as the axis); the zero is the comparison's, no magnitude.
    - "aligned (rel.same_direction, with heading_tolerance …)": `rel_same_direction a b` with the
      formal parameter as its cosine tolerance.
    - "true at the observation at which a lies wholly ahead … and did not at the observation
      before": `rises wholly-ahead`.
    - "a lay wholly behind b at some earlier observation and was not wholly behind it at any
      observation since": `since (¬ wholly-behind) wholly-behind`; at an observation where a is
      wholly ahead it is not wholly behind, so the observation `since` finds is an earlier one.
  No choice beyond the contract's words: no narrowing.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.interaction.passes_from_behind

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aA : Arg := .var "a"
def aB : Arg := .var "b"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pHeadingTolerance : Term := .param "heading_tolerance"

/-- The projections of the two bodies on b's heading share no length (rel.longitudinal_overlap of
    b and a, negative). -/
def noSharedLength : Formula :=
  .cmp (.measure "rel_longitudinal_overlap" [aB, aA]) .lt (.lit Q.zero .metre)

/-- Wholly ahead: a in front of b in b's frame (rel.bearing of a from b, longitudinal component
    positive) and no shared length. -/
def whollyAhead : Formula :=
  .and (.atom "rel_bearing" [aB, aA, .lit "ahead"] []) noSharedLength

/-- Wholly behind: the longitudinal component of the bearing of a from b negative and no shared
    length. -/
def whollyBehind : Formula :=
  .and (.atom "rel_bearing" [aB, aA, .lit "behind"] []) noSharedLength

/-- The headings of a and b aligned at the observation. -/
def aligned : Formula :=
  .atom "rel_same_direction" [aA, aB] [pHeadingTolerance]

/-- The event: aligned here, wholly ahead here and not at the observation before (`rises`), and
    wholly behind at some earlier observation with not wholly behind at any observation since
    (`since`, whose anchor lies before the observation since a wholly-ahead a is not wholly behind). -/
def body : Formula :=
  .and aligned
    (.and (.rises whollyAhead)
      (.since (.not whollyBehind) whollyBehind))

def concept : Concept :=
  { id := "drv.interaction.passes_from_behind"
    contract := "Road user a passes road user b from behind at the observation: a draws wholly ahead of b, measured along b's heading, having come up from wholly behind b. It is an event, true at the observation at which a lies wholly ahead of b along b's heading and did not at the observation before, where a lay wholly behind b at some earlier observation and was not wholly behind it at any observation since, and where the headings of a and b are aligned at the observation (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned). Wholly ahead: a lies in front of b in b's frame (rel.bearing of a from b, longitudinal component positive) and the projections of the two bodies on b's heading share no length (rel.longitudinal_overlap of b and a, negative); wholly behind: the longitudinal component negative and no shared length. False at every other observation; unknown where the bearing, the overlap or the alignment, at the observation or at an observation the history depends on, is unobserved. Not denoted: on which side or in which lane a passes, how close it passes, whether b is moving or at rest, a road user moving the other way, or a road user never wholly behind b in the recording."
    definition := none
    args := [("a", .track), ("b", .track)]
    params := [⟨"heading_tolerance", .ratio⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.interaction.passes_from_behind
