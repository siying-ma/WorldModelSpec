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
    e3: atoms ['dev.stop_sign', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    e4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e6: atoms ['st.region_geometry', 'prim.region_offset_along'], derived ['drv.motion.at_rest']
    e7: atoms ['rel.occupies', 'st.railway_crossing'], derived ['drv.position.enters_region']

  How each is written:
    e4: `ru_aggregate s DEF-NRS-484A-320::vehicle`, the class of `s`.
    e1/e7: a region x of kind railway_crossing (`st_railway_crossing x`) whose kind is railroad
        (`st_railway_crossing_kind x railroad`), entered by s at the observation
        (`drv_position_enters_region s x`).
    e2/e3: a travel region c (`st_travel_region c`) that s's footprint overlaps (e3,
        `rel_occupies s c`) and overlapped at the observation before (s did not newly enter c:
        not `drv_position_enters_region s c`), governed by a stop sign
        (`dev_stop_sign d`, `dev_governs d c`), and recorded as entering no intersection (every
        intersection i: not `st_lane_enters c i`).
    e6: "afterward": since the approach start — an observation at which s overlaps c, x lies ahead
        along c (`prim_region_offset_along s x c > 0`) and s's body is more than 50 ft from x
        (`st_region_geometry_distance s x`) — s has been at rest (`drv_motion_at_rest`) on c with
        its body at most 50 ft and at least 15 ft from x, x ahead along c. Written as
        `since (not approachStart) stoppedInBand`: a stop in the band at some observation, and no
        approach start from it up to the judged one. The figures 50 ft and 15 ft are the law's own
        (span e5), written through `Units.feet`.
    e8: the node's surrogate: no road user r with `ru_rail_vehicle r` approaches s within
        p.conflict_horizon (`prim_closest_approach_within s r`) to a closest-approach centre
        distance below p.conflict_clearance (`prim_closest_approach_distance s r`).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_557_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantified variables: the crossing, the carrier, the sign, an intersection, a road user. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vD : Arg := .var "d"
def vI : Arg := .var "i"
def vR : Arg := .var "r"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The law's figures (span e5): 50 feet and 15 feet. -/
def fiftyFeet : Term := .lit (Units.feet 50) .metre
def fifteenFeet : Term := .lit (Units.feet 15) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s's footprint overlaps the carrier c. -/
def onC : Formula := .atom "rel_occupies" [vS, vC] []

/-- s overlaps c here (e3) and overlapped it at the previous observation: it overlaps c and did
    not newly enter it (`drv_position_enters_region s c` false). -/
def onCBefore : Formula :=
  .and onC (.not (.derived "drv_position_enters_region" [vS, vC] []))

/-- s's body to the crossing x (st.region_geometry). -/
def distToX : Term := .measure "st_region_geometry_distance" [vS, vX]

/-- x lies ahead of s along c's designated direction. -/
def xAheadAlongC : Formula :=
  .cmp (.quantity "prim_region_offset_along" [vS, vX, vC] []) .gt zeroMetres

/-- A stop sign governs c (e2, e3). -/
def stopSignGovernsC : Formula :=
  .existsDevice (.lit "stop_sign") "d"
    (.and (.atom "dev_stop_sign" [vD] []) (.atom "dev_governs" [vD, vC] []))

/-- c is recorded as entering no intersection (e2). -/
def entersNoIntersection : Formula :=
  .forallRegion (.lit "intersection") "i" (.not (.atom "st_lane_enters" [vC, vI] []))

/-- The approach start: s on c, x ahead along c, s's body more than 50 ft from x. -/
def approachStart : Formula :=
  .and onC (.and xAheadAlongC (.cmp distToX .gt fiftyFeet))

/-- The stop the preceding words require: s at rest on c, its body at most 50 ft and at least
    15 ft from x, x ahead along c. -/
def stoppedInBand : Formula :=
  .and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.and onC
      (.and (.cmp distToX .le fiftyFeet)
        (.and (.cmp distToX .ge fifteenFeet) xAheadAlongC)))

/-- "and afterward": since the approach start, s has made that stop. -/
def afterStop : Formula := .since (.not approachStart) stoppedInBand

/-- Applicability: e1 (condition): The Department of Transportation, and local authorities with the approval of the Department of Transportation, may designate dangerous highway grade crossings of railroads; e2 (condition): and erect official traffic-control devices at such crossings directing a stop.; e3 (trigger): When such stop signs are erected; e6 (condition): and afterward -/
def applicability : Formula :=
  .existsRegion (.lit "railway_crossing") "x"
    (.and (.atom "st_railway_crossing" [vX] [])
      (.and (.atom "st_railway_crossing_kind" [vX, .lit "railroad"] [])
        (.and (.derived "drv_position_enters_region" [vS, vX] [])
          (.existsRegion (.lit "travel_region") "c"
            (.and (.atom "st_travel_region" [vC] [])
              (.and onCBefore
                (.and stopSignGovernsC
                  (.and entersNoIntersection afterStop))))))))

/-- Obligation: e7 (obligation): may proceed only upon; e8 (standard): exercising due care. -/
def obligation : Formula :=
  .forallUser "r"
    (.implies (.atom "ru_rail_vehicle" [vR] [])
      (.not (.and (.derived "prim_closest_approach_within" [vS, vR] [pConflictHorizon])
        (.cmp (.quantity "prim_closest_approach_distance" [vS, vR] [pConflictHorizon])
          .lt pConflictClearance))))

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
    residues := []
    narrowings := []
    surrogate := true
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_557_o2
