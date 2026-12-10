/-
  NRS_484B_223_4a — NRS-484B-223-4a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t (trigger): 4. If a highway has been designed to provide a single right lane to be used only for turning
    subj (subject): a vehicle
    ob (obligation): must: (a) Be driven
    place (condition): in the right turn lane
    ex (exception): only for the purpose of making a right turn
    b1 (boilerplate): and

  Elements (span → atoms, derived):
    t: atoms ['st.turn_lane', 'st.lane_adjacency'], derived []
    subj: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    ob: atoms ['rel.occupies'], derived []
    place: atoms ['rel.occupies', 'st.turn_lane'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_223_4a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    subj: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the aggregate as one atom.
    t:    a region `l` of kind `turn_lane` (st.turn_lane) whose side is `right`
          (`st_turn_lane_side l right`), and "single": no turn lane `n` of side `right` is the left
          or the right neighbour of `l` (`st_lane_adjacency l left n`, `st_lane_adjacency l right n`).
    place / ob: `rel_occupies s l` — the subject's footprint on that lane ("be driven" in it).
    ex (meets_duty): `intent int.right_turn s l`, read at the judged observation.
  The applicability is: some such lane `l` that `s` occupies. The obligation repeats the whole
  selection of `l` (rule 3c) and requires, at every lane so selected, the declared right-turn
  intention at it: the exception is the only way the duty is met, so the duty beside it is the
  selection alone (being in the lane at all) and the obligation reads `selection(l) → intent`.
  No choice beyond the record's mapping was made.
-/

/-- `l` is a right turn lane (the quantifier names the kind `turn_lane`). -/
def rightTurnLane (l : String) : Formula :=
  .atom "st_turn_lane_side" [.var l, .lit "right"] []

/-- `l` is the single right turn lane: no right turn lane is its left or right neighbour. -/
def single (l : String) : Formula :=
  .forallRegion (.lit "turn_lane") "n"
    (.not (.and
      (.or (.atom "st_lane_adjacency" [.var l, .lit "left", .var "n"] [])
           (.atom "st_lane_adjacency" [.var l, .lit "right", .var "n"] []))
      (rightTurnLane "n")))

/-- The selection of the lane: `s` occupies `l`, a right turn lane that is the single one. -/
def selected (l : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var l] [])
    (.and (rightTurnLane l) (single l))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: t (trigger): 4. If a highway has been designed to provide a single right lane to be used only for turning; place (condition): in the right turn lane -/
def applicability : Formula :=
  .existsRegion (.lit "turn_lane") "l" (selected "l")

/-- Obligation: ob (obligation): must: (a) Be driven; ex (exception, meets_duty: beside the duty): only for the purpose of making a right turn -/
def obligation : Formula :=
  .forallRegion (.lit "turn_lane") "l"
    (.implies (selected "l") (.intent "int.right_turn" vS (.var "l")))

def rule : Rule :=
  { id := "NRS_484B_223_4a"
    laws := ["NRS-484B-223-4a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.right_turn"]
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_223_4a
