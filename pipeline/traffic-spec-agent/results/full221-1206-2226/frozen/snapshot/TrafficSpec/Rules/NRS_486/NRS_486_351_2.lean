/-
  NRS_486_351_2 — NRS-486-351-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    S1 (boilerplate): 2. Except as provided in subsection 3
    S2 (subject): a person shall not drive
    S3 (subject): a motorcycle, moped or trimobile
    S4 (obligation): abreast of or overtake or pass another vehicle within the same traffic lane
    S5 (exception): 3. Motorcycles and mopeds may
    S6 (exception): with the consent of the drivers
    S7 (exception): be operated no more than two abreast in a single traffic lane

  Elements (span → atoms, derived):
    S2: atoms ['ru.subject'], derived []
    S3: atoms ['ru.aggregate=DEF-NRS-486-041::motorcycle', 'ru.aggregate=DEF-NRS-486-038::moped', 'ru.aggregate=DEF-NRS-486-057::trimobile'], derived []
    S4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.lane'], derived ['drv.interaction.abreast', 'drv.interaction.passes_from_behind', 'drv.interaction.wholly_behind']
    S5: atoms ['ru.aggregate=DEF-NRS-486-041::motorcycle', 'ru.aggregate=DEF-NRS-486-038::moped'], derived []
    S7: atoms ['rel.occupies', 'st.lane'], derived ['drv.interaction.abreast']

  Literals the text states (each written through its Units constructor):
    S7: 2 count — two

  How each span is written.
    S2: `ru_subject s` is the applicability (the road user judged is the ego the source names).
    S3: the class of `s` is the disjunction of the three admitted aggregates.
    S4: no road user `b`, other than `s` (`not (same s b)`), of the vehicle aggregate, such that
        (A) some lane `l` (`existsRegion lane`) is occupied by both footprints (`rel_occupies`)
        and `drv_interaction_abreast s b` holds, the exception of S5–S7 not holding for s, b, l;
        or (B) `drv_interaction_passes_from_behind s b` holds and, since the last observation at
        which `drv_interaction_wholly_behind s b` held, some lane `m` has been occupied by both
        at every observation (`since`).
    S5–S7 (meets_duty): written beside (A) as its excuse: s and b each of the motorcycle or the
        moped aggregate; `fact.consent_to_travel_abreast` declared for (s, b) and for (b, s); and
        the rank in lane `l` no more than two: the count of road users `v` other than `s` whose
        footprint overlaps `l` and of which `s` is abreast is below the literal two (that count
        plus `s` itself at most two). The exception never excuses (B).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_486_351_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
/-- Quantifier variables: the other vehicle, the shared lane (A), the shared lane (B), the
    members of the rank. -/
def vB : Arg := .var "b"
def vL : Arg := .var "l"
def vM : Arg := .var "m"
def vV : Arg := .var "v"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pInLaneAbreastLateralGap : Term := .param "p.in_lane_abreast_lateral_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-- S7's literal: two, a count. -/
def twoCount : Term := .lit (Q.ofInt 2) .count
def zeroCount : Term := .lit Q.zero .count

def agg (x : Arg) (id : String) : Formula := .atom "ru_aggregate" [x, .lit id] []
def occ (x r : Arg) : Formula := .atom "rel_occupies" [x, r] []
def abreast (a b : Arg) : Formula :=
  .derived "drv_interaction_abreast" [a, b] [pFollowingHeadingTolerance, pInLaneAbreastLateralGap]
def passesFromBehind (a b : Arg) : Formula :=
  .derived "drv_interaction_passes_from_behind" [a, b] [pFollowingHeadingTolerance]
def whollyBehind (a b : Arg) : Formula :=
  .derived "drv_interaction_wholly_behind" [a, b] []

/-- Class of `s`: ru.aggregate=DEF-NRS-486-041::motorcycle, ru.aggregate=DEF-NRS-486-038::moped, ru.aggregate=DEF-NRS-486-057::trimobile -/
def clsS : Formula :=
  .or (agg vS "DEF-NRS-486-041::motorcycle")
    (.or (agg vS "DEF-NRS-486-038::moped") (agg vS "DEF-NRS-486-057::trimobile"))

/-- Applicability: S2, the road user judged. -/
def applicability : Formula := .atom "ru_subject" [vS] []

/-- S5: a motorcycle or a moped. -/
def motorcycleOrMoped (x : Arg) : Formula :=
  .or (agg x "DEF-NRS-486-041::motorcycle") (agg x "DEF-NRS-486-038::moped")

/-- S7: the rank in lane `l` is no more than two: fewer than two road users other than `s` overlap
    `l` abreast of `s`. -/
def rankAtMostTwo : Formula :=
  .cmp (.aggregate .count "v"
          (.and (.not (.same vS vV)) (.and (occ vV vL) (abreast vS vV)))
          zeroCount)
    .lt twoCount

/-- S5–S7: the exception of subsection 3, for s, b and lane l. -/
def exception : Formula :=
  .and (motorcycleOrMoped vS)
    (.and (motorcycleOrMoped vB)
      (.and (.fact "fact.consent_to_travel_abreast" [vS, vB])
        (.and (.fact "fact.consent_to_travel_abreast" [vB, vS]) rankAtMostTwo)))

/-- (A): abreast within the same lane, not excepted. -/
def abreastInLane : Formula :=
  .existsRegion (.lit "lane") "l"
    (.and (occ vS vL) (.and (occ vB vL) (.and (abreast vS vB) (.not exception))))

/-- (B): overtaking within the same lane. -/
def overtakesInLane : Formula :=
  .and (passesFromBehind vS vB)
    (.since (.existsRegion (.lit "lane") "m" (.and (occ vS vM) (occ vB vM)))
      (whollyBehind vS vB))

/-- Obligation: S4 (obligation): abreast of or overtake or pass another vehicle within the same traffic lane; S5 (exception, meets_duty: beside the duty): 3. Motorcycles and mopeds may; S6 (exception, meets_duty: beside the duty): with the consent of the drivers; S7 (exception, meets_duty: beside the duty): be operated no more than two abreast in a single traffic lane -/
def obligation : Formula :=
  .not (.existsUser "b"
    (.and (.not (.same vS vB))
      (.and (agg vB "DEF-NRS-484A-320::vehicle")
        (.or abreastInLane overtakesInLane))))

def rule : Rule :=
  { id := "NRS_486_351_2"
    laws := ["NRS-486-351-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := ["fact.consent_to_travel_abreast"]
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_486_351_2
