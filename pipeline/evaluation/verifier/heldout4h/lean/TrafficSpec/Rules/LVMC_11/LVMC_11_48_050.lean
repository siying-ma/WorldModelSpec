/-
  LVMC_11_48_050 — LVMC-11-48-050

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (subject): No vehicle
    e2 (subject): in excess of eight thousand pounds unladen weight
    e3 (obligation): shall be operated or moved
    e4 (condition): upon any
    e4b (condition): street
    e5 (exception): (other than a truck route)
    e6 (condition): in any residence district
    e7 (condition): between the hours of seven p.m. and six a.m.
    e8 (exception): provided, however, that the Department of Public Works may, at its discretion, upon application in writing, issue a special permit in writing authorizing the applicant to operate or move such vehicle between the hours of seven p.m. and six a.m. In issuing such permit, the Department may impose such conditions thereon, such as routes to be followed, time of operation or movement, or other matters, as it deems necessary or desirable

  Elements (span → atoms, derived):
    e1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e2: atoms ['ru.unladen_mass'], derived []
    e3: atoms [], derived ['drv.motion.at_rest']
    e4: atoms ['rel.occupies', 'st.highway'], derived []
    e5: atoms ['dev.regulatory_sign', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []

  Literals the text states (each written through its Units constructor):
    e2: 8000 lb — eight thousand pounds

  How each span is written:
    e1: the class of s, `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    e2: `ru_unladen_mass s > 8000 lb` (the literal through `Units.pounds`, compared in kilograms),
        strictly greater ("in excess of").
    e4: some highway region h whose footprint s overlaps: `∃ h:highway. rel_occupies s h`.
    e4b, e6, e7: the declared assumptions, conjoined.
    e5 (lifts_duty, negated in the applicability): no travel region r that s occupies is governed
        by a regulatory sign d of code truck_route:
        `¬ ∃ r:travel_region. rel_occupies s r ∧ ∃ d:regulatory_sign. dev_governs d r ∧ code d = truck_route`.
        It speaks of the travel region occupied, not of the highway selection of e4; the obligation
        reads no region, so nothing is restated there.
    e8 (lifts_duty, negated in the applicability): `¬ fact.special_movement_permit [s]`.
    e3: the obligation, `drv_motion_at_rest s p.halt_speed_tolerance`.
  Case `heavy_vehicle_on_residence_street_at_night` (requires halt): its situation is the whole
  applicability, so `when` is `tt`; `shown` is the obligation.

  No choice was left open beyond what the record states; no narrowing of this session's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_48_050

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- e2: eight thousand pounds, the law's literal. -/
def eightThousandPounds : Term := .lit (Units.pounds 8000) .kilogram

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- e2: unladen weight in excess of eight thousand pounds. -/
def heavy : Formula :=
  .cmp (.measure "ru_unladen_mass" [vS]) .gt eightThousandPounds

/-- e4: upon any street (as a way, a highway). -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- e5: on a truck route — a travel region s occupies governed by a truck_route regulatory sign. -/
def onTruckRoute : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsDevice (.lit "regulatory_sign") "d"
        (.and (.atom "dev_governs" [.var "d", .var "r"] [])
          (.atom "dev_regulatory_sign_code" [.var "d", .lit "truck_route"] []))))

/-- e8: the special movement permit. -/
def permitted : Formula := .fact "fact.special_movement_permit" [vS]

/-- Applicability: e4 (condition): upon any; e4b (condition): street; e5 (exception, lifts_duty: negated): (other than a truck route); e6 (condition): in any residence district; e7 (condition): between the hours of seven p.m. and six a.m.; e8 (exception, lifts_duty: negated): provided, however, that the Department of Public Works may, at its discretion, upon application in writing, issue a special permit in writing authorizing the applicant to operate or move such vehicle between the hours of seven p.m. and six a.m. In issuing such permit, the Department may impose such conditions thereon, such as routes to be followed, time of operation or movement, or other matters, as it deems necessary or desirable -/
def applicability : Formula :=
  .and heavy
    (.and onHighway
      (.and (.not onTruckRoute)
        (.and (.asm "asm.within_city_limits")
          (.and (.asm "asm.in_residence_district")
            (.and (.asm "asm.between_seven_pm_and_six_am")
              (.not permitted))))))

/-- Obligation: e3 (obligation): shall be operated or moved -/
def obligation : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

def rule : Rule :=
  { id := "LVMC_11_48_050"
    laws := ["LVMC-11-48-050"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "heavy_vehicle_on_residence_street_at_night"
          kind := .requires .halt
          shown := obligation
          when := .tt } ]
    assumptions := ["asm.within_city_limits", "asm.in_residence_district", "asm.between_seven_pm_and_six_am"]
    intentions := []
    facts := ["fact.special_movement_permit"]
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_48_050
