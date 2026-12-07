/-
  NRS_484B_227_1_o1 — NRS-484B-227-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    subj (subject): 1. Every vehicle
    t (trigger): driven upon a divided highway
    o1 (obligation): must be driven only upon the right-hand roadway
    o2 (sibling): and must not be driven over, across or within any dividing space, barrier or section or make any left turn, semicircular turn or U-turn
    ex (exception): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority

  Elements (span → atoms, derived):
    subj: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t: atoms ['rel.occupies', 'st.highway', 'st.on_way', 'st.median_or_divider', 'st.roadway'], derived []
    o1: atoms ['rel.occupies', 'st.lane', 'st.roadway', 'st.on_way'], derived ['drv.motion.moves_against_carrier']
    ex: atoms ['rel.occupies', 'st.median_or_divider', 'st.intersection'], derived []

  How each span is written:
    subj: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    t: some highway region h (quantifier kind `highway`) whose region s's footprint overlaps
       (`rel_occupies s h`), on which some median or divider lies (`st_on_way d h`) and on which two
       distinct roadways lie (`st_on_way r1 h`, `st_on_way r2 h`, `not (same r1 r2)`): `dividedOn h`.
    o1: the obligation selects h again with the trigger's whole selection (occupied highway that is
       divided), and for every such h, for every lane and for every roadway c lying on h whose
       region s occupies, `not (drv_motion_moves_against_carrier s c)` with speed tolerance
       p.halt_speed_tolerance and alignment tolerance p.following_heading_tolerance, in the concept's
       parameter order. Lanes and roadways are two quantifiers (one per claimed kind).
    ex (meets_duty): `.or duty exception`, the exception being: s occupies some intersection, or s
       occupies some median or divider whose opening attribute is true. As the record states it, the
       median or intersection is not further required to lie on h.

  No choice beyond the record's reading was needed: no narrowing of this file's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_227_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- The highway bound to `h` is divided: a median or divider and two distinct roadways lie on it. -/
def dividedOn (h : String) : Formula :=
  .and
    (.existsRegion (.lit "median_or_divider") "d"
      (.atom "st_on_way" [.var "d", .var h] []))
    (.existsRegion (.lit "roadway") "r1"
      (.existsRegion (.lit "roadway") "r2"
        (.and (.not (.same (.var "r1") (.var "r2")))
          (.and (.atom "st_on_way" [.var "r1", .var h] [])
                (.atom "st_on_way" [.var "r2", .var h] [])))))

/-- The trigger's selection of the highway `h`: s's footprint overlaps it and it is divided. -/
def selectedHighway (h : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var h] []) (dividedOn h)

/-- Applicability: t (trigger): driven upon a divided highway -/
def applicability : Formula :=
  .existsRegion (.lit "highway") "h" (selectedHighway "h")

/-- s does not move against the designated direction of the carrier `c`. -/
def notAgainst (c : String) : Formula :=
  .not (.derived "drv_motion_moves_against_carrier" [vS, .var c]
    [pHaltSpeedTolerance, pFollowingHeadingTolerance])

/-- For every carrier of kind `kind` lying on `h` and occupied by s, s does not move against it. -/
def everyCarrier (kind : String) (h : String) : Formula :=
  .forallRegion (.lit kind) "c"
    (.implies
      (.and (.atom "st_on_way" [.var "c", .var h] []) (.atom "rel_occupies" [vS, .var "c"] []))
      (notAgainst "c"))

/-- o1: on every selected divided highway, s travels with every lane and roadway it occupies. -/
def duty : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (selectedHighway "h")
      (.and (everyCarrier "lane" "h") (everyCarrier "roadway" "h")))

/-- ex (meets_duty): s's footprint overlaps an intersection, or a median or divider with an opening. -/
def exception : Formula :=
  .or
    (.existsRegion (.lit "intersection") "i" (.atom "rel_occupies" [vS, .var "i"] []))
    (.existsRegion (.lit "median_or_divider") "o"
      (.and (.atom "rel_occupies" [vS, .var "o"] [])
            (.atom "st_median_or_divider_opening" [.var "o"] [])))

/-- Obligation: o1 (obligation): must be driven only upon the right-hand roadway; ex (exception, meets_duty: beside the duty): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority -/
def obligation : Formula := .or duty exception

def rule : Rule :=
  { id := "NRS_484B_227_1_o1"
    laws := ["NRS-484B-227-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_227_1_o1
