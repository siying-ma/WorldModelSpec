/-
  NRS_484B_307_8b — NRS-484B-307-8b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    n1 (trigger): 8. Where the signal is a steady red signal alone:
    n2 (subject): (b) Pedestrians
    n3 (condition): facing such a signal
    n4 (obligation): shall not enter the highway,
    n5 (exception): unless permitted to proceed by another device
    n6 (reference): as provided in NRS 484B.283 [NRS-484B-283-1d1, NRS-484B-283-1d2, NRS-484B-283-1d3, NRS-484B-283-1d4].

  Elements (span → atoms, derived):
    n1: atoms ['dev.traffic_signal'], derived []
    n2: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    n3: atoms ['dev.governs_crossing', 'dev.traffic_signal', 'st.crosswalk'], derived []
    n4: atoms ['rel.occupies', 'st.crosswalk'], derived ['drv.position.enters_region']
    n5: atoms ['dev.pedestrian_signal', 'dev.governs_crossing', 'st.crosswalk'], derived []

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    n6: NRS_484B_283_1d1 disjoint map {'p': 's'} — witnesses no_effect_1_target, no_effect_1_node
    n6: NRS_484B_283_1d2 cumulative map {'s': 's'} — witnesses no_effect_2_complied, no_effect_2_broken
    n6: NRS_484B_283_1d3_o1 cumulative map {'s': 's'} — witnesses no_effect_3_complied, no_effect_3_broken
    n6: NRS_484B_283_1d3_o2 cumulative map {'s': 's'} — witnesses no_effect_4_complied, no_effect_4_broken
    n6: NRS_484B_283_1d4_o1 cumulative map {'s': 's'} — witnesses no_effect_5_complied, no_effect_5_broken
    n6: NRS_484B_283_1d4_o2 cumulative map {'s': 's'} — witnesses no_effect_6_complied, no_effect_6_broken

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_8b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    n2: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`, the binder's class.
    n1: "a steady red signal alone" — the traffic signal head `h` (a device quantified over the kind
        `traffic_signal`) shows `circular_red` (dev_traffic_signal_shows) and none of the other
        indications of the enumeration (one negated disjunction over the same accessor:
        circular_green, circular_yellow, flashing_red, flashing_yellow, dark, unknown and every
        arrow of every direction).
    n3: "facing such a signal" — `h` directs the pedestrian crossing of crosswalk `w`
        (dev_governs_crossing h w), `w` a region of kind `crosswalk` the subject's footprint
        overlaps (rel_occupies s w), which anchors `w` and through it `h`.
    n5 (lifts_duty): no pedestrian signal head `p` directing `w` (dev_governs_crossing p w) shows
        `walk`, or `dont_walk_flashing` with its countdown displayed. The exception speaks of the
        selected crosswalk, so it is part of the selection (rule 3c): negated in the applicability
        inside the crosswalk quantifier, and carried again for each crosswalk in the obligation.
    n4: for every crosswalk the applicability selects (the whole selection re-bound), the subject
        does not enter it: `.not (drv_position_enters_region s w)`. The record's narrowing (entry
        read at the crosswalk the facing head directs) is the plan's and is not restated.
  No choice beyond the record was made; no narrowing is declared.
-/

def vW : Arg := .var "w"
def vH : Arg := .var "h"
def vP : Arg := .var "p"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

def shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [vH, .lit i] []

def dirs : List String := ["left", "right", "straight", "u_turn"]

/-- The indications other than circular_red. -/
def otherIndications : List String :=
  ["circular_green", "circular_yellow", "flashing_red", "flashing_yellow", "dark", "unknown"]
    ++ dirs.map (fun d => s!"green_arrow({d})")
    ++ dirs.map (fun d => s!"yellow_arrow({d})")
    ++ dirs.map (fun d => s!"red_arrow({d})")
    ++ dirs.map (fun d => s!"flashing_yellow_arrow({d})")

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- n1: `h` shows a steady red signal alone. -/
def redAlone : Formula :=
  .and (shows "circular_red") (.not (anyOf (otherIndications.map shows)))

/-- n1 + n3: some traffic signal head directing the crossing of `w` shows a steady red alone. -/
def facingRed : Formula :=
  .existsDevice (.lit "traffic_signal") "h"
    (.and (.atom "dev_governs_crossing" [vH, vW] []) redAlone)

/-- n5: a pedestrian signal head directing `w` permits proceeding: walk, or dont_walk_flashing with
    its countdown displayed. -/
def permittedByOther : Formula :=
  .existsDevice (.lit "pedestrian_signal") "p"
    (.and (.atom "dev_governs_crossing" [vP, vW] [])
      (.or (.atom "dev_pedestrian_signal_state" [vP, .lit "walk"] [])
        (.and (.atom "dev_pedestrian_signal_state" [vP, .lit "dont_walk_flashing"] [])
          (.atom "dev_pedestrian_signal_countdown" [vP] []))))

/-- The selection of a crosswalk `w`: the subject overlaps it, a head directing it shows red alone,
    and no other device directing it permits proceeding (n5 negated). -/
def selected : Formula :=
  .and (.atom "rel_occupies" [vS, vW] [])
    (.and facingRed (.not permittedByOther))

/-- Applicability: n1 (trigger): 8. Where the signal is a steady red signal alone:; n3 (condition): facing such a signal; n5 (exception, lifts_duty: negated): unless permitted to proceed by another device -/
def applicability : Formula :=
  .existsRegion (.lit "crosswalk") "w" selected

/-- Obligation: n4 (obligation): shall not enter the highway, -/
def obligation : Formula :=
  .forallRegion (.lit "crosswalk") "w"
    (.implies selected (.not (.derived "drv_position_enters_region" [vS, vW] [])))

def rule : Rule :=
  { id := "NRS_484B_307_8b"
    laws := ["NRS-484B-307-8b"]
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

end TrafficSpec.Rules.NRS_484B_307_8b
