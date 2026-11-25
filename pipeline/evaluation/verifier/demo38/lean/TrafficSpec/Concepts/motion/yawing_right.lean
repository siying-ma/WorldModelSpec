/-
  drv.motion.yawing_right — The road user's heading is turning to its right more quickly than following the roadway's bend would turn it: its yaw rate to the right (the negative of kin.yaw_rate, which is left positive) exceeds, by at least the yaw tolerance, the yaw rate that following the bend at its speed would give, which is the roadway's curvature at its position (st.curvature) times its speed (kin.speed), converted to degrees per second. deg/s compared; a state at one observation: it holds at every observation at which the yaw rate to the right stands so far above the bend's and at none at which it does not. The curvature is a magnitude, so the bend's yaw rate is counted toward the right whichever way the road bends: on a bend to the left, turning to the right is recognized only once its yaw rate exceeds that magnitude by the tolerance. Not denoted: a bend of the road followed without turning; turning to the left; the heading change accumulated over a manoeuvre, which a turn concept measures.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    its yaw rate to the right (the negative of kin.yaw_rate, which is left positive): atoms ['kin.yaw_rate'], concepts []
      written `Term.neg (kin_yaw_rate u)`.
    the roadway's curvature at its position (st.curvature): atoms ['st.curvature'], concepts []
      written `st_curvature u` (a magnitude, as the accessor returns it).
    its speed (kin.speed): atoms ['kin.speed'], concepts []
      written `kin_speed u`; the bend's yaw rate is curvature × speed (rad/s) × degrees per radian.

  "exceeds, by at least the yaw tolerance": `-yaw ≥ bend + yaw_tolerance` (`ge`, as "at least"
  says). A state at one observation: no time operator.

  Literals the contract states (declared; written through a `Units` constructor):
    57.29577951308232 deg — a geometric constant, degrees per radian: converts the bend's yaw rate, curvature times speed in rad/s, into deg/s
      written exactly as the rational 5729577951308232 / 10^14 (`Units.ratio`, unit tag `.degree`):
      no degree constructor takes a fraction finer than a millidegree.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.yawing_right

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pYawTolerance : Term := .param "yaw_tolerance"

/-- Degrees per radian, the record's declared literal. -/
def degPerRad : Term := .lit (Units.ratio 5729577951308232 100000000000000) .degree

/-- The yaw rate to the right: the negative of the left-positive yaw rate (deg/s). -/
def yawRight : Term := .neg (.measure "kin_yaw_rate" [aU])

/-- The yaw rate of following the roadway's bend at the road user's speed, in deg/s. -/
def bendYaw : Term :=
  .mul (.mul (.measure "st_curvature" [aU]) (.measure "kin_speed" [aU])) degPerRad

def body : Formula :=
  .cmp yawRight .ge (.add bendYaw pYawTolerance)

def concept : Concept :=
  { id := "drv.motion.yawing_right"
    contract := "The road user's heading is turning to its right more quickly than following the roadway's bend would turn it: its yaw rate to the right (the negative of kin.yaw_rate, which is left positive) exceeds, by at least the yaw tolerance, the yaw rate that following the bend at its speed would give, which is the roadway's curvature at its position (st.curvature) times its speed (kin.speed), converted to degrees per second. deg/s compared; a state at one observation: it holds at every observation at which the yaw rate to the right stands so far above the bend's and at none at which it does not. The curvature is a magnitude, so the bend's yaw rate is counted toward the right whichever way the road bends: on a bend to the left, turning to the right is recognized only once its yaw rate exceeds that magnitude by the tolerance. Not denoted: a bend of the road followed without turning; turning to the left; the heading change accumulated over a manoeuvre, which a turn concept measures."
    definition := none
    args := [("u", .track)]
    params := [⟨"yaw_tolerance", .degreePerSecond⟩]
    body := .formula body
    residues := []
    narrowings := []
    supersedes := none }

end TrafficSpec.Concepts.motion.yawing_right
