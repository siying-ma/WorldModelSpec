/-
  NRS_484B_127_1 — NRS-484B-127-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    w0 (boilerplate): 1.
    w1 (subject): The driver of a vehicle
    w2 (obligation): shall not follow another vehicle
    w3 (standard): more closely than is reasonable and prudent, having due regard for the speed of such vehicles and the traffic upon and the condition of the highway

  Elements (span → atoms, derived):
    w1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    w2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.surface_gap'], derived ['drv.interaction.following']

  How each is written:
    w1: the class of `ego` is ru_aggregate(ego, "DEF-NRS-484A-320::vehicle"); "driver" is the
        record's observable reading through the vehicle's controlled motion (not restated).
    w2: "follow another vehicle" is ∃ l. ru_aggregate(l, vehicle) ∧ drv_interaction_following(ego, l)
        with p.following_heading_tolerance and p.speed_resolution: the applicability. The obligation
        re-binds l with the same selection (∀ l. selection → bound), so every vehicle ego follows is
        held to the bound. "closely" is the longitudinal component of rel_surface_gap(ego, l).
    w3: the operationalization (surrogate): gap ≥ h · kin_speed(ego) + Δ, with
        h = cond(env_ice_or_snow, p.following_headway_ice, cond(env_wet_road, p.following_headway_wet,
        p.following_headway_dry)) and Δ = cond(kin_speed(ego) > kin_speed(l),
        (v_ego² − v_l²) / (p.following_braking_decel + p.following_braking_decel), 0).
        "Twice the deceleration" is written as the parameter added to itself, so no literal 2 enters.
  No choice beyond the record's: no narrowing of this session's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_127_1

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingBrakingDecel : Term := .param "p.following_braking_decel"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pFollowingHeadwayDry : Term := .param "p.following_headway_dry"
def pFollowingHeadwayIce : Term := .param "p.following_headway_ice"
def pFollowingHeadwayWet : Term := .param "p.following_headway_wet"
def pSpeedResolution : Term := .param "p.speed_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- The road user followed: a quantifier variable, never a binder (the record's "another vehicle"). -/
def vLead : Arg := .var "l"

/-- The admitted aggregate "vehicle" (DEF-NRS-484A-320), as the record claims it. -/
def aggVehicle : Arg := .lit "DEF-NRS-484A-320::vehicle"

/-- w1 / w2: membership of the legal aggregate "vehicle". -/
def isVehicle (x : Arg) : Formula := .atom "ru_aggregate" [x, aggVehicle] []

/-- w2 "follow": drv.interaction.following(ego, l) with the record's tolerances. -/
def follows : Formula :=
  .derived "drv_interaction_following" [vEgo, vLead] [pFollowingHeadingTolerance, pSpeedResolution]

/-- w2 + w3 selection, written identically in the applicability and the obligation: l is a vehicle
    and ego follows it. -/
def followsVehicle : Formula := .and (isVehicle vLead) follows

/-- w2 "closely": the longitudinal component of rel.surface_gap(ego, l). -/
def gapLong : Term := .measure "rel_surface_gap" [vEgo, vLead, .lit "longitudinal"]

def speedEgo : Term := .measure "kin_speed" [vEgo]
def speedLead : Term := .measure "kin_speed" [vLead]

/-- w3 "the condition of the highway": the headway by surface condition — ice or snow first, then
    wet, else dry (Term.cond, as the record states). -/
def headway : Term :=
  .cond (.atom "env_ice_or_snow" [] []) pFollowingHeadwayIce
    (.cond (.atom "env_wet_road" [] []) pFollowingHeadwayWet pFollowingHeadwayDry)

/-- w3 "the speed of such vehicles": the difference of the two braking distances at the design
    deceleration, (v_ego² − v_l²) / (2·decel), counted only where the follower is faster. The
    divisor is the parameter alone (twice it written as a sum), never a measured atom. -/
def brakingDifference : Term :=
  .cond (.cmp speedEgo .gt speedLead)
    (.div (.sub (.mul speedEgo speedEgo) (.mul speedLead speedLead))
          (.add pFollowingBrakingDecel pFollowingBrakingDecel))
    zeroMetres

/-- The bound of the operationalization: h · v_ego + the braking-distance difference. -/
def requiredGap : Term := .add (.mul headway speedEgo) brakingDifference

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := isVehicle vEgo

/-- Applicability: ego follows some road user l that is a vehicle. -/
def applicability : Formula := .existsUser "l" followsVehicle

/-- Obligation: w2 (obligation): shall not follow another vehicle; w3 (standard): more closely than is
    reasonable and prudent, having due regard for the speed of such vehicles and the traffic upon and
    the condition of the highway. For every vehicle l ego follows (the same selection), the
    longitudinal surface gap is at least the required gap. -/
def obligation : Formula :=
  .forallUser "l" (.implies followsVehicle (.cmp gapLong .ge requiredGap))

def rule : Rule :=
  { id := "NRS_484B_127_1"
    laws := ["NRS-484B-127-1"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "more closely than is reasonable and prudent, having due regard for the speed of such vehicles and the traffic upon and the condition of the highway"
          concepts := ["drv.interaction.following", "env.ice_or_snow", "env.wet_road", "kin.speed", "rel.surface_gap"]
          params := ["p.following_headway_dry", "p.following_headway_wet", "p.following_headway_ice", "p.following_braking_decel"]
          convention := "Time-headway convention by surface condition (the two-second rule on a dry surface, longer headways on a wet surface and on ice or snow) applied to the follower's speed, plus, where the follower is faster than the leader, the difference of the two vehicles' braking distances at the design braking deceleration: the longitudinal surface gap is at least h(condition) times the follower's speed plus (follower speed squared minus leader speed squared) over twice the deceleration, that term counted only where positive; h is the ice headway on ice or snow, else the wet headway on a wet road, else the dry headway."
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_127_1
