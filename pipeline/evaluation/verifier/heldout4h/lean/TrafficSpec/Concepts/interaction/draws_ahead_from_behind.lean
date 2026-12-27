/-
  drv.interaction.draws_ahead_from_behind — Road user a draws ahead of road user b, having come up from behind it, at the observation: an event. It holds at the observation at which b lies wholly behind a, measured along a's heading (drv.interaction.wholly_behind of b and a), and did not at the observation before, where a lay wholly behind b, measured along b's heading (drv.interaction.wholly_behind of a and b), at some earlier observation of the recording and b has lain wholly behind a at no observation from that one up to the observation before this one. It is false at the later observations at which b stays wholly behind a, at every observation at which b does not lie wholly behind a, and where a lay wholly behind b at no earlier observation of the recording. History boundary: the search for the earlier observation at which a lay wholly behind b runs back from the event to the latest earlier observation at which b lay wholly behind a, or to the first observation of the recording where there is none; conduct before the recording is not counted. Unknown where either relation, at the observation, at the one before it or at an observation of that search, is unobserved and could change the answer. Not denoted: on which side a passes b, how close, whether either moves or how fast, the lane or region either occupies, the class of either, or a road user travelling the other way.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    b lies wholly behind a, measured along a's heading: atoms [], concepts ['drv.interaction.wholly_behind']
    a lay wholly behind b, measured along b's heading: atoms [], concepts ['drv.interaction.wholly_behind']

  How they are written:
  - b wholly behind a along a's heading: `drv_interaction_wholly_behind [b, a]` (bBehindA);
  - a wholly behind b along b's heading: `drv_interaction_wholly_behind [a, b]` (aBehindB);
  - the history, at an observation k: `since (¬ bBehindA) (aBehindB ∧ ¬ bBehindA)` — a lay wholly
    behind b at some observation j ≤ k and b lay wholly behind a at no observation of [j, k]; the
    search reads the recording only (Core's `since` is false before the first observation), and
    stops at the latest observation at which b lay wholly behind a;
  - the event: `rises (¬ history)`: the history held at the observation before and fails here. As
    the history at k is `¬ bBehindA k ∧ (aBehindB k ∨ history (k-1))`, once it held at k-1 it fails
    at k exactly where b lies wholly behind a at k; so the edge is the contract's event (b wholly
    behind a here, not at the observation before, a wholly behind b at an earlier observation with b
    wholly behind a at none from that one up to the observation before). It is false at the first
    observation (`rises`), false at later observations while b stays wholly behind a (the history
    has failed), false wherever b is not wholly behind a, and unknown, by the Kleene connectives,
    only where an unobserved relation at the observation, the one before or one of the search could
    change it. No choice was left open by the contract: no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.interaction.draws_ahead_from_behind

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aA : Arg := .var "a"
def aB : Arg := .var "b"

/-- b lies wholly behind a, measured along a's heading. -/
def bBehindA : Formula := .derived "drv_interaction_wholly_behind" [aB, aA] []

/-- a lies wholly behind b, measured along b's heading. -/
def aBehindB : Formula := .derived "drv_interaction_wholly_behind" [aA, aB] []

/-- The history the event needs, at an observation k: a lay wholly behind b at some observation
    j ≤ k of the recording, and b has lain wholly behind a at no observation of [j, k]. `since` is
    non-strict and reads the recording only (false before its first observation), so the search
    stops at the latest observation at which b lay wholly behind a, or at the first observation. -/
def cameFromBehind : Formula :=
  .since (.not bBehindA) (.and aBehindB (.not bBehindA))

/-- The event: `cameFromBehind` held at the observation before and does not hold here. Since
    `cameFromBehind` at k is `¬ bBehindA k ∧ (aBehindB k ∨ cameFromBehind (k-1))`, given it held at
    the observation before it fails here exactly where b lies wholly behind a here; so this edge is
    "b wholly behind a here, not at the observation before, and a wholly behind b at some earlier
    observation with b wholly behind a at none from that one up to the observation before". `rises`
    is false at the first observation of the recording. -/
def body : Formula := .rises (.not cameFromBehind)

def concept : Concept :=
  { id := "drv.interaction.draws_ahead_from_behind"
    contract := "Road user a draws ahead of road user b, having come up from behind it, at the observation: an event. It holds at the observation at which b lies wholly behind a, measured along a's heading (drv.interaction.wholly_behind of b and a), and did not at the observation before, where a lay wholly behind b, measured along b's heading (drv.interaction.wholly_behind of a and b), at some earlier observation of the recording and b has lain wholly behind a at no observation from that one up to the observation before this one. It is false at the later observations at which b stays wholly behind a, at every observation at which b does not lie wholly behind a, and where a lay wholly behind b at no earlier observation of the recording. History boundary: the search for the earlier observation at which a lay wholly behind b runs back from the event to the latest earlier observation at which b lay wholly behind a, or to the first observation of the recording where there is none; conduct before the recording is not counted. Unknown where either relation, at the observation, at the one before it or at an observation of that search, is unobserved and could change the answer. Not denoted: on which side a passes b, how close, whether either moves or how fast, the lane or region either occupies, the class of either, or a road user travelling the other way."
    definition := none
    args := [("a", .track), ("b", .track)]
    params := []
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.interaction.draws_ahead_from_behind
