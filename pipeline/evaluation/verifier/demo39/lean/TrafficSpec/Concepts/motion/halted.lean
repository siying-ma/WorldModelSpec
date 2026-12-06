/-
  drv.motion.halted — Road user u is at rest at the observation: "complete cessation from movement", observed as its speed (kin.speed) at or below speed_tolerance, the magnitude at or below which a sampled speed counts as no movement (the source's speed resolution). A road user moving at any speed above speed_tolerance is not at rest. Not denoted: how long the rest lasts (the concept holds at one observation), where it happens, why, or whether the service brake or the brake lamp is applied.

  Based on the posted definition `DEF-NRS-484A-255`: the contract above is this record's reading
  of it, not its text.

  The posted text (the definition's words; the concept denotes its contract):
    “Stop,” when required, means complete cessation from movement.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    its speed (kin.speed) at or below speed_tolerance: atoms ['kin.speed'], concepts []
      written `.cmp (.measure "kin_speed" [u]) .le (.param "speed_tolerance")` — "at or below" is
      `le`, so a speed equal to the tolerance counts as rest; no choice was left open (no narrowing).

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.halted

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pSpeedTolerance : Term := .param "speed_tolerance"

/-- "its speed (kin.speed) at or below speed_tolerance": the sampled speed of `u` compared with the
    tolerance by `le`; a speed above it is not at rest, an unobserved speed is unknown. -/
def body : Formula := .cmp (.measure "kin_speed" [aU]) .le pSpeedTolerance

def concept : Concept :=
  { id := "drv.motion.halted"
    contract := "Road user u is at rest at the observation: \"complete cessation from movement\", observed as its speed (kin.speed) at or below speed_tolerance, the magnitude at or below which a sampled speed counts as no movement (the source's speed resolution). A road user moving at any speed above speed_tolerance is not at rest. Not denoted: how long the rest lasts (the concept holds at one observation), where it happens, why, or whether the service brake or the brake lamp is applied."
    definition := some "DEF-NRS-484A-255"
    args := [("u", .track)]
    params := [⟨"speed_tolerance", .metrePerSecond⟩]
    body := .formula body
    residues := ["The definition's scope (a stop a rule requires) belongs to the calling rule; the notion of rest is the same whatever rule calls it."]  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.halted
