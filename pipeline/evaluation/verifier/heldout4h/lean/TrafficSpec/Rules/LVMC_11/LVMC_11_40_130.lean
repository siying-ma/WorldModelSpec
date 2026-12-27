/-
  LVMC_11_40_130 — LVMC-11-40-130

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (obligation): It shall be unlawful for any person to operate
    s2 (subject): a bicycle
    s3 (standard): at a speed greater than is reasonable and prudent under the conditions then existing

  Elements (span → atoms, derived):
    s1: atoms ['kin.speed'], derived []
    s2: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle'], derived []

  How each is written:
    s2 → the class of `s`: `ru_aggregate s "DEF-NRS-484A-025::bicycle"`. No trigger or condition
         span: the applicability is `tt`.
    s1 → the subject's speed `v = kin_speed s`, read through the bicycle's controlled motion (the
         record's observable reading).
    s3 → the operationalization (surrogate), with `a` the braking deceleration selected by the
         surface: `p.bicycle_braking_deceleration_ice` where `env_ice_or_snow`, else
         `p.bicycle_braking_deceleration_wet` where `env_wet_road`, else
         `p.bicycle_braking_deceleration_dry` (a `Term.cond`, so the comparison is decided wherever
         the surface reading selects one deceleration).
         * Stopping bound: `v·t_pr + v²/(2a) ≤ min(sight, visibility)`, written as the
           conjunction of `v·t_pr + v²/(2a) ≤ d` for d each of the two distances (a bound by a
           minimum is the conjunction of the bounds by each); the divisor `2a` reads only reading
           parameters, the selection among them is a `Term.cond` over the braking distances.
         * The sight distance is that of the roadway the bicycle occupies: for every roadway `r`
           with `rel_occupies s r`, `st_sight_distance r` bounds the stopping distance.
         * Visibility: `env_visibility`, a scene-wide reading, bounds it at every place.
         * Bend: `v² · st_curvature s ≤ p.bicycle_lateral_acceleration_max`.

  Choice the record left open (declared as a narrowing on s3): where the bicycle occupies several
  roadways the stopping bound is held against the sight distance of each of them; where it
  occupies none, no place's sight distance is read (the visibility and bend bounds still are).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_40_130

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pBicycleBrakingDecelerationDry : Term := .param "p.bicycle_braking_deceleration_dry"
def pBicycleBrakingDecelerationIce : Term := .param "p.bicycle_braking_deceleration_ice"
def pBicycleBrakingDecelerationWet : Term := .param "p.bicycle_braking_deceleration_wet"
def pBicycleLateralAccelerationMax : Term := .param "p.bicycle_lateral_acceleration_max"
def pBicyclePerceptionReactionTime : Term := .param "p.bicycle_perception_reaction_time"

def zeroMetres : Term := .lit Q.zero .metre

/-- The roadway variable of the obligation. -/
def vR : Arg := .var "r"

/-- s1: the subject's speed. -/
def speed : Term := .measure "kin_speed" [vS]

/-- The braking distance at deceleration `a`: `v² / (2a)` (the divisor a reading parameter). -/
def brakingAt (a : Term) : Term := .div (.mul speed speed) (.add a a)

/-- s3: the braking distance at the deceleration the surface selects (ice or snow, else wet,
    else dry). -/
def brakingDistance : Term :=
  .cond (.atom "env_ice_or_snow" [] []) (brakingAt pBicycleBrakingDecelerationIce)
    (.cond (.atom "env_wet_road" [] []) (brakingAt pBicycleBrakingDecelerationWet)
      (brakingAt pBicycleBrakingDecelerationDry))

/-- The stopping distance: reaction distance plus braking distance. -/
def stoppingDistance : Term :=
  .add (.mul speed pBicyclePerceptionReactionTime) brakingDistance

/-- The stopping distance is at most `d`. -/
def stopsWithin (d : Term) : Formula :=
  .cmp stoppingDistance .le d

/-- Stopping bound at the sight distance of every roadway the subject occupies. -/
def withinSightDistance : Formula :=
  .forallRegion (.lit "roadway") "r"
    (.implies (.atom "rel_occupies" [vS, vR] [])
      (stopsWithin (.measure "st_sight_distance" [vR])))

/-- Stopping bound at the atmospheric visibility. -/
def withinVisibility : Formula := stopsWithin (.measure "env_visibility" [])

/-- Lateral acceleration in the bend: `v² · curvature ≤ limit`. -/
def withinLateralLimit : Formula :=
  .cmp (.mul (.mul speed speed) (.measure "st_curvature" [vS])) .le pBicycleLateralAccelerationMax

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-025::bicycle"] []

/-- Applicability: (no trigger/condition span) -/
def applicability : Formula := .tt

/-- Obligation: s1 (obligation): It shall be unlawful for any person to operate; s3 (standard): at a speed greater than is reasonable and prudent under the conditions then existing -/
def obligation : Formula :=
  .and withinSightDistance (.and withinVisibility withinLateralLimit)

def rule : Rule :=
  { id := "LVMC_11_40_130"
    laws := ["LVMC-11-40-130"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "reasonable and prudent under the conditions then existing"
          concepts := ["env.ice_or_snow", "env.visibility", "env.wet_road", "kin.speed", "rel.occupies", "st.curvature", "st.roadway", "st.sight_distance"]
          params := ["p.bicycle_perception_reaction_time", "p.bicycle_braking_deceleration_dry", "p.bicycle_braking_deceleration_wet", "p.bicycle_braking_deceleration_ice", "p.bicycle_lateral_acceleration_max"]
          convention := "bicycle stopping sight distance and curve design, read at the roadway the bicycle occupies (rel.occupies, st.roadway; the sight distance and curvature are those of the subject's place): the distance travelled during the bicyclist perception-reaction time plus the braking distance at the surface's deceleration (ice or snow, else wet, else dry) does not exceed the smaller of the place's sight distance and the atmospheric visibility, and the lateral acceleration in the bend (speed squared times curvature) does not exceed the design lean limit"
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "s3"
          why := "the place's sight distance is read at every roadway the bicycle occupies (the stopping distance bounded by each); where it occupies no roadway no place's sight distance is read, the visibility and bend bounds still are"
          kind := "reading" } ]
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_40_130
