/-
  drv.motion.moving_forward — Road user u moves forwards at the observation: its motion points along the direction its body points. It holds where the component of u's velocity (kin.velocity, m/s) along its heading (kin.heading, read normalised) is positive and exceeds speed_tolerance, a magnitude that stands only for the source's speed resolution. It fails where that component is zero, negative or within speed_tolerance of zero (a halt, backward motion, or motion across the heading); it is unknown where u's velocity or heading is unobserved. Not denoted: the gear selected (kin.gear), how far or how long u has moved forwards, how fast it moves relative to any limit, where u is, or u's motion relative to a lane's direction.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the component of u's velocity (kin.velocity, m/s) along its heading (kin.heading, read normalised) is positive and exceeds speed_tolerance: atoms ['kin.velocity', 'kin.heading'], concepts []

  How they are written:
  - u's velocity: `Term.measure "kin_velocity" [u, "x"|"y"]`, its world-frame components (m/s);
  - u's heading, read normalised: `Term.measure "kin_heading" [u, "x"|"y"]`, the components of the
    heading the measure reads as a unit vector;
  - the component of the velocity along the heading: their dot product
    `vx·hx + vy·hy` (m/s) — `alongHeading`;
  - "is positive and exceeds speed_tolerance": `alongHeading > speed_tolerance`. The contract calls
    speed_tolerance a magnitude (the source's speed resolution), so it is non-negative and a
    component that exceeds it is positive; the separate "positive" conjunct would decide nothing
    for any admissible tolerance and is not written (declared as a narrowing).
  - False where the component is zero, negative or at most speed_tolerance (a halt, backing, motion
    across the heading); unknown where either vector is unobserved, through the measures' absence.
    The gear (kin.gear) is not read.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.moving_forward

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pSpeedTolerance : Term := .param "speed_tolerance"

/-- u's velocity components (m/s, world frame). -/
def velX : Term := .measure "kin_velocity" [aU, .lit "x"]
def velY : Term := .measure "kin_velocity" [aU, .lit "y"]

/-- u's heading components, read normalised (the measure reads `kin.heading` as a unit vector). -/
def headX : Term := .measure "kin_heading" [aU, .lit "x"]
def headY : Term := .measure "kin_heading" [aU, .lit "y"]

/-- The component of u's velocity along its heading: their dot product (m/s). -/
def alongHeading : Term := .add (.mul velX headX) (.mul velY headY)

/-- That component exceeds the speed tolerance (a non-negative magnitude): forward motion. -/
def body : Formula := .cmp alongHeading .gt pSpeedTolerance

def concept : Concept :=
  { id := "drv.motion.moving_forward"
    contract := "Road user u moves forwards at the observation: its motion points along the direction its body points. It holds where the component of u's velocity (kin.velocity, m/s) along its heading (kin.heading, read normalised) is positive and exceeds speed_tolerance, a magnitude that stands only for the source's speed resolution. It fails where that component is zero, negative or within speed_tolerance of zero (a halt, backward motion, or motion across the heading); it is unknown where u's velocity or heading is unobserved. Not denoted: the gear selected (kin.gear), how far or how long u has moved forwards, how fast it moves relative to any limit, where u is, or u's motion relative to a lane's direction."
    definition := none
    args := [("u", .track)]
    params := [⟨"speed_tolerance", .metrePerSecond⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := [
      { span := "is positive and exceeds speed_tolerance"
        why := "speed_tolerance is a magnitude (the source's speed resolution), hence non-negative; a component exceeding it is positive, so the body writes the single comparison component > speed_tolerance"
        kind := "reading" } ]
    supersedes := none }

end TrafficSpec.Concepts.motion.moving_forward
