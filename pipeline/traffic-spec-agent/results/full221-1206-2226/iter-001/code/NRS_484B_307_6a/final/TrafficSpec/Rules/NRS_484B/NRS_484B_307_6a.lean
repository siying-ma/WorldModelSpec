/-
  NRS_484B_307_6a — NRS-484B-307-6a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (trigger): 6. Where the signal is a steady yellow signal alone:
    c2 (subject): (a) Vehicular traffic
    c3 (condition): facing the signal
    c4 (condition): is thereby warned that the related green movement is being terminated or that a steady red indication will be exhibited immediately thereafter,
    c5 (subject): and such vehicular traffic
    c6 (obligation): must not enter the intersection
    c7 (condition): when the red signal is exhibited.

  Elements (span → atoms, derived):
    c1: atoms ['dev.traffic_signal'], derived []
    c2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c3: atoms ['dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    c4: atoms ['dev.traffic_signal'], derived []
    c5: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c6: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    c7: atoms ['dev.traffic_signal', 'dev.governs'], derived []

  How each span is written:
    c2, c5: the class of `s` is both admitted aggregates (`ru_aggregate` with each id).
    c1: "a steady yellow signal alone" is `yellowAlone h`: h shows circular_yellow and none of the
        other states of `dev.traffic_signal` (every other spelling of its state set, arrows in every
        direction, dark and unknown included).
    c3: the selection of the carrier c and the intersection x: c a `travel_region` the subject's
        footprint overlaps here or at the previous observation (`rel_occupies`, or a rise of its
        negation, which is "occupied at the previous observation and not here"), whose entrance end
        is x (`st_lane_enters c x`, x an `intersection`), governed by a `traffic_signal` head h
        (`dev_governs h c`). Facing the steady yellow alone: the subject occupied c at an observation
        of the yellow-alone run that the current red followed (inner `since`, below).
    c4, c7: h shows circular_red here, and the red run reaching here began right after an
        observation at which h showed yellow alone: `since red ψ` with ψ the yellow-alone
        observation (past `since` is `ψ ∨ (φ ∧ since')`, non-strict; yellow alone excludes red, so
        the observation where ψ holds is the one just before the red's onset). ψ is itself
        `since yellowAlone (yellowAlone ∧ occupies s c)`: within that yellow-alone run the subject
        occupied c (it faced the signal).
    c6: `drv_position_enters_region s x` is false. The obligation repeats the whole selection
        (c, x, h) and requires no entry into every x it selects (a carrier/head pair on which the
        duty arises violates it on entry, whichever other carriers the subject also occupies).

  No choice beyond the record's; no narrowing declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_6a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-- Quantifier variables: the carrier, the intersection, the signal head. -/
def vC : Arg := .var "c"
def vX : Arg := .var "x"
def vH : Arg := .var "h"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Head h displays the state (dev.traffic_signal). -/
def shows (state : String) : Formula := .atom "dev_traffic_signal_shows" [vH, .lit state] []

/-- Every state of dev.traffic_signal other than circular_yellow. -/
def otherStates : List String :=
  [ "circular_green", "circular_red", "flashing_red", "flashing_yellow", "dark", "unknown"
  , "green_arrow(left)", "green_arrow(right)", "green_arrow(straight)", "green_arrow(u_turn)"
  , "yellow_arrow(left)", "yellow_arrow(right)", "yellow_arrow(straight)", "yellow_arrow(u_turn)"
  , "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)"
  , "flashing_yellow_arrow(left)", "flashing_yellow_arrow(right)"
  , "flashing_yellow_arrow(straight)", "flashing_yellow_arrow(u_turn)" ]

/-- The disjunction of a list of formulas (false for none). -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- c1: h displays a steady yellow signal alone: circular_yellow and no other state. -/
def yellowAlone : Formula :=
  .and (shows "circular_yellow") (.not (anyOf (otherStates.map shows)))

/-- c7: h displays circular_red. -/
def red : Formula := shows "circular_red"

/-- The subject's footprint overlaps c. -/
def occC : Formula := .atom "rel_occupies" [vS, vC] []

/-- The whole selection of c, x and h (c1, c3, c4, c7). -/
def selection : Formula :=
  .and (.atom "st_lane_enters" [vC, vX] [])
  (.and (.atom "dev_governs" [vH, vC] [])
  (.and (.or occC (.rises (.not occC)))
  (.and red
        (.since red (.since yellowAlone (.and yellowAlone occC))))))

/-- The quantifiers over the selection's carrier, intersection and head. -/
def overSelection (φ : Formula) : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.existsRegion (.lit "intersection") "x"
      (.existsDevice (.lit "traffic_signal") "h" φ))

/-- Applicability: c1 (trigger): 6. Where the signal is a steady yellow signal alone:; c3 (condition): facing the signal; c4 (condition): is thereby warned that the related green movement is being terminated or that a steady red indication will be exhibited immediately thereafter,; c7 (condition): when the red signal is exhibited. -/
def applicability : Formula := overSelection selection

/-- Obligation: c6 (obligation): must not enter the intersection -/
def obligation : Formula :=
  .forallRegion (.lit "travel_region") "c"
    (.forallRegion (.lit "intersection") "x"
      (.forallDevice (.lit "traffic_signal") "h"
        (.implies selection (.not (.derived "drv_position_enters_region" [vS, vX] [])))))

def rule : Rule :=
  { id := "NRS_484B_307_6a"
    laws := ["NRS-484B-307-6a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_6a
