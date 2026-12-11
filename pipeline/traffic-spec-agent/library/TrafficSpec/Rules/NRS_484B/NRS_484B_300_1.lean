/-
  NRS_484B_300_1 — NRS-484B-300-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    l1 (reference): 1. Except as otherwise provided in NRS 484B.307 [NRS-484B-307-2a, NRS-484B-307-2b, NRS-484B-307-3a, NRS-484B-307-4a, NRS-484B-307-4b, NRS-484B-307-5a, NRS-484B-307-6a, NRS-484B-307-7a, NRS-484B-307-8a, NRS-484B-307-8b, NRS-484B-307-8c, NRS-484B-307-8d, NRS-484B-307-8e, NRS-484B-307-9a, NRS-484B-307-9b, NRS-484B-307-9c, NRS-484B-307-11, NRS-484B-307-12a, NRS-484B-307-12b]
    l2 (subject): it is unlawful for any driver
    l3 (obligation): to disobey the instructions
    l5 (condition): of any official traffic-control device
    l6 (condition): placed in accordance with the provisions of chapters 484A to 484E, inclusive, of NRS
    l4 (exception): unless at the time otherwise directed by a police officer

  Elements (span → atoms, derived):
    l2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    l3: atoms ['dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    l6: atoms ['dev.governs', 'dev.traffic_signal', 'dev.regulatory_sign', 'dev.pedestrian_signal'], derived []
    l4: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []

  Compositions (span → node, as, map):
    l1: NRS_484B_307_8d as exception map {'s': 's'}
    l1: NRS_484B_307_9b as exception map {'s': 's'}
    l1: NRS_484B_307_12a as exception map {'s': 's'}

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    l1: NRS_484B_307_2a cumulative map {'s': 's'} — witnesses no_effect_1_complied, no_effect_1_broken
    l1: NRS_484B_307_2b disjoint map {'s': 's'} — witnesses no_effect_2_target, no_effect_2_node
    l1: NRS_484B_307_3a cumulative map {'s': 's'} — witnesses no_effect_3_complied, no_effect_3_broken
    l1: NRS_484B_307_4a_o1 cumulative map {'s': 's'} — witnesses no_effect_4_complied, no_effect_4_broken
    l1: NRS_484B_307_4a_o2 cumulative map {'s': 's'} — witnesses no_effect_5_complied, no_effect_5_broken
    l1: NRS_484B_307_4b disjoint map {'s': 's'} — witnesses no_effect_6_target, no_effect_6_node
    l1: NRS_484B_307_5a_o1 cumulative map {'s': 's'} — witnesses no_effect_7_complied, no_effect_7_broken
    l1: NRS_484B_307_5a_o2 cumulative map {'s': 's'} — witnesses no_effect_8_complied, no_effect_8_broken
    l1: NRS_484B_307_6a cumulative map {'s': 's'} — witnesses no_effect_9_complied, no_effect_9_broken
    l1: NRS_484B_307_7a_o1 cumulative map {'s': 's'} — witnesses no_effect_10_complied, no_effect_10_broken
    l1: NRS_484B_307_7a_o2 cumulative map {'s': 's'} — witnesses no_effect_11_complied, no_effect_11_broken
    l1: NRS_484B_307_7a_o3 cumulative map {'s': 's'} — witnesses no_effect_12_complied, no_effect_12_broken
    l1: NRS_484B_307_8a_o1 cumulative map {'s': 's'} — witnesses no_effect_13_complied, no_effect_13_broken
    l1: NRS_484B_307_8a_o2 cumulative map {'s': 's'} — witnesses no_effect_14_complied, no_effect_14_broken
    l1: NRS_484B_307_8b disjoint map {'s': 's'} — witnesses no_effect_15_target, no_effect_15_node
    l1: NRS_484B_307_8c cumulative map {'s': 's'} — witnesses no_effect_16_complied, no_effect_16_broken
    l1: NRS_484B_307_8e cumulative map {'s': 's'} — witnesses no_effect_17_complied, no_effect_17_broken
    l1: NRS_484B_307_9a_o1 cumulative map {'s': 's'} — witnesses no_effect_18_complied, no_effect_18_broken
    l1: NRS_484B_307_9a_o2 cumulative map {'s': 's'} — witnesses no_effect_19_complied, no_effect_19_broken
    l1: NRS_484B_307_9c disjoint map {'s': 's'} — witnesses no_effect_20_target, no_effect_20_node
    l1: NRS_484B_307_12b cumulative map {'s': 's'} — witnesses no_effect_21_complied, no_effect_21_broken

  How each span is written:
    l2  the binder class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the record's observable
        reading of "driver": the vehicle driven).
    l5/l6  the official device, read (the record's observable reading of the legal status) as the
        presence of a traffic signal head, a pedestrian signal head or a regulatory sign governing
        (`dev_governs`) a travel region (`st.travel_region`, the region quantifier's kind) that `s`'s
        footprint overlaps (`rel_occupies`): `officialDevice`, conjoined into the applicability as the
        harness places the condition spans. The three device kinds are the three disjuncts.
    l4  lifts_duty: a device of kind human_direction whose role is police_officer governing a travel
        region `s` occupies; negated in the applicability. The role is read as stated, never another.
    l1  the three exception compositions, each `.not (.ruleCase id case {s ↦ s})` in the
        applicability. The no_effect entries make no call.
    l3  the obligation: `lawful (purpose device_instruction) s` — `s` complies with every rule of the
        run declaring the device-instruction purpose that is engaged for it (the record's rule set).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_300_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

def mapS : List (String × String) := [("s", "s")]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Device `d` governs a travel region `r` that `s`'s footprint overlaps (dev.governs, rel.occupies,
    st.travel_region). -/
def governsOccupied (d r : String) : Formula :=
  .existsRegion (.lit "travel_region") r
    (.and (.atom "dev_governs" [.var d, .var r] []) (.atom "rel_occupies" [vS, .var r] []))

/-- l5/l6: an official traffic-control device placed in accordance with the chapters, read through
    its presence as a traffic signal head, a pedestrian signal head or a regulatory sign governing a
    travel region `s` occupies. -/
def officialDevice : Formula :=
  .or (.existsDevice (.lit "traffic_signal") "g" (governsOccupied "g" "r"))
    (.or (.existsDevice (.lit "pedestrian_signal") "p" (governsOccupied "p" "r"))
         (.existsDevice (.lit "regulatory_sign") "n" (governsOccupied "n" "r")))

/-- l4: a police officer directing traffic over a travel region `s` occupies, at the time. -/
def policeDirects : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
          (governsOccupied "h" "q"))

/-- Applicability: l5 (condition): of any official traffic-control device; l6 (condition): placed in accordance with the provisions of chapters 484A to 484E, inclusive, of NRS; l4 (exception, lifts_duty: negated): unless at the time otherwise directed by a police officer -/
def applicability : Formula :=
  .and officialDevice
    (.and (.not policeDirects)
      (.and (.not (.ruleCase "NRS_484B_307_8d" "proceed_after_two_cycles" mapS))
        (.and (.not (.ruleCase "NRS_484B_307_9b" "proceed_after_two_cycles" mapS))
              (.not (.ruleCase "NRS_484B_307_12a" "drive_in_green_arrow_lane" mapS)))))

/-- Obligation: l3 (obligation): to disobey the instructions — s complies with every rule declaring
    the device-instruction purpose engaged for it. -/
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
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_300_1
