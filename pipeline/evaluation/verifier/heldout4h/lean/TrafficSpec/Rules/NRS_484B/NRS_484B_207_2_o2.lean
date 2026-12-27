/-
  NRS_484B_207_2_o2 — NRS-484B-207-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 2.
    s2 (sibling): Except when overtaking and passing on the right
    s3 (sibling): is permitted,
    s4 (sibling): the driver of an overtaken vehicle
    s5 (sibling): shall give way to the right
    s6 (sibling): in favor of the overtaking vehicle
    s7 (sibling): upon observing the overtaking vehicle or hearing a signal.
    s8 (subject): The driver of an overtaken vehicle
    s9 (obligation): shall not increase the speed of the vehicle
    s10 (condition): until completely passed by the overtaking vehicle.

  Elements (span → atoms, derived):
    s8: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s9: atoms ['kin.accel_longitudinal'], derived []
    s10: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.same_direction', 'kin.speed'], derived ['drv.interaction.passes_alongside', 'drv.interaction.wholly_behind', 'drv.interaction.ahead_within_travel_time', 'drv.interaction.follows']

  How each is written:
    s8: the binder class `ru_aggregate s DEF-NRS-484A-320::vehicle`; "driver" is the record's
        observable reading (agency), not restated.
    s9: `kin_accel_longitudinal s ≤ p.deceleration_resolution` — increasing speed is a positive
        longitudinal acceleration beyond the measurement's noise floor.
    s10: `∃ w` (not s, of the vehicle aggregate): passes_alongside(w, s; heading tol, speed tol)
        or [wholly_behind(w, s) ∧ ¬follows(w, s) ∧ same_direction(w, s) ∧ speed(w) > speed(s) +
        p.halt_speed_tolerance ∧ ahead_within_travel_time(w, s; p.pass_manoeuvre_time)], and not
        wholly_behind(s, w) (completely passed ends the duty). The heading tolerance of
        passes_alongside, follows and same_direction is p.following_heading_tolerance, the node's
        only ratio; the speed tolerance of passes_alongside is p.halt_speed_tolerance, as the
        record states for the closing limb. `w ≠ s` excludes the subject from the quantifier.
  No choice beyond the record's mapping was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_207_2_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDecelerationResolution : Term := .param "p.deceleration_resolution"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPassManoeuvreTime : Term := .param "p.pass_manoeuvre_time"

def zeroMetres : Term := .lit Q.zero .metre

/-- The overtaking road user, bound by the applicability's quantifier. -/
def vW : Arg := .var "w"

/-- The admitted aggregate the node claims for both the subject and the overtaking vehicle. -/
def vehicleAggregate : Arg := .lit "DEF-NRS-484A-320::vehicle"

/-- Class of `s` (s8): ru.aggregate=DEF-NRS-484A-320::vehicle, claimed whole. -/
def clsS : Formula := .atom "ru_aggregate" [vS, vehicleAggregate] []

/-- s10, first limb: w passes alongside s (abreast, aligned within p.following_heading_tolerance,
    faster by more than p.halt_speed_tolerance). -/
def passesAlongside : Formula :=
  .derived "drv_interaction_passes_alongside" [vW, vS] [pFollowingHeadingTolerance, pHaltSpeedTolerance]

/-- s10, second limb: w, wholly behind s and not following it in its lane, closes on it travelling
    the same way, faster than it by more than p.halt_speed_tolerance, s ahead within w's travel in
    p.pass_manoeuvre_time. -/
def closesFromBehind : Formula :=
  .and (.derived "drv_interaction_wholly_behind" [vW, vS] [])
    (.and (.not (.derived "drv_interaction_follows" [vW, vS] [pFollowingHeadingTolerance]))
      (.and (.atom "rel_same_direction" [vW, vS] [pFollowingHeadingTolerance])
        (.and (.cmp (.measure "kin_speed" [vW]) .gt
                    (.add (.measure "kin_speed" [vS]) pHaltSpeedTolerance))
          (.derived "drv_interaction_ahead_within_travel_time" [vW, vS] [pPassManoeuvreTime]))))

/-- s10, the end: s completely passed, lying wholly behind w along w's heading. -/
def completelyPassed : Formula :=
  .derived "drv_interaction_wholly_behind" [vS, vW] []

/-- Applicability (s10): some other road user w of the vehicle aggregate is overtaking s, and s is
    not yet completely passed by it. -/
def applicability : Formula :=
  .existsUser "w"
    (.and (.not (.same vW vS))
      (.and (.atom "ru_aggregate" [vW, vehicleAggregate] [])
        (.and (.or passesAlongside closesFromBehind)
          (.not completelyPassed))))

/-- Obligation (s9): s does not increase its speed — its longitudinal acceleration is at most the
    measurement's noise floor p.deceleration_resolution. -/
def obligation : Formula :=
  .cmp (.measure "kin_accel_longitudinal" [vS]) .le pDecelerationResolution

def rule : Rule :=
  { id := "NRS_484B_207_2_o2"
    laws := ["NRS-484B-207-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_207_2_o2
