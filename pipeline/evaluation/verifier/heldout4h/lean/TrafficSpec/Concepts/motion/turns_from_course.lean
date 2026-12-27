/-
  drv.motion.turns_from_course — Road user u turns from its course to either side: its direction of travel changes by at least a turn. It holds at the observation where the magnitude of the signed heading change of u over the window of length window behind the observation (prim.heading_change, degrees, left positive, integrated from its yaw rate, the window cut at the first observation) is at least turn_heading_min, turn_heading_min being the heading change at or beyond which a passage counts as a turn rather than straight travel; a change to the left and a change to the right count alike, and a change that goes on to reverse the direction of travel counts too. The turn is recognized at the observation at which the magnitude of the heading change over the window first reaches turn_heading_min; it began within the window behind that observation, at the observation from which the heading change accumulates; it holds at the later observations while the magnitude over the window stays at or above turn_heading_min, and ends when the window no longer holds the turn; conduct before the window is not read. A turn made with halts between its parts is counted alike, since the change integrates every movement within the window. False where the magnitude is below turn_heading_min; unknown where the heading change over the window is unknown (the window sampled too sparsely, or a yaw rate missing). Not denoted: to which side u turns, where the turn is made (in which lane, at an intersection, at a driveway or on a curve), a lateral move whose heading change stays below turn_heading_min (a lane change), u's speed, or the class of u.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the magnitude of the signed heading change of u over the window of length window behind the observation: atoms ['prim.heading_change'], concepts []

  How they are written:
  - the signed heading change of u over the window of length window behind the observation:
    `Term.quantity "prim_heading_change" [u] [window]` (degrees, left positive, integrated from
    the yaw rate, the window cut at the first observation; unknown where the window is sampled too
    sparsely or a yaw rate is missing) — `headingChange`;
  - its magnitude, so that a change to the left and one to the right count alike: `Term.abs`;
  - is at least turn_heading_min: `|headingChange| ≥ turn_heading_min`, false below it, unknown
    where the heading change is unknown. A change that goes on to reverse the direction of travel
    has a magnitude above turn_heading_min and counts too; there is no upper bound.
  - recognition, onset, extent and history are those of the primitive's back window: the body
    holds at each observation whose window holds a change of that magnitude, and reads nothing
    before the window. No choice was left open by the contract: no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.turns_from_course

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pWindow : Term := .param "window"
def pTurnHeadingMin : Term := .param "turn_heading_min"

/-- The signed heading change of u over the window behind the observation (deg, left positive). -/
def headingChange : Term := .quantity "prim_heading_change" [aU] [pWindow]

/-- Its magnitude reaches the turn heading: a turn to either side. -/
def body : Formula := .cmp (.abs headingChange) .ge pTurnHeadingMin

def concept : Concept :=
  { id := "drv.motion.turns_from_course"
    contract := "Road user u turns from its course to either side: its direction of travel changes by at least a turn. It holds at the observation where the magnitude of the signed heading change of u over the window of length window behind the observation (prim.heading_change, degrees, left positive, integrated from its yaw rate, the window cut at the first observation) is at least turn_heading_min, turn_heading_min being the heading change at or beyond which a passage counts as a turn rather than straight travel; a change to the left and a change to the right count alike, and a change that goes on to reverse the direction of travel counts too. The turn is recognized at the observation at which the magnitude of the heading change over the window first reaches turn_heading_min; it began within the window behind that observation, at the observation from which the heading change accumulates; it holds at the later observations while the magnitude over the window stays at or above turn_heading_min, and ends when the window no longer holds the turn; conduct before the window is not read. A turn made with halts between its parts is counted alike, since the change integrates every movement within the window. False where the magnitude is below turn_heading_min; unknown where the heading change over the window is unknown (the window sampled too sparsely, or a yaw rate missing). Not denoted: to which side u turns, where the turn is made (in which lane, at an intersection, at a driveway or on a curve), a lateral move whose heading change stays below turn_heading_min (a lane change), u's speed, or the class of u."
    definition := none
    args := [("u", .track)]
    params := [⟨"window", .second⟩, ⟨"turn_heading_min", .degree⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.turns_from_course
