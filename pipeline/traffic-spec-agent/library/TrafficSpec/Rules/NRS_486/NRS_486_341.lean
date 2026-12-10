/-
  NRS_486_341 — NRS-486-341

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    k1 (condition): Every motorcycle or moped
    k2 (condition): when being driven
    k3 (condition): on the highway
    k4 (condition): is entitled to full use of the traffic lane it is occupying
    k6 (subject): and a person
    k7 (obligation): shall not drive
    k8 (subject): another motor vehicle
    k9 (standard): in a manner which would deprive any such motorcycle or moped of such use

  Elements (span → atoms, derived):
    k1: atoms ['ru.aggregate=DEF-NRS-486-041::motorcycle', 'ru.aggregate=DEF-NRS-486-038::moped'], derived []
    k2: atoms ['rel.occupies'], derived []
    k3: atoms ['rel.occupies', 'st.highway'], derived []
    k4: atoms ['rel.occupies', 'st.lane'], derived []
    k6: atoms ['ru.subject'], derived []
    k7: atoms ['rel.occupies', 'st.lane'], derived []
    k8: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_486_341

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pLaneIntrusionTolerance : Term := .param "p.lane_intrusion_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    k8 (another motor vehicle): the class of `s`, `ru_aggregate s DEF-NRS-484A-130::motor_vehicle`.
    k6 (a person): the applicability, `ru_subject s` — the road user whose conduct is judged.
    k1 (every motorcycle or moped): a road user `m` other than `s` (`.not (.same m s)`) of the
      aggregate DEF-NRS-486-041::motorcycle or DEF-NRS-486-038::moped.
    k2/k3 (when being driven, on the highway): `m` occupies some `highway` region.
    k4 (the traffic lane it is occupying): every `lane` region `L` that `m` occupies.
    k7/k9 (shall not drive … in a manner which would deprive): for each such `m` and `L`, not both
      `rel_longitudinal_overlap s m > 0` and `drv_position_lateral_intrusion s L > p.lane_intrusion_tolerance`.
    k7's own atoms (rel.occupies, st.lane) are the ones already read through `L` and `m`'s occupancy;
      the record's obligation states no lane occupancy of `s` itself, so none is added.
  The conditions k1–k4 are the antecedent inside the obligation (the record's obligation quantifies
  over the two-wheelers); a scene with none of them is compliant (branch_1), as planned.
  No choice beyond the record's own narrowings was made.
-/

def vM : Arg := .var "m"
def vH : Arg := .var "h"
def vL : Arg := .var "L"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- Applicability: k6 — `s` is the road user whose conduct is judged. -/
def applicability : Formula := .atom "ru_subject" [vS] []

/-- k1–k3: `m`, another road user, is a motorcycle or moped on the highway. -/
def protectedTwoWheeler : Formula :=
  .and (.not (.same vM vS))
    (.and
      (.or (.atom "ru_aggregate" [vM, .lit "DEF-NRS-486-041::motorcycle"] [])
           (.atom "ru_aggregate" [vM, .lit "DEF-NRS-486-038::moped"] []))
      (.existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vM, vH] [])))

/-- k9: `s` abreast of `m` with its body reaching into `L` beyond the tolerance. -/
def deprives : Formula :=
  .and (.cmp (.measure "rel_longitudinal_overlap" [vS, vM]) .gt zeroMetres)
       (.cmp (.quantity "drv_position_lateral_intrusion" [vS, vL] []) .gt pLaneIntrusionTolerance)

/-- Obligation: k7 (obligation): shall not drive; k9 (standard): in a manner which would deprive any such motorcycle or moped of such use -/
def obligation : Formula :=
  .forallUser "m"
    (.implies protectedTwoWheeler
      (.forallRegion (.lit "lane") "L"
        (.implies (.atom "rel_occupies" [vM, vL] [])
          (.not deprives))))

def rule : Rule :=
  { id := "NRS_486_341"
    laws := ["NRS-486-341"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "in a manner which would deprive any such motorcycle or moped of such use"
          concepts := ["drv.position.lateral_intrusion", "rel.longitudinal_overlap"]
          params := ["p.lane_intrusion_tolerance"]
          convention := "Lane-keeping convention: a vehicle stays out of a lane while its body reaches into it by no more than the width of a lane-line marking plus lateral positioning noise. The motor vehicle deprives the two-wheeler of the full use of its lane where, side by side with it (rel.longitudinal_overlap of s and the two-wheeler above zero), its body reaches into the lane the two-wheeler occupies by more than p.lane_intrusion_tolerance (drv.position.lateral_intrusion of s and that lane), so that the two share the lane's width abreast."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_486_341
