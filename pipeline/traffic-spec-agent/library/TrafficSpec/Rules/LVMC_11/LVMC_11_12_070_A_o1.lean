/-
  LVMC_11_12_070_A_o1 — LVMC-11-12-070-A

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s0 (boilerplate): (A)
    s1 (subject): The driver of any vehicle
    s2 (obligation): shall stop
    s3 (condition): as required by this Code
    s4 (trigger): at the entrance to a through highway
    s5 (boilerplate): and
    s6 (sibling): shall yield the right-of-way to other vehicles which have entered the intersection from the through highway or which are approaching so closely on the through highway as to constitute an immediate hazard

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s4: atoms ['rel.occupies', 'st.travel_region', 'st.intersection', 'st.lane_enters', 'st.highway'], derived ['drv.road.yield_controlled_carrier', 'drv.road.priority_way_at']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_12_070_A_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    s1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the binder's class.
    s4: some travel region c the subject occupies (`rel_occupies s c`) enters some intersection x
        (`st_lane_enters c x`), c is yield-controlled (`drv_road_yield_controlled_carrier c`), some
        highway h is the priority way at x (`drv_road_priority_way_at x h`), and the subject does
        not occupy x. c ranges over the kind travel_region, x over intersection, h over highway, as
        the record states. Several such carriers: the existential over c makes the rule apply
        where any of them qualifies; the obligation does not depend on the carrier, so the duty is
        the same through each of them.
    s3: the record's `required_by` rule set, `.requiredBy .halt "s"`, placed in the obligation as
        the record's obligation text states it: where no rule of the library requires the subject
        at rest, the duty is met.
    s2: `drv_motion_at_rest s` with speed_tolerance = p.halt_speed_tolerance, at the judged
        observation only.
  No choice beyond the record was made; no narrowing is declared.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s4: the subject at the entrance to a through highway. -/
def atEntrance : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.existsRegion (.lit "intersection") "x"
        (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
          (.and (.derived "drv_road_yield_controlled_carrier" [.var "c"] [])
            (.and (.existsRegion (.lit "highway") "h"
                    (.derived "drv_road_priority_way_at" [.var "x", .var "h"] []))
              (.not (.atom "rel_occupies" [vS, .var "x"] [])))))))

/-- Applicability: s4 (trigger): at the entrance to a through highway -/
def applicability : Formula := atEntrance

/-- Obligation: s3 (condition) as required by this Code; s2 (obligation): shall stop -/
def obligation : Formula :=
  .implies (.requiredBy .halt "s")
    (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

def rule : Rule :=
  { id := "LVMC_11_12_070_A_o1"
    laws := ["LVMC-11-12-070-A"]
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

end TrafficSpec.Rules.LVMC_11_12_070_A_o1
