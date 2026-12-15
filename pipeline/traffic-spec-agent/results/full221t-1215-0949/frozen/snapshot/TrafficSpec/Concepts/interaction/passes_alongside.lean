/-
  drv.interaction.passes_alongside — Road user a moves past road user b at the observation, side by side with it and faster than it, travelling the same way: the projections of the two bodies on a's heading share a length (rel.longitudinal_overlap of a and b above zero, so that the bodies are abreast), their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned), and a's speed (kin.speed, m/s) exceeds b's speed by more than speed_tolerance, a magnitude that stands only for the source's speed resolution. It is a state at the observation: false where the bodies are not abreast, where the headings are not aligned, or where a's speed does not exceed b's by more than speed_tolerance; unknown where the overlap, the alignment or either speed is unobserved. Not denoted: on which side of b or in which lane a moves, how close a passes, whether a came up from behind b or will draw wholly ahead of it, whether b is moving or at rest, or a road user moving the other way.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the projections of the two bodies on a's heading share a length: atoms ['rel.longitudinal_overlap'], concepts []
    their headings are aligned: atoms ['rel.same_direction'], concepts []
    a's speed (kin.speed, m/s) exceeds b's speed: atoms ['kin.speed'], concepts []

  Written as: rel_longitudinal_overlap(a, b) > 0 (the contract's "above zero", strict) ∧
  rel_same_direction(a, b; heading_tolerance) ∧ kin_speed(a) > kin_speed(b) + speed_tolerance (the
  contract's "by more than", strict). A conjunction, so false where any conjunct is false and unknown
  where one is unobserved and none is false. No choice was left open: no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.interaction.passes_alongside

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aA : Arg := .var "a"
def aB : Arg := .var "b"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pHeadingTolerance : Term := .param "heading_tolerance"
def pSpeedTolerance : Term := .param "speed_tolerance"

/-- Abreast: the projections on a's heading share a length (overlap strictly above zero). -/
def abreast : Formula :=
  .cmp (.measure "rel_longitudinal_overlap" [aA, aB]) .gt (.lit (Units.metres 0) .metre)

/-- Headings aligned, with heading_tolerance the cosine bound. -/
def aligned : Formula :=
  .atom "rel_same_direction" [aA, aB] [pHeadingTolerance]

/-- a's speed exceeds b's by more than speed_tolerance. -/
def faster : Formula :=
  .cmp (.measure "kin_speed" [aA]) .gt (.add (.measure "kin_speed" [aB]) pSpeedTolerance)

/-- The state at the observation: abreast, aligned and faster, all three. -/
def body : Formula := .and abreast (.and aligned faster)

def concept : Concept :=
  { id := "drv.interaction.passes_alongside"
    contract := "Road user a moves past road user b at the observation, side by side with it and faster than it, travelling the same way: the projections of the two bodies on a's heading share a length (rel.longitudinal_overlap of a and b above zero, so that the bodies are abreast), their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned), and a's speed (kin.speed, m/s) exceeds b's speed by more than speed_tolerance, a magnitude that stands only for the source's speed resolution. It is a state at the observation: false where the bodies are not abreast, where the headings are not aligned, or where a's speed does not exceed b's by more than speed_tolerance; unknown where the overlap, the alignment or either speed is unobserved. Not denoted: on which side of b or in which lane a moves, how close a passes, whether a came up from behind b or will draw wholly ahead of it, whether b is moving or at rest, or a road user moving the other way."
    definition := none
    args := [("a", .track), ("b", .track)]
    params := [⟨"heading_tolerance", .ratio⟩, ⟨"speed_tolerance", .metrePerSecond⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.interaction.passes_alongside
