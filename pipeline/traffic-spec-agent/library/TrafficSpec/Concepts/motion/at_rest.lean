/-
  drv.motion.at_rest — The road user is at rest at the observation: "complete cessation from movement", observed on the sampled speed. It holds where the road user's speed (kin.speed, m/s) is at most the tolerance speed_tolerance, a magnitude that stands only for the source's speed resolution, so that measurement noise on a standing body still reads as at rest; it fails where the speed exceeds that tolerance, and it is unknown where the speed is not observed. It states the observation only: not how long the road user has been at rest, not where it is, not why it halted, and not whether its engine runs, its parking brake is set or its brake lamps are lit.

  Based on the posted definition `DEF-NRS-484A-255`: the contract above is this record's reading
  of it, not its text.

  The posted text (the definition's words; the concept denotes its contract):
    “Stop,” when required, means complete cessation from movement.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the road user's speed (kin.speed, m/s) is at most the tolerance speed_tolerance: atoms ['kin.speed'], concepts []

  Written: `kin_speed s ≤ speed_tolerance` (`.cmp … .le …`). "at most" is `le`, "exceeds" its
  negation; the comparison is unknown where the speed is not observed. No choice was left open:
  no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.at_rest

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aS : Arg := .var "s"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pSpeedTolerance : Term := .param "speed_tolerance"

/-- "the road user's speed (kin.speed, m/s) is at most the tolerance speed_tolerance": the sampled
    speed of `s` compared with the formal tolerance by `le`; an unobserved speed leaves the
    comparison unknown. -/
def body : Formula := .cmp (.measure "kin_speed" [aS]) .le pSpeedTolerance

def concept : Concept :=
  { id := "drv.motion.at_rest"
    contract := "The road user is at rest at the observation: \"complete cessation from movement\", observed on the sampled speed. It holds where the road user's speed (kin.speed, m/s) is at most the tolerance speed_tolerance, a magnitude that stands only for the source's speed resolution, so that measurement noise on a standing body still reads as at rest; it fails where the speed exceeds that tolerance, and it is unknown where the speed is not observed. It states the observation only: not how long the road user has been at rest, not where it is, not why it halted, and not whether its engine runs, its parking brake is set or its brake lamps are lit."
    definition := some "DEF-NRS-484A-255"
    args := [("s", .track)]
    params := [⟨"speed_tolerance", .metrePerSecond⟩]
    body := .formula body
    residues := ["The definition's words \"when required\" state when the word applies, which is the calling rule's own condition; the concept states only the state of being at rest."]  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.at_rest
