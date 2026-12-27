/-
  NRS_484B_413_3 — NRS-484B-413-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): 3. A driver
    s2 (obligation): shall not stop
    s3 (standard): or suddenly decrease the speed
    s4 (subject): of a vehicle
    s5 (exception): without first giving an appropriate signal
    s6 (condition): to the driver of any vehicle immediately to the rear

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['sig.brake_lamp', 'sig.hand_signal', 'kin.accel_longitudinal'], derived []
    s6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.interaction.follows']

  How each span is written:
    s1, s4  the binder `s`: class `ru_aggregate s DEF-NRS-484A-320::vehicle`; `ru_subject s` is
            conjoined into the applicability (the ego whose conduct is judged; agency reading is the
            record's).
    s2      the stop: `rises (drv_motion_at_rest s p.halt_speed_tolerance)` — at rest here and not at
            the observation before.
    s3      the operationalization: `rises (kin_accel_longitudinal s ≤ −p.sudden_deceleration)` — the
            observation at which the sudden decrease first holds.
    s6      `existsUser t`: t is not s, t is a vehicle of the same admitted aggregate, and
            `drv_interaction_follows t s p.following_heading_tolerance` (s is the road user
            immediately ahead of t) at the observation; t is tied to the binder by the concept.
    s5      (meets_duty, so the obligation): the signal S is `sig_brake_lamp s` or
            `sig_hand_signal s stop_or_slow`; slowing is `kin_accel_longitudinal s ≤
            −p.deceleration_resolution`. The record: S at this observation, or S at an earlier
            observation j with s slowing at every observation after j up to the previous one.
            With X := since(slowing, S) (S at some j ≤ i, slowing at every observation in (j, i]),
            that is S[i] ∨ X[i−1]; the language has no "previous observation" operator, so it is
            written `X ∨ rises (¬X)`: where X holds here it implies S[i] ∨ X[i−1]; where X fails
            here and held at the observation before, `rises (¬X)` holds; where X failed at both,
            S[i] fails (S here would make X hold) and X[i−1] fails. At the first observation it is
            S there. So the slowing at the judged observation itself is not required (at the
            observation a vehicle comes to rest its sampled acceleration may read zero).
  Choice the record left open: "from which s has been slowing" is read with the slowing required at
  the observations after the signal's, up to the previous one (the signal's own observation is not
  required to show slowing: the signal may be given at the onset).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_413_3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The following vehicle, quantified in the applicability. -/
def vT : Arg := .var "t"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDecelerationResolution : Term := .param "p.deceleration_resolution"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pSuddenDeceleration : Term := .param "p.sudden_deceleration"

def zeroMetres : Term := .lit Q.zero .metre

/-- The admitted aggregate `vehicle` of DEF-NRS-484A-320. -/
def vehicleAgg : Arg := .lit "DEF-NRS-484A-320::vehicle"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, vehicleAgg] []

/-- s's longitudinal acceleration. -/
def accelS : Term := .measure "kin_accel_longitudinal" [vS]

/-- s2: s comes to rest — at rest here (DEF-NRS-484A-255 via drv.motion.at_rest) and not before. -/
def stops : Formula := .rises (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- s3 (operationalization): a sudden decrease of speed begins here. -/
def suddenDecrease : Formula := .rises (.cmp accelS .le (.neg pSuddenDeceleration))

/-- s6: some vehicle t other than s is immediately to the rear of s (t follows s). -/
def vehicleToRear : Formula :=
  .existsUser "t"
    (.and (.not (.same vT vS))
      (.and (.atom "ru_aggregate" [vT, vehicleAgg] [])
        (.derived "drv_interaction_follows" [vT, vS] [pFollowingHeadingTolerance])))

/-- Applicability: s1 (the subject), s2/s3 (the stop or the sudden decrease, the occasion of the
    signal), s6 (a vehicle immediately to the rear). -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and (.or stops suddenDecrease) vehicleToRear)

/-- s5: the appropriate signal — brake lamps lit, or the stop_or_slow arm signal. -/
def signal : Formula :=
  .or (.atom "sig_brake_lamp" [vS] []) (.atom "sig_hand_signal" [vS, .lit "stop_or_slow"] [])

/-- s5 ('first'): s slowing, beyond the resolution of the acceleration measurement. -/
def slowing : Formula := .cmp accelS .le (.neg pDecelerationResolution)

/-- The signal shown at some observation j up to here, s slowing at every observation after j up
    to here. -/
def signalledSlowing : Formula := .since slowing signal

/-- Obligation: s2 (obligation): shall not stop; s3 (standard): or suddenly decrease the speed; s5 (exception, meets_duty: beside the duty): without first giving an appropriate signal.
    The signal here, or the signalled slowing at the previous observation (`X ∨ rises ¬X`, see the
    header). -/
def obligation : Formula :=
  .or signalledSlowing (.rises (.not signalledSlowing))

def rule : Rule :=
  { id := "NRS_484B_413_3"
    laws := ["NRS-484B-413-3"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "suddenly decrease the speed"
          concepts := ["kin.accel_longitudinal"]
          params := ["p.sudden_deceleration"]
          convention := "harsh-braking threshold of naturalistic driving and telematics studies: a decrease of speed is sudden where s's longitudinal acceleration (kin.accel_longitudinal) is at most minus p.sudden_deceleration; the decrease is the observation at which that first holds after not holding at the observation before."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_413_3
