/-
  drv.motion.right_turn — The road user turns to its right more sharply than the roadway bends: a change of its own direction of travel to the right, not the heading change of following a bend of the road. Observed where the signed heading change over the window behind the observation (prim.heading_change, left positive) is at most the negative of the minimum angle, and at some observation of that window the road user's yaw rate to the right (the negative of kin.yaw_rate) exceeds, by at least the yaw tolerance, the yaw rate that following the roadway's bend at its speed would give: the roadway's curvature at its position (st.curvature) times its speed (kin.speed), in degrees per second. The act is recognized at the observation at which this condition becomes true. The concept holds at every later observation at which the condition still holds and ends at the first observation at which it does not. Its beginning is not observed apart: it lies within the window behind the observation of recognition. No conduct before that window is read. Not denoted: a lane change or a swerve, whose heading change stays below the minimum angle; a bend of the road followed without turning; a turn to the left; the turn indicator.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the signed heading change over the window behind the observation (prim.heading_change, left positive): atoms ['prim.heading_change'], concepts []
    the road user's yaw rate to the right (the negative of kin.yaw_rate): atoms ['kin.yaw_rate'], concepts []
    the roadway's curvature at its position (st.curvature): atoms ['st.curvature'], concepts []
    its speed (kin.speed): atoms ['kin.speed'], concepts []

  Literals the contract states (declared; written through a `Units` constructor):
    57.29577951308232 deg — a geometric constant, degrees per radian: converts the bend's yaw rate, curvature times speed in rad/s, into deg/s

  No magnitude below is this file's own: parameters are formals the caller fills.

  How the contract's words are written:
    "the signed heading change over the window behind the observation ... is at most the negative
    of the minimum angle": `prim_heading_change u [window] ≤ −min_angle`.
    "at some observation of that window the road user's yaw rate to the right (the negative of
    kin.yaw_rate) exceeds, by at least the yaw tolerance, the yaw rate that following the roadway's
    bend at its speed would give: st.curvature times kin.speed, in degrees per second":
    `¬ holdsFor time window u ¬ (−kin_yaw_rate u ≥ st_curvature u · kin_speed u · 57.29…° + yaw_tolerance)`,
    the same time window behind the observation that the heading change is accumulated over; the
    literal converts curvature × speed (rad/s) into deg/s.
    Recognition and extent: the concept holds from the observation at which the condition becomes
    true, at every later observation at which it still holds, and ends at the first at which it
    does not: that is the condition itself at each observation, so the body is the conjunction.
    Nothing before the window is read: both parts read only the window behind the observation.
  No reading was chosen that the contract leaves open: no narrowing.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.right_turn

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pWindow : Term := .param "window"
def pMinAngle : Term := .param "min_angle"
def pYawTolerance : Term := .param "yaw_tolerance"

/-- Degrees per radian, the record's declared literal 57.29577951308232 deg, exactly. -/
def degPerRad : Term := .lit (Units.ratio 5729577951308232 100000000000000) .degree

/-- The signed heading change over the window behind is at most the negative of the minimum angle. -/
def turnedRight : Formula :=
  .cmp (.quantity "prim_heading_change" [aU] [pWindow]) .le (.neg pMinAngle)

/-- The yaw rate that following the roadway's bend at the road user's speed gives, in deg/s. -/
def bendYawRate : Term :=
  .mul (.mul (.measure "st_curvature" [aU]) (.measure "kin_speed" [aU])) degPerRad

/-- The yaw rate to the right exceeds the bend's yaw rate by at least the yaw tolerance. -/
def yawsRightPastBend : Formula :=
  .cmp (.neg (.measure "kin_yaw_rate" [aU])) .ge (.add bendYawRate pYawTolerance)

/-- At some observation of the window behind. -/
def yawedRightInWindow : Formula :=
  .not (.holdsFor .time pWindow "u" (.not yawsRightPastBend))

def body : Formula := .and turnedRight yawedRightInWindow

def concept : Concept :=
  { id := "drv.motion.right_turn"
    contract := "The road user turns to its right more sharply than the roadway bends: a change of its own direction of travel to the right, not the heading change of following a bend of the road. Observed where the signed heading change over the window behind the observation (prim.heading_change, left positive) is at most the negative of the minimum angle, and at some observation of that window the road user's yaw rate to the right (the negative of kin.yaw_rate) exceeds, by at least the yaw tolerance, the yaw rate that following the roadway's bend at its speed would give: the roadway's curvature at its position (st.curvature) times its speed (kin.speed), in degrees per second. The act is recognized at the observation at which this condition becomes true. The concept holds at every later observation at which the condition still holds and ends at the first observation at which it does not. Its beginning is not observed apart: it lies within the window behind the observation of recognition. No conduct before that window is read. Not denoted: a lane change or a swerve, whose heading change stays below the minimum angle; a bend of the road followed without turning; a turn to the left; the turn indicator."
    definition := none
    args := [("u", .track)]
    params := [⟨"window", .second⟩, ⟨"min_angle", .degree⟩, ⟨"yaw_tolerance", .degreePerSecond⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.right_turn
