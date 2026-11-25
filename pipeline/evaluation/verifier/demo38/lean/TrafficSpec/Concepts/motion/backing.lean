/-
  drv.motion.backing — The road user moves rearward at the observation: the component of its velocity (kin.velocity) along the direction its body points (kin.heading) is below the negative of the speed tolerance, the bound below which a sampled speed counts as no movement. The component is taken along the heading as a formula reads it, the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶, so it carries that rounding: a component whose magnitude lies within that relative rounding of the tolerance may be read on either side of it. m/s, world frame; a state at one observation. Not denoted: the gear selected (kin.gear), since a vehicle in reverse gear may stand or roll forward and one in a forward gear may roll back; a halt; travel against a lane's designated direction while facing along it.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the component of its velocity (kin.velocity) along the direction its body points (kin.heading): atoms ['kin.velocity', 'kin.heading'], concepts []
    taken along the heading as a formula reads it, the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶, so it carries that rounding: atoms ['kin.heading'], concepts []

  No magnitude below is this file's own: parameters are formals the caller fills.

  How the body writes it:
    alongHeading    kin_velocity(u).x · kin_heading(u).x + kin_velocity(u).y · kin_heading(u).y
                    (the heading as a formula reads it: normalised, carrying its rounding factor)
    body            alongHeading < −speed_tolerance
  No choice is left open by the contract: no narrowing.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.backing

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pSpeedTolerance : Term := .param "speed_tolerance"

/-- The component of the velocity along the heading as a formula reads it (the normalised heading,
    the unit vector times a factor in [1, 1 + 2·10⁻⁶)): vx·hx + vy·hy, m/s. -/
def alongHeading : Term :=
  .add (.mul (.measure "kin_velocity" [aU, .lit "x"]) (.measure "kin_heading" [aU, .lit "x"]))
       (.mul (.measure "kin_velocity" [aU, .lit "y"]) (.measure "kin_heading" [aU, .lit "y"]))

/-- Rearward motion: the component along the heading below the negative of the speed tolerance. -/
def body : Formula :=
  .cmp alongHeading .lt (.neg pSpeedTolerance)

def concept : Concept :=
  { id := "drv.motion.backing"
    contract := "The road user moves rearward at the observation: the component of its velocity (kin.velocity) along the direction its body points (kin.heading) is below the negative of the speed tolerance, the bound below which a sampled speed counts as no movement. The component is taken along the heading as a formula reads it, the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶, so it carries that rounding: a component whose magnitude lies within that relative rounding of the tolerance may be read on either side of it. m/s, world frame; a state at one observation. Not denoted: the gear selected (kin.gear), since a vehicle in reverse gear may stand or roll forward and one in a forward gear may roll back; a halt; travel against a lane's designated direction while facing along it."
    definition := none
    args := [("u", .track)]
    params := [⟨"speed_tolerance", .metrePerSecond⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.backing
