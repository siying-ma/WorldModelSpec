/-
  NRS_484B_557_o1 — NRS-484B-557

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (condition): The Department of Transportation, and local authorities with the approval of the Department of Transportation, may designate dangerous highway grade crossings of railroads
    e2 (condition): and erect official traffic-control devices at such crossings directing a stop.
    e3 (trigger): When such stop signs are erected
    e4 (subject): the driver of any vehicle
    e5 (obligation): shall stop within 50 feet but not less than 15 feet from the nearest track of such a grade crossing
    e6 (sibling): and afterward
    e7 (sibling): may proceed only upon
    e8 (sibling): exercising due care.

  Elements (span → atoms, derived):
    e1: atoms ['st.railway_crossing', 'st.region_geometry'], derived []
    e2: atoms ['dev.stop_sign', 'dev.governs', 'st.travel_region', 'st.lane_enters', 'st.intersection'], derived []
    e3: atoms ['dev.stop_sign', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    e4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e5: atoms ['st.railway_crossing', 'st.region_geometry', 'rel.occupies', 'prim.region_offset_along', 'st.travel_region'], derived ['drv.motion.at_rest', 'drv.position.enters_region']

  Literals the text states (each written through its Units constructor):
    e5: 50 ft — 50 feet
    e5: 15 ft — 15 feet

  How each span is written.
    e4: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the binder's class).
    e1: the crossing `x` is a region of kind `railway_crossing` whose kind is `railroad`
        (`st_railway_crossing_kind x railroad`); its outline gives the ground distance from s's body
        (`st_region_geometry_distance s x`). Its designation is read through the sign (e2), as the
        record's observable reading says.
    e2/e3: a travel region `c` (`existsRegion travel_region`) governed by a stop sign
        (`existsDevice stop_sign d, dev_governs d c`) and recorded as entering no intersection
        (`forallRegion intersection i, ¬ st_lane_enters c i`), that s's footprint overlapped at the
        observation before the entry.
    Trigger: s enters x (`drv_position_enters_region s x`).

  "At the observation before the entry". The language has no previous-observation operator; the
  edge `rises` is the one that reads the previous observation. At the entry, `rel_occupies s x`
  holds here and not at the previous observation, so `rises (occ x ∨ χ)` is exactly χ at the
  previous observation (its present operand is true, and its previous value reduces to χ there).
  The applicability uses χ = ¬ occ c (s overlapped c before the entry); the obligation, per carrier,
  χ = occ c ∧ ¬ search: "s overlapped c before the entry implies the search, read at the
  observation before the entry, finds the halt".

  e5 (obligation) and its history bound, as the record states it:
    halt in the band (on c): `drv_motion_at_rest s (p.halt_speed_tolerance)`, `rel_occupies s c`,
      distance to x ≤ 50 ft and ≥ 15 ft, and x ahead along c (`prim_region_offset_along s x c > 0`).
    approach start: s on c, x ahead along c, distance to x > 50 ft.
    search (read at the observation before the entry): `since (¬ approachStart ∧ ¬ enters s x) halt`
      — a halt at some observation after the later of the last approach start and the previous
      entry of s into x; the run of `since` is cut by either end and by nothing else; the recording's
      start ends it too (history before the recording is not counted). Kleene evaluation leaves it
      unknown where an unobserved distance, offset, direction, occupancy or speed could hide the
      halt or an approach start.
    Several carriers: the obligation is stated for every carrier c of the selection
      (`forallRegion travel_region c`), and every crossing x the selection names, each with the
      applicability's whole selection repeated as the antecedent.

  No narrowing was chosen: the record's two observable readings (e1, e4) are the plan's.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_557_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantified variables: the crossing, the carrier, the sign, an intersection. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's literals (e5). -/
def fiftyFeet : Term := .lit (Units.feet 50) .metre
def fifteenFeet : Term := .lit (Units.feet 15) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- e1: the crossing is a highway grade crossing of a railroad. -/
def railroadCrossing : Formula := .atom "st_railway_crossing_kind" [vX, .lit "railroad"] []

/-- Trigger: s enters the crossing. -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []

def occX : Formula := .atom "rel_occupies" [vS, vX] []
def occC : Formula := .atom "rel_occupies" [vS, vC] []

/-- e2/e3: a stop sign governs the carrier. -/
def stopSignGoverns : Formula :=
  .existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", vC] [])

/-- e2: the carrier is recorded as entering no intersection. -/
def entersNoIntersection : Formula :=
  .forallRegion (.lit "intersection") "i" (.not (.atom "st_lane_enters" [vC, .var "i"] []))

/-- At the entry into x: s overlapped c at the observation before it. -/
def occCBefore : Formula := .rises (.or occX (.not occC))

/-- The ground distance from s's body to the crossing. -/
def distX : Term := .measure "st_region_geometry_distance" [vS, vX]

/-- The signed offset of the crossing from s along c's designated direction. -/
def offsetX : Term := .quantity "prim_region_offset_along" [vS, vX, vC] []

/-- e5: s at rest on c, 15 to 50 ft from x, x ahead along c. -/
def haltInBand : Formula :=
  .and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.and occC
      (.and (.cmp distX .le fiftyFeet)
        (.and (.cmp distX .ge fifteenFeet)
          (.cmp offsetX .gt zeroMetres))))

/-- The approach start: s on c, x ahead along c, its body more than 50 ft from x. -/
def approachStart : Formula :=
  .and occC (.and (.cmp offsetX .gt zeroMetres) (.cmp distX .gt fiftyFeet))

/-- The search back: a halt in the band after the later of the last approach start and the
    previous entry of s into x (the recording's start ends it too). -/
def search : Formula := .since (.and (.not approachStart) (.not entersX)) haltInBand

/-- Through carrier c, at the entry: where s overlapped c at the observation before, the search
    read at that observation finds the halt. -/
def owedThrough : Formula := .rises (.or occX (.and occC (.not search)))

/-- Applicability: e1 (condition): The Department of Transportation, and local authorities with the approval of the Department of Transportation, may designate dangerous highway grade crossings of railroads; e2 (condition): and erect official traffic-control devices at such crossings directing a stop.; e3 (trigger): When such stop signs are erected -/
def applicability : Formula :=
  .existsRegion (.lit "railway_crossing") "x"
    (.and railroadCrossing
      (.and entersX
        (.existsRegion (.lit "travel_region") "c"
          (.and occCBefore (.and stopSignGoverns entersNoIntersection)))))

/-- Obligation: e5 (obligation): shall stop within 50 feet but not less than 15 feet from the nearest track of such a grade crossing -/
def obligation : Formula :=
  .forallRegion (.lit "railway_crossing") "x"
    (.implies (.and railroadCrossing entersX)
      (.forallRegion (.lit "travel_region") "c"
        (.implies (.and stopSignGoverns entersNoIntersection) owedThrough)))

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
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_557_o1
