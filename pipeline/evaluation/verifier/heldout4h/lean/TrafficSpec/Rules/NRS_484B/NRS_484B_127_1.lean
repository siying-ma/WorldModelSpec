/-
  NRS_484B_127_1 — NRS-484B-127-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): The driver of a vehicle
    s3 (obligation): shall not follow another vehicle
    s4 (standard): more closely than is reasonable and prudent, having due regard for the speed of such vehicles and the traffic upon and the condition of the highway

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.interaction.follows']

  How each is written:
    s2 → the class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the driver read through
         the vehicle's controlled motion: the record's observable reading).
    s3 → applicability: some road user `b`, not `s`, member of the same aggregate, that `s`
         follows (`drv_interaction_follows s b` with p.following_heading_tolerance).
    s4 → obligation: for every such `b` (the applicability's whole selection repeated), the
         longitudinal component of `rel_surface_gap s b` is at least
           H · kin_speed s + p.following_closing_time · closing,
         H = cond(env_ice_or_snow, ice, cond(env_wet_road, wet, dry)) and
         closing = cond(kin_speed s > kin_speed b, kin_speed s − kin_speed b, 0).
         The "where positive" of the closing speed is written as a `Term.cond` on the comparison
         of the two speeds, zero otherwise; this is the record's wording, not a choice of mine.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_127_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
/-- The followed road user, a quantifier variable. -/
def vB : Arg := .var "b"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingClosingTime : Term := .param "p.following_closing_time"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pFollowingTimeHeadwayDry : Term := .param "p.following_time_headway_dry"
def pFollowingTimeHeadwayIce : Term := .param "p.following_time_headway_ice"
def pFollowingTimeHeadwayWet : Term := .param "p.following_time_headway_wet"

def zeroMetres : Term := .lit Q.zero .metre
def zeroSpeed : Term := .lit Q.zero .metrePerSecond

def vehicleId : String := "DEF-NRS-484A-320::vehicle"

/-- Membership of the admitted aggregate DEF-NRS-484A-320::vehicle. -/
def isVehicle (x : Arg) : Formula := .atom "ru_aggregate" [x, .lit vehicleId] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := isVehicle vS

/-- `b` is another vehicle that `s` follows (s3). -/
def followedVehicle : Formula :=
  .and (.not (.same vB vS))
    (.and (isVehicle vB)
      (.derived "drv_interaction_follows" [vS, vB] [pFollowingHeadingTolerance]))

/-- Applicability: s follows another vehicle (s3). -/
def applicability : Formula := .existsUser "b" followedVehicle

def speedS : Term := .measure "kin_speed" [vS]
def speedB : Term := .measure "kin_speed" [vB]

/-- The headway the surface condition selects (s4). -/
def headway : Term :=
  .cond (.atom "env_ice_or_snow" [] []) pFollowingTimeHeadwayIce
    (.cond (.atom "env_wet_road" [] []) pFollowingTimeHeadwayWet pFollowingTimeHeadwayDry)

/-- The closing speed where positive, else zero (s4). -/
def closingSpeed : Term :=
  .cond (.cmp speedS .gt speedB) (.sub speedS speedB) zeroSpeed

/-- The longitudinal gap between the bodies of s and b. -/
def gapLongitudinal : Term := .measure "rel_surface_gap" [vS, vB, .lit "longitudinal"]

/-- The gap required behind b (s4). -/
def requiredGap : Term :=
  .add (.mul headway speedS) (.mul pFollowingClosingTime closingSpeed)

/-- Obligation: s3 (obligation): shall not follow another vehicle; s4 (standard): more closely than is reasonable and prudent, having due regard for the speed of such vehicles and the traffic upon and the condition of the highway -/
def obligation : Formula :=
  .forallUser "b" (.implies followedVehicle (.cmp gapLongitudinal .ge requiredGap))

def rule : Rule :=
  { id := "NRS_484B_127_1"
    laws := ["NRS-484B-127-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "more closely than is reasonable and prudent, having due regard for the speed of such vehicles and the traffic upon and the condition of the highway"
          concepts := ["env.ice_or_snow", "env.wet_road", "kin.speed", "rel.surface_gap"]
          params := ["p.following_time_headway_dry", "p.following_time_headway_wet", "p.following_time_headway_ice", "p.following_closing_time"]
          convention := "time-headway following rule: the longitudinal gap between the bodies (rel.surface_gap, 'distance between the nearest points of two bodies', longitudinal component) is at least the follower's speed (kin.speed) times a headway selected by the surface condition (env.ice_or_snow: 'road surface icy or snow-covered' selects the ice headway; else env.wet_road: 'road surface wet, standing water' selects the wet headway; else the dry headway), plus the closing speed (the follower's speed less the leader's, where positive) times one perception-reaction time. The speed of such vehicles enters by degree through both speeds; the condition of the highway selects among headways."
          surrogate := true } ]
    residues := []
    narrowings := []
    surrogate := true
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_127_1
