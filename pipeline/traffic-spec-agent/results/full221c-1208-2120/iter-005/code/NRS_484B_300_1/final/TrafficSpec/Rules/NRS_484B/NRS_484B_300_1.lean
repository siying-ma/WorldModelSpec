/-
  NRS_484B_300_1 — NRS-484B-300-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (boilerplate): 1.
    a2 (reference): Except as otherwise provided in NRS 484B.307 [NRS-484B-307-2a, NRS-484B-307-2b, NRS-484B-307-3a, NRS-484B-307-4a, NRS-484B-307-4b, NRS-484B-307-5a, NRS-484B-307-6a, NRS-484B-307-7a, NRS-484B-307-8a, NRS-484B-307-8b, NRS-484B-307-8c, NRS-484B-307-8d, NRS-484B-307-8e, NRS-484B-307-9a, NRS-484B-307-9b, NRS-484B-307-9c, NRS-484B-307-11, NRS-484B-307-12a, NRS-484B-307-12b]
    a3 (subject): it is unlawful for any driver
    a4 (obligation): to disobey
    a6 (condition): the instructions of any official traffic-control device placed in accordance with the provisions of chapters 484A to 484E, inclusive, of NRS
    a5 (exception): unless at the time otherwise directed by a police officer.

  Elements (span → atoms, derived):
    a4: atoms ['dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    a3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a5: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []

  Compositions (span → node, as, map):
    a2: NRS_484B_307_8c as exception map {'s': 's'}
    a2: NRS_484B_307_8d as exception map {'s': 's'}
    a2: NRS_484B_307_9b as exception map {'s': 's'}

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    a2: NRS_484B_307_2a cumulative map {'s': 's'} — witnesses no_effect_1_complied, no_effect_1_broken
    a2: NRS_484B_307_2b disjoint map {'s': 's'} — witnesses no_effect_2_target, no_effect_2_node
    a2: NRS_484B_307_3a cumulative map {'s': 's'} — witnesses no_effect_3_complied, no_effect_3_broken
    a2: NRS_484B_307_4a_o1 cumulative map {'s': 's'} — witnesses no_effect_4_complied, no_effect_4_broken
    a2: NRS_484B_307_4a_o2 cumulative map {'s': 's'} — witnesses no_effect_5_complied, no_effect_5_broken
    a2: NRS_484B_307_4b disjoint map {'s': 's'} — witnesses no_effect_6_target, no_effect_6_node
    a2: NRS_484B_307_5a_o1 cumulative map {'s': 's'} — witnesses no_effect_7_complied, no_effect_7_broken
    a2: NRS_484B_307_5a_o2 cumulative map {'s': 's'} — witnesses no_effect_8_complied, no_effect_8_broken
    a2: NRS_484B_307_6a cumulative map {'s': 's'} — witnesses no_effect_9_complied, no_effect_9_broken
    a2: NRS_484B_307_7a_o1 cumulative map {'s': 's'} — witnesses no_effect_10_complied, no_effect_10_broken
    a2: NRS_484B_307_7a_o2 cumulative map {'s': 's'} — witnesses no_effect_11_complied, no_effect_11_broken
    a2: NRS_484B_307_8a_o1 cumulative map {'s': 's'} — witnesses no_effect_12_complied, no_effect_12_broken
    a2: NRS_484B_307_8a_o2 cumulative map {'s': 's'} — witnesses no_effect_13_complied, no_effect_13_broken
    a2: NRS_484B_307_8b disjoint map {'s': 's'} — witnesses no_effect_14_target, no_effect_14_node
    a2: NRS_484B_307_8e cumulative map {'s': 's'} — witnesses no_effect_15_complied, no_effect_15_broken
    a2: NRS_484B_307_9a_o1 cumulative map {'s': 's'} — witnesses no_effect_16_complied, no_effect_16_broken
    a2: NRS_484B_307_9a_o2 cumulative map {'s': 's'} — witnesses no_effect_17_complied, no_effect_17_broken
    a2: NRS_484B_307_9c disjoint map {'s': 's'} — witnesses no_effect_18_target, no_effect_18_node
    a2: NRS_484B_307_12a cumulative map {'s': 's'} — witnesses no_effect_19_complied, no_effect_19_broken
    a2: NRS_484B_307_12b cumulative map {'s': 's'} — witnesses no_effect_20_complied, no_effect_20_broken

  How each span is written:
    a3 (subject): the binder `s` carries the admitted aggregate DEF-NRS-484A-320::vehicle
      (`ru_aggregate s "DEF-NRS-484A-320::vehicle"`); "driver" is the record's observable reading
      (the vehicle's controlled motion), so no role atom appears.
    a4 + a6 (obligation, condition): the rule-set operator of the record,
      `lawful (purpose deviceInstruction) s`: s complies at the judged observation with every rule
      of the run that declares the device-instruction purpose and is engaged for it. The official
      status of a device ("placed in accordance with ...") is the record's status reading: presumed
      from its presence, as the composed rules read it. The a4 atoms (dev.governs, rel.occupies,
      st.travel_region) say how an instruction reaches s: the instruction rules read them
      themselves; in this rule they are read in a5's selection, the same relation.
    a5 (exception, lifts_duty): negated in the applicability: some travel region r
      (`existsRegion travel_region`) that s's footprint overlaps (`rel_occupies s r`) is governed
      (`dev_governs d r`) by a human direction d (`existsDevice human_direction`) whose role is
      `police_officer` (`dev_human_direction_role`); any indication, as the record reads
      "otherwise directed". The exception speaks of the road user, not of a region the obligation
      selects, so it stays in the applicability alone.
    a2 (reference, exceptions): the three compositions `as: exception` with a case are
      `.not (.ruleCase id case [("s","s")])` in the applicability; the no_effect entries make no
      call and are evaluated beside this rule by their witnesses.

  No choice beyond the record was needed: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_300_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The admitted aggregate the subject span names. -/
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit aggVehicle] []

/-- a5: a police officer's direction governs a travel region s's footprint overlaps, at the judged
    observation; any indication. -/
def officerDirects : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
          (.atom "dev_governs" [.var "d", .var "r"] []))))

/-- Applicability: a5 (exception, lifts_duty: negated); a2 (the composed cases, negated). -/
def applicability : Formula :=
  .and (.not officerDirects)
    (.and (.not (.ruleCase "NRS_484B_307_8c" "turn_on_red_after_stop" [("s", "s")]))
      (.and (.not (.ruleCase "NRS_484B_307_8d" "proceed_on_unchanging_red" [("s", "s")]))
        (.not (.ruleCase "NRS_484B_307_9b" "proceed_on_unchanging_red_arrow" [("s", "s")]))))

/-- Obligation: a4 + a6: s does not disobey the instructions of any official traffic-control
    device — it complies with every device-instruction rule of the run engaged for it. -/
def obligation : Formula := .lawful (.purpose .deviceInstruction) "s"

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
