/-
  NRS_484B_307_4b — NRS-484B-307-4b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): 4. Where the signal is a green turn arrow alone:
    t2 (subject): (b) Pedestrians
    t3 (condition): facing such a signal
    t4 (obligation): shall not enter the highway
    t5 (exception): until permitted to proceed by another device
    t6 (reference): as provided in NRS 484B.283 [NRS-484B-283-1d1, NRS-484B-283-1d2, NRS-484B-283-1d3, NRS-484B-283-1d4].

  Elements (span → atoms, derived):
    t1: atoms ['dev.traffic_signal'], derived []
    t2: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    t3: atoms ['dev.governs_crossing', 'dev.traffic_signal', 'st.crosswalk'], derived []
    t4: atoms ['rel.occupies', 'st.crosswalk'], derived ['drv.position.enters_region']
    t5: atoms ['dev.pedestrian_signal', 'dev.governs_crossing', 'st.crosswalk'], derived []

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    t6: NRS_484B_283_1d1 disjoint map {'p': 's'} — witnesses no_effect_1_target, no_effect_1_node
    t6: NRS_484B_283_1d2 cumulative map {'s': 's'} — witnesses no_effect_2_complied, no_effect_2_broken
    t6: NRS_484B_283_1d3_o1 cumulative map {'s': 's'} — witnesses no_effect_3_complied, no_effect_3_broken
    t6: NRS_484B_283_1d3_o2 cumulative map {'s': 's'} — witnesses no_effect_4_complied, no_effect_4_broken
    t6: NRS_484B_283_1d4_o1 cumulative map {'s': 's'} — witnesses no_effect_5_complied, no_effect_5_broken
    t6: NRS_484B_283_1d4_o2 cumulative map {'s': 's'} — witnesses no_effect_6_complied, no_effect_6_broken

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_4b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    t2: the class of `s` is `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
    t1: "a green turn arrow alone" is a traffic signal head `h` (quantifier over kind
        `traffic_signal`, dev.traffic_signal) that shows `green_arrow(d)` for one turn direction
        d ∈ {left, right, u_turn} and shows no other indication of the enumeration (every other
        spelling of `dev_traffic_signal_shows`, the other arrows included, negated). Straight is no
        turn arrow, so `green_arrow(straight)` alone does not trigger.
    t3: "facing such a signal" is `dev_governs_crossing h w` for a crosswalk `w` (quantifier over
        kind `crosswalk`, st.crosswalk) whose footprint the pedestrian overlaps
        (`rel_occupies s w`); no position or heading is read.
    t5: (lifts_duty, negated, per crosswalk) no pedestrian signal head `p` (kind
        `pedestrian_signal`, dev.pedestrian_signal) directing `w` (`dev_governs_crossing p w`) shows
        `walk`, or `dont_walk_flashing` with its countdown (`dev_pedestrian_signal_countdown`). It
        speaks of the selected crosswalk, so it is part of the selection (rule 3c).
    t4: the obligation re-binds the whole selection of `w` (occupancy, facing head showing a turn
        arrow alone, no permitting pedestrian head) for every crosswalk, and requires
        `drv_position_enters_region s w` false there. The record's narrowing on t4 (the highway read
        as the crosswalk the facing head directs) is the plan's and is not restated.
  No choice beyond the record's was made.
-/

/-- The turn directions of a green turn arrow (straight is no turn). -/
def turnDirs : List String := ["left", "right", "u_turn"]

/-- Every indication spelling of `dev.traffic_signal`'s state enumeration. -/
def allIndications : List String :=
  [ "circular_green", "circular_yellow", "circular_red", "flashing_red", "flashing_yellow",
    "dark", "unknown",
    "green_arrow(left)", "green_arrow(right)", "green_arrow(straight)", "green_arrow(u_turn)",
    "yellow_arrow(left)", "yellow_arrow(right)", "yellow_arrow(straight)", "yellow_arrow(u_turn)",
    "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)",
    "flashing_yellow_arrow(left)", "flashing_yellow_arrow(right)",
    "flashing_yellow_arrow(straight)", "flashing_yellow_arrow(u_turn)" ]

/-- Conjunction of a non-empty list. -/
def andAll : List Formula → Formula
  | [] => .tt
  | [f] => f
  | f :: r => .and f (andAll r)

/-- Disjunction of a non-empty list. -/
def orAll : List Formula → Formula
  | [] => .ff
  | [f] => f
  | f :: r => .or f (orAll r)

/-- Head `h` shows indication `i`. -/
def shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [.var "h", .lit i] []

/-- t1: head `h` shows `green_arrow(d)` for a turn direction d and no other indication. -/
def turnArrowAlone : Formula :=
  orAll (turnDirs.map fun d =>
    let own := "green_arrow(" ++ d ++ ")"
    andAll (shows own :: ((allIndications.filter (· != own)).map fun i => .not (shows i))))

/-- t1 + t3: some traffic signal head directing crosswalk `w` shows a green turn arrow alone. -/
def facingTurnArrowAlone : Formula :=
  .existsDevice (.lit "traffic_signal") "h"
    (.and (.atom "dev_governs_crossing" [.var "h", .var "w"] []) turnArrowAlone)

/-- t5: some pedestrian signal head directing `w` permits proceeding: walk, or dont_walk_flashing
    with its countdown displayed. -/
def permittedByPedHead : Formula :=
  .existsDevice (.lit "pedestrian_signal") "p"
    (.and (.atom "dev_governs_crossing" [.var "p", .var "w"] [])
      (.or (.atom "dev_pedestrian_signal_state" [.var "p", .lit "walk"] [])
           (.and (.atom "dev_pedestrian_signal_state" [.var "p", .lit "dont_walk_flashing"] [])
                 (.atom "dev_pedestrian_signal_countdown" [.var "p"] []))))

/-- The whole selection of crosswalk `w`: `s` overlaps it, a head directing it shows a green turn
    arrow alone, and no pedestrian head directing it permits proceeding. -/
def selected : Formula :=
  .and (.atom "rel_occupies" [vS, .var "w"] [])
    (.and facingTurnArrowAlone (.not permittedByPedHead))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- Applicability: t1 (trigger): 4. Where the signal is a green turn arrow alone:; t3 (condition): facing such a signal; t5 (exception, lifts_duty: negated): until permitted to proceed by another device -/
def applicability : Formula := .existsRegion (.lit "crosswalk") "w" selected

/-- Obligation: t4 (obligation): shall not enter the highway -/
def obligation : Formula :=
  .forallRegion (.lit "crosswalk") "w"
    (.implies selected (.not (.derived "drv_position_enters_region" [vS, .var "w"] [])))

def rule : Rule :=
  { id := "NRS_484B_307_4b"
    laws := ["NRS-484B-307-4b"]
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
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_307_4b
