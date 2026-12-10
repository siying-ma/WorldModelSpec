/-
  NRS_484B_557_o1 — NRS-484B-557

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    x1 (condition): The Department of Transportation, and local authorities with the approval of the Department of Transportation, may designate dangerous highway grade crossings of railroads
    x2 (condition): and erect official traffic-control devices at such crossings directing a stop.
    x3 (trigger): When such stop signs are erected
    x4 (subject): the driver of any vehicle
    x5 (obligation): shall stop within 50 feet but not less than 15 feet from the nearest track of such a grade crossing
    x6 (sibling): and afterward may proceed only upon exercising
    x7 (sibling): due care

  Elements (span → atoms, derived):
    x1: atoms ['st.railway_crossing'], derived []
    x2: atoms ['dev.stop_sign', 'dev.governs', 'st.travel_region'], derived []
    x3: atoms ['dev.stop_sign', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.railway_crossing', 'st.highway', 'st.on_way', 'prim.region_offset_along'], derived []
    x4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    x5: atoms ['st.region_geometry', 'st.railway_crossing', 'prim.region_offset_along', 'rel.occupies', 'st.travel_region'], derived ['drv.motion.at_rest']

  Literals the text states (each written through its Units constructor):
    x5: 50 ft — 50 feet
    x5: 15 ft — 15 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    x4: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the binder's class).
    x1/x2/x3: the applicability — some travel region c s occupies, governed by some stop sign,
      and some railway crossing r of kind railroad lying on a highway c lies on, ahead of s along c
      (prim_region_offset_along > 0). `approach c r` is that selection for one c and r; the
      obligation re-states it whole (with the railroad kind) wherever it speaks of c and r.
    x5: the obligation, per the record's approach convention, for every crossing r and every
      carrier c (the duty owed through each carrier):
      event — s within 15 ft of r here (st_region_geometry_distance), and 15 ft or more at the
        observation before while `approach c r` held (`rises (inside ∨ ¬approach)`);
      act — drv_motion_at_rest (p.halt_speed_tolerance), `approach c r`, distance in [15 ft, 50 ft];
      search end — `approach c r` with distance > 50 ft (approach start), or an occurrence of the
        event (the previous occurrence);
      verdict at the event — the language has no "previous observation" operator, so the search
        from the observation before is read through `rises`: at the event, `found = (¬end) S act`
        is decided false and `missed = (¬act) S end` decided true, so `rises ¬found` is `found`
        before and `¬rises missed` is `missed` before. Compliant where found; violated where missed;
        unknown (`definedWhen missed ff`) only where the search reaches the first observation.
    x6/x7 (siblings): not this node's.
  No choice beyond the record's reading was made; no narrowing is declared.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_557_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's literals (x5): 15 feet and 50 feet. -/
def fifteenFeet : Term := .lit (Units.feet 15) .metre
def fiftyFeet : Term := .lit (Units.feet 50) .metre

/-- x1: the crossing `r` is a highway grade crossing of a railroad. -/
def railroad (r : String) : Formula := .atom "st_railway_crossing_kind" [.var r, .lit "railroad"] []

/-- x5: the ground distance between s's body and the crossing `r` (st.region_geometry). -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- x2/x3: s's footprint overlaps the carrier `c` (rel.occupies), a stop sign governs `c`
    (dev.stop_sign, dev.governs), the crossing `r` lies on a highway `c` lies on (st.highway,
    st.on_way), and `r` lies ahead of s along `c` (prim.region_offset_along > 0). -/
def approach (c r : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var c] [])
    (.and (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", .var c] []))
      (.and (.existsRegion (.lit "highway") "h"
              (.and (.atom "st_on_way" [.var c, .var "h"] []) (.atom "st_on_way" [.var r, .var "h"] [])))
        (.cmp (.quantity "prim_region_offset_along" [vS, .var r, .var c] []) .gt zeroMetres)))

/-- Within 15 ft of the crossing's nearest rail. -/
def inside (r : String) : Formula := .cmp (distTo r) .lt fifteenFeet

/-- The event, through carrier `c`: s is within 15 ft of `r` here, and at the observation before
    it was 15 ft or more from `r` while on `c` with `r` ahead along it (a rise of
    `inside ∨ ¬approach`: false at the observation before, so there `¬inside ∧ approach`). -/
def event (c r : String) : Formula :=
  .and (inside r) (.rises (.or (inside r) (.not (approach c r))))

/-- The act, through carrier `c`: s at rest (drv.motion.at_rest), on `c` with `r` ahead along it,
    between 15 ft and 50 ft from `r`. -/
def act (c r : String) : Formula :=
  .and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.and (approach c r)
      (.and (.cmp (distTo r) .ge fifteenFeet) (.cmp (distTo r) .le fiftyFeet)))

/-- Where the search ends: the approach start (on `c` with `r` ahead, farther than 50 ft from
    `r`) or an occurrence of the event. -/
def searchEnd (c r : String) : Formula :=
  .or (.and (approach c r) (.cmp (distTo r) .gt fiftyFeet)) (event c r)

/-- The act found since the search end (inclusive of the observation it is read at). -/
def found (c r : String) : Formula := .since (.not (searchEnd c r)) (act c r)

/-- The search end reached without the act. -/
def missed (c r : String) : Formula := .since (.not (act c r)) (searchEnd c r)

/-- The verdict at the event: the search from the observation before it. At the event both
    `found` (false: no act within 15 ft, and the event ends its own search) and `missed` (true:
    the event is a search end) are decided, so `rises (¬found)` is `found` at the observation
    before, and `¬rises missed` is `missed` there. Compliant where the act is found; violated
    where the search end is reached without it; unknown (`definedWhen`) where neither, i.e. the
    search reached the first observation. -/
def searched (c r : String) : Formula :=
  .or (.rises (.not (found c r))) (.definedWhen (.not (.rises (missed c r))) .ff)

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: x1 (condition): The Department of Transportation, and local authorities with the approval of the Department of Transportation, may designate dangerous highway grade crossings of railroads; x2 (condition): and erect official traffic-control devices at such crossings directing a stop.; x3 (trigger): When such stop signs are erected -/
def applicability : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.existsRegion (.lit "railway_crossing") "r" (.and (railroad "r") (approach "c" "r")))

/-- Obligation: x5 (obligation): shall stop within 50 feet but not less than 15 feet from the nearest track of such a grade crossing.
    At every occurrence of the event, through every carrier it occurs through, the search finds the act. -/
def obligation : Formula :=
  .forallRegion (.lit "railway_crossing") "r"
    (.forallRegion (.lit "travel_region") "c"
      (.implies (.and (railroad "r") (event "c" "r")) (searched "c" "r")))

def rule : Rule :=
  { id := "NRS_484B_557_o1"
    laws := ["NRS-484B-557"]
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

end TrafficSpec.Rules.NRS_484B_557_o1
