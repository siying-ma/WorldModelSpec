/-
  LVMC_11_52_305_A — LVMC-11-52-305-A

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    p1 (reference): (A) Except as otherwise provided in this Section
    p2 (exception): or as permitted by posted sign,
    p3 (subject): it is unlawful for a person
    p4 (obligation): to stand, park or store,
    p5 (condition): upon any
    p6 (condition): street
    p7 (condition): adjacent to a residence district,
    p8 (condition): public school or public park,
    p9 (subject): a commercial vehicle,
    p10 (subject): trailer,
    p11 (subject): or any combination of vehicle and trailer
    p12 (condition): having an overall length of twenty-four feet or more
    p13 (condition): or an unladen weight in excess of eight thousand pounds.
    p14 (condition): For purposes of the preceding sentence, a "residence district" means the territory contiguous to a street, not comprising a business district, in which the parcels abutting such street for a distance of three hundred feet or more are mainly occupied by dwellings or by dwellings and buildings in use for residence.
    p15 (exception): (B) The provisions of Subsection (A) do not apply to a commercial vehicle that is:
    p16 (exception): (1) Parked in front of property from which or to which goods or passengers are being picked up or delivered,
    p17 (standard): but only for that period of time during which goods or passengers are being expeditiously loaded or unloaded;
    p18 (exception): or (2) Being used in conjunction with the performance of service, repair, construction or similar essential use within the immediate neighborhood.

  Elements (span → atoms, derived):
    p2: atoms ['dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region'], derived []
    p3: atoms ['ru.subject'], derived []
    p4: atoms [], derived ['drv.motion.standing']
    p5: atoms ['rel.occupies', 'st.highway'], derived []
    p9: atoms ['ru.aggregate=DEF-LVMC-11-02-070::commercial_vehicle'], derived []
    p10: atoms ['ru.aggregate=DEF-LVMC-11-02-170::trailer'], derived []
    p11: atoms ['ru.vehicle_combination', 'ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.aggregate=DEF-LVMC-11-02-170::trailer'], derived []
    p12: atoms ['kin.extent'], derived []
    p13: atoms ['ru.unladen_mass'], derived []
    p15: atoms ['ru.aggregate=DEF-LVMC-11-02-070::commercial_vehicle'], derived []
    p16: atoms ['sig.door_open'], derived ['drv.motion.at_rest']

  Literals the text states (each written through its Units constructor):
    p12: 24 ft — twenty-four feet
    p13: 8000 lb — eight thousand pounds

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    class (p9, p10, p11): ru_aggregate commercial_vehicle ∨ ru_aggregate trailer ∨
      (ru_vehicle_combination ∧ ru_aggregate DEF-NRS-484A-320::vehicle).
    p3: ru_subject s, in the applicability.
    p12 ∨ p13: kin_extent(s, length) ≥ 24 ft ∨ ru_unladen_mass(s) > 8000 lb (one disjunction,
      read of every class of the binder).
    p5: some highway region s occupies (existsRegion "highway", rel_occupies).
    p6, p7/p14, p8: asm.within_city_limits ∧ (asm.in_residence_district ∨
      asm.adjacent_to_public_school_or_park).
    p2 (lifts_duty, negated): no regulatory sign of code parking_permitted, whose conditions hold
      for s (prim_conditions_hold), governs a travel region s occupies.
    p15–p18 (lifts_duty, negated): ¬(commercial_vehicle ∧ (loading ∨ fact.essential_work_nearby)),
      loading = drv_motion_at_rest ∧ sig_door_open (either side) ∧
      sinceRise(drv_motion_at_rest) ≤ p.commercial_loading_dwell_time (p17's operationalization;
      kin.time is read through the elapsed-time term).
    p4: obligation ¬ drv_motion_standing(s, p.halt_speed_tolerance).
  No choice beyond the record's was made; `narrowings` is empty.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_305_A

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCommercialLoadingDwellTime : Term := .param "p.commercial_loading_dwell_time"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's literals (p12, p13), each through its Units constructor. -/
def twentyFourFeet : Term := .lit (Units.feet 24) .metre
def eightThousandPounds : Term := .lit (Units.pounds 8000) .kilogram

/-- p9, p15: s is of the admitted aggregate DEF-LVMC-11-02-070::commercial_vehicle. -/
def commercialVehicle : Formula :=
  .atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-070::commercial_vehicle"] []

/-- p10: s is of the admitted aggregate DEF-LVMC-11-02-170::trailer (tracked on its own). -/
def trailer : Formula :=
  .atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-170::trailer"] []

/-- p11: a vehicle combination tracked as one body, a vehicle (DEF-NRS-484A-320::vehicle). -/
def combination : Formula :=
  .and (.atom "ru_vehicle_combination" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Class of `s`: ru.aggregate=DEF-LVMC-11-02-070::commercial_vehicle, ru.aggregate=DEF-LVMC-11-02-170::trailer, ru.vehicle_combination -/
def clsS : Formula := .or commercialVehicle (.or trailer combination)

/-- p12 or p13: overall length of twenty-four feet or more, or unladen mass above eight thousand
    pounds (series qualifier: read of each of the three road users). -/
def sizeOrWeight : Formula :=
  .or (.cmp (.measure "kin_extent" [vS, .lit "length"]) .ge twentyFourFeet)
      (.cmp (.measure "ru_unladen_mass" [vS]) .gt eightThousandPounds)

/-- p5: s's footprint overlaps a highway. -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- p6, p7, p8, p14: the declared place of the scene. -/
def declaredPlace : Formula :=
  .and (.asm "asm.within_city_limits")
       (.or (.asm "asm.in_residence_district") (.asm "asm.adjacent_to_public_school_or_park"))

/-- p2: a parking_permitted regulatory sign whose conditions hold for s governs a travel region
    s's footprint overlaps. -/
def permittedBySign : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_regulatory_sign_code" [.var "d", .lit "parking_permitted"] [])
      (.and (.derived "prim_conditions_hold" [.var "d", vS] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- drv.motion.at_rest of s at the reading's speed tolerance. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- p16 with p17: at rest with a door open (either side), for no longer than
    p.commercial_loading_dwell_time since s came to rest (the halt's duration is the time since
    at_rest last became true). -/
def loading : Formula :=
  .and atRest
    (.and (.atom "sig_door_open" [vS] [])
          (.cmp (.sinceRise atRest) .le pCommercialLoadingDwellTime))

/-- p18: declared in use for essential work in the immediate neighbourhood. -/
def essentialWork : Formula := .fact "fact.essential_work_nearby" [vS]

/-- p15: the exceptions of (B), for a commercial vehicle only. -/
def exceptionB : Formula := .and commercialVehicle (.or loading essentialWork)

/-- Applicability: p2 (exception, lifts_duty: negated): or as permitted by posted sign,; p5 (condition): upon any; p6 (condition): street; p7 (condition): adjacent to a residence district,; p8 (condition): public school or public park,; p12 (condition): having an overall length of twenty-four feet or more; p13 (condition): or an unladen weight in excess of eight thousand pounds.; p14 (condition): For purposes of the preceding sentence, a "residence district" means the territory contiguous to a street, not comprising a business district, in which the parcels abutting such street for a distance of three hundred feet or more are mainly occupied by dwellings or by dwellings and buildings in use for residence.; p15 (exception, lifts_duty: negated): (B) The provisions of Subsection (A) do not apply to a commercial vehicle that is:; p16 (exception, lifts_duty: negated): (1) Parked in front of property from which or to which goods or passengers are being picked up or delivered,; p18 (exception, lifts_duty: negated): or (2) Being used in conjunction with the performance of service, repair, construction or similar essential use within the immediate neighborhood. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and sizeOrWeight
      (.and onHighway
        (.and declaredPlace
          (.and (.not permittedBySign) (.not exceptionB)))))

/-- Obligation: p4 (obligation): to stand, park or store,; p17 (standard): but only for that period of time during which goods or passengers are being expeditiously loaded or unloaded; -/
def obligation : Formula := .not (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])

def rule : Rule :=
  { id := "LVMC_11_52_305_A"
    laws := ["LVMC-11-52-305-A"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.within_city_limits", "asm.in_residence_district", "asm.in_residence_district", "asm.adjacent_to_public_school_or_park"]
    purposes := [.standingOrParking]
    intentions := []
    facts := ["fact.essential_work_nearby"]
    operationalizations :=
      [ { standard := "expeditiously loaded or unloaded"
          concepts := ["drv.motion.at_rest", "kin.time", "sig.door_open"]
          params := ["p.commercial_loading_dwell_time", "p.halt_speed_tolerance"]
          convention := "Upper end of observed urban commercial delivery dwell times at one address: a halt with a door open that has lasted longer than p.commercial_loading_dwell_time since the vehicle came to rest is no longer expeditious loading or unloading; the halt's duration is the time since at_rest last became true."
          surrogate := false } ]
    residues := ["Refers to the provisions of LVMC 11.52.305 that provide otherwise; subsection (B), supplied in this line, is carried by its own exception spans p15 to p18; no other subsection of the section is in the corpus."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_52_305_A
