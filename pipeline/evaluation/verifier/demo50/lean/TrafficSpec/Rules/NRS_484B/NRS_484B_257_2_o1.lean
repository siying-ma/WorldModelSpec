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
    s6 (condition): prior to entering an intersection
    s7 (trigger): if a stop sign or a yield sign is erected at one or more entrances thereto
    s8 (condition): although not a part of a through highway
    s9 (sibling): and shall proceed
    s10 (sibling): cautiously, yielding
    s11 (sibling): to vehicles not so obligated to stop or yield
    s12 (sibling): and which are within the intersection
    s13 (sibling): or approaching so closely as to constitute an immediate hazard
    s14 (sibling): during the time such driver is moving across or within the intersection.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.traffic_signal', 'dev.inoperative', 'dev.governs', 'st.lane_enters', 'st.intersection'], derived []
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs'], derived []
    s6: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region', 'st.lane'], derived []
    s7: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters'], derived []

  Compositions (span → node, as, map):
    s5: NRS_484B_257_1_o1 as compliance map {'x': 'x'}

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    s5: NRS_484B_257_1_o2 cumulative map {'x': 'x'} — witnesses no_effect_1_complied, no_effect_1_broken

  How each is written:
    s3: binder class `ru_aggregate x DEF-NRS-484A-320::vehicle`.
    s6: some intersection j with `rises (rel_occupies x j)`; the approach carrier c is a region x
        occupied at the observation before (`atPrev`, written from `rises`: ψ held before iff ψ here
        and not just risen, or ¬ψ just risen) with `st_lane_enters c j` — first over `lane`, then over
        `travel_region` guarded by no `lane` l x occupied at the observation before entering j.
    s4/s7: a `stop_sign` or `yield_sign` device that `dev_governs` c.
    s1 (lifts_duty): negated beside the carrier, per (c, j): x a member of DEF-NRS-484A-285::traffic
        and either a `human_direction` device of role police_officer, or a `traffic_signal` device
        `dev_traffic_signal_uncovered` and not `dev_inoperative`, governing c or j (a covered head
        controls no traffic and lifts nothing).
    s5: the obligation is `.rule "NRS_484B_257_1_o1" [("x","x")]` (compliance); nothing inlined.
    s8: residue (concessive), not written. s9–s14 are the sibling NRS_484B_257_1_o2 territory.
    purposes: deviceInstruction (s7). No narrowing chosen by the coding session.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_2_o1

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle (s3; 'driver' read through the vehicle's
    controlled motion, the record's observable reading). -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] []

/-- `ψ` held at the observation before this one: held here and did not just rise, or its negation
    just rose. At the first observation it reads `ψ` here, which no use below relies on: every use
    sits beside `rises (rel_occupies x j)`, false at the first observation. -/
def atPrev (ψ : Formula) : Formula :=
  .or (.and ψ (.not (.rises ψ))) (.rises (.not ψ))

/-- x's footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vX, .var r] []

/-- s6: `r` is a carrier x occupied at the observation before and which enters `j` (st.lane_enters). -/
def carrier (r j : String) : Formula :=
  .and (atPrev (occ r)) (.atom "st_lane_enters" [.var r, .var j] [])

/-- s4/s7: a stop sign or a yield sign governs carrier `c`. -/
def signed (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "ds" (.atom "dev_governs" [.var "ds", .var c] []))
      (.existsDevice (.lit "yield_sign") "dy" (.atom "dev_governs" [.var "dy", .var c] []))

/-- s1: the traffic of x's approach (x a member of DEF-NRS-484A-285::traffic) is controlled by a
    police officer (dev.human_direction, role police_officer) or a traffic signal head that is
    uncovered (dev.traffic_signal uncovered attribute) and not inoperative, governing carrier `c` or
    intersection `j`. A covered head (uncovered false) lifts nothing. -/
def controlled (c j : String) : Formula :=
  .and (.atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-285::traffic"] [])
    (.or
      (.existsDevice (.lit "human_direction") "po"
        (.and (.atom "dev_human_direction_role" [.var "po", .lit "police_officer"] [])
              (.or (.atom "dev_governs" [.var "po", .var c] [])
                   (.atom "dev_governs" [.var "po", .var j] []))))
      (.existsDevice (.lit "traffic_signal") "sg"
        (.and (.atom "dev_traffic_signal_uncovered" [.var "sg"] [])
          (.and (.not (.atom "dev_inoperative" [.var "sg"] []))
                (.or (.atom "dev_governs" [.var "sg", .var c] [])
                     (.atom "dev_governs" [.var "sg", .var j] []))))))

/-- An approach carrier `c` of x into `j` that a sign governs and whose traffic is not controlled. -/
def engagedThrough (c j : String) : Formula :=
  .and (signed c) (.not (controlled c j))

/-- Applicability: s6 (x enters intersection j: occupies it here, not at the observation before)
    through an approach carrier c it occupied at the observation before — a lane entering j, or,
    only where x occupied no lane entering j, another travel region entering j; s7 a stop or yield
    sign governs c; s1 (lifts_duty, negated) no police officer and no uncovered, not inoperative
    signal head governs c or j. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "j"
    (.and (.rises (occ "j"))
      (.or
        (.existsRegion (.lit "lane") "c"
          (.and (carrier "c" "j") (engagedThrough "c" "j")))
        (.existsRegion (.lit "travel_region") "c"
          (.and (.and (carrier "c" "j")
                      (.not (.existsRegion (.lit "lane") "l" (carrier "l" "j"))))
                (engagedThrough "c" "j")))))

/-- Obligation: s4/s5 — the stop or the yield in the manner subsection 1 prescribes, read through
    the composition with NRS_484B_257_1_o1 (as compliance), x ↦ x. -/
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
    residues := ["'although' is concessive: the duty holds where the intersection is not part of a through highway as well as where it is; the words extend, never restrict, so the duty is the same whether or not they hold."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_257_2_o1
