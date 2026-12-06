/-
  drv.motion.decelerating — Road user u is slowing down while moving forward at the observation: its speed (kin.speed) is above speed_tolerance, it is not backing (drv.motion.backing, with the same speed_tolerance), and its longitudinal acceleration (kin.accel_longitudinal, along its heading) is below the negative of accel_tolerance, the magnitude at or below which a sampled acceleration counts as no slowing (the source's acceleration resolution). Not denoted: how much the speed falls or to what speed; whether the service brake or the brake lamp is applied; a halt, which is drv.motion.halted; a road user speeding up while backing, whose longitudinal acceleration is also negative; where or why it slows.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    its speed (kin.speed) is above speed_tolerance: atoms ['kin.speed'], concepts []
    it is not backing (drv.motion.backing, with the same speed_tolerance): atoms [], concepts ['drv.motion.backing']
    its longitudinal acceleration (kin.accel_longitudinal, along its heading) is below the negative of accel_tolerance: atoms ['kin.accel_longitudinal'], concepts []

  Written: the conjunction of three comparisons/calls, at the judged observation.
    - kin_speed u > speed_tolerance ("above": strict, at or below is no movement).
    - ¬ drv_motion_backing(u; speed_tolerance), the caller's speed_tolerance passed through.
    - kin_accel_longitudinal u < −accel_tolerance ("below the negative": strict, a magnitude at or
      below the tolerance counts as no slowing).
  The service brake, brake lamp, gear and place are not read. Where any read atom is unobserved
  and the others do not already decide false, the concept is unknown. No choice was left open:
  no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.decelerating

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pAccelTolerance : Term := .param "accel_tolerance"
def pSpeedTolerance : Term := .param "speed_tolerance"

/-- u's speed (m/s) and its signed longitudinal acceleration along its heading (m/s²). -/
def speed : Term := .measure "kin_speed" [aU]
def accel : Term := .measure "kin_accel_longitudinal" [aU]

/-- Moving: the speed is above speed_tolerance (strict: at or below is no movement). -/
def moving : Formula := .cmp speed .gt pSpeedTolerance

/-- Not backing, with the same speed_tolerance. -/
def notBacking : Formula := .not (.derived "drv_motion_backing" [aU] [pSpeedTolerance])

/-- Slowing: the longitudinal acceleration is below −accel_tolerance (strict: a magnitude at or
    below the tolerance is no slowing). -/
def slowing : Formula := .cmp accel .lt (.neg pAccelTolerance)

def body : Formula := .and moving (.and notBacking slowing)

def concept : Concept :=
  { id := "drv.motion.decelerating"
    contract := "Road user u is slowing down while moving forward at the observation: its speed (kin.speed) is above speed_tolerance, it is not backing (drv.motion.backing, with the same speed_tolerance), and its longitudinal acceleration (kin.accel_longitudinal, along its heading) is below the negative of accel_tolerance, the magnitude at or below which a sampled acceleration counts as no slowing (the source's acceleration resolution). Not denoted: how much the speed falls or to what speed; whether the service brake or the brake lamp is applied; a halt, which is drv.motion.halted; a road user speeding up while backing, whose longitudinal acceleration is also negative; where or why it slows."
    definition := none
    args := [("u", .track)]
    params := [⟨"accel_tolerance", .metrePerSecondSq⟩, ⟨"speed_tolerance", .metrePerSecond⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.decelerating
