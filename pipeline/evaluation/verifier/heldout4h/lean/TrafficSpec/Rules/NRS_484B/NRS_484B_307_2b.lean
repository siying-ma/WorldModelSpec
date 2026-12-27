/-
  NRS_484B_307_2b — NRS-484B-307-2b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c0 (condition): 2. When the signal is circular green alone:
    s1 (subject): (b) Pedestrians
    c1 (condition): facing such a signal
    p1 (permission): may proceed across the highway
    c2 (condition): within any marked or unmarked crosswalk,
    e1 (exception): unless directed otherwise by another device
    r1 (reference): as provided in NRS 484B.283 [NRS-484B-283-1d1, NRS-484B-283-1d2, NRS-484B-283-1d3, NRS-484B-283-1d4].

  Elements (span → atoms, derived):
    c0: atoms ['dev.traffic_signal'], derived []
    s1: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    c1: atoms ['dev.governs_crossing', 'dev.traffic_signal', 'st.crosswalk'], derived []
    p1: atoms ['rel.occupies', 'st.highway', 'st.on_way'], derived []
    c2: atoms ['rel.occupies', 'st.crosswalk'], derived []
    e1: atoms ['dev.pedestrian_signal', 'dev.governs_crossing', 'st.crosswalk'], derived []

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    r1: NRS_484B_283_1d1 cumulative map {'p': 's'} — witnesses no_effect_1_complied, no_effect_1_broken
    r1: NRS_484B_283_1d2 cumulative map {'s': 's'} — witnesses no_effect_2_complied, no_effect_2_broken
    r1: NRS_484B_283_1d3_o1 cumulative map {'s': 's'} — witnesses no_effect_3_complied, no_effect_3_broken
    r1: NRS_484B_283_1d3_o2 cumulative map {'s': 's'} — witnesses no_effect_4_complied, no_effect_4_broken
    r1: NRS_484B_283_1d4_o1 cumulative map {'s': 's'} — witnesses no_effect_5_complied, no_effect_5_broken
    r1: NRS_484B_283_1d4_o2 cumulative map {'s': 's'} — witnesses no_effect_6_complied, no_effect_6_broken

  How each span is written:
    s1: ru_aggregate(s, "DEF-NRS-484A-165::pedestrian") as the class of s.
    c2 + p1: some crosswalk k (existsRegion "crosswalk", either marking: st_crosswalk_marked not
        read) with rel_occupies(s, k), lying on some highway h (existsRegion "highway",
        st_on_way(k, h)).
    c0 + c1: some traffic signal head g (existsDevice "traffic_signal") with
        dev_governs_crossing(g, k) that shows circular_green and none of the other states of
        dev.traffic_signal's state set (every other circular, flashing, dark, unknown and arrow state).
    e1 (lifts_duty, negated in the applicability, inside k's quantifier since it speaks of the
        selected crosswalk): no pedestrian signal head q with dev_governs_crossing(q, k) shows
        dont_walk_flashing without its countdown, or dont_walk_steady.
    Obligation: tt (permission). Case proceed_across_in_crosswalk (permits): shown is s within a
        crosswalk lying on a highway (p1 + c2); `when` is tt, the case's situation being the
        applicability itself.
  No choice beyond the record's was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_2b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

def vK : Arg := .var "k"
def vH : Arg := .var "h"
def vG : Arg := .var "g"
def vQ : Arg := .var "q"

/-- Disjunction of a list (`ff` for the empty list). -/
def orList : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: ψs => .or φ (orList ψs)

/-- Class of `s` (s1): ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- Every state of a traffic signal head other than circular_green (dev.traffic_signal's state set). -/
def otherIndications : List String :=
  ["circular_yellow", "circular_red", "flashing_red", "flashing_yellow", "dark", "unknown"] ++
  (["green_arrow", "yellow_arrow", "red_arrow", "flashing_yellow_arrow"].flatMap fun a =>
    ["left", "right", "straight", "u_turn"].map fun d => a ++ "(" ++ d ++ ")")

/-- c0: head `g` displays circular_green and no other state. -/
def greenAlone : Formula :=
  .and (.atom "dev_traffic_signal_shows" [vG, .lit "circular_green"] [])
    (.not (orList (otherIndications.map fun i => .atom "dev_traffic_signal_shows" [vG, .lit i] [])))

/-- c0 + c1: some traffic signal head directing crossing on crosswalk `k` shows circular green alone. -/
def facingGreen : Formula :=
  .existsDevice (.lit "traffic_signal") "g"
    (.and (.atom "dev_governs_crossing" [vG, vK] []) greenAlone)

/-- e1: some pedestrian signal head directing crossing on `k` directs otherwise: dont_walk_flashing
    without its countdown, or dont_walk_steady. -/
def directedOtherwise : Formula :=
  .existsDevice (.lit "pedestrian_signal") "q"
    (.and (.atom "dev_governs_crossing" [vQ, vK] [])
      (.or (.and (.atom "dev_pedestrian_signal_state" [vQ, .lit "dont_walk_flashing"] [])
                 (.not (.atom "dev_pedestrian_signal_countdown" [vQ] [])))
           (.atom "dev_pedestrian_signal_state" [vQ, .lit "dont_walk_steady"] [])))

/-- p1 + c2: `s`'s footprint overlaps crosswalk `k` (either marking), and `k` lies on a highway. -/
def inCrosswalkOnHighway (body : Formula) : Formula :=
  .existsRegion (.lit "crosswalk") "k"
    (.and (.atom "rel_occupies" [vS, vK] [])
      (.and (.existsRegion (.lit "highway") "h" (.atom "st_on_way" [vK, vH] [])) body))

/-- Applicability: c0 (condition): 2. When the signal is circular green alone:; c1 (condition): facing such a signal; c2 (condition): within any marked or unmarked crosswalk,; e1 (exception, lifts_duty: negated): unless directed otherwise by another device -/
def applicability : Formula :=
  inCrosswalkOnHighway (.and facingGreen (.not directedOtherwise))

/-- Obligation: (no obligation span) — a permission. -/
def obligation : Formula := .tt

/-- p1: the permitted act, s proceeding within a crosswalk lying on a highway. -/
def shownProceed : Formula := inCrosswalkOnHighway .tt

def rule : Rule :=
  { id := "NRS_484B_307_2b"
    laws := ["NRS-484B-307-2b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "proceed_across_in_crosswalk", kind := .permits, shown := shownProceed, when := .tt } ]
    permission := true
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_307_2b
