/-
  LVMC_11_52_340 — LVMC-11-52-340

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (condition): The City Council may designate parking spaces upon City streets or in City parking facilities for the parking of City vehicles
    s2 (obligation): It is unlawful to park
    s3 (subject): a vehicle
    s4 (exception): other than a City vehicle
    s5 (condition): in any such space
    s6 (condition): that has been duly posted or marked

  Elements (span → atoms, derived):
    s1: atoms ['st.parking_space'], derived []
    s2: atoms [], derived ['drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.official_vehicle'], derived []
    s5: atoms ['rel.occupies', 'st.parking_space'], derived []
    s6: atoms ['st.parking_space'], derived []

  How each span is written:
    s3: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s4 (lifts_duty): negated in the applicability. "a City vehicle" is ru.official_vehicle of kind
        municipal: the class atom `ru_official_vehicle` conjoined with `ru_official_vehicle_kind s
        municipal`, so a road user that is decidedly no official vehicle is decidedly not excepted
        (the kind attribute alone is unobserved on such a user).
    s1, s5, s6: some region of kind parking_space whose designation is municipal (the recorded
        designation stands for the Council's designation and the posting or marking, the record's
        observable reading) that the footprint of `s` overlaps (`rel_occupies s p`).
    s2: `s` is not standing (`drv_motion_standing s` with p.halt_speed_tolerance), the record's
        observable reading of "park".
  No choice beyond the record's was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_340

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The parking space the subject occupies. -/
def vP : Arg := .var "p"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s4: a City vehicle — an official vehicle of kind municipal. -/
def cityVehicle : Formula :=
  .and (.atom "ru_official_vehicle" [vS] [])
       (.atom "ru_official_vehicle_kind" [vS, .lit "municipal"] [])

/-- s1, s5, s6: the subject's footprint overlaps a parking space of municipal designation. -/
def inMunicipalSpace : Formula :=
  .existsRegion (.lit "parking_space") "p"
    (.and (.atom "rel_occupies" [vS, vP] [])
          (.atom "st_parking_space_designation" [vP, .lit "municipal"] []))

/-- Applicability: s1 (condition): The City Council may designate parking spaces upon City streets or in City parking facilities for the parking of City vehicles; s4 (exception, lifts_duty: negated): other than a City vehicle; s5 (condition): in any such space; s6 (condition): that has been duly posted or marked -/
def applicability : Formula :=
  .and (.not cityVehicle) inMunicipalSpace

/-- Obligation: s2 (obligation): It is unlawful to park -/
def obligation : Formula :=
  .not (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])

def rule : Rule :=
  { id := "LVMC_11_52_340"
    laws := ["LVMC-11-52-340"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_340
