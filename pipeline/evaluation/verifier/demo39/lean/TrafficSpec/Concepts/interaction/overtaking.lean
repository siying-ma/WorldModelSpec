/-
  drv.interaction.overtaking — Road user u is overtaking road user o at the observation: they travel in the same direction (rel.same_direction with heading_tolerance), u's speed (kin.speed) exceeds o's by more than speed_tolerance, and o is not yet behind u: o lies ahead of u along u's heading (the forward component of rel.bearing of o from u is positive) or their bodies overlap along u's heading (rel.longitudinal_overlap not negative). It ends at the observation at which u's speed no longer exceeds o's by more than the tolerance or o is behind u with no overlap. Not denoted: the lane either occupies, a lane change, the clearance between them, or whether the overtaking is lawful or safe.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    they travel in the same direction (rel.same_direction with heading_tolerance): atoms ['rel.same_direction'], concepts []
    u's speed (kin.speed) exceeds o's by more than speed_tolerance: atoms ['kin.speed'], concepts []
    o lies ahead of u along u's heading (the forward component of rel.bearing of o from u is positive): atoms ['rel.bearing'], concepts []
    their bodies overlap along u's heading (rel.longitudinal_overlap not negative): atoms ['rel.longitudinal_overlap'], concepts []

  How each element is written:
    - same direction: `rel_same_direction u o` with `heading_tolerance` as its cosine tolerance.
    - u faster than o by more than the tolerance: `kin_speed u − kin_speed o > speed_tolerance`.
    - o ahead of u: `rel_bearing u o "ahead"`, which is the forward component of the bearing of o
      in u's frame strictly above zero (Semantics: `rel_bearing_ahead`).
    - bodies overlapping along u's heading: `rel_longitudinal_overlap u o ≥ 0` (zero, touching
      projections, counts as "not negative").
    - the "ends at" sentence is the negation of the conjunction, so it needs no formula of its own:
      the body is an observation-wise predicate.
  No choice beyond the contract's words was needed: no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.interaction.overtaking

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"
def aO : Arg := .var "o"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pHeadingTolerance : Term := .param "heading_tolerance"
def pSpeedTolerance : Term := .param "speed_tolerance"

/-- "they travel in the same direction (rel.same_direction with heading_tolerance)". -/
def sameDirection : Formula := .atom "rel_same_direction" [aU, aO] [pHeadingTolerance]

/-- "u's speed (kin.speed) exceeds o's by more than speed_tolerance": the difference of the two
    speeds strictly above the tolerance. -/
def faster : Formula :=
  .cmp (.sub (.measure "kin_speed" [aU]) (.measure "kin_speed" [aO])) .gt pSpeedTolerance

/-- "o lies ahead of u along u's heading (the forward component of rel.bearing of o from u is
    positive)": the `ahead` reading of rel.bearing is exactly that forward component above zero. -/
def ahead : Formula := .atom "rel_bearing" [aU, aO, .lit "ahead"] []

/-- "their bodies overlap along u's heading (rel.longitudinal_overlap not negative)". -/
def overlapping : Formula :=
  .cmp (.measure "rel_longitudinal_overlap" [aU, aO]) .ge (.lit (Units.metres 0) .metre)

/-- The three conditions at the observation; the end the contract states is their failing. -/
def body : Formula := .and sameDirection (.and faster (.or ahead overlapping))

def concept : Concept :=
  { id := "drv.interaction.overtaking"
    contract := "Road user u is overtaking road user o at the observation: they travel in the same direction (rel.same_direction with heading_tolerance), u's speed (kin.speed) exceeds o's by more than speed_tolerance, and o is not yet behind u: o lies ahead of u along u's heading (the forward component of rel.bearing of o from u is positive) or their bodies overlap along u's heading (rel.longitudinal_overlap not negative). It ends at the observation at which u's speed no longer exceeds o's by more than the tolerance or o is behind u with no overlap. Not denoted: the lane either occupies, a lane change, the clearance between them, or whether the overtaking is lawful or safe."
    definition := none
    args := [("u", .track), ("o", .track)]
    params := [⟨"heading_tolerance", .ratio⟩, ⟨"speed_tolerance", .metrePerSecond⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.interaction.overtaking
