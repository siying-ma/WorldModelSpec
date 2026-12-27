/-
  drv.motion.reversing — Road user u moves backwards at the observation: its motion points against the direction its body points. It holds where the component of u's velocity (kin.velocity, m/s) along its heading (kin.heading, read normalised) is negative and its magnitude exceeds speed_tolerance, a magnitude that stands only for the source's speed resolution. It fails where that component is zero, positive or within speed_tolerance of zero (a halt, forward motion, or motion across the heading); it is unknown where u's velocity or heading is unobserved. Not denoted: the gear selected (kin.gear), how far or how long u has moved backwards, where u is, or u's motion relative to a lane's direction.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the component of u's velocity (kin.velocity, m/s): atoms ['kin.velocity'], concepts []
    along its heading (kin.heading, read normalised): atoms ['kin.heading'], concepts []

  How they are written: the component along the heading is the dot product
  vx·hx + vy·hy of `kin_velocity u` and `kin_heading u` (read normalised by Core: a unit vector up
  to a factor below 1 + 2·10⁻⁶, exactly unit for an axis-aligned heading). "Negative and its
  magnitude exceeds speed_tolerance" is the strict comparison component < −speed_tolerance; a
  component at −speed_tolerance or above (zero, positive, or within the tolerance) fails. Either
  atom unobserved leaves the product, and so the comparison, unknown. No choice was left open.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.reversing

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pSpeedTolerance : Term := .param "speed_tolerance"

/-- The component of u's velocity along its heading (read normalised): the dot product of
    `kin_velocity` and `kin_heading`, in m/s; unknown where either is unobserved. -/
def alongHeading : Term :=
  .add (.mul (.measure "kin_velocity" [aU, .lit "x"]) (.measure "kin_heading" [aU, .lit "x"]))
       (.mul (.measure "kin_velocity" [aU, .lit "y"]) (.measure "kin_heading" [aU, .lit "y"]))

/-- The component is negative and its magnitude exceeds speed_tolerance: below −speed_tolerance. -/
def body : Formula := .cmp alongHeading .lt (.neg pSpeedTolerance)

def concept : Concept :=
  { id := "drv.motion.reversing"
    contract := "Road user u moves backwards at the observation: its motion points against the direction its body points. It holds where the component of u's velocity (kin.velocity, m/s) along its heading (kin.heading, read normalised) is negative and its magnitude exceeds speed_tolerance, a magnitude that stands only for the source's speed resolution. It fails where that component is zero, positive or within speed_tolerance of zero (a halt, forward motion, or motion across the heading); it is unknown where u's velocity or heading is unobserved. Not denoted: the gear selected (kin.gear), how far or how long u has moved backwards, where u is, or u's motion relative to a lane's direction."
    definition := none
    args := [("u", .track)]
    params := [⟨"speed_tolerance", .metrePerSecond⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.reversing
