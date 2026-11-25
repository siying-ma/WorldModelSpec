/-
  NRS_484B_227_1_o2 — NRS-484B-227-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): Every vehicle
    s2 (trigger): driven upon a divided highway
    s3 (sibling): must be driven only upon the right-hand roadway
    s4 (obligation): and must not be driven over, across or within any dividing space, barrier or section
    s5 (sibling): or make any left turn, semicircular turn or U-turn,
    s6 (exception): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms ['st.highway', 'st.roadway', 'st.median_or_divider', 'st.on_way', 'rel.occupies'], derived []
    s4: atoms ['st.median_or_divider', 'st.on_way', 'rel.occupies'], derived []
    s6: atoms ['st.median_or_divider', 'st.intersection', 'rel.occupies'], derived []

  How each is written:
    s1: `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`.
    s2: a highway H (quantifier of kind `highway`) that is divided — some median_or_divider lies on
        it (`st_on_way M H`) and two distinct roadways lie on it (`st_on_way R1 H`, `st_on_way R2 H`,
        `¬ same R1 R2`) — and the subject's footprint overlaps a roadway or a median_or_divider
        lying on H (`rel_occupies`).
    s4: for every divided highway H (the same selection of H, its divided-ness restated) and every
        median_or_divider M lying on H, the subject's footprint does not overlap M.
        The applicability's "ego on H" conjunct is not restated in the obligation: the duty is only
        at stake where ego occupies an M lying on H, which already places ego on H, so the
        restatement would be logically idle (no choice of reading).
    s6 (meets_duty, beside the duty): `.or`: M carries the opening attribute
        (`st_median_or_divider_opening M`), or the subject's footprint overlaps some intersection
        (`rel_occupies ego I`, I of kind `intersection`) at that observation, as the record's
        obligation states (no relation of I to H is added).
  No choice beyond the record's own narrowings was made.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_227_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

def zeroMetres : Term := .lit Q.zero .metre

def vH : Arg := .var "H"
def vM : Arg := .var "M"

def onWay (x h : Arg) : Formula := .atom "st_on_way" [x, h] []
def occ (r : Arg) : Formula := .atom "rel_occupies" [vEgo, r] []

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- H is divided: a median or divider and two distinct roadways lie on it. -/
def dividedH : Formula :=
  .and
    (.existsRegion (.lit "median_or_divider") "D" (onWay (.var "D") vH))
    (.existsRegion (.lit "roadway") "R1"
      (.existsRegion (.lit "roadway") "R2"
        (.and (onWay (.var "R1") vH)
          (.and (onWay (.var "R2") vH) (.not (.same (.var "R1") (.var "R2")))))))

/-- The subject's footprint overlaps a roadway or a median or divider lying on H. -/
def egoOnH : Formula :=
  .or
    (.existsRegion (.lit "roadway") "X" (.and (onWay (.var "X") vH) (occ (.var "X"))))
    (.existsRegion (.lit "median_or_divider") "Y" (.and (onWay (.var "Y") vH) (occ (.var "Y"))))

/-- Applicability: s2 (trigger): driven upon a divided highway -/
def applicability : Formula :=
  .existsRegion (.lit "highway") "H" (.and dividedH egoOnH)

/-- s6: through an opening (crossover) in M, or at an intersection. -/
def exceptionS6 : Formula :=
  .or (.atom "st_median_or_divider_opening" [vM] [])
    (.existsRegion (.lit "intersection") "I" (occ (.var "I")))

/-- Obligation: s4 (obligation): and must not be driven over, across or within any dividing space, barrier or section; s6 (exception, meets_duty: beside the duty): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority. -/
def obligation : Formula :=
  .forallRegion (.lit "highway") "H"
    (.implies dividedH
      (.forallRegion (.lit "median_or_divider") "M"
        (.implies (onWay vM vH)
          (.or (.not (occ vM)) exceptionS6))))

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
    narrowings := []
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_227_1_o2
