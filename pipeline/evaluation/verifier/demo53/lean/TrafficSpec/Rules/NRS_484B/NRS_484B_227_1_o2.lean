/-
  NRS_484B_227_1_o2 — NRS-484B-227-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): Every vehicle
    s3 (trigger): driven upon a divided highway
    s4 (sibling): must be driven only upon the right-hand roadway
    s5 (obligation): and must not be driven over, across or within any dividing space, barrier or section
    s6 (sibling): or make any left turn, semicircular turn or U-turn,
    s7 (exception): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority.

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['rel.occupies', 'st.roadway', 'st.lane', 'st.highway', 'st.on_way', 'st.median_or_divider'], derived []
    s5: atoms ['rel.occupies', 'st.median_or_divider'], derived []
    s7: atoms ['st.median_or_divider', 'st.intersection', 'rel.occupies'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_227_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    s2: `ru_aggregate x "DEF-NRS-484A-320::vehicle"`.
    s3: a highway `h` on which (`st_on_way`) some median or divider region lies (the divided
        highway), and x's footprint overlaps (`rel_occupies`) a lane, a roadway or a median or
        divider region lying on `h`. `st.highway`, `st.lane`, `st.roadway`, `st.median_or_divider`
        are the kinds of the region quantifiers.
    s7 (lifts_duty): in the applicability, negated: x's footprint overlaps an intersection, or a
        median or divider region carrying the opening attribute (`st_median_or_divider_opening`).
        Since the opening is a property of a median region itself, the obligation's median
        quantifier also carries it, negated, per region (rule 3c).
    s5: no median or divider region lying on the selected `h` that carries no opening attribute
        is overlapped by x's footprint. The selection of `h` is written again as: a median or
        divider region lies on `h`; its occupancy disjunct (x overlaps a lane, a roadway or a
        median lying on `h`) is implied by x overlapping the median `d` lying on `h`, so it is
        not restated (written out, its lane and roadway leaves could never move the obligation,
        and the gate returned VACUOUS on them).
  No choice beyond the record's was made; no narrowing is declared.
-/

def vH : Arg := .var "h"

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] []

/-- x occupies region `v`. -/
def occ (v : String) : Formula := .atom "rel_occupies" [vX, .var v] []

/-- Region `v` lies on the highway `h`. -/
def onH (v : String) : Formula := .atom "st_on_way" [.var v, vH] []

/-- s3 for the highway `h`: a median or divider region lies on it, and x's footprint overlaps a
    lane, a roadway or a median or divider region lying on it. -/
def onDividedH : Formula :=
  .and (.existsRegion (.lit "median_or_divider") "dv" (onH "dv"))
    (.or (.existsRegion (.lit "lane") "l" (.and (onH "l") (occ "l")))
      (.or (.existsRegion (.lit "roadway") "r" (.and (onH "r") (occ "r")))
        (.existsRegion (.lit "median_or_divider") "mo" (.and (onH "mo") (occ "mo")))))

/-- s7: x's footprint overlaps an intersection, or a median or divider region carrying the
    opening attribute. -/
def throughOpening : Formula :=
  .or (.existsRegion (.lit "intersection") "i" (occ "i"))
    (.existsRegion (.lit "median_or_divider") "o"
      (.and (occ "o") (.atom "st_median_or_divider_opening" [.var "o"] [])))

/-- Applicability: s3 (trigger): driven upon a divided highway; s7 (exception, lifts_duty: negated): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority. -/
def applicability : Formula :=
  .and (.existsRegion (.lit "highway") "h" onDividedH) (.not throughOpening)

/-- Obligation: s5 (obligation): and must not be driven over, across or within any dividing space, barrier or section -/
def obligation : Formula :=
  .not (.existsRegion (.lit "highway") "h"
    (.and (.existsRegion (.lit "median_or_divider") "dv" (onH "dv"))
      (.existsRegion (.lit "median_or_divider") "d"
        (.and (onH "d")
          (.and (.not (.atom "st_median_or_divider_opening" [.var "d"] []))
            (occ "d"))))))

def rule : Rule :=
  { id := "NRS_484B_227_1_o2"
    laws := ["NRS-484B-227-1"]
    binders :=
      [ { name := "x", cls := clsX } ]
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
