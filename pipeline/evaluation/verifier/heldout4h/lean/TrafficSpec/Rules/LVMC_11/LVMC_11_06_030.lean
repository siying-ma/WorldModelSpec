/-
  LVMC_11_06_030 — LVMC-11-06-030

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (subject): No person
    t2 (standard): shall wilfully
    t3 (obligation): fail or refuse to comply with
    t4 (condition): any lawful order or direction
    t5 (condition): of any Officer or official who is authorized to enforce the provisions of this Chapter.

  Elements (span → atoms, derived):
    t1: atoms ['ru.subject'], derived []
    t3: atoms ['kin.accel_longitudinal'], derived ['drv.motion.at_rest']
    t4: atoms ['dev.human_direction'], derived []
    t5: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []

  How each span is written:
    t1: the binder's class is `ru_subject`; no class restricts 'person'.
    t4, t5: some device of kind human_direction in the role police_officer governs (`dev_governs`)
      a travel region (quantifier kind `travel_region`) that s's footprint overlaps
      (`rel_occupies`). The obligation restates that whole selection inside each window, with the
      indication added.
    t2 (surrogate): per indication, the direction has governed s at every observation of the
      window behind (`holdsFor .time`): p.immediate_stop_window for stop,
      p.direction_response_window for slow, proceed and turn(dir).
    t3: stop → `drv_motion_at_rest` (p.halt_speed_tolerance); slow → at rest or
      `kin_accel_longitudinal` ≤ −p.deceleration_resolution; proceed or turn(left|right|straight|
      u_turn) → not at rest at every observation of p.direction_response_window. The turn
      indication is enumerated over every ArrowDir spelling (the record's own reading: the side is
      not checked).
    Case officer_directs_stop: `when` is the stop window, `shown` is at rest.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_06_030

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDecelerationResolution : Term := .param "p.deceleration_resolution"
def pDirectionResponseWindow : Term := .param "p.direction_response_window"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pImmediateStopWindow : Term := .param "p.immediate_stop_window"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.subject (t1; 'person' restricts no class). -/
def clsS : Formula := .atom "ru_subject" [vS] []

/-- t5: a device `d` that is a person directing traffic in the role police_officer, governing a
    travel region `r` that `s`'s footprint overlaps; `extra` constrains `d` (the indication). -/
def officerGoverningS (extra : Formula) : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.and extra
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- t4: the order or direction is the indication `ind` of that police officer's direction. -/
def directs (ind : String) : Formula :=
  officerGoverningS (.atom "dev_human_direction_indication" [.var "d", .lit ind] [])

/-- t2 (wilfully, surrogate): a direction with indication `ind` has governed `s` at every
    observation of the response window `w` behind. -/
def directedThroughout (w : Term) (ind : String) : Formula :=
  .holdsFor .time w "s" (directs ind)

/-- t3: `s` at rest (drv.motion.at_rest at p.halt_speed_tolerance). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- t3: `s` decelerating: longitudinal acceleration at or below −p.deceleration_resolution. -/
def decelerating : Formula :=
  .cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pDecelerationResolution)

/-- Applicability: t4, t5 — `s` overlaps a travel region a police officer's direction governs. -/
def applicability : Formula := officerGoverningS .tt

/-- A stop has governed `s` throughout p.immediate_stop_window. -/
def stopThroughout : Formula := directedThroughout pImmediateStopWindow "stop"

/-- A move-on indication (proceed, or turn in any direction) has governed `s` throughout
    p.direction_response_window. -/
def moveOnThroughout : Formula :=
  .or (directedThroughout pDirectionResponseWindow "proceed")
    (.or (directedThroughout pDirectionResponseWindow "turn(left)")
      (.or (directedThroughout pDirectionResponseWindow "turn(right)")
        (.or (directedThroughout pDirectionResponseWindow "turn(straight)")
             (directedThroughout pDirectionResponseWindow "turn(u_turn)"))))

/-- Obligation: t2 (standard): shall wilfully; t3 (obligation): fail or refuse to comply with —
    stop asks rest; slow asks rest or deceleration; proceed / turn(dir) ask not remaining at rest
    over the whole response window. -/
def obligation : Formula :=
  .and (.implies stopThroughout atRest)
    (.and (.implies (directedThroughout pDirectionResponseWindow "slow") (.or atRest decelerating))
          (.implies moveOnThroughout (.not (.holdsFor .time pDirectionResponseWindow "s" atRest))))

def rule : Rule :=
  { id := "LVMC_11_06_030"
    laws := ["LVMC-11-06-030"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "officer_directs_stop"
          kind := .requires .halt
          shown := atRest
          when := stopThroughout } ]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "wilfully"
          concepts := ["dev.human_direction", "drv.motion.at_rest", "kin.accel_longitudinal"]
          params := ["p.immediate_stop_window", "p.direction_response_window"]
          convention := "a failure to comply counts as wilful where the direction has governed the road user for at least the time a road user needs to perceive it and respond: for a stop indication the immediate-stop window (perception-reaction time plus braking from urban speed), for any other indication the direction-response window (perception-reaction time plus the start of the directed movement); a state of mind is unobservable, so the node is a surrogate"
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_06_030
