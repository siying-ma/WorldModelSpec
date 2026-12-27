/-
  NRS_484B_710_o1 — NRS-484B-710

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    i1 (subject): The driver of any motor vehicle
    i2 (exception): other than an authorized emergency vehicle
    i3 (exception): on official business
    i4 (obligation): shall not follow
    i5 (trigger): any fire apparatus
    i6 (trigger): traveling
    i7 (trigger): in response to a fire alarm
    i8 (condition): closer than 500 feet
    i9 (sibling): or driving to or park such vehicle
    i10 (sibling): within 500 feet
    i11 (sibling): of fire apparatus
    i12 (sibling): which stopped
    i13 (sibling): in answer to a fire alarm.

  Elements (span → atoms, derived):
    i1: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    i2: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle'], derived []
    i4: atoms ['rel.ahead_behind_in_lane', 'rel.same_direction'], derived ['drv.motion.at_rest']
    i5: atoms ['ru.fire_apparatus'], derived []
    i6: atoms [], derived ['drv.motion.at_rest']
    i8: atoms ['rel.surface_gap'], derived []

  Literals the text states (each written through its Units constructor):
    i8: 500 ft — 500 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_710_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    i1  class of `s`: `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`; the driver is read through
        the vehicle's controlled motion (the record's observable_reading, not restated).
    i2+i3  lifts_duty, in the applicability negated, joined as the record joins them: not both
        `ru_aggregate s "DEF-NRS-484A-020::authorized_emergency_vehicle"` and
        `fact.on_official_business` of `s`.
    i4  following: the subject is moving (not `drv_motion_at_rest s`, p.halt_speed_tolerance),
        the apparatus `f` is ahead of `s` in the same lane (`rel_ahead_behind_in_lane f s`, a ahead
        of b) and the headings are aligned (`rel_same_direction s f`, p.following_heading_tolerance).
    i5  `ru_fire_apparatus f`, `f` a road user quantified in the scene, anchored to `s` by the
        in-lane relation (and in the obligation also by the gap it measures).
    i6  traveling: not `drv_motion_at_rest f` (p.halt_speed_tolerance).
    i7  `fact.answering_fire_alarm` of `f`.
    i8  `rel_surface_gap s f` (the distance, no component) at least 500 ft, the literal through
        `Units.feet 500`; "closer than" is violated below it, so the duty is `≥`.
  Applicability: some such apparatus exists; obligation: for every such apparatus the gap holds
  (the whole selection of `f` is written again in the obligation, so it denotes the same users).
  No choice beyond the record's own was made; no narrowing is declared.
-/

def vF : Arg := .var "f"

/-- The text's distance (i8): 500 feet. -/
def fiveHundredFeet : Term := .lit (Units.feet 500) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- i6 / i4: the road user is moving (not at rest at the observation). -/
def moving (x : Arg) : Formula := .not (.derived "drv_motion_at_rest" [x] [pHaltSpeedTolerance])

/-- i5, i6, i7, i4: `f` is a fire apparatus, traveling, declared answering a fire alarm, ahead of
    `s` in the same lane with headings aligned. -/
def followedApparatus : Formula :=
  .and (.atom "ru_fire_apparatus" [vF] [])
    (.and (moving vF)
      (.and (.fact "fact.answering_fire_alarm" [vF])
        (.and (.atom "rel_ahead_behind_in_lane" [vF, vS] [])
          (.atom "rel_same_direction" [vS, vF] [pFollowingHeadingTolerance]))))

/-- i2 + i3: an authorized emergency vehicle on official business. -/
def exceptedVehicle : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
    (.fact "fact.on_official_business" [vS])

/-- Applicability: i2 (exception, lifts_duty: negated): other than an authorized emergency vehicle; i3 (exception, lifts_duty: negated): on official business; i5 (trigger): any fire apparatus; i6 (trigger): traveling; i7 (trigger): in response to a fire alarm; i8 (condition): closer than 500 feet -/
def applicability : Formula :=
  .and (moving vS)
    (.and (.not exceptedVehicle)
      (.existsUser "f" followedApparatus))

/-- Obligation: i4 (obligation): shall not follow -/
def obligation : Formula :=
  .forallUser "f"
    (.implies followedApparatus
      (.cmp (.measure "rel_surface_gap" [vS, vF]) .ge fiveHundredFeet))

def rule : Rule :=
  { id := "NRS_484B_710_o1"
    laws := ["NRS-484B-710"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := ["fact.on_official_business", "fact.answering_fire_alarm"]
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_710_o1
