/-
  NRS_484B_557_o2 — NRS-484B-557

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    x1 (condition): The Department of Transportation, and local authorities with the approval of the Department of Transportation, may designate dangerous highway grade crossings of railroads
    x2 (condition): and erect official traffic-control devices at such crossings directing a stop.
    x3 (trigger): When such stop signs are erected
    x4 (subject): the driver of any vehicle
    x5 (condition): shall stop within 50 feet but not less than 15 feet from the nearest track of such a grade crossing
    x6 (obligation): and afterward may proceed only upon exercising
    x7 (standard): due care

  Elements (span → atoms, derived):
    x1: atoms ['st.railway_crossing'], derived []
    x2: atoms ['dev.stop_sign', 'dev.governs', 'st.travel_region'], derived []
    x3: atoms ['dev.stop_sign', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.railway_crossing', 'st.highway', 'st.on_way', 'prim.region_offset_along'], derived []
    x4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    x5: atoms ['st.region_geometry', 'st.railway_crossing', 'prim.region_offset_along', 'rel.occupies', 'st.travel_region'], derived ['drv.motion.at_rest']
    x6: atoms ['st.region_geometry', 'rel.occupies', 'st.railway_crossing'], derived ['drv.motion.at_rest']

  How each is written:
    x4: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the class of `s`.
    x1: a region `r` of kind `railway_crossing` whose kind attribute is `railroad`
        (`st_railway_crossing_kind`), lying on a `highway` region `h` (`st_on_way r h`).
    x2/x3: `governedCarrierAhead`: a `travel_region` `c` on the same highway `h`, governed by some
        `stop_sign` device `d` (`dev_governs d c`), occupied by `s` (`rel_occupies s c`), with `r`
        ahead of `s` along `c` (`prim_region_offset_along s r c > 0`).
    x5: `stopInBand`: `s` at rest (`drv_motion_at_rest`, `p.halt_speed_tolerance`), its body at a
        ground distance (`st_region_geometry_distance s r`) of at least 15 ft and at most 50 ft from
        `r`, with `governedCarrierAhead`.
    x6: `notYetPassed`: `s` within 50 ft of `r` with `governedCarrierAhead`, or its footprint
        overlapping `r` (`rel_occupies s r`). The applicability is `s` not at rest now and
        `notYetPassed since stopInBand` (some earlier or current observation with the stop, and
        `notYetPassed` at every observation after it up to and including the judged one).
    x7: obligation: no road user `u` other than `s` approaches `s` within `p.conflict_horizon`
        (`prim_closest_approach_within s u`) to a closest-approach centre distance
        (`prim_closest_approach_distance s u`) below `p.conflict_clearance` (surrogate).

  Literals the text states (each written through its Units constructor):
    x5: 50 ft — 50 feet
    x5: 15 ft — 15 feet

  No choice beyond the record's applicability and obligation was made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_557_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables: the crossing, its highway, the governed carrier, the stop sign, the other
    road user. -/
def vR : Arg := .var "r"
def vH : Arg := .var "h"
def vC : Arg := .var "c"
def vD : Arg := .var "d"
def vU : Arg := .var "u"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- x5: the text's literals. -/
def fifteenFeet : Term := .lit (Units.feet 15) .metre
def fiftyFeet : Term := .lit (Units.feet 50) .metre

/-- x4: the vehicle at rest (DEF-NRS-484A-255). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Ground distance from the body of `s` to the crossing `r`. -/
def distToCrossing : Term := .measure "st_region_geometry_distance" [vS, vR]

/-- x2/x3: `s` occupies a travel region `c` on the crossing's highway `h`, governed by a stop sign,
    with the crossing `r` ahead of `s` along `c`. -/
def governedCarrierAhead : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "st_on_way" [vC, vH] [])
      (.and (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [vD, vC] []))
        (.and (.atom "rel_occupies" [vS, vC] [])
          (.cmp (.quantity "prim_region_offset_along" [vS, vR, vC] []) .gt zeroMetres))))

/-- x5: the required stop, at rest within the band of 15 to 50 ft from the crossing. -/
def stopInBand : Formula :=
  .and atRest
    (.and (.cmp distToCrossing .ge fifteenFeet)
      (.and (.cmp distToCrossing .le fiftyFeet) governedCarrierAhead))

/-- x6: `s` has not yet passed the crossing: within 50 ft of it on the governed approach, or on it. -/
def notYetPassed : Formula :=
  .or (.and (.cmp distToCrossing .le fiftyFeet) governedCarrierAhead)
    (.atom "rel_occupies" [vS, vR] [])

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: x1 (condition): The Department of Transportation, and local authorities with the approval of the Department of Transportation, may designate dangerous highway grade crossings of railroads; x2 (condition): and erect official traffic-control devices at such crossings directing a stop.; x3 (trigger): When such stop signs are erected; x5 (condition): shall stop within 50 feet but not less than 15 feet from the nearest track of such a grade crossing -/
def applicability : Formula :=
  .and (.not atRest)
    (.existsRegion (.lit "railway_crossing") "r"
      (.existsRegion (.lit "highway") "h"
        (.and (.atom "st_railway_crossing_kind" [vR, .lit "railroad"] [])
          (.and (.atom "st_on_way" [vR, vH] [])
            (.since notYetPassed stopInBand)))))

/-- Obligation: x6 (obligation): and afterward may proceed only upon exercising; x7 (standard): due care -/
def obligation : Formula :=
  .not (.existsUser "u"
    (.and (.not (.same vU vS))
      (.and (.derived "prim_closest_approach_within" [vS, vU] [pConflictHorizon])
        (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pConflictHorizon]) .lt
          pConflictClearance))))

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
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance"]
          convention := "s proceeds with due care where no other road user (a train included) approaches s within p.conflict_horizon (prim.closest_approach_within) to a closest-approach centre distance (prim.closest_approach_distance) below p.conflict_clearance: proceeding into a serious traffic conflict is the want of care the outcome shows"
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := true
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_557_o2
