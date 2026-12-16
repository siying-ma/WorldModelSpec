/-
  drv.interaction.passing_from_line_of_traffic — Road user x is passing road user y from behind at an observation, having left y's line of traffic: x is overtaking y (drv.interaction.overtaking with the formal direction_tolerance and the formal speed_tolerance: both travel in the same direction, x is faster than y by more than speed_tolerance, x occupies a lane that y does not occupy, and y is not wholly behind x); x does not travel behind y in y's line of traffic (drv.interaction.following_in_line_of_traffic with the formal direction_tolerance), so that x has left y's line; and at some observation of the window of length window behind the observation, the window cut at the first observation of the trace, x travelled behind y in y's line of traffic (drv.interaction.following_in_line_of_traffic with the formal direction_tolerance), so that x came up behind y in its line. It is false where any of the three fails, and unknown where a condition that could decide it is not observed. A state at one observation; travel behind y before the first observation of the trace is not counted. Not denoted: a road user that x did not travel behind in its line of traffic within the window; x still in y's line of traffic, whatever their speeds; a completed pass (y wholly behind x); the closing up behind y before x leaves y's line, which the caller states.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    x is overtaking y (drv.interaction.overtaking with the formal direction_tolerance and the formal speed_tolerance: atoms [], concepts ['drv.interaction.overtaking']
    x does not travel behind y in y's line of traffic (drv.interaction.following_in_line_of_traffic with the formal direction_tolerance): atoms [], concepts ['drv.interaction.following_in_line_of_traffic']
    at some observation of the window of length window behind the observation, the window cut at the first observation of the trace: atoms ['kin.time'], concepts ['drv.interaction.following_in_line_of_traffic']

  No magnitude below is this file's own: parameters are formals the caller fills.

  The writing:
    overtaking   := drv_interaction_overtaking(x, y; direction_tolerance, speed_tolerance)
    inLine       := drv_interaction_following_in_line_of_traffic(x, y; direction_tolerance)
    body         := overtaking ∧ ¬ inLine ∧ onceWithin(time, window, x, inLine)
  The window is the formal window, measured in time (kin_time), cut at the first observation of
  the trace, so travel behind y before the trace is not counted. Kleene conjunction and negation
  throughout: unknown where a condition that could decide it is not observed. No choice was left
  open: no narrowing.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.interaction.passing_from_line_of_traffic

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aX : Arg := .var "x"
def aY : Arg := .var "y"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pDirectionTolerance : Term := .param "direction_tolerance"
def pSpeedTolerance : Term := .param "speed_tolerance"
def pWindow : Term := .param "window"

/-- x is overtaking y (the accepted concept, with direction_tolerance and speed_tolerance). -/
def overtaking : Formula :=
  .derived "drv_interaction_overtaking" [aX, aY] [pDirectionTolerance, pSpeedTolerance]

/-- x travels behind y in y's line of traffic (the accepted concept, with direction_tolerance). -/
def inLine : Formula :=
  .derived "drv_interaction_following_in_line_of_traffic" [aX, aY] [pDirectionTolerance]

/-- At some observation of the window behind (measured in time, cut at the first observation),
    x travelled behind y in y's line of traffic. -/
def cameUpBehind : Formula := .onceWithin .time pWindow "x" inLine

def body : Formula := .and overtaking (.and (.not inLine) cameUpBehind)

def concept : Concept :=
  { id := "drv.interaction.passing_from_line_of_traffic"
    contract := "Road user x is passing road user y from behind at an observation, having left y's line of traffic: x is overtaking y (drv.interaction.overtaking with the formal direction_tolerance and the formal speed_tolerance: both travel in the same direction, x is faster than y by more than speed_tolerance, x occupies a lane that y does not occupy, and y is not wholly behind x); x does not travel behind y in y's line of traffic (drv.interaction.following_in_line_of_traffic with the formal direction_tolerance), so that x has left y's line; and at some observation of the window of length window behind the observation, the window cut at the first observation of the trace, x travelled behind y in y's line of traffic (drv.interaction.following_in_line_of_traffic with the formal direction_tolerance), so that x came up behind y in its line. It is false where any of the three fails, and unknown where a condition that could decide it is not observed. A state at one observation; travel behind y before the first observation of the trace is not counted. Not denoted: a road user that x did not travel behind in its line of traffic within the window; x still in y's line of traffic, whatever their speeds; a completed pass (y wholly behind x); the closing up behind y before x leaves y's line, which the caller states."
    definition := none
    args := [("x", .track), ("y", .track)]
    params := [⟨"direction_tolerance", .ratio⟩, ⟨"speed_tolerance", .metrePerSecond⟩, ⟨"window", .second⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.interaction.passing_from_line_of_traffic
