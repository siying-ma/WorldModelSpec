/-
  drv.motion.slowing — Road user x is slowing at an observation: its speed is decreasing while it moves forward or stands. It holds where its longitudinal acceleration (kin.accel_longitudinal, m/s², signed along its heading) is below the negative of the formal decel_tolerance, the source's resolution below which a measured acceleration counts as none, and x is not backing (drv.motion.backing with the formal speed_tolerance). It is false where that acceleration is at least the negative of decel_tolerance, or where x is backing, since a backing road user's speed grows under a negative acceleration along its heading; unknown where the acceleration is not observed, or where a velocity or heading that could decide whether x is backing is not observed. A state at one observation. Not denoted: a halt (a road user at rest with no acceleration is not slowing), a lit brake lamp or a pressed service brake, or how much x has slowed in all.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    its longitudinal acceleration (kin.accel_longitudinal, m/s², signed along its heading) is below the negative of the formal decel_tolerance: atoms ['kin.accel_longitudinal'], concepts []
    x is not backing (drv.motion.backing with the formal speed_tolerance): atoms [], concepts ['drv.motion.backing']

  No magnitude below is this file's own: parameters are formals the caller fills.

  The writing:
    decelerating := kin_accel_longitudinal(x) < −decel_tolerance
    notBacking   := ¬ drv_motion_backing(x; speed_tolerance)
    body         := decelerating ∧ notBacking
  Three-valued conjunction gives the contract's verdicts: false where the acceleration is at least
  −decel_tolerance or x is backing (either conjunct false decides), unknown where the acceleration,
  or a velocity or heading that could decide backing, is unobserved and no conjunct is false. The
  strict comparison is the contract's "below"; equality reads false ("at least"). No literal, no
  narrowing.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.slowing

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aX : Arg := .var "x"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pDecelTolerance : Term := .param "decel_tolerance"
def pSpeedTolerance : Term := .param "speed_tolerance"

/-- "its longitudinal acceleration (kin.accel_longitudinal, m/s², signed along its heading) is below
    the negative of the formal decel_tolerance": a < −decel_tolerance; equality reads false, as the
    contract states ("at least the negative of decel_tolerance" is false). -/
def decelerating : Formula :=
  .cmp (.measure "kin_accel_longitudinal" [aX]) .lt (.neg pDecelTolerance)

/-- "x is not backing (drv.motion.backing with the formal speed_tolerance)": a call to the accepted
    concept, never a copy of its body. -/
def notBacking : Formula :=
  .not (.derived "drv_motion_backing" [aX] [pSpeedTolerance])

def body : Formula := .and decelerating notBacking

def concept : Concept :=
  { id := "drv.motion.slowing"
    contract := "Road user x is slowing at an observation: its speed is decreasing while it moves forward or stands. It holds where its longitudinal acceleration (kin.accel_longitudinal, m/s², signed along its heading) is below the negative of the formal decel_tolerance, the source's resolution below which a measured acceleration counts as none, and x is not backing (drv.motion.backing with the formal speed_tolerance). It is false where that acceleration is at least the negative of decel_tolerance, or where x is backing, since a backing road user's speed grows under a negative acceleration along its heading; unknown where the acceleration is not observed, or where a velocity or heading that could decide whether x is backing is not observed. A state at one observation. Not denoted: a halt (a road user at rest with no acceleration is not slowing), a lit brake lamp or a pressed service brake, or how much x has slowed in all."
    definition := none
    args := [("x", .track)]
    params := [⟨"decel_tolerance", .metrePerSecondSq⟩, ⟨"speed_tolerance", .metrePerSecond⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.slowing
