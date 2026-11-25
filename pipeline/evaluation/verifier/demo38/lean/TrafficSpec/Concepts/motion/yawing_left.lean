/-
  drv.motion.yawing_left — The road user's heading is turning to its left more quickly than following the roadway's bend would turn it: its yaw rate (kin.yaw_rate, left positive) exceeds, by at least the yaw tolerance, the yaw rate that following the bend at its speed would give, which is the roadway's curvature at its position (st.curvature) times its speed (kin.speed), converted to degrees per second. deg/s compared; a state at one observation: it holds at every observation at which the yaw rate stands so far above the bend's and at none at which it does not. The curvature is a magnitude, so the bend's yaw rate is counted toward the left whichever way the road bends: on a bend to the right, turning to the left is recognized only once its yaw rate exceeds that magnitude by the tolerance. Not denoted: a bend of the road followed without turning; turning to the right; the heading change accumulated over a manoeuvre, which a turn concept measures.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    its yaw rate (kin.yaw_rate, left positive): atoms ['kin.yaw_rate'], concepts []
    the roadway's curvature at its position (st.curvature): atoms ['st.curvature'], concepts []
    its speed (kin.speed): atoms ['kin.speed'], concepts []

  Literals the contract states (declared; written through a `Units` constructor):
    57.29577951308232 deg — a geometric constant, degrees per radian: converts the bend's yaw rate, curvature times speed in rad/s, into deg/s

  No magnitude below is this file's own: parameters are formals the caller fills.

  How the elements are written (one observation, no time operator):
    kin_yaw_rate(u) ≥ st_curvature(u) · kin_speed(u) · 57.29577951308232 deg + yaw_tolerance
  "exceeds, by at least the yaw tolerance" is `ge` on the difference, written as the yaw rate at
  least the bend's yaw rate plus the tolerance. The curvature is the atom's magnitude, so the bend's
  yaw rate counts toward the left on either hand of bend, as the contract states. Any of the three
  atoms unobserved leaves the comparison unknown.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.yawing_left

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pYawTolerance : Term := .param "yaw_tolerance"

/-- Degrees per radian, the record's declared literal (57.29577951308232 deg), exactly: no degree
    constructor reaches its fourteen decimals, so the value is written as the exact fraction
    57.29577951308232 = 5729577951308232 / 10^14 through `Units.ratio`, tagged `.degree`. -/
def degPerRad : Term := .lit (Units.ratio 5729577951308232 100000000000000) .degree

/-- The yaw rate of following the bend at the road user's speed, deg/s: curvature (1/m, a
    magnitude) times speed (m/s), in rad/s, times degrees per radian. -/
def bendYawRate : Term :=
  .mul (.mul (.measure "st_curvature" [aU]) (.measure "kin_speed" [aU])) degPerRad

/-- At the observation: the yaw rate (left positive) is at least the bend's yaw rate plus the
    tolerance ("exceeds, by at least the yaw tolerance"). -/
def body : Formula :=
  .cmp (.measure "kin_yaw_rate" [aU]) .ge (.add bendYawRate pYawTolerance)

def concept : Concept :=
  { id := "drv.motion.yawing_left"
    contract := "The road user's heading is turning to its left more quickly than following the roadway's bend would turn it: its yaw rate (kin.yaw_rate, left positive) exceeds, by at least the yaw tolerance, the yaw rate that following the bend at its speed would give, which is the roadway's curvature at its position (st.curvature) times its speed (kin.speed), converted to degrees per second. deg/s compared; a state at one observation: it holds at every observation at which the yaw rate stands so far above the bend's and at none at which it does not. The curvature is a magnitude, so the bend's yaw rate is counted toward the left whichever way the road bends: on a bend to the right, turning to the left is recognized only once its yaw rate exceeds that magnitude by the tolerance. Not denoted: a bend of the road followed without turning; turning to the right; the heading change accumulated over a manoeuvre, which a turn concept measures."
    definition := none
    args := [("u", .track)]
    params := [⟨"yaw_tolerance", .degreePerSecond⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.yawing_left
