/-
  drv.motion.left_turn — The road user turns to its left more sharply than the roadway bends: a change of its own direction of travel to the left, not the heading change of following a bend of the road. Observed where the signed heading change over the window behind the observation (prim.heading_change, left positive) is at least the minimum angle, and at some observation of that window the road user's yaw rate to the left (kin.yaw_rate) exceeds, by at least the yaw tolerance, the yaw rate that following the roadway's bend at its speed would give: the roadway's curvature at its position (st.curvature) times its speed (kin.speed), in degrees per second. The act is recognized at the observation at which this condition becomes true. The concept holds at every later observation at which the condition still holds and ends at the first observation at which it does not. Its beginning is not observed apart: it lies within the window behind the observation of recognition. No conduct before that window is read. Not denoted: a lane change or a swerve, whose heading change stays below the minimum angle; a bend of the road followed without turning; a turn to the right; the turn indicator.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the signed heading change over the window behind the observation (prim.heading_change, left positive): atoms ['prim.heading_change'], concepts []
    the road user's yaw rate to the left (kin.yaw_rate): atoms ['kin.yaw_rate'], concepts []
    the roadway's curvature at its position (st.curvature) times its speed (kin.speed): atoms ['st.curvature', 'kin.speed'], concepts []

  Literals the contract states (declared; written through a `Units` constructor):
    57.29577951 deg — degrees per radian: converts curvature times speed (rad/s) into deg/s to compare with the yaw rate

  No magnitude below is this file's own: parameters are formals the caller fills.

  How the words are written:
    - "the signed heading change over the window behind the observation … is at least the minimum
      angle": `Term.quantity "prim_heading_change" [u] [window] ≥ min_angle`.
    - "at some observation of that window the road user's yaw rate … exceeds, by at least the yaw
      tolerance, the yaw rate that following the roadway's bend … would give": the same back window
      (`holdsFor .time window u`), negated over the negated comparison
      `kin_yaw_rate u ≥ st_curvature u × kin_speed u × 57.29577951 + yaw_tolerance`.
    - recognition / extent: the condition is the body, judged at each observation; it is true from
      the observation at which it becomes true until the first at which it does not. No operator
      reads before the window.
  No choice beyond the contract's words was needed: no narrowing.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.left_turn

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pWindow : Term := .param "window"
def pMinAngle : Term := .param "min_angle"
def pYawTolerance : Term := .param "yaw_tolerance"

/-- The declared literal: degrees per radian, 57.29577951 deg (exactly 5729577951 / 10^8). -/
def degPerRad : Term := .lit (Q.div (Units.degrees 5729577951) (Units.ratio 100000000 1)) .degree

/-- "the signed heading change over the window behind the observation (prim.heading_change, left
    positive) is at least the minimum angle". -/
def turnedEnough : Formula :=
  .cmp (.quantity "prim_heading_change" [aU] [pWindow]) .ge pMinAngle

/-- "the yaw rate that following the roadway's bend at its speed would give: the roadway's
    curvature at its position (st.curvature) times its speed (kin.speed), in degrees per second". -/
def bendYawRate : Term :=
  .mul (.mul (.measure "st_curvature" [aU]) (.measure "kin_speed" [aU])) degPerRad

/-- "the road user's yaw rate to the left (kin.yaw_rate) exceeds, by at least the yaw tolerance,
    the yaw rate that following the roadway's bend at its speed would give", at one observation. -/
def yawExceedsBend : Formula :=
  .cmp (.measure "kin_yaw_rate" [aU]) .ge (.add bendYawRate pYawTolerance)

/-- "at some observation of that window": not at every observation of the window behind does the
    yaw rate fail to exceed the bend's. -/
def yawExceedsSomewhere : Formula :=
  .not (.holdsFor .time pWindow "u" (.not yawExceedsBend))

/-- The condition, judged at every observation: it holds from the observation at which it becomes
    true and ends at the first at which it does not; nothing before the window is read. -/
def body : Formula := .and turnedEnough yawExceedsSomewhere

def concept : Concept :=
  { id := "drv.motion.left_turn"
    contract := "The road user turns to its left more sharply than the roadway bends: a change of its own direction of travel to the left, not the heading change of following a bend of the road. Observed where the signed heading change over the window behind the observation (prim.heading_change, left positive) is at least the minimum angle, and at some observation of that window the road user's yaw rate to the left (kin.yaw_rate) exceeds, by at least the yaw tolerance, the yaw rate that following the roadway's bend at its speed would give: the roadway's curvature at its position (st.curvature) times its speed (kin.speed), in degrees per second. The act is recognized at the observation at which this condition becomes true. The concept holds at every later observation at which the condition still holds and ends at the first observation at which it does not. Its beginning is not observed apart: it lies within the window behind the observation of recognition. No conduct before that window is read. Not denoted: a lane change or a swerve, whose heading change stays below the minimum angle; a bend of the road followed without turning; a turn to the right; the turn indicator."
    definition := none
    args := [("u", .track)]
    params := [⟨"window", .second⟩, ⟨"min_angle", .degree⟩, ⟨"yaw_tolerance", .degreePerSecond⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.left_turn
