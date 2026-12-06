/-
  NRS_484B_227_1_o2 — NRS-484B-227-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t0 (boilerplate): 1.
    t1 (subject): Every vehicle
    t2 (trigger): driven upon a divided highway
    t3 (sibling): must be driven only upon the right-hand roadway
    t4 (obligation): and must not be driven over, across or within any dividing space, barrier or section
    t5 (sibling): or make any left turn, semicircular turn or U-turn
    t6 (exception): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority

  Elements (span → atoms, derived):
    t1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t2: atoms ['st.roadway', 'st.highway', 'st.on_way', 'st.median_or_divider', 'rel.occupies'], derived []
    t4: atoms ['st.median_or_divider', 'rel.occupies'], derived []
    t6: atoms ['st.median_or_divider', 'st.intersection', 'rel.occupies'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_227_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    t1: `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`, the admitted aggregate id as the literal.
    t2: the divided highway H is a `highway` region on which a `median_or_divider` lies
        (`st_on_way d H`); "driven upon" it is ego occupying a `roadway` or a `median_or_divider`
        that lies on H (`rel_occupies`, `st_on_way`). This is `divided h` below, the whole
        selection of H, used in the applicability under `existsRegion highway`.
    t4: in the obligation H is re-bound with that selection (`forallRegion highway`, the
        selection as antecedent), less its roadway branch (`dividedAtMedian`): under the duty's own
        antecedent (ego occupies a median lying on H) the median branch holds wherever the duty
        could fail, so the roadway branch decides nothing there (the gate found it vacuous) and
        the region denoted is the same; "any dividing space, barrier or section" is every
        `median_or_divider` m lying on H (`forallRegion`, `st_on_way m H`); "driven over, across or
        within" is ego's footprint overlapping m (`rel_occupies ego m`).
    t6 (meets_duty, beside the duty): m is recorded with an opening
        (`st_median_or_divider_opening m`, "opening in the barrier ... or at a crossover") or ego
        occupies an `intersection` (`rel_occupies ego i`), read at the same observation; the
        authority's establishment is read from presence on the map (the record's status narrowing).
  The rule is judged at each observation; no window, no parameter, no literal but the aggregate id.
  No choice beyond the record was needed: `narrowings` is empty.
-/

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- The selection of the divided highway `h` ego is driven upon (t2): ego occupies a roadway or a
    median or divider lying on `h`, and a median or divider lies on `h`. -/
def divided (h : String) : Formula :=
  .and
    (.or
      (.existsRegion (.lit "roadway") "r"
        (.and (.atom "rel_occupies" [vEgo, .var "r"] []) (.atom "st_on_way" [.var "r", .var h] [])))
      (.existsRegion (.lit "median_or_divider") "s"
        (.and (.atom "rel_occupies" [vEgo, .var "s"] []) (.atom "st_on_way" [.var "s", .var h] []))))
    (.existsRegion (.lit "median_or_divider") "d" (.atom "st_on_way" [.var "d", .var h] []))

/-- Applicability: t2 (trigger): driven upon a divided highway -/
def applicability : Formula := .existsRegion (.lit "highway") "h" (divided "h")

/-- The selection of `h` as the obligation re-binds it: the same selection less its roadway branch,
    which there decides nothing — the duty's antecedent (ego occupies a median lying on `h`) makes
    the median branch true wherever the consequent could fail, so the region denoted is the same. -/
def dividedAtMedian (h : String) : Formula :=
  .and
    (.existsRegion (.lit "median_or_divider") "s"
      (.and (.atom "rel_occupies" [vEgo, .var "s"] []) (.atom "st_on_way" [.var "s", .var h] [])))
    (.existsRegion (.lit "median_or_divider") "d" (.atom "st_on_way" [.var "d", .var h] []))

/-- Obligation: t4 (obligation): and must not be driven over, across or within any dividing space, barrier or section; t6 (exception, meets_duty: beside the duty): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority -/
def obligation : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (dividedAtMedian "h")
      (.forallRegion (.lit "median_or_divider") "m"
        (.implies
          (.and (.atom "st_on_way" [.var "m", .var "h"] []) (.atom "rel_occupies" [vEgo, .var "m"] []))
          (.or
            (.atom "st_median_or_divider_opening" [.var "m"] [])
            (.existsRegion (.lit "intersection") "i" (.atom "rel_occupies" [vEgo, .var "i"] []))))))

def rule : Rule :=
  { id := "NRS_484B_227_1_o2"
    laws := ["NRS-484B-227-1"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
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

end TrafficSpec.Rules.NRS_484B_227_1_o2
