/-
  drv.motion.turns_left — Road user u turns to the left, changing its direction of travel by a turn short of reversing it. It holds at the observation where the signed heading change of u over the window of length window behind the observation (prim.heading_change, degrees, left positive, integrated from its yaw rate, the window cut at the first observation) is at least turn_heading_min and below reversal_heading_min, turn_heading_min being the heading change to the left at or beyond which a passage counts as a turn rather than straight travel, and reversal_heading_min the heading change at or beyond which a turn counts as reversing the direction of travel. The turn is recognized at the observation at which the heading change over the window first reaches turn_heading_min; it began within the window behind that observation, at the observation from which the heading change accumulates; it holds at the later observations while the change over the window stays in that band, and ends when the window no longer holds the turn; conduct before the window is not read. A turn made with halts between its parts is counted alike, since the change integrates every movement within the window. False where the change is below turn_heading_min, to the right, or at or beyond reversal_heading_min; unknown where the heading change over the window is unknown (the window sampled too sparsely, or a yaw rate missing). Not denoted: where the turn is made (in which lane, at an intersection or at a driveway), whether the turn goes on after the observation to reverse the direction of travel, u's speed, the class of u, or a turn to the right.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the signed heading change of u over the window of length window behind the observation: atoms ['prim.heading_change'], concepts []

  How they are written:
  - the signed heading change over the window: `Term.quantity "prim_heading_change" [u] [window]`
    (degrees, left positive; the primitive cuts the window at the first observation and is unknown
    where the window is sampled too sparsely or a yaw rate in it is missing) — `headingChange`;
  - at least turn_heading_min: `headingChange ≥ turn_heading_min` — false where the change is
    below it, so false for straight travel and for any turn to the right (a negative change);
  - below reversal_heading_min: `headingChange < reversal_heading_min` — false at or beyond it;
  - the body is the Kleene conjunction of the two, evaluated at each observation: recognition,
    extent and end of the turn are the observations at which the windowed change lies in the band;
    nothing before the window is read. Unknown where the change is unknown. No choice was left
    open by the contract: no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.turns_left

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pWindow : Term := .param "window"
def pTurnHeadingMin : Term := .param "turn_heading_min"
def pReversalHeadingMin : Term := .param "reversal_heading_min"

/-- The signed heading change of u over the window of length `window` behind the observation
    (degrees, left positive), integrated from u's yaw rate, the window cut at the first
    observation: the primitive `prim_heading_change`. -/
def headingChange : Term := .quantity "prim_heading_change" [aU] [pWindow]

/-- At least turn_heading_min: a turn to the left rather than straight travel (false to the right). -/
def atLeastTurn : Formula := .cmp headingChange .ge pTurnHeadingMin

/-- Below reversal_heading_min: short of reversing the direction of travel. -/
def belowReversal : Formula := .cmp headingChange .lt pReversalHeadingMin

def body : Formula := .and atLeastTurn belowReversal

def concept : Concept :=
  { id := "drv.motion.turns_left"
    contract := "Road user u turns to the left, changing its direction of travel by a turn short of reversing it. It holds at the observation where the signed heading change of u over the window of length window behind the observation (prim.heading_change, degrees, left positive, integrated from its yaw rate, the window cut at the first observation) is at least turn_heading_min and below reversal_heading_min, turn_heading_min being the heading change to the left at or beyond which a passage counts as a turn rather than straight travel, and reversal_heading_min the heading change at or beyond which a turn counts as reversing the direction of travel. The turn is recognized at the observation at which the heading change over the window first reaches turn_heading_min; it began within the window behind that observation, at the observation from which the heading change accumulates; it holds at the later observations while the change over the window stays in that band, and ends when the window no longer holds the turn; conduct before the window is not read. A turn made with halts between its parts is counted alike, since the change integrates every movement within the window. False where the change is below turn_heading_min, to the right, or at or beyond reversal_heading_min; unknown where the heading change over the window is unknown (the window sampled too sparsely, or a yaw rate missing). Not denoted: where the turn is made (in which lane, at an intersection or at a driveway), whether the turn goes on after the observation to reverse the direction of travel, u's speed, the class of u, or a turn to the right."
    definition := none
    args := [("u", .track)]
    params := [⟨"window", .second⟩, ⟨"turn_heading_min", .degree⟩, ⟨"reversal_heading_min", .degree⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.turns_left
