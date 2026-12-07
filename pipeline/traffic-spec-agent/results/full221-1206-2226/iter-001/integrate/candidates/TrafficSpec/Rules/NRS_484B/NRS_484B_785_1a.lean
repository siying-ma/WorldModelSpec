/-
  NRS_484B_785_1a — NRS-484B-785-1a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    p1 (exception): 1. Except as otherwise provided in an ordinance
    p2 (condition): enacted pursuant to NRS 484A.469
    p3 (reference): [DEF-LVMC-11-40-185-A],
    p4 (subject): an electric scooter
    p5 (permission): may be operated:
    p6 (condition): (a) On a roadway, bicycle lane, path or route
    p7 (condition): at a speed of not more than 15 miles per hour;
    p8 (boilerplate): and

  Elements (span → atoms, derived):
    p1: atoms ['dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region'], derived [], borrowing ['p3']
    p4: atoms ['ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    p5: atoms ['kin.speed'], derived ['drv.motion.at_rest']
    p6: atoms ['rel.occupies', 'st.roadway', 'st.bicycle_lane_or_path'], derived []
    p7: atoms ['kin.speed'], derived []

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    p3: DEF-LVMC-11-40-185-A: Unless otherwise designated or posted, an electric bicycle or an electric scooter may be operated on a public roadway or sidewalk, or a lane, path, or route designated for bicycle, electric bicycle, or electric scooter use.

  Literals the text states (each written through its Units constructor):
    p7: 15 mph — 15 miles per hour

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_785_1a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    p4: `ru_aggregate s "DEF-NRS-484B-018::electric_scooter"` — the binder's class.
    p5: "may be operated" — the scooter moving: `not (drv_motion_at_rest s p.halt_speed_tolerance)`,
        in the applicability (the record's applicability) and as the `shown` act of the permits case
        `operate_within_speed`.
    p6: the footprint overlaps (`rel_occupies`) some region of kind `roadway` or of kind
        `bicycle_lane_or_path` (each a quantifier over its kind, the kinds refining it included).
    p7: `kin_speed s ≤ 15 mph`, the literal through `Units.mph 15`.
    p1/p2/p3 (lifts_duty, negated in the applicability): the trace declares
        `asm.local_micromobility_ordinance` and some regulatory sign of code
        `bicycle_ebike_escooter_prohibited` whose conditions hold for s (`prim_conditions_hold`)
        governs (`dev_governs`) a travel region s's footprint overlaps (`rel_occupies`). The sign is
        anchored through the governed region, the region through `rel_occupies` of s.
  Obligation: `tt` (a permission). No choice beyond the record's mapping was made.
-/

/-- The scooter moving: the permitted act (p5). -/
def moving : Formula :=
  .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- Class of `s`: ru.aggregate=DEF-NRS-484B-018::electric_scooter -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484B-018::electric_scooter"] []

/-- p6: on a roadway, or on a bicycle lane or path. -/
def onRoadwayOrBicycleLane : Formula :=
  .or (.existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vS, .var "r"] []))
      (.existsRegion (.lit "bicycle_lane_or_path") "b" (.atom "rel_occupies" [vS, .var "b"] []))

/-- p7: at a speed of not more than 15 miles per hour. -/
def withinSpeed : Formula :=
  .cmp (.measure "kin_speed" [vS]) .le (.lit (Units.mph 15) .metrePerSecond)

/-- p1–p3: the ordinance provides otherwise — a posted prohibition of electric-scooter riding whose
    conditions hold governs a travel region the scooter overlaps. -/
def ordinanceProvidesOtherwise : Formula :=
  .and (.asm "asm.local_micromobility_ordinance")
    (.existsDevice (.lit "regulatory_sign") "d"
      (.and (.atom "dev_regulatory_sign_code" [.var "d", .lit "bicycle_ebike_escooter_prohibited"] [])
        (.and (.derived "prim_conditions_hold" [.var "d", vS] [])
          (.existsRegion (.lit "travel_region") "g"
            (.and (.atom "dev_governs" [.var "d", .var "g"] [])
                  (.atom "rel_occupies" [vS, .var "g"] []))))))

/-- Applicability: p1 (exception, lifts_duty: negated): 1. Except as otherwise provided in an ordinance; p2 (condition): enacted pursuant to NRS 484A.469; p6 (condition): (a) On a roadway, bicycle lane, path or route; p7 (condition): at a speed of not more than 15 miles per hour; -/
def applicability : Formula :=
  .and moving
    (.and onRoadwayOrBicycleLane
      (.and withinSpeed
        (.not ordinanceProvidesOtherwise)))

/-- Obligation: (no obligation span) — a permission. -/
def obligation : Formula := .tt

def rule : Rule :=
  { id := "NRS_484B_785_1a"
    laws := ["NRS-484B-785-1a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "operate_within_speed", kind := .permits, shown := moving, when := .tt } ]
    permission := true
    assumptions := ["asm.local_micromobility_ordinance"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_785_1a
