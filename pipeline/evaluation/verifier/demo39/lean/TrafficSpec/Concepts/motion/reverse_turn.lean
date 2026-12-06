/-
  drv.motion.reverse_turn — Road user u has turned while backing: at every observation of the window of length window behind the observation it was backing (drv.motion.backing, with speed_tolerance), and over that window the magnitude of its heading change (prim.heading_change, to either side) is at least min_angle; any heading change beyond min_angle made backing still denotes a turn made backing. The act began within the window behind the observation at which it is recognized; it is recognized at the observation at which both conditions first hold together (the concept rises there); it holds at every later observation at which both still hold, and ends at the first observation at which either fails; no conduct before the window is read. Not denoted: the place of the turn, the gear selected, a turn made moving forward, or a straight reverse movement with small steering corrections.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    it was backing (drv.motion.backing, with speed_tolerance): atoms [], concepts ['drv.motion.backing']
    the magnitude of its heading change (prim.heading_change, to either side): atoms ['prim.heading_change'], concepts []

  Written: "at every observation of the window of length window behind the observation it was
  backing" is `holdsFor .time window u (drv_motion_backing u speed_tolerance)`; "over that window the
  magnitude of its heading change ... is at least min_angle" is
  `|prim_heading_change(u; window)| ≥ min_angle` (the primitive integrates the yaw rate over the
  same back window; `abs` reads a turn to either side, `ge` is "at least", and any larger change
  satisfies it). The two are conjoined at the judged observation, so the concept rises at the first
  observation at which both hold, holds wherever both still hold and is false at the first at which
  either fails, exactly the act's recognition and extent; both read only the window behind, so no
  conduct before it is read (a window reaching past the trace's start is unknown). The gear and
  place are not read. No choice was left open: no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.reverse_turn

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pWindow : Term := .param "window"
def pMinAngle : Term := .param "min_angle"
def pSpeedTolerance : Term := .param "speed_tolerance"

/-- It was backing at every observation of the time window of length `window` behind the
    observation (drv.motion.backing, with speed_tolerance). -/
def backedThroughout : Formula :=
  .holdsFor .time pWindow "u" (.derived "drv_motion_backing" [aU] [pSpeedTolerance])

/-- The signed heading change of u over that same window (degrees, left positive). -/
def headingChange : Term := .quantity "prim_heading_change" [aU] [pWindow]

/-- Its magnitude, to either side, is at least min_angle: any larger change still counts. -/
def turnedEnough : Formula := .cmp (.abs headingChange) .ge pMinAngle

/-- Both together at the observation: the concept rises where both first hold, holds while both
    hold, and ends where either fails; nothing before the window is read. -/
def body : Formula := .and backedThroughout turnedEnough

def concept : Concept :=
  { id := "drv.motion.reverse_turn"
    contract := "Road user u has turned while backing: at every observation of the window of length window behind the observation it was backing (drv.motion.backing, with speed_tolerance), and over that window the magnitude of its heading change (prim.heading_change, to either side) is at least min_angle; any heading change beyond min_angle made backing still denotes a turn made backing. The act began within the window behind the observation at which it is recognized; it is recognized at the observation at which both conditions first hold together (the concept rises there); it holds at every later observation at which both still hold, and ends at the first observation at which either fails; no conduct before the window is read. Not denoted: the place of the turn, the gear selected, a turn made moving forward, or a straight reverse movement with small steering corrections."
    definition := none
    args := [("u", .track)]
    params := [⟨"window", .second⟩, ⟨"min_angle", .degree⟩, ⟨"speed_tolerance", .metrePerSecond⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.reverse_turn
