/-
  drv.motion.stopping_distance — The distance the road user would cover from the observation until it comes to rest if it kept its speed for the reaction time and then decelerated uniformly at the deceleration: its speed (kin.speed) times the reaction time, plus its speed squared divided by twice the deceleration. m; a quantity at one observation, computed for level ground. Not denoted: whether the road user is braking or will stop; the friction, surface or grade of the road, which a caller reads in choosing the deceleration it passes; a distance actually travelled (kin.path_length).

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    its speed (kin.speed): atoms ['kin.speed'], concepts []

  Literals the contract states (declared; written through a `Units` constructor):
    0.5 ratio — a geometric constant, the factor one half of uniform-deceleration kinematics: the braking distance is the speed squared over twice the deceleration

  No magnitude below is this file's own: parameters are formals the caller fills.

  How the contract's words are written:
    "its speed (kin.speed)" — `Term.measure "kin_speed" [u]`, the speed of the formal `u`.
    "its speed times the reaction time" — `speed * reaction_time`.
    "its speed squared divided by twice the deceleration" — `(1/2 · speed · speed) / deceleration`,
      the declared literal one half written through `Units.ratio 1 2`; the divisor is the formal
      parameter `deceleration` (strictly positive by its meaning), never a measured atom.
    "plus" — `Term.add` of the two.
  No choice was left open: the body is the contract's formula term for term; no narrowing.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.stopping_distance

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pReactionTime : Term := .param "reaction_time"
def pDeceleration : Term := .param "deceleration"

/-- Its speed (kin.speed), m/s. -/
def speed : Term := .measure "kin_speed" [aU]

/-- The declared literal one half (ratio) of uniform-deceleration kinematics. -/
def half : Term := .lit (Units.ratio 1 2) .ratio

/-- The reaction distance: its speed times the reaction time (m). -/
def reactionDistance : Term := .mul speed pReactionTime

/-- The braking distance: its speed squared divided by twice the deceleration, written as one half
    of the speed squared over the deceleration (m). The divisor is the parameter, never a
    measurement. -/
def brakingDistance : Term := .div (.mul half (.mul speed speed)) pDeceleration

/-- The stopping distance: the reaction distance plus the braking distance (m). -/
def body : Term := .add reactionDistance brakingDistance

def concept : Concept :=
  { id := "drv.motion.stopping_distance"
    contract := "The distance the road user would cover from the observation until it comes to rest if it kept its speed for the reaction time and then decelerated uniformly at the deceleration: its speed (kin.speed) times the reaction time, plus its speed squared divided by twice the deceleration. m; a quantity at one observation, computed for level ground. Not denoted: whether the road user is braking or will stop; the friction, surface or grade of the road, which a caller reads in choosing the deceleration it passes; a distance actually travelled (kin.path_length)."
    definition := none
    args := [("u", .track)]
    params := [⟨"reaction_time", .second⟩, ⟨"deceleration", .metrePerSecondSq⟩]
    body := .quantity body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.stopping_distance
