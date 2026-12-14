/-
  drv.motion.turns_to_opposite_direction — Road user u has turned so as to proceed in the opposite direction: "the turning of a vehicle upon a highway so as to proceed in the opposite direction, whether accomplished by one continuous movement or not", observed on its heading. It holds at the observation where the signed heading change of u over the window of length window behind the observation (prim.heading_change, degrees, left positive, integrated from its yaw rate, the window cut at the first observation) has a magnitude of at least reversal_heading_min and at most a full turn of 360 degrees less reversal_heading_min, reversal_heading_min being the heading change at or beyond which a turn counts as reversing the direction of travel; a change beyond that band is a loop that leaves u heading as before, and does not denote the concept. A turn made in several movements, with halts or backing between them, is counted alike, since the change integrates every movement within the window. The turn is recognized at the observation at which the heading change over the window first enters the band; it began within the window behind that observation, at the observation from which the heading change accumulates; it holds at the later observations while the change over the window stays in the band, and ends when the window no longer holds the turn; conduct before the window is not read. False where the magnitude lies below reversal_heading_min or beyond the band; unknown where the heading change over the window is unknown (the window sampled too sparsely, or a yaw rate missing). Not denoted: where the turn is made (on a highway, in a lane, at an intersection), whether u moves on after it, its speed, the lanes or regions it uses, the class of u, or a reversal of motion without a change of heading (backing).

  Based on the posted definition `DEF-NRS-484B-077`: the contract above is this record's reading
  of it, not its text.

  The posted text (the definition's words; the concept denotes its contract):
    “U-turn” means the turning of a vehicle upon a highway so as to proceed in the opposite direction, whether accomplished by one continuous movement or not.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the signed heading change of u over the window of length window behind the observation: atoms ['prim.heading_change'], concepts []
    has a magnitude of at least reversal_heading_min and at most a full turn of 360 degrees less reversal_heading_min: atoms ['prim.heading_change'], concepts []

  Literals the contract states (declared; written through a `Units` constructor):
    360 deg — a full turn: a heading change of a full turn leaves the road user heading as before, so the band ends a full turn less reversal_heading_min

  How they are written: the heading change is `Term.quantity "prim_heading_change" [u] [window]`;
  "a magnitude of at least reversal_heading_min and at most a full turn of 360 degrees less
  reversal_heading_min" is |change| ≥ reversal_heading_min ∧ |change| ≤ 360 deg −
  reversal_heading_min, both bounds inclusive as the words say. The 360 is the declared literal,
  written `Units.degrees 360`. An unknown change leaves both comparisons, and so the body, unknown.
  Recognition, onset and extent follow from evaluating the band at every observation over the
  sliding window; nothing else is read. No choice was left open.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.turns_to_opposite_direction

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pWindow : Term := .param "window"
def pReversalHeadingMin : Term := .param "reversal_heading_min"

/-- The signed heading change of u over the window of length `window` behind the observation
    (degrees, left positive); unknown where the window is sampled too sparsely or a yaw rate is
    missing. -/
def headingChange : Term := .quantity "prim_heading_change" [aU] [pWindow]

/-- Its magnitude: a reversal to the left or to the right alike. -/
def magnitude : Term := .abs headingChange

/-- A full turn, the contract's declared literal (360 deg). -/
def fullTurn : Term := .lit (Units.degrees 360) .degree

/-- The magnitude lies in the band [reversal_heading_min, 360 deg − reversal_heading_min]. -/
def body : Formula :=
  .and (.cmp magnitude .ge pReversalHeadingMin)
       (.cmp magnitude .le (.sub fullTurn pReversalHeadingMin))

def concept : Concept :=
  { id := "drv.motion.turns_to_opposite_direction"
    contract := "Road user u has turned so as to proceed in the opposite direction: \"the turning of a vehicle upon a highway so as to proceed in the opposite direction, whether accomplished by one continuous movement or not\", observed on its heading. It holds at the observation where the signed heading change of u over the window of length window behind the observation (prim.heading_change, degrees, left positive, integrated from its yaw rate, the window cut at the first observation) has a magnitude of at least reversal_heading_min and at most a full turn of 360 degrees less reversal_heading_min, reversal_heading_min being the heading change at or beyond which a turn counts as reversing the direction of travel; a change beyond that band is a loop that leaves u heading as before, and does not denote the concept. A turn made in several movements, with halts or backing between them, is counted alike, since the change integrates every movement within the window. The turn is recognized at the observation at which the heading change over the window first enters the band; it began within the window behind that observation, at the observation from which the heading change accumulates; it holds at the later observations while the change over the window stays in the band, and ends when the window no longer holds the turn; conduct before the window is not read. False where the magnitude lies below reversal_heading_min or beyond the band; unknown where the heading change over the window is unknown (the window sampled too sparsely, or a yaw rate missing). Not denoted: where the turn is made (on a highway, in a lane, at an intersection), whether u moves on after it, its speed, the lanes or regions it uses, the class of u, or a reversal of motion without a change of heading (backing)."
    definition := some "DEF-NRS-484B-077"
    args := [("u", .track)]
    params := [⟨"window", .second⟩, ⟨"reversal_heading_min", .degree⟩]
    body := .formula body
    residues := ["the place of the turn is the caller's: the calling rule binds the region in or under which the turn is made", "the class of the road user is the caller's: a calling rule states the class of its track with its own aggregate"]  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.turns_to_opposite_direction
