/-
  NRS_484B_227_1_o2 — NRS-484B-227-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (subject): 1. Every vehicle
    f2 (trigger): driven upon a divided highway
    f3 (sibling): must be driven only upon the right-hand roadway
    f4 (boilerplate): and
    f5 (obligation): must not be driven over, across or within any dividing space, barrier or section or make any left turn, semicircular turn or U-turn
    f6 (exception): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority.

  Elements (span → atoms, derived):
    f1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f2: atoms ['rel.occupies', 'st.highway', 'st.median_or_divider', 'st.on_way'], derived []
    f5: atoms ['rel.occupies', 'st.median_or_divider'], derived ['drv.motion.at_rest']
    f6: atoms ['rel.occupies', 'st.median_or_divider', 'st.intersection'], derived []

  How each span is written:
    f1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    f2: some highway region `h` that s occupies, on which (`st_on_way d h`) some median or divider
        region `d` lies.
    f5: for every highway `h` s occupies and every median or divider `d` lying on `h` that s also
        occupies, s is at rest (`drv_motion_at_rest s p.halt_speed_tolerance`). The selection of
        `h` and `d` is the applicability's, written again in the obligation.
    f6 (meets_duty): beside the duty, per region `d`: `d`'s opening attribute holds, or s occupies
        some intersection region.
    Case `within_dividing_section` (requires halt): s occupies a highway and a median or divider
        lying on it whose opening attribute does not hold, and s occupies no intersection;
        shown: s at rest.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_227_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vH : Arg := .var "h"
def vD : Arg := .var "d"
def vI : Arg := .var "i"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s's footprint overlaps the region `r`. -/
def occ (r : Arg) : Formula := .atom "rel_occupies" [vS, r] []

/-- s's footprint overlaps some intersection region (f6). -/
def atIntersection : Formula :=
  .existsRegion (.lit "intersection") "i" (occ vI)

/-- The median or divider region `d` has an opening (f6). -/
def opening : Formula := .atom "st_median_or_divider_opening" [vD] []

/-- s at rest (f5's standard). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Applicability: f2 (trigger): driven upon a divided highway -/
def applicability : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (occ vH)
      (.existsRegion (.lit "median_or_divider") "d" (.atom "st_on_way" [vD, vH] [])))

/-- Obligation: f5 (obligation): must not be driven over, across or within any dividing space, barrier or section or make any left turn, semicircular turn or U-turn; f6 (exception, meets_duty: beside the duty): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority. -/
def obligation : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (occ vH)
      (.forallRegion (.lit "median_or_divider") "d"
        (.implies (.and (.atom "st_on_way" [vD, vH] []) (occ vD))
          (.or atRest (.or opening atIntersection)))))

/-- Case `within_dividing_section`: the situation in which s is required to be at rest. -/
def withinDividingSection : Formula :=
  .and
    (.existsRegion (.lit "highway") "h"
      (.and (occ vH)
        (.existsRegion (.lit "median_or_divider") "d"
          (.and (.atom "st_on_way" [vD, vH] [])
            (.and (occ vD) (.not opening))))))
    (.not atIntersection)

def rule : Rule :=
  { id := "NRS_484B_227_1_o2"
    laws := ["NRS-484B-227-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "within_dividing_section"
          kind := .requires .halt
          shown := atRest
          when := withinDividingSection } ]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_227_1_o2
