/-
  NRS_484B_300_1 — NRS-484B-300-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (boilerplate): 1.
    t2 (reference): Except as otherwise provided in NRS 484B.307 [NRS-484B-307-2a, NRS-484B-307-2b, NRS-484B-307-3a, NRS-484B-307-4a, NRS-484B-307-4b, NRS-484B-307-5a, NRS-484B-307-6a, NRS-484B-307-7a, NRS-484B-307-8a, NRS-484B-307-8b, NRS-484B-307-8c, NRS-484B-307-8d, NRS-484B-307-8e, NRS-484B-307-9a, NRS-484B-307-9b, NRS-484B-307-9c, NRS-484B-307-11, NRS-484B-307-12a, NRS-484B-307-12b]
    t3 (subject): it is unlawful for any driver
    t4 (obligation): to disobey the instructions of any official traffic-control device
    t5 (condition): placed in accordance with the provisions of chapters 484A to 484E, inclusive, of NRS
    t6 (exception): unless at the time otherwise directed by a police officer

  Elements (span → atoms, derived):
    t3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    t4: atoms ['dev.governs', 'dev.lane_control_signal', 'dev.railway_signal_or_gate', 'dev.regulatory_sign', 'dev.speed_limit_sign', 'dev.stop_sign', 'dev.temporary_traffic_control', 'dev.traffic_signal', 'dev.yield_sign', 'dev.zone_sign', 'rel.occupies', 'st.travel_region'], derived []

  Compositions (span → node, as, map):
    t2: NRS_484B_307_8c as exception map {'s': 's'}
    t2: NRS_484B_307_8d as exception map {'s': 's'}
    t2: NRS_484B_307_9b as exception map {'s': 's'}
    t2: NRS_484B_307_12a as compliance map {'s': 's'}

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    t2: NRS_484B_307_2a cumulative map {'s': 's'} — witnesses no_effect_1_complied, no_effect_1_broken
    t2: NRS_484B_307_2b disjoint map {'s': 's'} — witnesses no_effect_2_target, no_effect_2_node
    t2: NRS_484B_307_3a cumulative map {'s': 's'} — witnesses no_effect_3_complied, no_effect_3_broken
    t2: NRS_484B_307_4a_o1 cumulative map {'s': 's'} — witnesses no_effect_4_complied, no_effect_4_broken
    t2: NRS_484B_307_4a_o2 cumulative map {'s': 's'} — witnesses no_effect_5_complied, no_effect_5_broken
    t2: NRS_484B_307_4b disjoint map {'s': 's'} — witnesses no_effect_6_target, no_effect_6_node
    t2: NRS_484B_307_5a_o1 cumulative map {'s': 's'} — witnesses no_effect_7_complied, no_effect_7_broken
    t2: NRS_484B_307_5a_o2 cumulative map {'s': 's'} — witnesses no_effect_8_complied, no_effect_8_broken
    t2: NRS_484B_307_6a cumulative map {'s': 's'} — witnesses no_effect_9_complied, no_effect_9_broken
    t2: NRS_484B_307_7a_o1 cumulative map {'s': 's'} — witnesses no_effect_10_complied, no_effect_10_broken
    t2: NRS_484B_307_7a_o2 cumulative map {'s': 's'} — witnesses no_effect_11_complied, no_effect_11_broken
    t2: NRS_484B_307_7a_o3 cumulative map {'s': 's'} — witnesses no_effect_12_complied, no_effect_12_broken
    t2: NRS_484B_307_8a_o1 cumulative map {'s': 's'} — witnesses no_effect_13_complied, no_effect_13_broken
    t2: NRS_484B_307_8a_o2 cumulative map {'s': 's'} — witnesses no_effect_14_complied, no_effect_14_broken
    t2: NRS_484B_307_8b disjoint map {'s': 's'} — witnesses no_effect_15_target, no_effect_15_node
    t2: NRS_484B_307_8e cumulative map {'s': 's'} — witnesses no_effect_16_complied, no_effect_16_broken
    t2: NRS_484B_307_9a_o1 cumulative map {'s': 's'} — witnesses no_effect_17_complied, no_effect_17_broken
    t2: NRS_484B_307_9a_o2 cumulative map {'s': 's'} — witnesses no_effect_18_complied, no_effect_18_broken
    t2: NRS_484B_307_9c disjoint map {'s': 's'} — witnesses no_effect_19_target, no_effect_19_node
    t2: NRS_484B_307_12b cumulative map {'s': 's'} — witnesses no_effect_20_complied, no_effect_20_broken

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_300_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-
  HOW EACH SPAN IS WRITTEN
    t3 (subject): the class of `s` is `ru_aggregate s DEF-NRS-484A-320::vehicle`, the vehicle whose
       controlled motion is judged (the record's agency reading).
    t6 (exception, lifts_duty): in the applicability, negated: some device of kind `human_direction`
       whose role is `police_officer` governs (`dev_governs`) a travel region (`travel_region`
       quantifier) that `s` occupies (`rel_occupies`). The direction itself is the device's presence
       with that role; no indication is singled out (the record reads none).
    t2 (reference, exceptions): `.not (.ruleCase …)` for NRS_484B_307_8c `turn_on_red`,
       NRS_484B_307_8d `proceed_after_two_cycles` and NRS_484B_307_9b `proceed_after_two_cycles`, in
       the applicability, each mapping s ↦ s.
    t4 (obligation): one existential per device kind the element claims (traffic_signal,
       lane_control_signal, stop_sign, yield_sign, regulatory_sign, speed_limit_sign, zone_sign,
       railway_signal_or_gate, temporary_traffic_control), each governing a travel region `s`
       occupies; where any holds, the instructions are read through t5, and where none holds the duty
       is met (`implies`).
    t5 (condition, rule set): `lawful (purpose deviceInstruction) "s"`: `s` complies with every rule
       of the library that states a device instruction.
    t2 (reference, compliance): `.rule "NRS_484B_307_12a" [(s, s)]`, conjoined with the lawful read
       under the same device guard, as the record places it (a permission: never violated).
  No choice was left open beyond these; no narrowing is declared.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- A device `d` (already bound) governs a travel region `s` occupies. -/
def governsOccupied (d : String) (r : String) : Formula :=
  .existsRegion (.lit "travel_region") r
    (.and (.atom "dev_governs" [.var d, .var r] []) (.atom "rel_occupies" [vS, .var r] []))

/-- t6: a police officer directing traffic at a travel region `s` occupies. -/
def officerDirects : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
          (governsOccupied "h" "rh"))

/-- Applicability: t5 (condition): placed in accordance with the provisions of chapters 484A to 484E, inclusive, of NRS; t6 (exception, lifts_duty: negated): unless at the time otherwise directed by a police officer -/
def applicability : Formula :=
  .and (.not officerDirects)
    (.and (.not (.ruleCase "NRS_484B_307_8c" "turn_on_red" [("s", "s")]))
      (.and (.not (.ruleCase "NRS_484B_307_8d" "proceed_after_two_cycles" [("s", "s")]))
            (.not (.ruleCase "NRS_484B_307_9b" "proceed_after_two_cycles" [("s", "s")]))))

/-- A device of kind `k` governs a travel region `s` occupies. -/
def deviceOfKind (k : String) : Formula :=
  .existsDevice (.lit k) "d" (governsOccupied "d" "r")

/-- t4: some official traffic-control device of the kinds the span names governs `s`. -/
def deviceGoverns : Formula :=
  .or (deviceOfKind "traffic_signal")
  (.or (deviceOfKind "lane_control_signal")
  (.or (deviceOfKind "stop_sign")
  (.or (deviceOfKind "yield_sign")
  (.or (deviceOfKind "regulatory_sign")
  (.or (deviceOfKind "speed_limit_sign")
  (.or (deviceOfKind "zone_sign")
  (.or (deviceOfKind "railway_signal_or_gate")
       (deviceOfKind "temporary_traffic_control"))))))))

/-- Obligation: t4 (obligation): to disobey the instructions of any official traffic-control device -/
def obligation : Formula :=
  .implies deviceGoverns
    (.and (.lawful (.purpose .deviceInstruction) "s")
          (.rule "NRS_484B_307_12a" [("s", "s")]))

def rule : Rule :=
  { id := "NRS_484B_300_1"
    laws := ["NRS-484B-300-1"]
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

end TrafficSpec.Rules.NRS_484B_300_1
