/-
  NRS_484B_257_2_o1 — NRS-484B-257-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (exception): Except when traffic is being controlled by a police officer or a traffic-control signal
    s2 (boilerplate): 2.
    s3 (subject): The driver of a vehicle
    s4 (obligation): shall stop in obedience to a stop sign or yield in compliance with a yield sign
    s5 (reference): in compliance with the manner prescribed in subsection 1 [NRS-484B-257-1]
    s6 (condition): prior to entering an intersection
    s7 (condition): if a stop sign or a yield sign is erected at one or more entrances thereto
    s8 (condition): although not a part of a through highway
    s9 (sibling): and shall proceed cautiously
    s10 (sibling): yielding to
    s11 (sibling): vehicles not so obligated to stop or yield
    s12 (sibling): and which are within the intersection
    s13 (sibling): or approaching so closely as to constitute an immediate hazard
    s14 (sibling): during the time such driver is moving across or within the intersection

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.traffic_signal', 'dev.inoperative', 'dev.governs', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived []
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs'], derived []
    s6: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived []
    s7: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived []
    s8: atoms ['st.on_way', 'st.highway', 'dev.governs', 'dev.stop_sign', 'dev.yield_sign', 'st.lane_enters', 'st.travel_region'], derived []

  Compositions (span → node, as, map):
    s5: NRS_484B_257_1_o1 as compliance map {'ego': 'ego'}

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    s5: NRS_484B_257_1_o2 cumulative map {'ego': 'ego'} — witnesses no_effect_1_complied, no_effect_1_broken

  How each span is written:
    s3: the class of `ego`, `ru_aggregate ego DEF-NRS-484A-320::vehicle`.
    s6: x ranges over the scene's intersections (`existsRegion intersection`), c over its travel
        regions with `st_lane_enters c x`; the entry is `rel_occupies ego x` here and, at the
        observation before, `rel_occupies ego c` and not `rel_occupies ego x`: written
        `occupies x ∧ rises (occupies c → occupies x)` (the implication is false exactly at an
        observation on c and not in x, so its rise is that observation followed by one at which
        the implication holds, and the ego is in x). Never read from velocity, heading or distance.
    s4/s7: some device of kind stop_sign, or of kind yield_sign, governs c (`dev_governs`); c is an
        entrance to x, so the sign is erected at one of x's entrances.
    s8: every highway h x lies on (`st_on_way x h`) has a travel region e, not x itself
        (`same e x` negated), on h (`st_on_way e h`) and entering x (`st_lane_enters e x`), that
        a stop sign or a yield sign governs.
    s1 (lifts_duty, negated in the applicability): the ego is traffic
        (`ru_aggregate ego DEF-NRS-484A-285::traffic`) and either a human_direction device of
        role police_officer giving an indication (any value of the indication enumeration, one
        disjunct each) governs c or x, or a traffic_signal not inoperative governs c or x.
    s5 (compliance): the obligation is `.rule "NRS_484B_257_1_o1" [("ego", "ego")]`, never
        inlined; its act, place and history bound are that rule's.
  No choice beyond the record's mapping was made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_2_o1

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDecelResolution : Term := .param "p.decel_resolution"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"
def pStopViewSightDistance : Term := .param "p.stop_view_sight_distance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The ego's footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vEgo, .var r] []

/-- Device `d` governs region `r`. -/
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []

/-- Carrier `r` enters the intersection `x`. -/
def entersX (r : String) : Formula := .atom "st_lane_enters" [.var r, .var "x"] []

/-- A stop sign or a yield sign governs region `r` (device variables `ds`, `dy`). -/
def signGoverns (r ds dy : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") ds (governs ds r))
      (.existsDevice (.lit "yield_sign") dy (governs dy r))

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s6: the ego enters x at this observation, having occupied c and not x at the one before. -/
def entry : Formula := .and (occ "x") (.rises (.implies (occ "c") (occ "x")))

/-- s4/s7: a stop sign or a yield sign governs the ego's approach carrier c, an entrance to x. -/
def signed : Formula := signGoverns "c" "ds" "dy"

/-- s8: x is part of no through highway: every highway it lies on has an entrance into x, other
    than x itself, that a stop sign or a yield sign governs. -/
def notThrough : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (.atom "st_on_way" [.var "x", .var "h"] [])
      (.existsRegion (.lit "travel_region") "e"
        (.and (.not (.same (.var "e") (.var "x")))
          (.and (.atom "st_on_way" [.var "e", .var "h"] [])
            (.and (entersX "e") (signGoverns "e" "fs" "fy"))))))

/-- A person directing traffic gives an indication: any value of the indication. -/
def indicationIs (p v : String) : Formula := .atom "dev_human_direction_indication" [.var p, .lit v] []
def indicationGiven (p : String) : Formula :=
  .or (indicationIs p "stop")
    (.or (indicationIs p "proceed")
      (.or (indicationIs p "slow")
        (.or (indicationIs p "turn(left)")
          (.or (indicationIs p "turn(right)")
            (.or (indicationIs p "turn(straight)") (indicationIs p "turn(u_turn)"))))))

/-- s1: traffic (the ego) is being controlled by a police officer or a traffic-control signal
    governing c or x. -/
def controlled : Formula :=
  .and (.atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-285::traffic"] [])
    (.or
      (.existsDevice (.lit "human_direction") "p"
        (.and (.atom "dev_human_direction_role" [.var "p", .lit "police_officer"] [])
          (.and (indicationGiven "p") (.or (governs "p" "c") (governs "p" "x")))))
      (.existsDevice (.lit "traffic_signal") "g"
        (.and (.not (.atom "dev_inoperative" [.var "g"] []))
          (.or (governs "g" "c") (governs "g" "x")))))

/-- Applicability: s1 (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer or a traffic-control signal; s6 (condition): prior to entering an intersection; s7 (condition): if a stop sign or a yield sign is erected at one or more entrances thereto; s8 (condition): although not a part of a through highway -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (.and (entersX "c")
        (.and entry
          (.and signed
            (.and notThrough (.not controlled))))))

/-- Obligation: s4 (obligation): shall stop in obedience to a stop sign or yield in compliance with a yield sign; s5: in the manner subsection 1 prescribes, read through NRS_484B_257_1_o1. -/
def obligation : Formula := .rule "NRS_484B_257_1_o1" [("ego", "ego")]

def rule : Rule :=
  { id := "NRS_484B_257_2_o1"
    laws := ["NRS-484B-257-2"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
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
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_257_2_o1
