/-
  NRS_484B_560_7b_o1 — NRS-484B-560-7b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (boilerplate): 7.
    c2 (subject): It is unlawful for the driver of any vehicle:
    c3 (obligation): (b) To fail to obey
    c4 (condition): an official traffic-control device
    c5 (sibling): or the directions of a police officer
    c6 (trigger): at a railroad crossing.

  Elements (span → atoms, derived):
    c3: atoms ['dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    c2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c6: atoms ['st.railway_crossing', 'rel.occupies', 'st.region_geometry'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_560_7b_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCrossingQueueReach : Term := .param "p.crossing_queue_reach"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    c2: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    c6: some level crossing (`existsRegion railway_crossing r`) whose kind is `railroad`
        (`st_railway_crossing_kind r railroad`), and `s` is at it: its footprint overlaps it
        (`rel_occupies s r`) or the ground distance from its body to it
        (`st_region_geometry_distance s r`) is at most `p.crossing_queue_reach`.
    c3/c4: `lawful (purpose deviceInstruction) s`: `s` complies with every device-instruction rule
        engaged for it at the judged observation.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- `s` is at the railroad crossing `r`: on it, or within the queue reach of it. -/
def atCrossing (r : Arg) : Formula :=
  .or (.atom "rel_occupies" [vS, r] [])
      (.cmp (.measure "st_region_geometry_distance" [vS, r]) .le pCrossingQueueReach)

/-- Applicability: c6 (trigger): at a railroad crossing. -/
def applicability : Formula :=
  .existsRegion (.lit "railway_crossing") "r"
    (.and (.atom "st_railway_crossing_kind" [.var "r", .lit "railroad"] [])
          (atCrossing (.var "r")))

/-- Obligation: c3 (obligation) / c4 (condition): to obey every device-instruction rule engaged for `s`. -/
def obligation : Formula := .lawful (.purpose .deviceInstruction) "s"

def rule : Rule :=
  { id := "NRS_484B_560_7b_o1"
    laws := ["NRS-484B-560-7b"]
    binders :=
      [ { name := "s", cls := clsS } ]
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

end TrafficSpec.Rules.NRS_484B_560_7b_o1
