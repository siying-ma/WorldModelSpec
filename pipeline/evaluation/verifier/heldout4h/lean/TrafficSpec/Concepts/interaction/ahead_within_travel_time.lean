/-
  drv.interaction.ahead_within_travel_time — Road user b lies ahead of road user a within the distance a covers at its current speed in the time horizon, at the observation: a is coming up to b. Observed as: the bearing of b from a in a's frame (rel.bearing, m) has a positive longitudinal component, and that component is at most a's speed (kin.speed, m/s) times horizon, horizon being the time ahead within which what lies before a road user counts as being come up to. It is a state at the observation: false where b lies abreast of or behind a's reference point along a's heading, and false where b lies farther ahead than that distance, so false where a's speed is zero; unknown where the bearing or a's speed is unobserved. Not denoted: the lateral offset of b from a, the lane, region or way either occupies, whether b moves or in which direction, the gap between the bodies, whether a's path bends, or the class of either.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the bearing of b from a in a's frame (rel.bearing, m) has a positive longitudinal component: atoms ['rel.bearing'], concepts []
    at most a's speed (kin.speed, m/s) times horizon: atoms ['kin.speed'], concepts []

  How they are written:
  - the longitudinal component of b's bearing from a: `rel_bearing [a, b, "x"]` (the measured
    atom's component in a's frame, x along a's heading, metres) — `longOffset`;
  - positive: `longOffset > 0` — false where b is abreast of (0) or behind a's reference point;
  - at most a's speed times horizon: `longOffset ≤ kin_speed [a] · horizon`, written as a product;
    with a's speed zero the bound is 0 and, with the first conjunct, the body is false;
  - the body is the Kleene conjunction of the two: unknown where the bearing or a's speed is
    unobserved and could change the answer. No choice was left open by the contract: no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.interaction.ahead_within_travel_time

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aA : Arg := .var "a"
def aB : Arg := .var "b"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pHorizon : Term := .param "horizon"

/-- The longitudinal component of the bearing of b from a, in a's frame (m): `rel_bearing` with
    the component selector `"x"` (along a's heading; `"y"` is the lateral component). -/
def longOffset : Term := .measure "rel_bearing" [aA, aB, .lit "x"]

/-- The distance a covers at its current speed in the horizon: a's speed times horizon (m). -/
def travelDistance : Term := .mul (.measure "kin_speed" [aA]) pHorizon

/-- b lies ahead of a's reference point along a's heading. -/
def ahead : Formula := .cmp longOffset .gt (.lit Q.zero .metre)

/-- b lies no farther ahead than a covers in the horizon (a product, no division). -/
def withinReach : Formula := .cmp longOffset .le travelDistance

def body : Formula := .and ahead withinReach

def concept : Concept :=
  { id := "drv.interaction.ahead_within_travel_time"
    contract := "Road user b lies ahead of road user a within the distance a covers at its current speed in the time horizon, at the observation: a is coming up to b. Observed as: the bearing of b from a in a's frame (rel.bearing, m) has a positive longitudinal component, and that component is at most a's speed (kin.speed, m/s) times horizon, horizon being the time ahead within which what lies before a road user counts as being come up to. It is a state at the observation: false where b lies abreast of or behind a's reference point along a's heading, and false where b lies farther ahead than that distance, so false where a's speed is zero; unknown where the bearing or a's speed is unobserved. Not denoted: the lateral offset of b from a, the lane, region or way either occupies, whether b moves or in which direction, the gap between the bodies, whether a's path bends, or the class of either."
    definition := none
    args := [("a", .track), ("b", .track)]
    params := [⟨"horizon", .second⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.interaction.ahead_within_travel_time
