/-
  drv.motion.left_turn — Road user u has turned to the left onto a crossing direction: over the window of length window behind the observation, its heading changed to the left (prim.heading_change, left positive) by at least min_angle and at most max_angle; a heading change below min_angle is a curve or a lane change, and one beyond max_angle is a reversal of direction, not a left turn. The act began within the window behind the observation at which it is recognized; it is recognized at the observation at which the heading change over the window first lies in the band (the concept rises there); it holds at every later observation at which the heading change over the window still lies in the band, and ends when it leaves the band; no conduct before the window is read. Not denoted: the place of the turn, the road or lane entered, a turn signal, or a steering input (kin.steer_angle).

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    its heading changed to the left (prim.heading_change, left positive): atoms ['prim.heading_change'], concepts []
      → `Term.quantity "prim_heading_change" [u] [window]`: the signed heading change of u over the
        back window of length `window`, left positive. Being primitive over that window, it reads
        no conduct before the window ("no conduct before the window is read").
    "by at least min_angle and at most max_angle" → two comparisons, `≥ min_angle` and
      `≤ max_angle`, both inclusive as the words say; a change below the band (a curve, a lane
      change) and one beyond it (a reversal) both make the body false.
    The act: the body is the band test at each observation, so it holds at every observation at
      which the change over the window lies in the band, rises at the first such observation
      (recognition) and falls where the change leaves the band (end). A caller that needs the
      instant of recognition reads `rises` of this concept; the concept itself is the state.
    Unknown wherever the primitive is: a window truncated at the trace start, sampled too
      sparsely, or a yaw rate missing in it.

  No choice beyond the words was needed: no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.left_turn

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pWindow : Term := .param "window"
def pMinAngle : Term := .param "min_angle"
def pMaxAngle : Term := .param "max_angle"

/-- The signed heading change of u over the back window (degrees, left positive). -/
def headingChange : Term := .quantity "prim_heading_change" [aU] [pWindow]

/-- The heading change over the window lies in the band [min_angle, max_angle]. -/
def body : Formula :=
  .and (.cmp headingChange .ge pMinAngle) (.cmp headingChange .le pMaxAngle)

def concept : Concept :=
  { id := "drv.motion.left_turn"
    contract := "Road user u has turned to the left onto a crossing direction: over the window of length window behind the observation, its heading changed to the left (prim.heading_change, left positive) by at least min_angle and at most max_angle; a heading change below min_angle is a curve or a lane change, and one beyond max_angle is a reversal of direction, not a left turn. The act began within the window behind the observation at which it is recognized; it is recognized at the observation at which the heading change over the window first lies in the band (the concept rises there); it holds at every later observation at which the heading change over the window still lies in the band, and ends when it leaves the band; no conduct before the window is read. Not denoted: the place of the turn, the road or lane entered, a turn signal, or a steering input (kin.steer_angle)."
    definition := none
    args := [("u", .track)]
    params := [⟨"window", .second⟩, ⟨"min_angle", .degree⟩, ⟨"max_angle", .degree⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []
    supersedes := none }

end TrafficSpec.Concepts.motion.left_turn
