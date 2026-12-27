/-
  NRS_484B_100 — NRS-484B-100

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): It is a misdemeanor for any person
    s2 (obligation): willfully to fail or refuse to comply with
    s3 (condition): any lawful order or direction
    s4 (condition): of any police officer while the officer is performing the duties of the officer in the enforcement of chapters 484A to 484E, inclusive, of NRS.

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms ['kin.accel_longitudinal', 'prim.heading_change'], derived ['drv.motion.at_rest']
    s3: atoms ['dev.human_direction'], derived []
    s4: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_100

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDecelerationResolution : Term := .param "p.deceleration_resolution"
def pDirectionResponseWindow : Term := .param "p.direction_response_window"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pImmediateStopWindow : Term := .param "p.immediate_stop_window"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    s1: the subject binder's class is `ru_subject s`; no aggregate narrows "any person".
    s3/s4: the officer is a device of kind `human_direction` (quantifier `d`) whose role is
      `police_officer` (`dev_human_direction_role`); the direction is its indication
      (`dev_human_direction_indication`). It reaches s through a travel region
      (`existsRegion travel_region r`) that `d` governs (`dev_governs d r`) and s's footprint
      overlaps (`rel_occupies s r`), the anchor. The "response window" of the record is a
      `holdsFor .time` of the indication (the same spelling at every observation) and of the
      governed-and-occupied region, over `p.immediate_stop_window` for stop and
      `p.direction_response_window` for slow, proceed and turn(dir). The region is chosen at each
      observation of the window (a subject moving from one governed lane to another stays under
      the direction).
    s2: compliance per indication, as the record's obligation states it: stop → at rest
      (`drv_motion_at_rest s p.halt_speed_tolerance`); slow → at rest or longitudinal acceleration
      below −p.deceleration_resolution; proceed and every turn(dir) → not at rest; turn(left) and
      turn(u_turn) → heading change over p.direction_response_window (`prim_heading_change`) above
      p.yaw_rate_resolution × p.direction_response_window; turn(right) → below its negation;
      turn(straight) → magnitude at most that product.
    The obligation restates the whole selection of the officer and the region (rule 3c) and is
    read for every officer of the scene (`forallDevice`).
-/

/-- Variables of the device and region quantifiers. -/
def vD : Arg := .var "d"
def vR : Arg := .var "r"

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

def allOf : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (allOf rest)

/-- s4: the person directing traffic is a police officer. -/
def officer : Formula := .atom "dev_human_direction_role" [vD, .lit "police_officer"] []

/-- s3: the direction given is the indication `i`. -/
def shows (i : String) : Formula := .atom "dev_human_direction_indication" [vD, .lit i] []

/-- s4: the direction governs a travel region s's footprint overlaps. -/
def governsOccupied : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "dev_governs" [vD, vR] []) (.atom "rel_occupies" [vS, vR] []))

/-- The direction has governed s's place at every observation of the window `w` behind. -/
def covered (w : Term) : Formula := .holdsFor .time w "s" governsOccupied

/-- The direction has shown indication `i` at every observation of the window `w` behind. -/
def held (i : String) (w : Term) : Formula := .holdsFor .time w "s" (shows i)

/-- A stop direction in force at s's place over the stop window. -/
def stopDirected : Formula := .and (held "stop" pImmediateStopWindow) (covered pImmediateStopWindow)

/-- The indications other than stop, each held over the response window. -/
def heldSlow : Formula := held "slow" pDirectionResponseWindow
def heldProceed : Formula := held "proceed" pDirectionResponseWindow
def heldLeft : Formula := held "turn(left)" pDirectionResponseWindow
def heldUTurn : Formula := held "turn(u_turn)" pDirectionResponseWindow
def heldRight : Formula := held "turn(right)" pDirectionResponseWindow
def heldStraight : Formula := held "turn(straight)" pDirectionResponseWindow

/-- s2: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s2: s slowing beyond the acceleration resolution. -/
def decelerating : Formula :=
  .cmp (.measure "kin_accel_longitudinal" [vS]) .lt (.neg pDecelerationResolution)

/-- s2: s's heading change over the response window, and the bound of a turn's sense. -/
def headingChange : Term := .quantity "prim_heading_change" [vS] [pDirectionResponseWindow]
def turnBound : Term := .mul pYawRateResolution pDirectionResponseWindow

/-- Class of `s`: ru.subject -/
def clsS : Formula := .atom "ru_subject" [vS] []

/-- Applicability: s3 (condition): any lawful order or direction; s4 (condition): of any police officer while the officer is performing the duties of the officer in the enforcement of chapters 484A to 484E, inclusive, of NRS. -/
def applicability : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and officer
      (.or stopDirected
        (.and (covered pDirectionResponseWindow)
          (anyOf [heldSlow, heldProceed, heldLeft, heldUTurn, heldRight, heldStraight]))))

/-- Obligation: s2 (obligation): willfully to fail or refuse to comply with -/
def obligation : Formula :=
  .forallDevice (.lit "human_direction") "d"
    (.implies officer
      (allOf
        [ .implies stopDirected atRest
        , .implies (covered pDirectionResponseWindow)
            (allOf
              [ .implies heldSlow (.or atRest decelerating)
              , .implies (anyOf [heldProceed, heldLeft, heldUTurn, heldRight, heldStraight]) (.not atRest)
              , .implies (.or heldLeft heldUTurn) (.cmp headingChange .gt turnBound)
              , .implies heldRight (.cmp headingChange .lt (.neg turnBound))
              , .implies heldStraight (.cmp (.abs headingChange) .le turnBound) ]) ]))

/-- The case: a police officer's stop direction in force at s's place over the stop window. -/
def caseStop : RuleCase :=
  { name := "officer_directs_stop"
    kind := .requires .halt
    shown := atRest
    when := .existsDevice (.lit "human_direction") "d" (.and officer stopDirected) }

def rule : Rule :=
  { id := "NRS_484B_100"
    laws := ["NRS-484B-100"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases := [caseStop]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_100
