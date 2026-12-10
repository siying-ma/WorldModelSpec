/-
  drv.interaction.in_path_ahead — Road user b lies in road user a's path ahead at the observation: b is in front of a along a's heading and within the width a's body sweeps moving straight on, so that a cannot move straight ahead without coming up to b. Observed as: the bearing of b from a in a's frame (rel.bearing, m) has a positive longitudinal component, and the magnitude of its lateral component is at most half the sum of a's width and b's width (kin.extent, read as full widths). It is a state at the observation: false where b lies beside a, behind a, or farther to the side than that half sum; unknown where the bearing or either width is unobserved. Not denoted: how far ahead b lies or the gap between the bodies, whether either moves or in which direction, the lane or region either occupies, whether a's path bends, or whether the bodies touch.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the bearing of b from a in a's frame (rel.bearing, m) has a positive longitudinal component, and the magnitude of its lateral component: atoms ['rel.bearing'], concepts []
    half the sum of a's width and b's width (kin.extent, read as full widths): atoms ['kin.extent'], concepts []

  Literals the contract states (declared; written through a `Units` constructor):
    0.5 ratio — half the sum of the two widths: the lateral reach of two bodies about their reference points, a geometric constant

  No magnitude below is this file's own: parameters are formals the caller fills.

  Writing (session):
    "positive longitudinal component" → `rel_bearing a b "x"` > 0 (the bearing is stored in a's
      frame as (long, lat), so component x is the longitudinal one, y the lateral one).
    "the magnitude of its lateral component is at most half the sum of a's width and b's width" →
      |`rel_bearing a b "y"`| ≤ 0.5 · (`kin_extent a "width"` + `kin_extent b "width"`); the
      accessor already returns the full width (twice the half-width the trace stores).
    Both are conjoined; an unobserved bearing or width leaves the comparison unknown. No narrowing:
    the contract fixes each comparison and its strictness.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.interaction.in_path_ahead

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aA : Arg := .var "a"
def aB : Arg := .var "b"

/-- The longitudinal component of the bearing of b from a in a's frame (`rel_bearing` component `x`:
    the measured relation stores (long, lat)), m. -/
def longitudinal : Term := .measure "rel_bearing" [aA, aB, .lit "x"]
/-- The lateral component of that bearing (component `y`), m. -/
def lateral : Term := .measure "rel_bearing" [aA, aB, .lit "y"]
/-- Half the sum of a's full width and b's full width (`kin_extent` reads full widths), m. -/
def halfSumWidths : Term :=
  .mul (.lit (Units.ratio 1 2) .ratio)
    (.add (.measure "kin_extent" [aA, .lit "width"]) (.measure "kin_extent" [aB, .lit "width"]))

/-- b in front of a (positive longitudinal component) and within the half sum of the widths to the
    side (|lateral| ≤ (width a + width b) / 2). -/
def body : Formula :=
  .and (.cmp longitudinal .gt (.lit Q.zero .metre))
       (.cmp (.abs lateral) .le halfSumWidths)

def concept : Concept :=
  { id := "drv.interaction.in_path_ahead"
    contract := "Road user b lies in road user a's path ahead at the observation: b is in front of a along a's heading and within the width a's body sweeps moving straight on, so that a cannot move straight ahead without coming up to b. Observed as: the bearing of b from a in a's frame (rel.bearing, m) has a positive longitudinal component, and the magnitude of its lateral component is at most half the sum of a's width and b's width (kin.extent, read as full widths). It is a state at the observation: false where b lies beside a, behind a, or farther to the side than that half sum; unknown where the bearing or either width is unobserved. Not denoted: how far ahead b lies or the gap between the bodies, whether either moves or in which direction, the lane or region either occupies, whether a's path bends, or whether the bodies touch."
    definition := none
    args := [("a", .track), ("b", .track)]
    params := []
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.interaction.in_path_ahead
