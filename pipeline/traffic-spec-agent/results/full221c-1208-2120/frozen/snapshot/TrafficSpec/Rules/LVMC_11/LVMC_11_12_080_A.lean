/-
  LVMC_11_12_080_A — LVMC-11-12-080-A

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): (A) The driver of a motor vehicle
    s2 (obligation): shall not follow another vehicle
    s3 (standard): more closely than is reasonable and prudent, having due regard for the speed of such vehicles and the traffic upon and the condition of the street
    s4 (boilerplate): (C)

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.interaction.follows']

  How each span is written:
    s1: the class of binder s is `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`; "the driver" is
        read through the vehicle's controlled motion (the record's observable reading).
    s2: "follow another vehicle" is `drv_interaction_follows s v` (heading tolerance
        p.following_heading_tolerance) with v a road user other than s (`not (same s v)`) of the
        aggregate DEF-NRS-484A-320::vehicle. The applicability is that some such v exists; the
        obligation quantifies over every such v, repeating the whole selection.
    s3: the operationalization: rel_surface_gap(s, v, longitudinal) ≥ kin_speed(s) · headway
        + closing term; headway = Term.cond on env_ice_or_snow (ice headway), else env_wet_road
        (wet headway), else the dry headway; closing term = (kin_speed s − kin_speed v) ·
        p.following_closing_time where kin_speed s > kin_speed v, zero metres otherwise.
    s4: boilerplate, not written.

  No choice beyond the record's: the record's own narrowings (traffic not read, condition read
  through the two surface atoms) are the plan's and are not restated.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_12_080_A

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingClosingTime : Term := .param "p.following_closing_time"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pFollowingTimeHeadwayDry : Term := .param "p.following_time_headway_dry"
def pFollowingTimeHeadwayIce : Term := .param "p.following_time_headway_ice"
def pFollowingTimeHeadwayWet : Term := .param "p.following_time_headway_wet"

def zeroMetres : Term := .lit Q.zero .metre

/-- The road user followed, a quantifier variable. -/
def vV : Arg := .var "v"

/-- Class of `s` (s1): ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- s2: `v` is another road user (not `s`), of the vehicle aggregate, that `s` follows
    (drv.interaction.follows s v, heading tolerance p.following_heading_tolerance). -/
def followedVehicle : Formula :=
  .and (.not (.same vS vV))
    (.and (.atom "ru_aggregate" [vV, .lit "DEF-NRS-484A-320::vehicle"] [])
      (.derived "drv_interaction_follows" [vS, vV] [pFollowingHeadingTolerance]))

/-- Applicability (s2): s follows some other road user of the vehicle aggregate. -/
def applicability : Formula := .existsUser "v" followedVehicle

/-- kin.speed of s and of v. -/
def speedS : Term := .measure "kin_speed" [vS]
def speedV : Term := .measure "kin_speed" [vV]

/-- The headway the street's surface condition selects: ice/snow, else wet, else dry. -/
def headway : Term :=
  .cond (.atom "env_ice_or_snow" [] []) pFollowingTimeHeadwayIce
    (.cond (.atom "env_wet_road" [] []) pFollowingTimeHeadwayWet pFollowingTimeHeadwayDry)

/-- The closing term: where s is faster than v, the closing speed times the closing time; zero
    otherwise. -/
def closingTerm : Term :=
  .cond (.cmp speedS .gt speedV) (.mul (.sub speedS speedV) pFollowingClosingTime) zeroMetres

/-- The bound on the longitudinal surface gap (s3). -/
def gapBound : Term := .add (.mul speedS headway) closingTerm

/-- The longitudinal component of the surface gap from s to v (rel.surface_gap, longitudinal). -/
def gapLongitudinal : Term := .measure "rel_surface_gap" [vS, vV, .lit "longitudinal"]

/-- Obligation (s2, s3): for every road user v of the vehicle aggregate that s follows here, the
    longitudinal surface gap is at least the bound. -/
def obligation : Formula :=
  .forallUser "v" (.implies followedVehicle (.cmp gapLongitudinal .ge gapBound))

def rule : Rule :=
  { id := "LVMC_11_12_080_A"
    laws := ["LVMC-11-12-080-A"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "more closely than is reasonable and prudent, having due regard for the speed of such vehicles and the traffic upon and the condition of the street"
          concepts := ["drv.interaction.follows", "env.ice_or_snow", "env.wet_road", "kin.speed", "rel.surface_gap"]
          params := ["p.following_heading_tolerance", "p.following_time_headway_dry", "p.following_time_headway_wet", "p.following_time_headway_ice", "p.following_closing_time"]
          convention := "time-headway following convention: the longitudinal gap between the bodies (rel.surface_gap, longitudinal) is at least the follower's speed (kin.speed) times a time headway, the headway selected by the street's surface condition (env.ice_or_snow, else env.wet_road, else dry), plus, where the follower is faster than the vehicle ahead, the closing speed times a closing time; both vehicles' speeds enter the bound by degree"
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_12_080_A
