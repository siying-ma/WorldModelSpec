/-
  NRS_486_351_2 — NRS-486-351-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (boilerplate): 2.
    d2 (exception): Except as provided in subsection 3,
    d3 (subject): a person shall not drive
    d4 (subject): a motorcycle, moped or trimobile
    d5 (obligation): abreast of or overtake or pass another vehicle
    d6 (condition): within the same traffic lane.
    d7 (exception): 3. Motorcycles and mopeds may,
    d8 (exception): with the consent of the drivers,
    d9 (exception): be operated no more than two abreast in a single traffic lane.

  Elements (span → atoms, derived):
    d3: atoms ['ru.subject'], derived []
    d4: atoms ['ru.aggregate=DEF-NRS-486-041::motorcycle', 'ru.aggregate=DEF-NRS-486-038::moped', 'ru.aggregate=DEF-NRS-486-057::trimobile'], derived []
    d5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.interaction.abreast', 'drv.interaction.draws_ahead_from_behind']
    d6: atoms ['rel.occupies', 'st.lane'], derived []
    d7: atoms ['ru.aggregate=DEF-NRS-486-041::motorcycle', 'ru.aggregate=DEF-NRS-486-038::moped'], derived []
    d9: atoms ['rel.occupies', 'st.lane'], derived ['drv.interaction.abreast']

  Literals the text states (each written through its Units constructor):
    d9: 2 count — two

  How each span is written:
    d3: the applicability is `ru_subject s` (the judged road user); "drive" is the record's agency
        reading (the vehicle's controlled motion), nothing further.
    d4: the class of `s` is the disjunction of the three admitted aggregates.
    d6: "within the same traffic lane" is, for every other road user `b` and every lane `l`
        (quantified over `st.lane`), both footprints overlapping `l` (`rel_occupies s l`,
        `rel_occupies b l`). It sits in the antecedent of the obligation, because the record's
        applicability is the subject alone (a motorcycle alone on its lane is compliant, not
        outside the rule). The lane is quantified universally so that the d9 rank condition can
        read the same lane `l`.
    d5: "another vehicle": `b` distinct from `s` and of DEF-NRS-484A-320::vehicle. "overtake or
        pass": `drv_interaction_draws_ahead_from_behind s b` must not hold. "abreast of":
        `drv_interaction_abreast s b` with p.following_heading_tolerance and
        p.in_lane_abreast_lateral_gap must not hold, unless the exception (d7–d9) holds.
    d7: both `s` and `b` of the motorcycle or the moped aggregate.
    d8: `fact.consent_to_travel_abreast` declared for (s, b) and for (b, s).
    d9: the rank on `l` — the road users `c` whose footprint overlaps `l` and that are `s`, `b`,
        or abreast of `s` or of `b` (`drv_interaction_abreast c s`, `drv_interaction_abreast c b`)
        — counts at most the literal two: since `s` and `b` are on `l`, no third road user
        distinct from both is abreast of either, as the record states it.
    The exceptions are `meets_duty`: joined to the abreast prohibition by `.or`.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_486_351_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
def vB : Arg := .var "b"
def vC : Arg := .var "c"
def vL : Arg := .var "l"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pInLaneAbreastLateralGap : Term := .param "p.in_lane_abreast_lateral_gap"

def zeroMetres : Term := .lit Q.zero .metre

def agg (x : Arg) (id : String) : Formula := .atom "ru_aggregate" [x, .lit id] []

def isMotorcycle (x : Arg) : Formula := agg x "DEF-NRS-486-041::motorcycle"
def isMoped (x : Arg) : Formula := agg x "DEF-NRS-486-038::moped"
def isTrimobile (x : Arg) : Formula := agg x "DEF-NRS-486-057::trimobile"
def isVehicle (x : Arg) : Formula := agg x "DEF-NRS-484A-320::vehicle"

def occupies (x l : Arg) : Formula := .atom "rel_occupies" [x, l] []

def abreast (a b : Arg) : Formula :=
  .derived "drv_interaction_abreast" [a, b] [pFollowingHeadingTolerance, pInLaneAbreastLateralGap]

def drawsAhead (a b : Arg) : Formula :=
  .derived "drv_interaction_draws_ahead_from_behind" [a, b] []

/-- Class of `s`: ru.aggregate=DEF-NRS-486-041::motorcycle, ru.aggregate=DEF-NRS-486-038::moped, ru.aggregate=DEF-NRS-486-057::trimobile -/
def clsS : Formula := .or (isMotorcycle vS) (.or (isMoped vS) (isTrimobile vS))

/-- Applicability: d3, the road user judged. -/
def applicability : Formula := .atom "ru_subject" [vS] []

/-- d7: motorcycles and mopeds. -/
def motorcycleOrMoped (x : Arg) : Formula := .or (isMotorcycle x) (isMoped x)

/-- d8: the consent of the drivers, both ways. -/
def consent : Formula :=
  .and (.fact "fact.consent_to_travel_abreast" [vS, vB])
       (.fact "fact.consent_to_travel_abreast" [vB, vS])

/-- d9: the literal "two" of the text, a count. -/
def two : Term := .lit (Q.ofInt 2) .count

/-- d9: the rank on lane `l`: `s`, `b`, and every road user `c` with its footprint on `l` abreast
    of `s` or of `b`; it holds no more than two (so no third road user is in it). -/
def noThirdInRank : Formula :=
  .cmp
    (.aggregate .count "c"
      (.and (occupies vC vL)
        (.or (.same vC vS)
          (.or (.same vC vB)
            (.or (abreast vC vS) (abreast vC vB)))))
      (.lit Q.zero .count))
    .le two

/-- d7–d9: the exception that meets the duty. -/
def exception : Formula :=
  .and (motorcycleOrMoped vS)
    (.and (motorcycleOrMoped vB)
      (.and consent noThirdInRank))

/-- d5 + d6: another vehicle with which `s` shares a lane. -/
def sameLaneOther : Formula :=
  .and (.not (.same vS vB))
    (.and (isVehicle vB)
      (.and (occupies vS vL) (occupies vB vL)))

/-- Obligation: d5 under d6, with the meets_duty exception d7–d9 beside the abreast prohibition. -/
def obligation : Formula :=
  .forallUser "b"
    (.forallRegion (.lit "lane") "l"
      (.implies sameLaneOther
        (.and (.not (drawsAhead vS vB))
          (.or (.not (abreast vS vB)) exception))))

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
    residues := ["The words only announce the exception; its content is subsection 3, appended to this line and carried by spans d7, d8 and d9. The duty is the same whether or not these connecting words are read."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_486_351_2
