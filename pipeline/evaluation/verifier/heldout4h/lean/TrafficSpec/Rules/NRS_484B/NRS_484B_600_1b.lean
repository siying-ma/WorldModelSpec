/-
  NRS_484B_600_1b — NRS-484B-600-1b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (subject): 1. It is unlawful for any person
    e2 (trigger): to drive or operate
    e3 (subject): a vehicle of any kind or character
    e4 (boilerplate): at:
    e5 (obligation): (b) Such a rate of speed
    e6 (standard): as to endanger the life, limb or property of any person.

  Elements (span → atoms, derived):
    e1: atoms ['ru.subject'], derived []
    e2: atoms ['kin.speed'], derived []
    e3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e5: atoms ['kin.speed'], derived []

  How each is written:
    e1: `ru_subject s` is the applicability.
    e3: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` is the class of `s`.
    e2, e5: `kin_speed s` is the speed the stopping distance is computed from (the record's
      observable reading of "drive or operate" through the vehicle's motion; at rest the
      stopping distance is zero and the duty is met).
    e6 (surrogate operationalization, the whole duty): for every road user o other than s with
      drv.interaction.in_path_ahead s o, rel_surface_gap s o (read as a distance, no component)
      ≥ kin_speed·p.perception_reaction_time + kin_speed² / (2·decel), decel selected by
      Term.cond: p.stopping_deceleration_ice where env_ice_or_snow, else
      p.stopping_deceleration_wet where env_wet_road, else p.stopping_deceleration_dry.
      The divisor is a parameter sum, never a measured atom.
  Choices: none beyond the record; `.not (.same o s)` only keeps the subject out of its own path.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_600_1b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pPerceptionReactionTime : Term := .param "p.perception_reaction_time"
def pStoppingDecelerationDry : Term := .param "p.stopping_deceleration_dry"
def pStoppingDecelerationIce : Term := .param "p.stopping_deceleration_ice"
def pStoppingDecelerationWet : Term := .param "p.stopping_deceleration_wet"

def zeroMetres : Term := .lit Q.zero .metre

/-- The other road user the duty is read for (bound by the obligation's quantifier). -/
def vO : Arg := .var "o"

/-- Class of `s` (e3): ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability (e1): `s` is the road user whose conduct is judged. The trigger e2 ("drive or
    operate", read through the vehicle's controlled motion) is carried by `kin.speed` inside the
    obligation: at rest the stopping distance is zero and the duty is met. -/
def applicability : Formula := .atom "ru_subject" [vS] []

/-- The deceleration the surface allows: ice or snow, else wet, else dry. -/
def deceleration : Term :=
  .cond (.atom "env_ice_or_snow" [] []) pStoppingDecelerationIce
    (.cond (.atom "env_wet_road" [] []) pStoppingDecelerationWet pStoppingDecelerationDry)

/-- e2/e5: the subject's speed. -/
def speedS : Term := .measure "kin_speed" [vS]

/-- The stopping distance: speed × reaction time + speed² / (2 × deceleration). -/
def stoppingDistance : Term :=
  .add (.mul speedS pPerceptionReactionTime)
    (.div (.mul speedS speedS) (.add deceleration deceleration))

/-- Obligation (e5, e6 surrogate): every other road user in `s`'s path ahead lies at a surface gap
    of at least `s`'s stopping distance. -/
def obligation : Formula :=
  .forallUser "o"
    (.implies
      (.and (.not (.same vO vS)) (.derived "drv_interaction_in_path_ahead" [vS, vO] []))
      (.cmp (.measure "rel_surface_gap" [vS, vO]) .ge stoppingDistance))

def rule : Rule :=
  { id := "NRS_484B_600_1b"
    laws := ["NRS-484B-600-1b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "a rate of speed that endangers the life, limb or property of any person"
          concepts := ["drv.interaction.in_path_ahead", "env.ice_or_snow", "env.wet_road", "kin.speed", "rel.surface_gap"]
          params := ["p.perception_reaction_time", "p.stopping_deceleration_dry", "p.stopping_deceleration_wet", "p.stopping_deceleration_ice"]
          convention := "stopping-distance model: a speed endangers a road user lying in the vehicle's path ahead where the distance the vehicle needs to stop (its speed times the perception-reaction time, plus its speed squared over twice the deceleration the surface allows: dry, wet, or icy and snow-covered, selected by env.wet_road and env.ice_or_snow) exceeds the gap between their bodies (rel.surface_gap)"
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_600_1b
