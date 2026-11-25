/-
  drv.motion.u_turn — The road user turns so as to reverse its direction of travel, the U-turn of the definition: "the turning of a vehicle upon a highway so as to proceed in the opposite direction, whether accomplished by one continuous movement or not". Observed where the magnitude of the signed heading change over the window behind the observation (prim.heading_change, integrated from the yaw rate through forward and backing movements alike, so that a turn made in several movements counts) is at least the reversal angle, and at some observation of that window the magnitude of the road user's yaw rate (kin.yaw_rate) exceeds, by at least the yaw tolerance, the yaw rate that following the roadway's bend at its speed would give: the roadway's curvature at its position (st.curvature) times its speed (kin.speed), in degrees per second. The act is recognized at the observation at which this condition becomes true. The concept holds at every later observation at which the condition still holds and ends at the first observation at which it does not. Its beginning is not observed apart: it lies within the window behind the observation of recognition. No conduct before that window is read. Not denoted: a turn through less than the reversal angle, a hairpin bend of the road followed without turning, or travel against a direction begun by backing without turning.

  Based on the posted definition `DEF-NRS-484B-077`: the contract above is this record's reading
  of it, not its text.

  The posted text (the definition's words; the concept denotes its contract):
    “U-turn” means the turning of a vehicle upon a highway so as to proceed in the opposite direction, whether accomplished by one continuous movement or not.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the magnitude of the signed heading change over the window behind the observation (prim.heading_change, integrated from the yaw rate through forward and backing movements alike, so that a turn made in several movements counts): atoms ['prim.heading_change'], concepts []
    the magnitude of the road user's yaw rate (kin.yaw_rate): atoms ['kin.yaw_rate'], concepts []
    the roadway's curvature at its position (st.curvature) times its speed (kin.speed): atoms ['st.curvature', 'kin.speed'], concepts []

  Literals the contract states (declared; written through a `Units` constructor):
    57.29577951 deg — degrees per radian: converts curvature times speed (rad/s) into deg/s to compare with the yaw rate

  No magnitude below is this file's own: parameters are formals the caller fills.

  How the body writes it:
    reversed        |prim_heading_change(u; window)| ≥ reversal_angle
    yawExceedsBend  |kin_yaw_rate(u)| − st_curvature(u) · kin_speed(u) · 57.29577951 deg ≥ yaw_tolerance
    body            reversed ∧ ¬ holdsFor(time, window, u, ¬ yawExceedsBend)
  The recognition/extent clauses (recognized where the condition becomes true, holding while it
  holds, ending at the first observation it does not) make the concept the condition itself at each
  observation; the onset lies within the window, and nothing before the window is read.

  Narrowing (reading): "at some observation of that window" is the back window of length `window`
  in time, the same one the heading change is integrated over, the judged observation included.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.u_turn

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pWindow : Term := .param "window"
def pReversalAngle : Term := .param "reversal_angle"
def pYawTolerance : Term := .param "yaw_tolerance"

/-- The declared literal: degrees per radian, 57.29577951 deg. -/
def degPerRad : Term := .lit (Units.ratio 5729577951 100000000) .degree

/-- The yaw rate following the roadway's bend at the road user's speed would give, in deg/s:
    curvature (1/m) × speed (m/s) = rad/s, times degrees per radian. -/
def bendYawRate : Term :=
  .mul (.mul (.measure "st_curvature" [aU]) (.measure "kin_speed" [aU])) degPerRad

/-- The magnitude of the yaw rate exceeds the bend's yaw rate by at least the yaw tolerance. -/
def yawExceedsBend : Formula :=
  .cmp (.sub (.abs (.measure "kin_yaw_rate" [aU])) bendYawRate) .ge pYawTolerance

/-- The magnitude of the signed heading change over the back window is at least the reversal angle. -/
def reversed : Formula :=
  .cmp (.abs (.quantity "prim_heading_change" [aU] [pWindow])) .ge pReversalAngle

/-- The condition: reversed over the window, and at some observation of that window the yaw rate
    exceeds the bend's (written as: not at every observation of the window the contrary). The act is
    recognized where the condition rises and holds while it holds, so the concept is the condition. -/
def body : Formula :=
  .and reversed (.not (.holdsFor .time pWindow "u" (.not yawExceedsBend)))

def concept : Concept :=
  { id := "drv.motion.u_turn"
    contract := "The road user turns so as to reverse its direction of travel, the U-turn of the definition: \"the turning of a vehicle upon a highway so as to proceed in the opposite direction, whether accomplished by one continuous movement or not\". Observed where the magnitude of the signed heading change over the window behind the observation (prim.heading_change, integrated from the yaw rate through forward and backing movements alike, so that a turn made in several movements counts) is at least the reversal angle, and at some observation of that window the magnitude of the road user's yaw rate (kin.yaw_rate) exceeds, by at least the yaw tolerance, the yaw rate that following the roadway's bend at its speed would give: the roadway's curvature at its position (st.curvature) times its speed (kin.speed), in degrees per second. The act is recognized at the observation at which this condition becomes true. The concept holds at every later observation at which the condition still holds and ends at the first observation at which it does not. Its beginning is not observed apart: it lies within the window behind the observation of recognition. No conduct before that window is read. Not denoted: a turn through less than the reversal angle, a hairpin bend of the road followed without turning, or travel against a direction begun by backing without turning."
    definition := some "DEF-NRS-484B-077"
    args := [("u", .track)]
    params := [⟨"window", .second⟩, ⟨"reversal_angle", .degree⟩, ⟨"yaw_tolerance", .degreePerSecond⟩]
    body := .formula body
    residues := ["Where the turn is made is the caller's: the calling rule places the road user on the highway its words name."]  -- the record's, verbatim; not yours to change
    narrowings := [
      { span := "at some observation of that window"
        why := "Read as some observation of the same back window of length `window` (time) that the heading change is taken over, the judged observation included: `not (holdsFor time window u (not ...))`."
        kind := "reading" }]
    supersedes := none }

end TrafficSpec.Concepts.motion.u_turn
