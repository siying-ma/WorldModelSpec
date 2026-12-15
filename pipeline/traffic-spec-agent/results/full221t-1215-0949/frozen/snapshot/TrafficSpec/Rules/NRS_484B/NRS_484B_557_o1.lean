/-
  NRS_484B_557_o1 — NRS-484B-557

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    r1 (condition): The Department of Transportation, and local authorities with the approval of the Department of Transportation, may designate dangerous highway grade crossings of railroads
    r2 (condition): and erect official traffic-control devices at such crossings directing a stop
    r3 (condition): When such stop signs are erected
    r4 (subject): the driver of any vehicle
    r5 (obligation): shall stop within 50 feet but not less than 15 feet from the nearest track of such a grade crossing
    r6 (sibling): and afterward
    r7 (sibling): may proceed only upon
    r8 (sibling): exercising due care

  Elements (span → atoms, derived):
    r1: atoms ['st.railway_crossing', 'st.on_way', 'st.highway'], derived []
    r2: atoms ['dev.stop_sign'], derived []
    r3: atoms ['dev.stop_sign', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.on_way', 'st.highway'], derived []
    r4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    r5: atoms ['rel.occupies', 'st.railway_crossing', 'st.region_geometry'], derived ['drv.motion.at_rest', 'drv.position.enters_region']

  Literals the text states (each written through its Units constructor):
    r5: 50 ft — 50 feet
    r5: 15 ft — 15 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    r4: the class of s is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    r1: the crossing c is a `railway_crossing` region of kind railroad (`st_railway_crossing_kind`),
        lying on a highway region h (`existsRegion highway`, `st_on_way c h`).
    r2/r3: a `stop_sign` device d governs (`dev_governs`) a `travel_region` l that s occupies
        (`rel_occupies`) and that lies on the same highway h (`st_on_way l h`). Per the record this
        holds "at the observation before" the entry: written `since (occupies s c) (approach ∧
        ¬occupies s c)` at the entry, i.e. the approach at the last observation before s's footprint
        reached c (Core has no `previous` operator; `since` with φ = occupancy of c steps back exactly
        over the entry observation). dev.governs is never read as a position.
    r5: event = `drv_position_enters_region s c` with the whole selection above (repeated in the
        obligation under a `forallRegion railway_crossing c`). Act = `drv_motion_at_rest s` with
        p.halt_speed_tolerance and 15 ft ≤ `st_region_geometry_distance s c` ≤ 50 ft (literals through
        `Units.feet`). Search: `since (dist ≤ 50 ft ∧ ¬occupies s c) act`, read at the observation
        before the entry by wrapping it in `since (occupies s c) …`; the search ends at the latest
        observation farther than 50 ft or at any earlier occupancy of c (the previous entry), and is
        false where it reaches the recording's start (violated), unknown where an unobserved speed,
        distance or occupancy could change it (three-valued `since`).
    Purpose: device_instruction.
  No reading of my own is chosen beyond the record's: `narrowings` is empty.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_557_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The crossing variable, bound by a `railway_crossing` quantifier in each formula. -/
def vC : Arg := .var "c"

/-- r5's literals: 50 ft and 15 ft, as ground distances. -/
def fiftyFeet : Term := .lit (Units.feet 50) .metre
def fifteenFeet : Term := .lit (Units.feet 15) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s's footprint overlaps the crossing c (rel.occupies). -/
def occupiesC : Formula := .atom "rel_occupies" [vS, vC] []

/-- r1/r3: s's footprint is on a travel region governed by a stop sign (dev.stop_sign, dev.governs,
    rel.occupies, st.travel_region), that region lying on a highway (st.highway) on which c lies
    (st.on_way, twice). -/
def governedApproach : Formula :=
  .existsDevice (.lit "stop_sign") "d"
    (.existsRegion (.lit "travel_region") "l"
      (.and (.atom "dev_governs" [.var "d", .var "l"] [])
        (.and (.atom "rel_occupies" [vS, .var "l"] [])
          (.existsRegion (.lit "highway") "h"
            (.and (.atom "st_on_way" [.var "l", .var "h"] [])
                  (.atom "st_on_way" [vC, .var "h"] []))))))

/-- The selection of the crossing c, the same in the applicability and the obligation: c is a
    railroad crossing (st.railway_crossing kind railroad), s enters it here
    (drv.position.enters_region), and at the observation before, off c, s was on a governed
    approach: `since (occupies c) (approach ∧ ¬occupies c)` at the entry reads the approach at the
    last observation before s's footprint reached c. -/
def selectsC : Formula :=
  .and (.atom "st_railway_crossing_kind" [vC, .lit "railroad"] [])
    (.and (.derived "drv_position_enters_region" [vS, vC] [])
      (.since occupiesC (.and governedApproach (.not occupiesC))))

/-- The ground distance from s's body outline to c (st.region_geometry). -/
def distC : Term := .measure "st_region_geometry_distance" [vS, vC]

/-- r5's act: s at rest (drv.motion.at_rest) with the distance at least 15 ft and at most 50 ft. -/
def haltInBand : Formula :=
  .and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.and (.cmp distC .ge fifteenFeet) (.cmp distC .le fiftyFeet))

/-- The search back from the observation before the entry: the act, at some observation after
    which, up to the observation before the entry, s was never farther than 50 ft from c (an
    observation farther begins a new approach) and never on c (an occupancy of c is the previous
    entry's). Reaching the recording's start without the act is false. -/
def searchBack : Formula :=
  .since (.and (.cmp distC .le fiftyFeet) (.not occupiesC)) haltInBand

/-- Applicability: r1 (condition): The Department of Transportation, and local authorities with the approval of the Department of Transportation, may designate dangerous highway grade crossings of railroads; r2 (condition): and erect official traffic-control devices at such crossings directing a stop; r3 (condition): When such stop signs are erected -/
def applicability : Formula := .existsRegion (.lit "railway_crossing") "c" selectsC

/-- Obligation: r5 (obligation): shall stop within 50 feet but not less than 15 feet from the nearest track of such a grade crossing.
    For each crossing the applicability selects, the search runs from the observation before the
    entry: `since (occupies c) searchBack` at the entry is `searchBack` at the observation before
    it (s is on c at the entry and off it just before). -/
def obligation : Formula :=
  .forallRegion (.lit "railway_crossing") "c"
    (.implies selectsC (.since occupiesC searchBack))

def rule : Rule :=
  { id := "NRS_484B_557_o1"
    laws := ["NRS-484B-557"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_557_o1
