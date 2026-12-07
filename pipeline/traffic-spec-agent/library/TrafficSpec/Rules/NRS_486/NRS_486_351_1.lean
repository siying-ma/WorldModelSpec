/-
  NRS_486_351_1 — NRS-486-351-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    h1 (subject): 1. A person
    h2 (exception): except a police officer in the performance of his or her duty
    h3 (condition): shall not drive
    h4 (subject): a motorcycle or moped
    h5 (obligation): between moving or stationary vehicles occupying adjacent traffic lanes

  Elements (span → atoms, derived):
    h1: atoms ['ru.subject'], derived []
    h3: atoms ['rel.occupies', 'st.lane'], derived []
    h4: atoms ['ru.aggregate=DEF-NRS-486-041::motorcycle', 'ru.aggregate=DEF-NRS-486-038::moped'], derived []
    h5: atoms ['rel.bearing', 'rel.longitudinal_overlap', 'ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.lane', 'st.lane_adjacency'], derived []

  How each is written:
    h1/h4: the binder `s` is the judged road user (`ru_subject s`, the person whose conduct is
      judged, as the conduct of the two-wheeler it drives); its class is that and
      `ru_aggregate s motorcycle ∨ ru_aggregate s moped`, the two admitted aggregates.
    h2 (lifts_duty): `¬ fact.driven_by_police_officer_on_duty [s]` in the applicability; undeclared,
      it is unknown and the verdict is unknown wherever it changes it.
    h3: driving is read through the subject's footprint on a lane of the way (the record's
      observable reading): `∃ lane L, rel_occupies s L` in the applicability.
    h5: the obligation is the negation of: two road users v1, v2 of the vehicle aggregate, distinct
      from s and from each other, and two distinct lanes L1, L2 (quantifier kind `lane`), v1's
      footprint on L1 and v2's on L2, the lanes neighbours (`st_lane_adjacency L1 left L2` or
      `st_lane_adjacency L1 right L2`: the record names no side) or both overlapped by s's footprint,
      s abreast of each (`rel_longitudinal_overlap s v > 0`), v1 on s's left and v2 on its right
      (`rel_bearing s v left/right`, the sign of the lateral component). No motion condition
      ("moving or stationary").
  No choice of my own narrows a span: `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_486_351_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-- Quantifier variables of the obligation. -/
def vV1 : Arg := .var "v1"
def vV2 : Arg := .var "v2"
def vL1 : Arg := .var "L1"
def vL2 : Arg := .var "L2"

/-- A conjunction of a list of formulas. -/
def conj : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (conj rest)

/-- Membership of an admitted aggregate. -/
def inAggregate (x : Arg) (id : String) : Formula := .atom "ru_aggregate" [x, .lit id] []

/-- A road user's footprint overlaps a region. -/
def occupies (x r : Arg) : Formula := .atom "rel_occupies" [x, r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-486-041::motorcycle, ru.aggregate=DEF-NRS-486-038::moped -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.or (inAggregate vS "DEF-NRS-486-041::motorcycle") (inAggregate vS "DEF-NRS-486-038::moped"))

/-- h2 (lifts_duty): the road user is driven by a police officer performing his or her duty. -/
def policeOnDuty : Formula := .fact "fact.driven_by_police_officer_on_duty" [vS]

/-- h3: driving, read through the subject's footprint on a lane. -/
def drivesOnLane : Formula :=
  .existsRegion (.lit "lane") "L" (occupies vS (.var "L"))

/-- Applicability: h2 (exception, lifts_duty: negated): except a police officer in the performance of his or her duty; h3 (condition): shall not drive -/
def applicability : Formula := .and (.not policeOnDuty) drivesOnLane

/-- L1 and L2 are neighbouring lanes, on either side. -/
def neighbours : Formula :=
  .or (.atom "st_lane_adjacency" [vL1, .lit "left", vL2] [])
      (.atom "st_lane_adjacency" [vL1, .lit "right", vL2] [])

/-- L1 and L2 are adjacent: neighbours, or both overlapped by the subject's footprint. -/
def adjacentLanes : Formula :=
  .or neighbours (.and (occupies vS vL1) (occupies vS vL2))

/-- The subject is abreast of road user `v`. -/
def abreast (v : Arg) : Formula :=
  .cmp (.measure "rel_longitudinal_overlap" [vS, v]) .gt zeroMetres

/-- h5: the subject is between v1 (on its left, in L1) and v2 (on its right, in L2), vehicles
    occupying adjacent lanes. -/
def betweenVehicles : Formula :=
  .existsUser "v1" (.existsUser "v2"
    (.existsRegion (.lit "lane") "L1" (.existsRegion (.lit "lane") "L2"
      (conj
        [ .not (.same vV1 vS)
        , .not (.same vV2 vS)
        , .not (.same vV1 vV2)
        , .not (.same vL1 vL2)
        , inAggregate vV1 "DEF-NRS-484A-320::vehicle"
        , inAggregate vV2 "DEF-NRS-484A-320::vehicle"
        , occupies vV1 vL1
        , occupies vV2 vL2
        , adjacentLanes
        , abreast vV1
        , abreast vV2
        , .atom "rel_bearing" [vS, vV1, .lit "left"] []
        , .atom "rel_bearing" [vS, vV2, .lit "right"] [] ]))))

/-- Obligation: h5 (obligation): between moving or stationary vehicles occupying adjacent traffic lanes -/
def obligation : Formula := .not betweenVehicles

def rule : Rule :=
  { id := "NRS_486_351_1"
    laws := ["NRS-486-351-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := ["fact.driven_by_police_officer_on_duty"]
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_486_351_1
