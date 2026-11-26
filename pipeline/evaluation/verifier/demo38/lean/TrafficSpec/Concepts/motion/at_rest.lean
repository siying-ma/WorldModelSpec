/-
  drv.motion.at_rest — The road user is at rest at the observation, the state a required stop denotes: "complete cessation from movement", observed as its speed (kin.speed) at that observation being at most the speed tolerance, the bound below which a sampled speed counts as no movement (the source's speed resolution). A state at one observation: it holds at every observation at which the road user is at rest and at none at which it moves faster than the tolerance. Not denoted: how long the road user stays at rest, where it is or why it halted, and its brake lamp, service brake or parking brake, none of which is a halt.

  Based on the posted definition `DEF-NRS-484A-255`: the contract above is this record's reading
  of it, not its text.

  The posted text (the definition's words; the concept denotes its contract):
    “Stop,” when required, means complete cessation from movement.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    its speed (kin.speed): atoms ['kin.speed'], concepts []
      written `.cmp (.measure "kin_speed" [u]) .le speed_tolerance`: "at most" is `le`, at the
      judged observation only (no window: the contract denotes no duration).

  Choices the contract left open: none; no narrowing is declared.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.at_rest

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pSpeedTolerance : Term := .param "speed_tolerance"

/-- "its speed (kin.speed) at that observation being at most the speed tolerance": the road user's
    sampled speed at the judged observation compared `le` with the formal tolerance. Unknown where the
    speed is unobserved (an absent atom), never false. -/
def body : Formula := .cmp (.measure "kin_speed" [aU]) .le pSpeedTolerance

def concept : Concept :=
  { id := "drv.motion.at_rest"
    contract := "The road user is at rest at the observation, the state a required stop denotes: \"complete cessation from movement\", observed as its speed (kin.speed) at that observation being at most the speed tolerance, the bound below which a sampled speed counts as no movement (the source's speed resolution). A state at one observation: it holds at every observation at which the road user is at rest and at none at which it moves faster than the tolerance. Not denoted: how long the road user stays at rest, where it is or why it halted, and its brake lamp, service brake or parking brake, none of which is a halt."
    definition := some "DEF-NRS-484A-255"
    args := [("u", .track)]
    params := [⟨"speed_tolerance", .metrePerSecond⟩]
    body := .formula body
    residues := ["The scope of the definition (a stop that the law requires) decides which definition of “stop” applies, not the state the concept observes."]  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.at_rest
