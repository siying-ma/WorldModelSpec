/-
  drv.motion.circulates_clockwise_about — Road user u travels clockwise about the reference point of region r at the observation, as seen from above in the world frame, in which counter-clockwise is the positive sense (as kin.yaw_rate counts it). It holds where the component of u's velocity (kin.velocity, m/s) perpendicular to the line from r's reference point (st.region_geometry) to u's reference point (kin.position), signed positive in the counter-clockwise sense about r's reference point, is negative and its magnitude exceeds speed_tolerance, a magnitude that stands only for the source's speed resolution. It is computed without a division: the cross product of the offset from r's reference point to u's reference point with u's velocity is negative, and its square exceeds the square of speed_tolerance times the squared length of that offset. It fails where that component is zero, positive, or within speed_tolerance of zero, so that motion straight toward or away from the reference point, a halt, and a reference point of u coinciding with r's all read false; it is unknown where u's position or velocity, or r's reference point, is unobserved. Not denoted: whether u is in r (its occupancy is the caller's), the radial part of u's motion, u's heading (the direction its body points), where in r its reference point lies, or for how long u has travelled so.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the component of u's velocity (kin.velocity, m/s): atoms ['kin.velocity'], concepts []
    u's reference point (kin.position): atoms ['kin.position'], concepts []
    r's reference point (st.region_geometry): atoms ['st.region_geometry'], concepts []

  Writing: with the offset d = (u's kin.position) − (r's st.region_geometry reference point) and
  u's velocity v = kin.velocity, the cross product c = d.x·v.y − d.y·v.x is |d| times the
  counter-clockwise-signed component of v perpendicular to d. The body is c < 0 ∧ c² >
  speed_tolerance² · (d.x² + d.y²), exactly the contract's division-free statement; c < 0 is
  written d.x·v.y < d.y·v.x (the same inequality: a zero literal would need a unit of m²/s,
  which no unit tag carries). Where the
  offset is zero, c = 0 and the first conjunct fails; a halt gives c = 0 likewise; purely radial
  motion gives c = 0. Any unobserved component of the three read atoms makes the comparisons
  unknown. The vector atoms are read component-wise through the "x"/"y" selectors.
  No choice was left open by the contract: no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.circulates_clockwise_about

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"
def aR : Arg := .var "r"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pSpeedTolerance : Term := .param "speed_tolerance"

/-- The offset from r's reference point (st.region_geometry) to u's reference point (kin.position),
    by world-frame component (+x east, +y north). -/
def dx : Term := .sub (.measure "kin_position" [aU, .lit "x"]) (.measure "st_region_geometry" [aR, .lit "x"])
def dy : Term := .sub (.measure "kin_position" [aU, .lit "y"]) (.measure "st_region_geometry" [aR, .lit "y"])

/-- u's velocity (kin.velocity), by world-frame component. -/
def vx : Term := .measure "kin_velocity" [aU, .lit "x"]
def vy : Term := .measure "kin_velocity" [aU, .lit "y"]

/-- The cross product offset × velocity: positive for counter-clockwise travel about r's
    reference point, negative for clockwise. -/
def cross : Term := .sub (.mul dx vy) (.mul dy vx)

/-- The squared length of the offset. -/
def offsetSq : Term := .add (.mul dx dx) (.mul dy dy)

/-- Clockwise, beyond the speed resolution, without a division: cross < 0 (written as
    d.x·v.y < d.y·v.x, the same inequality, since no unit tag carries m²/s for a zero literal) and
    cross² > speed_tolerance² · |offset|². -/
def body : Formula :=
  .and (.cmp (.mul dx vy) .lt (.mul dy vx))
       (.cmp (.mul cross cross) .gt (.mul (.mul pSpeedTolerance pSpeedTolerance) offsetSq))

def concept : Concept :=
  { id := "drv.motion.circulates_clockwise_about"
    contract := "Road user u travels clockwise about the reference point of region r at the observation, as seen from above in the world frame, in which counter-clockwise is the positive sense (as kin.yaw_rate counts it). It holds where the component of u's velocity (kin.velocity, m/s) perpendicular to the line from r's reference point (st.region_geometry) to u's reference point (kin.position), signed positive in the counter-clockwise sense about r's reference point, is negative and its magnitude exceeds speed_tolerance, a magnitude that stands only for the source's speed resolution. It is computed without a division: the cross product of the offset from r's reference point to u's reference point with u's velocity is negative, and its square exceeds the square of speed_tolerance times the squared length of that offset. It fails where that component is zero, positive, or within speed_tolerance of zero, so that motion straight toward or away from the reference point, a halt, and a reference point of u coinciding with r's all read false; it is unknown where u's position or velocity, or r's reference point, is unobserved. Not denoted: whether u is in r (its occupancy is the caller's), the radial part of u's motion, u's heading (the direction its body points), where in r its reference point lies, or for how long u has travelled so."
    definition := none
    args := [("u", .track), ("r", .region)]
    params := [⟨"speed_tolerance", .metrePerSecond⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.circulates_clockwise_about
