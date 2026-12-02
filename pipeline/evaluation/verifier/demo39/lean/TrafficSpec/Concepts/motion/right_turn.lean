/-
  drv.motion.right_turn — Road user u has turned to the right onto a crossing direction: over the window of length window behind the observation, its heading changed to the right (prim.heading_change, left positive, so a change to the right is negative) by a magnitude of at least min_angle and at most max_angle; a heading change to the right below min_angle is a curve or a lane change, and one beyond max_angle is a reversal of direction, not a right turn. The act began within the window behind the observation at which it is recognized; it is recognized at the observation at which the heading change over the window first lies in the band (the concept rises there); it holds at every later observation at which the heading change over the window still lies in the band, and ends when it leaves the band; no conduct before the window is read. Not denoted: the place of the turn, the road or lane entered, a turn signal, a turn to the left, or a steering input (kin.steer_angle).

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    its heading changed to the right (prim.heading_change, left positive, so a change to the right is negative) by a magnitude of at least min_angle and at most max_angle: atoms ['prim.heading_change'], concepts []

  Written: `prim_heading_change u window` is the signed heading change over the window behind the
  observation, left positive; its negation is the change to the right, and the body is that
  negation lying between `min_angle` and `max_angle`, both bounds inclusive ("at least", "at most").
  The act clauses (recognized where the change first lies in the band, holds while it does, ends
  when it leaves) are the band condition itself at each observation: no further operator is needed,
  and nothing before the window is read, since the primitive integrates only inside it. Where the
  primitive is unknown (window truncated, sparse sampling, a yaw rate missing), so is the concept.
  No choice was left open: no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.right_turn

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pWindow : Term := .param "window"
def pMinAngle : Term := .param "min_angle"
def pMaxAngle : Term := .param "max_angle"

/-- The heading change of u over the window behind the observation (degrees, left positive). -/
def headingChange : Term := .quantity "prim_heading_change" [aU] [pWindow]

/-- The change to the right: the negated heading change, positive for a turn to the right. -/
def rightChange : Term := .neg headingChange

/-- Its magnitude lies in the band [min_angle, max_angle]. Where the band holds at an observation and
    did not at the one before, the concept rises: the recognition the contract states; it holds for
    as long as the band holds and ends where it leaves it. -/
def body : Formula :=
  .and (.cmp rightChange .ge pMinAngle) (.cmp rightChange .le pMaxAngle)

def concept : Concept :=
  { id := "drv.motion.right_turn"
    contract := "Road user u has turned to the right onto a crossing direction: over the window of length window behind the observation, its heading changed to the right (prim.heading_change, left positive, so a change to the right is negative) by a magnitude of at least min_angle and at most max_angle; a heading change to the right below min_angle is a curve or a lane change, and one beyond max_angle is a reversal of direction, not a right turn. The act began within the window behind the observation at which it is recognized; it is recognized at the observation at which the heading change over the window first lies in the band (the concept rises there); it holds at every later observation at which the heading change over the window still lies in the band, and ends when it leaves the band; no conduct before the window is read. Not denoted: the place of the turn, the road or lane entered, a turn signal, a turn to the left, or a steering input (kin.steer_angle)."
    definition := none
    args := [("u", .track)]
    params := [⟨"window", .second⟩, ⟨"min_angle", .degree⟩, ⟨"max_angle", .degree⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.right_turn
