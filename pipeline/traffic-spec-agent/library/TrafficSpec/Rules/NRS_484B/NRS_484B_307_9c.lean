/-
  NRS_484B_307_9c — NRS-484B-307-9c

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (trigger): 9. Where the signal is a steady red with a green turn arrow:
    c2 (subject): (c) Pedestrians
    c3 (condition): facing such a signal
    c4 (obligation): shall not enter the highway,
    c5 (exception): unless permitted to proceed by another device
    c6 (reference): as provided in NRS 484B.283 [NRS-484B-283-1d1, NRS-484B-283-1d2, NRS-484B-283-1d3, NRS-484B-283-1d4].

  Elements (span → atoms, derived):
    c1: atoms ['dev.traffic_signal'], derived []
    c2: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    c3: atoms ['dev.governs_crossing', 'dev.traffic_signal', 'st.crosswalk'], derived []
    c4: atoms ['rel.occupies', 'st.crosswalk'], derived ['drv.position.enters_region']
    c5: atoms ['dev.pedestrian_signal', 'dev.governs_crossing', 'st.crosswalk'], derived []

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    c6: NRS_484B_283_1d1 disjoint map {'p': 's'} — witnesses no_effect_1_target, no_effect_1_node
    c6: NRS_484B_283_1d2 cumulative map {'s': 's'} — witnesses no_effect_2_complied, no_effect_2_broken
    c6: NRS_484B_283_1d3_o1 cumulative map {'s': 's'} — witnesses no_effect_3_complied, no_effect_3_broken
    c6: NRS_484B_283_1d3_o2 cumulative map {'s': 's'} — witnesses no_effect_4_complied, no_effect_4_broken
    c6: NRS_484B_283_1d4_o1 cumulative map {'s': 's'} — witnesses no_effect_5_complied, no_effect_5_broken
    c6: NRS_484B_283_1d4_o2 cumulative map {'s': 's'} — witnesses no_effect_6_complied, no_effect_6_broken

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_9c

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    c2: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
    c1 + c3: some traffic signal head `h` (a `traffic_signal` device quantifier) directs crosswalk `w`
        (`dev_governs_crossing h w`) and shows `circular_red` together with `green_arrow(left)`,
        `green_arrow(right)` or `green_arrow(u_turn)` (`dev_traffic_signal_shows`); a straight
        arrow is no turn arrow (the element's reading).
    c5 (lifts_duty): some pedestrian signal head `d` directing `w` (`dev_governs_crossing d w`)
        shows `walk`, or `dont_walk_flashing` with its countdown (`dev_pedestrian_signal_state`,
        `dev_pedestrian_signal_countdown`). It speaks of the selected crosswalk, so it is part of
        the selection: negated for `w` in the applicability, and again for each `w` in the
        obligation.
    Applicability: some crosswalk `w` that `s` overlaps (`rel_occupies s w`) is so selected.
    c4: for every crosswalk `w` the applicability's whole selection picks (re-bound: `s` overlaps
        `w`, a head directing `w` shows red with a green turn arrow, no pedestrian head directing
        `w` permits proceeding), `s` does not enter `w` (`drv_position_enters_region s w` false).
        The reading of "enter the highway" as entering that crosswalk is the record's narrowing.
  No choice beyond the record's was made.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- c1 + c3: a traffic signal head directing crosswalk `w` shows a steady red with a green turn arrow. -/
def facing (w : String) : Formula :=
  .existsDevice (.lit "traffic_signal") "h"
    (.and (.atom "dev_governs_crossing" [.var "h", .var w] [])
      (.and (.atom "dev_traffic_signal_shows" [.var "h", .lit "circular_red"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var "h", .lit "green_arrow(left)"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var "h", .lit "green_arrow(right)"] [])
               (.atom "dev_traffic_signal_shows" [.var "h", .lit "green_arrow(u_turn)"] [])))))

/-- c5: a pedestrian signal head directing crosswalk `w` permits proceeding: walk, or
    dont_walk_flashing with its countdown. -/
def permitted (w : String) : Formula :=
  .existsDevice (.lit "pedestrian_signal") "d"
    (.and (.atom "dev_governs_crossing" [.var "d", .var w] [])
      (.or (.atom "dev_pedestrian_signal_state" [.var "d", .lit "walk"] [])
        (.and (.atom "dev_pedestrian_signal_state" [.var "d", .lit "dont_walk_flashing"] [])
              (.atom "dev_pedestrian_signal_countdown" [.var "d"] []))))

/-- The whole selection of crosswalk `w`: `s` overlaps it, it is faced, and it is not permitted. -/
def selected (w : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var w] [])
    (.and (facing w) (.not (permitted w)))

/-- Applicability: c1 (trigger): 9. Where the signal is a steady red with a green turn arrow:; c3 (condition): facing such a signal; c5 (exception, lifts_duty: negated): unless permitted to proceed by another device -/
def applicability : Formula :=
  .existsRegion (.lit "crosswalk") "w" (selected "w")

/-- Obligation: c4 (obligation): shall not enter the highway, -/
def obligation : Formula :=
  .forallRegion (.lit "crosswalk") "w"
    (.implies (selected "w")
      (.not (.derived "drv_position_enters_region" [vS, .var "w"] [])))

def rule : Rule :=
  { id := "NRS_484B_307_9c"
    laws := ["NRS-484B-307-9c"]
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

end TrafficSpec.Rules.NRS_484B_307_9c
