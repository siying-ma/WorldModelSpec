/-
  NRS_484B_257_2_o1 — NRS-484B-257-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (exception): Except when traffic is being controlled by a police officer or a traffic-control signal:
    s2 (boilerplate): 2.
    s3 (subject): The driver of a vehicle
    s4 (obligation): shall stop in obedience to a stop sign or yield in compliance with a yield sign,
    s5 (reference): in compliance with the manner prescribed in subsection 1 [NRS-484B-257-1],
    s6 (trigger): prior to entering an intersection
    s7 (condition): if a stop sign or a yield sign is erected at one or more entrances thereto
    s8 (condition): although not a part of a through highway
    s9 (sibling): and shall proceed
    s10 (sibling): cautiously, yielding
    s11 (sibling): to vehicles not so obligated to stop or yield
    s12 (sibling): and which are within the intersection
    s13 (sibling): or approaching so closely as to constitute an immediate hazard
    s14 (sibling): during the time such driver is moving across or within the intersection.

  Elements (span → atoms, derived):
    s1: atoms ['dev.governs', 'dev.human_direction', 'dev.inoperative', 'dev.traffic_signal', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'st.intersection', 'st.lane_enters'], derived []
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['dev.governs', 'dev.stop_sign', 'dev.yield_sign', 'st.travel_region'], derived []
    s6: atoms ['rel.occupies', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.stop_sign', 'dev.yield_sign', 'st.lane_enters'], derived []

  Compositions (span → node, as, map):
    s5: NRS_484B_257_1_o1 as compliance map {'x': 'x'}

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    s5: NRS_484B_257_1_o2 cumulative map {'x': 'x'} — witnesses no_effect_1_complied, no_effect_1_broken

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_2_o1

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    s3: x's class is `ru_aggregate x DEF-NRS-484A-320::vehicle`.
    s6: "prior to entering an intersection": x occupies an approach carrier c of an intersection j
        (`rel_occupies x c`, `st_lane_enters c j`) at the judged observation or at the observation
        before it. "At the observation before" is written `rises (not φ)` (φ false here and true at
        the observation before), so `φ ∨ rises (¬φ)` is φ here or at the one before. Lane-first
        guard: c ranges over the lanes (quantifier kind `lane`, which covers the kinds refining
        it) entering j, or over the travel regions entering j while no lane x occupies enters j;
        the guard is read at the same observation as c's occupancy.
    s4/s7: a stop sign or a yield sign governs c (`existsDevice stop_sign/yield_sign d`,
        `dev_governs d c`), read at the judged observation.
    s1 (lifts_duty): x is traffic (`ru_aggregate x DEF-NRS-484A-285::traffic`) and a police
        officer (`human_direction`, `dev_human_direction_role … police_officer`) or a traffic
        signal head uncovered and not inoperative governs c or j, at the judged observation. It
        speaks of the selected carrier and its intersection, so it is part of the selection of
        (j, c), negated (rule 3c).
    s5: the obligation is `.rule "NRS_484B_257_1_o1" [("x","x")]`: that rule's verdict, nothing of
        its formula restated.
    s8: residue (no condition).
  No choice beyond the record's words was made: no narrowing is declared.
-/

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] []

def vC : Arg := .var "c"
def vJ : Arg := .var "j"

/-- φ here or at the observation before. -/
def hereOrBefore (φ : Formula) : Formula := .or φ (.rises (.not φ))

/-- x occupies carrier c, and c enters j. -/
def occEnters (c : Arg) : Formula :=
  .and (.atom "rel_occupies" [vX, c] []) (.atom "st_lane_enters" [c, vJ] [])

/-- No lane x occupies enters j (the lane-first guard). -/
def noLaneEnters : Formula :=
  .not (.existsRegion (.lit "lane") "l" (occEnters (.var "l")))

/-- s4/s7: a stop sign or a yield sign governs c. -/
def signGoverns : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", vC] []))
      (.existsDevice (.lit "yield_sign") "d" (.atom "dev_governs" [.var "d", vC] []))

/-- The device governs c or j. -/
def governsCOrJ (d : Arg) : Formula :=
  .or (.atom "dev_governs" [d, vC] []) (.atom "dev_governs" [d, vJ] [])

/-- s1: traffic is being controlled by a police officer or a traffic-control signal governing c or j. -/
def controlled : Formula :=
  .and (.atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-285::traffic"] [])
    (.or
      (.existsDevice (.lit "human_direction") "p"
        (.and (.atom "dev_human_direction_role" [.var "p", .lit "police_officer"] [])
              (governsCOrJ (.var "p"))))
      (.existsDevice (.lit "traffic_signal") "s"
        (.and (.and (.atom "dev_traffic_signal_uncovered" [.var "s"] [])
                    (.not (.atom "dev_inoperative" [.var "s"] [])))
              (governsCOrJ (.var "s")))))

/-- The selected carrier c of j, with its sign and without the exception. -/
def selected (carrier : Formula) : Formula :=
  .and (hereOrBefore carrier) (.and signGoverns (.not controlled))

/-- Applicability: s1 (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer or a traffic-control signal:; s6 (trigger): prior to entering an intersection; s7 (condition): if a stop sign or a yield sign is erected at one or more entrances thereto; s8 (condition): although not a part of a through highway -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "j"
    (.or
      (.existsRegion (.lit "lane") "c" (selected (occEnters vC)))
      (.existsRegion (.lit "travel_region") "c" (selected (.and (occEnters vC) noLaneEnters))))

/-- Obligation: s4 (obligation): shall stop in obedience to a stop sign or yield in compliance with a yield sign, -/
def obligation : Formula := .rule "NRS_484B_257_1_o1" [("x", "x")]

def rule : Rule :=
  { id := "NRS_484B_257_2_o1"
    laws := ["NRS-484B-257-2"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The concessive 'although' extends the duty to an intersection with a sign at one or more entrances even where it is not part of a through highway; it imposes no condition: the duty is the same whether or not j is part of a through highway."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_257_2_o1
