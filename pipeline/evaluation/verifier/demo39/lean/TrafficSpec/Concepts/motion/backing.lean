/-
  drv.motion.backing — Road user u is moving rearward at the observation: the component of its velocity (kin.velocity) along its heading (kin.heading) is negative, with a magnitude above speed_tolerance (the source's speed resolution). The component is the projection on the unit direction the body points, whatever the length at which the heading is read: a heading read longer than a unit vector does not lengthen the component. A road user at rest, moving forward, or moving with no rearward component beyond the tolerance is not backing. Not denoted: the gear selected (kin.gear) — a vehicle in reverse gear rolling forward is not backing, one in a forward gear rolling back on a grade is; a turn; the place of the movement.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the component of its velocity (kin.velocity) along its heading (kin.heading): atoms ['kin.velocity', 'kin.heading'], concepts []
    The component is the projection on the unit direction the body points, whatever the length at which the heading is read: a heading read longer than a unit vector does not lengthen the component.: atoms ['kin.heading', 'kin.velocity'], concepts []

  Written: the component of the velocity along the heading is v·h = vx·hx + vy·hy, with h the
  heading as Core reads it (normalised: the unit direction times a factor k in [1, 1 + 2·10⁻⁶)), so
  v·h is k times the unit-direction component c. "Negative" is v·h < 0 (k > 0, so the sign is c's).
  "A magnitude above speed_tolerance" (strict: at or below is no rearward movement, per the
  parameter's meaning) is (v·h)² > speed_tolerance² · (hx² + hy²): both sides are k² times
  c² > speed_tolerance², so the factor cancels and the heading's read length does not lengthen the
  component. The gear is not read. Where velocity or heading is unobserved, the concept is unknown.
  No choice was left open: no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.backing

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pSpeedTolerance : Term := .param "speed_tolerance"

/-- Components of u's velocity (m/s) and of its heading as read (normalised by Core, a unit vector
    times a factor in [1, 1 + 2·10⁻⁶)). -/
def vx : Term := .measure "kin_velocity" [aU, .lit "x"]
def vy : Term := .measure "kin_velocity" [aU, .lit "y"]
def hx : Term := .measure "kin_heading" [aU, .lit "x"]
def hy : Term := .measure "kin_heading" [aU, .lit "y"]

/-- v · h with h as read: the component along the heading times the read factor. -/
def dot : Term := .add (.mul vx hx) (.mul vy hy)

/-- The heading's squared length as read: the read factor squared. -/
def headingSq : Term := .add (.mul hx hx) (.mul hy hy)

def zero : Term := .lit (Units.metresPerSecond 0) .metrePerSecond

/-- The component is negative (toward the rear) and its magnitude is above speed_tolerance:
    (v·h)² > speed_tolerance² · |h|², both sides scaled by the read factor squared, so the verdict
    is that of the unit-direction component. -/
def body : Formula :=
  .and (.cmp dot .lt zero)
       (.cmp (.mul dot dot) .gt (.mul (.mul pSpeedTolerance pSpeedTolerance) headingSq))

def concept : Concept :=
  { id := "drv.motion.backing"
    contract := "Road user u is moving rearward at the observation: the component of its velocity (kin.velocity) along its heading (kin.heading) is negative, with a magnitude above speed_tolerance (the source's speed resolution). The component is the projection on the unit direction the body points, whatever the length at which the heading is read: a heading read longer than a unit vector does not lengthen the component. A road user at rest, moving forward, or moving with no rearward component beyond the tolerance is not backing. Not denoted: the gear selected (kin.gear) — a vehicle in reverse gear rolling forward is not backing, one in a forward gear rolling back on a grade is; a turn; the place of the movement."
    definition := none
    args := [("u", .track)]
    params := [⟨"speed_tolerance", .metrePerSecond⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.backing
