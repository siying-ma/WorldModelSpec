/-
  NRS_484B_557_o2 — NRS-484B-557

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (condition): The Department of Transportation, and local authorities with the approval of the Department of Transportation, may designate dangerous highway grade crossings of railroads
    e2 (condition): and erect official traffic-control devices at such crossings directing a stop.
    e3 (trigger): When such stop signs are erected
    e4 (subject): the driver of any vehicle
    e5 (sibling): shall stop within 50 feet but not less than 15 feet from the nearest track of such a grade crossing
    e6 (condition): and afterward
    e7 (obligation): may proceed only upon
    e8 (standard): exercising due care.

  Elements (span → atoms, derived):
    e1: atoms ['st.railway_crossing', 'st.region_geometry'], derived []
    e2: atoms ['dev.stop_sign', 'dev.governs', 'st.travel_region', 'st.lane_enters', 'st.intersection'], derived []
    e3: atoms ['dev.stop_sign', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived ['drv.position.enters_region', 'drv.position.leaves_region']
    e4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e6: atoms ['st.region_geometry', 'prim.region_offset_along'], derived ['drv.motion.at_rest']
    e7: atoms ['rel.occupies', 'st.railway_crossing'], derived ['drv.position.enters_region']

  Literals the text states (each written through its Units constructor):
    e5: 15.24 metre — 50 feet
    e5: 4.572 metre — 15 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    e4: class of s is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    e1/e7: a region x of kind railway_crossing with `st_railway_crossing_kind x railroad`, which s
        enters at the judged observation (`drv_position_enters_region s x`).
    e2/e3: a travel region c, governed by some stop sign (`dev_governs d c`), with no intersection i
        such that `st_lane_enters c i` (c recorded as entering no intersection), which s overlapped at
        the observation before: `drv_position_leaves_region s c`, or `rel_occupies s c` and not
        `drv_position_enters_region s c`.
    e6 (with e5's figures, declared literals 50 ft / 15 ft): `since (not far) stopInBand`, where
        far = s on c, x ahead along c (`prim_region_offset_along s x c > 0`), body distance
        (`st_region_geometry_distance s x`) > 50 ft — the approach start; stopInBand = at rest
        (`drv_motion_at_rest`, p.halt_speed_tolerance), on c, x ahead along c, body distance within
        [15 ft, 50 ft]. So a stop in the band happened and no approach-start observation followed it.
    e8 (surrogate, operationalization): no road user r with `ru_rail_vehicle r`,
        `prim_closest_approach_within s r p.conflict_horizon` and
        `prim_closest_approach_distance s r p.conflict_horizon < p.conflict_clearance`.
  No reading beyond the record's was chosen; no narrowing is declared.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_557_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's own figures (span e5): 50 feet and 15 feet. -/
def fiftyFeet : Term := .lit (Units.feet 50) .metre
def fifteenFeet : Term := .lit (Units.feet 15) .metre

/-- Variables: the crossing `x`, the carrier `c` s comes from, the stop sign `d`, an intersection `i`,
    a road user `r` in conflict. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vD : Arg := .var "d"
def vI : Arg := .var "i"
def vR : Arg := .var "r"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s's footprint overlaps the carrier c. -/
def onC : Formula := .atom "rel_occupies" [vS, vC] []

/-- The body distance from s to the crossing x (st.region_geometry). -/
def distX : Term := .measure "st_region_geometry_distance" [vS, vX]

/-- The crossing x lies ahead of s along c's designated direction (prim.region_offset_along). -/
def xAheadAlongC : Formula :=
  .cmp (.quantity "prim_region_offset_along" [vS, vX, vC] []) .gt zeroMetres

/-- The approach start: s on c, x ahead along c, its body more than 50 ft from x. -/
def farFromX : Formula :=
  .and onC (.and xAheadAlongC (.cmp distX .gt fiftyFeet))

/-- e6 (with e5's qualifications): s at rest on c, x ahead along c, its body within 50 ft and not
    less than 15 ft from x. -/
def stopInBand : Formula :=
  .and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.and onC
      (.and xAheadAlongC
        (.and (.cmp distX .le fiftyFeet) (.cmp distX .ge fifteenFeet))))

/-- e6 "and afterward": since the approach start s has stopped in the band (a stop in the band, and
    no approach-start observation after it). -/
def stoppedSinceApproach : Formula := .since (.not farFromX) stopInBand

/-- e3: s overlapped c at the observation before the entry — it leaves c now, or overlaps c now and
    did not newly enter it. -/
def overlappedCBefore : Formula :=
  .or (.derived "drv_position_leaves_region" [vS, vC] [])
    (.and onC (.not (.derived "drv_position_enters_region" [vS, vC] [])))

/-- e2/e3: a stop sign governs c. -/
def stopSignGovernsC : Formula :=
  .existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [vD, vC] [])

/-- e2: c is recorded as entering no intersection (the sign is the crossing's). -/
def cEntersNoIntersection : Formula :=
  .not (.existsRegion (.lit "intersection") "i" (.atom "st_lane_enters" [vC, vI] []))

/-- The carrier s enters the crossing from, with its sign and the stop made on it. -/
def fromSignedCarrier : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and overlappedCBefore
      (.and stopSignGovernsC
        (.and cEntersNoIntersection stoppedSinceApproach)))

/-- Applicability: e1 (condition): The Department of Transportation, and local authorities with the approval of the Department of Transportation, may designate dangerous highway grade crossings of railroads; e2 (condition): and erect official traffic-control devices at such crossings directing a stop.; e3 (trigger): When such stop signs are erected; e6 (condition): and afterward -/
def applicability : Formula :=
  .existsRegion (.lit "railway_crossing") "x"
    (.and (.atom "st_railway_crossing_kind" [vX, .lit "railroad"] [])
      (.and (.derived "drv_position_enters_region" [vS, vX] [])
        fromSignedCarrier))

/-- Obligation: e7 (obligation): may proceed only upon; e8 (standard): exercising due care.
    Surrogate: no rail vehicle approaches s within the conflict horizon to a closest-approach centre
    distance below the conflict clearance. -/
def obligation : Formula :=
  .not (.existsUser "r"
    (.and (.atom "ru_rail_vehicle" [vR] [])
      (.and (.derived "prim_closest_approach_within" [vS, vR] [pConflictHorizon])
        (.cmp (.quantity "prim_closest_approach_distance" [vS, vR] [pConflictHorizon]) .lt pConflictClearance))))

def rule : Rule :=
  { id := "NRS_484B_557_o2"
    laws := ["NRS-484B-557"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "due care"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within", "ru.rail_vehicle"]
          params := ["p.conflict_horizon", "p.conflict_clearance"]
          convention := "traffic-conflict technique: proceeding onto the crossing with due care is read as entering it while no rail vehicle (ru.rail_vehicle) approaches s within the time-to-collision horizon p.conflict_horizon to a closest-approach centre distance below p.conflict_clearance"
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_557_o2
