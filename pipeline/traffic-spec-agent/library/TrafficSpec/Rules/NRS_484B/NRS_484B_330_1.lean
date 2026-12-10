/-
  NRS_484B_330_1 — NRS-484B-330-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (subject): 1. It is unlawful for a driver of a vehicle
    a2 (obligation): to fail or refuse to comply with any signal
    a3 (condition): of an authorized flagger serving in a traffic control capacity
    a4 (condition): in a clearly marked area of highway construction or maintenance
    a5 (condition): or any other area which has been designated as a temporary traffic control zone.

  Elements (span → atoms, derived):
    a1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a2: atoms ['kin.accel_longitudinal', 'kin.yaw_rate'], derived ['drv.motion.at_rest']
    a3: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    a4: atoms ['dev.temporary_traffic_control', 'dev.governs', 'st.travel_region'], derived []
    a5: atoms ['dev.zone_sign', 'dev.governs', 'st.travel_region'], derived []

  How each span is written:
    a1: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    a3: a travel region `r` (quantifier kind `travel_region`) the subject occupies (`rel_occupies`),
        governed (`dev_governs`) by a device of kind `human_direction` whose role is `flagger`.
    a4: `r` governed by some device of kind `temporary_traffic_control`.
    a5: or `r` governed by a device of kind `zone_sign` whose kind is `temporary_traffic_control`
        and which is not an end sign. a4 and a5 are joined by `or`, as the record's applicability.
    a2: in the obligation, the record's whole selection of `r` is written again (rule 3c); for every
        flagger device `d` governing `r`, where `d` has governed `r` as a flagger with one indication
        at every observation of the window `p.immediate_stop_window` behind (`holdsFor .time`):
        stop → `drv_motion_at_rest s` (p.halt_speed_tolerance); slow → longitudinal acceleration at
        most p.deceleration_resolution; turn(left) or turn(u_turn) → yaw rate at least
        −p.yaw_rate_resolution; turn(right) → yaw rate at most p.yaw_rate_resolution;
        turn(straight) → |yaw rate| at most p.yaw_rate_resolution; proceed → no constraint.
    case flagger_directs_stop: `when` is the applicability's selection with the stop indication held
        over the window; `shown` is `drv_motion_at_rest s`.

  No choice beyond the record's was made: no narrowing of this session's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_330_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDecelerationResolution : Term := .param "p.deceleration_resolution"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pImmediateStopWindow : Term := .param "p.immediate_stop_window"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

def vR : Arg := .var "r"
def vD : Arg := .var "d"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- a3: device `dv` is a flagger's direction governing region `rv`. -/
def flaggerAt (dv rv : Arg) : Formula :=
  .and (.atom "dev_governs" [dv, rv] [])
       (.atom "dev_human_direction_role" [dv, .lit "flagger"] [])

/-- a3: some flagger's direction governs `r`. -/
def flaggerGoverns : Formula :=
  .existsDevice (.lit "human_direction") "d" (flaggerAt vD vR)

/-- a4 or a5: `r` is governed by a temporary traffic control device, or by a temporary traffic
    control zone sign that is not an end sign. -/
def worksArea : Formula :=
  .or (.existsDevice (.lit "temporary_traffic_control") "c"
        (.atom "dev_governs" [.var "c", vR] []))
      (.existsDevice (.lit "zone_sign") "z"
        (.and (.atom "dev_governs" [.var "z", vR] [])
          (.and (.atom "dev_zone_sign_kind" [.var "z", .lit "temporary_traffic_control"] [])
                (.not (.atom "dev_zone_sign_end" [.var "z"] [])))))

/-- The record's selection of `r`: occupied by `s`, governed by a flagger, in a works area. -/
def selection : Formula :=
  .and (.atom "rel_occupies" [vS, vR] []) (.and flaggerGoverns worksArea)

/-- Applicability: a3 (condition): of an authorized flagger serving in a traffic control capacity; a4 (condition): in a clearly marked area of highway construction or maintenance; a5 (condition): or any other area which has been designated as a temporary traffic control zone. -/
def applicability : Formula :=
  .existsRegion (.lit "travel_region") "r" selection

/-- The flagger `d` has governed `r` with indication `ind` at every observation of the window. -/
def held (ind : String) : Formula :=
  .holdsFor .time pImmediateStopWindow "s"
    (.and (flaggerAt vD vR) (.atom "dev_human_direction_indication" [vD, .lit ind] []))

def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
def yaw : Term := .measure "kin_yaw_rate" [vS]

/-- a2: compliance with the indication `d` has held over the window. -/
def complies : Formula :=
  .and (.implies (held "stop") atRest)
    (.and (.implies (held "slow")
            (.cmp (.measure "kin_accel_longitudinal" [vS]) .le pDecelerationResolution))
      (.and (.implies (.or (held "turn(left)") (held "turn(u_turn)"))
              (.cmp yaw .ge (.neg pYawRateResolution)))
        (.and (.implies (held "turn(right)") (.cmp yaw .le pYawRateResolution))
              (.implies (held "turn(straight)") (.cmp (.abs yaw) .le pYawRateResolution)))))

/-- Obligation: a2 (obligation): to fail or refuse to comply with any signal -/
def obligation : Formula :=
  .forallRegion (.lit "travel_region") "r"
    (.implies selection
      (.forallDevice (.lit "human_direction") "d" (.implies (flaggerAt vD vR) complies)))

/-- Case flagger_directs_stop: the selection with a flagger's stop held over the window. -/
def whenStop : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, vR] [])
      (.and worksArea
        (.existsDevice (.lit "human_direction") "d" (.and (flaggerAt vD vR) (held "stop")))))

def rule : Rule :=
  { id := "NRS_484B_330_1"
    laws := ["NRS-484B-330-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "flagger_directs_stop", kind := .requires .halt, shown := atRest, when := whenStop } ]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_330_1
