/-
  NRS_484B_777_3 — NRS-484B-777-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    w1 (subject): 3. Persons riding bicycles, electric bicycles or electric scooters
    w2 (condition): upon a roadway
    w3 (obligation): shall not ride more than two abreast
    w4 (exception): except on paths or parts of roadways set aside for the exclusive use of bicycles, electric bicycles and electric scooters.

  Elements (span → atoms, derived):
    w1: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    w2: atoms ['rel.occupies', 'st.roadway'], derived []
    w3: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived ['drv.interaction.abreast', 'drv.motion.at_rest']
    w4: atoms ['rel.occupies', 'st.bicycle_lane_or_path'], derived []

  Literals the text states (each written through its Units constructor):
    w3: 2 count — two

  How each span is written:
    w1: the class of `s` is the disjunction of the three admitted aggregates (`ru_aggregate` with
        the aggregate id as literal argument).
    w2: some region of kind `roadway` that the footprint of `s` overlaps (`rel_occupies`).
    w3: "ride" is moving: `s` not `drv_motion_at_rest` (p.halt_speed_tolerance) in the
        applicability, as the record's applicability states. The obligation is the record's,
        written as a count so that the literal "two" is stated: the riders of `s`'s rank are `s`
        and every other road user u of the three aggregates, not at rest, with abreast(s, u), or
        with abreast(v, u) for another such rider v other than u with abreast(s, v)
        (p.following_heading_tolerance, p.abreast_lateral_gap); the count of the rank is not more
        than two. A rank of more than two is exactly two distinct others u1, u2 with
        abreast(s, u1) and (abreast(s, u2) or abreast(u1, u2)), the record's formula.
    w4: lifts_duty, negated in the applicability: `s` overlaps no region of kind
        `bicycle_lane_or_path`.

  No choice beyond the record's was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_777_3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pAbreastLateralGap : Term := .param "p.abreast_lateral_gap"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Membership of road user `v` in one of the three aggregates (w1, w3). -/
def riderClass (v : String) : Formula :=
  .or (.atom "ru_aggregate" [.var v, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [.var v, .lit "DEF-NRS-484B-017::electric_bicycle"] [])
      (.atom "ru_aggregate" [.var v, .lit "DEF-NRS-484B-018::electric_scooter"] []))

/-- Road user `v` moving: not at rest (w3, "ride"). -/
def moving (v : String) : Formula :=
  .not (.derived "drv_motion_at_rest" [.var v] [pHaltSpeedTolerance])

/-- Road user `a` rides abreast of road user `b` (w3). -/
def abreast (a b : String) : Formula :=
  .derived "drv_interaction_abreast" [.var a, .var b]
    [pFollowingHeadingTolerance, pAbreastLateralGap]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-NRS-484B-017::electric_bicycle, ru.aggregate=DEF-NRS-484B-018::electric_scooter -/
def clsS : Formula := riderClass "s"

/-- Applicability: w2 (condition): upon a roadway; w4 (exception, lifts_duty: negated): except on paths or parts of roadways set aside for the exclusive use of bicycles, electric bicycles and electric scooters. -/
def applicability : Formula :=
  .and (moving "s")
    (.and (.existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vS, .var "r"] []))
      (.not (.existsRegion (.lit "bicycle_lane_or_path") "b"
        (.atom "rel_occupies" [vS, .var "b"] []))))

/-- The literal of w3: "two" (count). -/
def two : Term := .lit (Units.ratio 2 1) .count

/-- Another rider of the aggregates, moving, not `s`. -/
def otherRider (v : String) : Formula :=
  .and (.not (.same (.var v) vS)) (.and (riderClass v) (moving v))

/-- Road user `u` rides in the rank of `s`: `u` is `s`; or `u` is another moving rider of the
    aggregates abreast of `s` (the record's u1), or abreast of such a rider `v` other than `u`
    (the record's u2 with abreast(u1, u2)). -/
def inRank : Formula :=
  .or (.same (.var "u") vS)
    (.and (otherRider "u")
      (.or (abreast "s" "u")
        (.existsUser "v"
          (.and (otherRider "v")
            (.and (.not (.same (.var "v") (.var "u")))
              (.and (abreast "s" "v") (abreast "v" "u")))))))

/-- The riders of `s`'s rank, `s` included. -/
def rankSize : Term := .aggregate .count "u" inRank zeroMetres

/-- Obligation: w3 (obligation): shall not ride more than two abreast — `s` rides in no rank of
    more than two. -/
def obligation : Formula :=
  .not (.cmp rankSize .gt two)

def rule : Rule :=
  { id := "NRS_484B_777_3"
    laws := ["NRS-484B-777-3"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_777_3
