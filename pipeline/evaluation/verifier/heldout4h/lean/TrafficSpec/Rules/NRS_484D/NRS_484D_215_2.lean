/-
  NRS_484D_215_2 — NRS-484D-215-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    k1 (subject): Whenever a motor vehicle
    k2 (trigger): is being operated
    k3 (trigger): on the traveled portion of the highway, or shoulder adjacent thereto,
    k4 (condition): during the times specified in NRS 484D.100
    k5 (reference): [NRS-484D-100-1],
    k6 (condition): the driver shall use a distribution of light, or composite beam, directed high enough and of sufficient intensity to reveal persons and vehicles at a safe distance in advance of the vehicle,
    k7 (boilerplate): subject to the following requirements and limitations:
    k8 (subject): 2. Whenever the driver of a vehicle
    k9 (trigger): follows another vehicle
    k10 (trigger): within 300 feet to the rear,
    k11 (obligation): the driver shall use a distribution of light permissible under this chapter other than the uppermost distribution of light specified in subsection 1 of NRS 484D.210
    k12 (reference): [DEF-NRS-484D-210-1-2].

  Elements (span → atoms, derived):
    k1: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    k2: atoms [], derived ['drv.motion.at_rest']
    k3: atoms ['rel.occupies', 'st.roadway', 'st.shoulder', 'st.highway', 'st.on_way'], derived []
    k4: atoms ['env.darkness', 'env.visibility', 'dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region'], derived [], borrowing ['k5']
    k8: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    k9: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.interaction.follows']
    k10: atoms ['rel.surface_gap'], derived []
    k11: atoms ['sig.headlamp'], derived [], borrowing ['k12']

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    k5: NRS-484D-100-1: (a) At any time from one-half hour after sunset to one-half hour before sunrise; (b) At any other time when, because of insufficient light or unfavorable atmospheric conditions, persons and vehicles on the highway are not clearly discernible at a distance of 1,000 feet ahead; and (c) When directed by an official traffic control device.
    k12: DEF-NRS-484D-210-1-2: There shall be an uppermost distribution of light, or composite beam, so aimed and of such intensity to reveal persons and vehicles at a distance of at least 350 feet ahead for all conditions of loading.

  Literals the text states (each written through its Units constructor):
    k10: 300 ft — 300 feet

  How each span is written:
    k1: ru_aggregate s DEF-NRS-484A-130::motor_vehicle (class of s).
    k2: not drv_motion_at_rest s (p.halt_speed_tolerance).
    k3: some roadway, or some shoulder, r that s occupies (rel_occupies) and that lies on some
        highway h (st_on_way r h); the two kinds are separate disjuncts as the record names them.
    k4/k5: env_darkness, or env_visibility < p.lamps_required_discernment_distance, or some
        regulatory_sign d with code lamps_on, prim_conditions_hold d s, governing (dev_governs) a
        travel_region g that s occupies.
    k8/k9: some road user v, ru_aggregate v DEF-NRS-484A-320::vehicle, drv_interaction_follows s v
        (p.following_heading_tolerance).
    k10: rel_surface_gap s v (distance, no component) <= 300 ft (Units.feet 300).
    k11/k12: sig_headlamp s low_beam.
    k6: the node's residue; not written.
  No choice beyond the record's mapping was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484D_215_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pLampsRequiredDiscernmentDistance : Term := .param "p.lamps_required_discernment_distance"

def zeroMetres : Term := .lit Q.zero .metre

/-- k10: the text's 300 feet. -/
def followGap : Term := .lit (Units.feet 300) .metre

/-- Class of `s` (k1): ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- k2: being operated, read through controlled motion: not at rest. -/
def operated : Formula :=
  .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- A region `r` of kind `k` that `s` occupies, lying on a highway. -/
def onPartOfHighway (k : String) : Formula :=
  .existsRegion (.lit k) "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
          (.existsRegion (.lit "highway") "h" (.atom "st_on_way" [.var "r", .var "h"] [])))

/-- k3: on the traveled portion (roadway) of the highway, or the shoulder adjacent thereto. -/
def onHighway : Formula := .or (onPartOfHighway "roadway") (onPartOfHighway "shoulder")

/-- k4 (borrowing k5, NRS 484D.100(1)(a)–(c)): darkness; or visibility below the discernment
    distance; or a lamps_on regulatory sign whose conditions hold governing a travel region `s`
    occupies. -/
def lampTimes : Formula :=
  .or (.atom "env_darkness" [] [])
    (.or (.cmp (.measure "env_visibility" []) .lt pLampsRequiredDiscernmentDistance)
      (.existsDevice (.lit "regulatory_sign") "d"
        (.and (.atom "dev_regulatory_sign_code" [.var "d", .lit "lamps_on"] [])
          (.and (.derived "prim_conditions_hold" [.var "d", vS] [])
            (.existsRegion (.lit "travel_region") "g"
              (.and (.atom "dev_governs" [.var "d", .var "g"] [])
                    (.atom "rel_occupies" [vS, .var "g"] [])))))))

/-- k8–k10: `s` follows another vehicle `v` with at most 300 ft between their bodies. -/
def followsClose : Formula :=
  .existsUser "v"
    (.and (.atom "ru_aggregate" [.var "v", .lit "DEF-NRS-484A-320::vehicle"] [])
      (.and (.derived "drv_interaction_follows" [vS, .var "v"] [pFollowingHeadingTolerance])
            (.cmp (.measure "rel_surface_gap" [vS, .var "v"]) .le followGap)))

/-- Applicability: k2, k3, k4 (k5), k8–k10. k6 is a residue. -/
def applicability : Formula :=
  .and operated (.and onHighway (.and lampTimes followsClose))

/-- Obligation (k11, borrowing k12): a distribution other than the uppermost (high beam): low_beam. -/
def obligation : Formula := .atom "sig_headlamp" [vS, .lit "low_beam"] []

def rule : Rule :=
  { id := "NRS_484D_215_2"
    laws := ["NRS-484D-215-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["the lead-in's general duty of light reaching a safe distance is the duty of NRS_484D_215_1_o1; subsection 2's duty is the same whether or not that duty is complied with"]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484D_215_2
