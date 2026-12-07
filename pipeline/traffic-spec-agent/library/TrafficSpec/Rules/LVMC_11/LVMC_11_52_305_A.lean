/-
  LVMC_11_52_305_A — LVMC-11-52-305-A

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (reference): (A) Except as otherwise provided in this Section
    s2 (exception): or as permitted by posted sign
    s3 (subject): it is unlawful for a person to
    s4 (obligation): stand, park or store
    s5 (condition): upon any
    s6 (condition): street
    s7 (condition): adjacent to a residence district, public school or public park
    s8 (subject): a commercial vehicle, recreational vehicle, trailer, or any combination of vehicle and trailer
    s9 (condition): having an overall length of twenty-four feet or more
    s10 (condition): or an unladen weight in excess of eight thousand pounds
    s11 (definitional): For purposes of the preceding sentence, a "residence district" means the territory contiguous to a street, not comprising a business district, in which the parcels abutting such street for a distance of three hundred feet or more are mainly occupied by dwellings or by dwellings and buildings in use for residence
    s12 (exception): (B) The provisions of Subsection (A) do not apply to a commercial vehicle that is
    s13 (exception): (1) Parked in front of property from which or to which goods or passengers are being picked up or delivered
    s14 (standard): but only for that period of time during which goods or passengers are being expeditiously loaded or unloaded
    s15 (exception): or (2) Being used in conjunction with the performance of service, repair, construction or similar essential use within the immediate neighborhood

  Elements (span → atoms, derived):
    s2: atoms ['dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region'], derived []
    s3: atoms ['ru.subject'], derived []
    s4: atoms [], derived ['drv.motion.standing']
    s5: atoms ['rel.occupies', 'st.highway'], derived []
    s8: atoms ['ru.aggregate=DEF-LVMC-11-02-070::commercial_vehicle', 'ru.aggregate=DEF-LVMC-11-02-110::recreational_vehicle', 'ru.aggregate=DEF-LVMC-11-02-170::trailer', 'ru.vehicle_combination', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s9: atoms ['kin.extent'], derived []
    s10: atoms ['ru.unladen_mass'], derived []
    s12: atoms ['ru.aggregate=DEF-LVMC-11-02-070::commercial_vehicle'], derived []
    s13: atoms ['sig.door_open'], derived ['drv.motion.at_rest']

  Literals the text states (each written through its Units constructor):
    s9: 24 ft — twenty-four feet
    s10: 8000 lb — eight thousand pounds

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    class: ru_aggregate(s, DEF-NRS-484A-320::vehicle).
    s3: ru_subject(s) conjoined into the applicability.
    s8: a disjunction of the three admitted aggregates and ru_vehicle_combination.
    s9/s10: kin_extent length ≥ 24 ft (Units.feet) OR ru_unladen_mass > 8000 lb (Units.pounds),
      the text's "or" between the two size conditions.
    s5: some highway region s occupies (rel_occupies over the kind `highway`).
    s6, s7/s11: the two declared assumptions.
    s2 (lifts_duty): negated in the applicability — some travel region s occupies is governed by a
      regulatory sign of code parking_permitted whose conditions hold for s (prim_conditions_hold).
      Region anchored by rel_occupies, the device by dev_governs to that region.
    s12 (lifts_duty): negated, read only with the commercial-vehicle aggregate, over the two limbs:
      s13+s14: drv.motion.at_rest ∧ sig_door_open (traffic or curb side) ∧
        Term.sinceRise(drv.motion.at_rest) ≤ p.commercial_loading_dwell_time (the at-rest conjunct
        guarantees the onset exists);
      s15: .fact fact.essential_work_nearby [s].
    s4: obligation ¬ drv.motion.standing(s, p.halt_speed_tolerance).
  No choice beyond the record's own was made: no narrowing is declared.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_305_A

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCommercialLoadingDwellTime : Term := .param "p.commercial_loading_dwell_time"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s3: the road user whose conduct the rule judges. -/
def isSubject : Formula := .atom "ru_subject" [vS] []

/-- s8 / s12: a commercial vehicle (admitted aggregate). -/
def isCommercial : Formula := .atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-070::commercial_vehicle"] []

/-- s8: a commercial vehicle, recreational vehicle, trailer, or combination of vehicle and trailer. -/
def listedKind : Formula :=
  .or isCommercial
    (.or (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-110::recreational_vehicle"] [])
      (.or (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-170::trailer"] [])
        (.atom "ru_vehicle_combination" [vS] [])))

/-- s9: overall length of twenty-four feet or more (the text's literal). -/
def longEnough : Formula :=
  .cmp (.measure "kin_extent" [vS, .lit "length"]) .ge (.lit (Units.feet 24) .metre)

/-- s10: unladen weight in excess of eight thousand pounds (the text's literal). -/
def heavyEnough : Formula :=
  .cmp (.measure "ru_unladen_mass" [vS]) .gt (.lit (Units.pounds 8000) .kilogram)

/-- s5: upon a street — the footprint overlaps some highway (its whole width). -/
def onStreet : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- s2: permitted by a posted parking_permitted regulatory sign governing a travel region the
    vehicle occupies, its conditions holding for the vehicle. -/
def permittedBySign : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsDevice (.lit "regulatory_sign") "d"
        (.and (.atom "dev_regulatory_sign_code" [.var "d", .lit "parking_permitted"] [])
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
            (.derived "prim_conditions_hold" [.var "d", vS] [])))))

/-- drv.motion.at_rest of the subject. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- sig.door_open on either side. -/
def doorOpen : Formula :=
  .or (.atom "sig_door_open" [vS, .lit "traffic"] []) (.atom "sig_door_open" [vS, .lit "curb"] [])

/-- s13 + s14: at rest with a door open, and the time since it came to rest at most the dwell time. -/
def loading : Formula :=
  .and atRest (.and doorOpen (.cmp (.sinceRise atRest) .le pCommercialLoadingDwellTime))

/-- s15: the declared essential work nearby. -/
def essentialWork : Formula := .fact "fact.essential_work_nearby" [vS]

/-- s12: subsection (B), read only for a commercial vehicle. -/
def subsectionB : Formula := .and isCommercial (.or loading essentialWork)

/-- Applicability: s2 (exception, lifts_duty: negated): or as permitted by posted sign; s5 (condition): upon any; s6 (condition): street; s7 (condition): adjacent to a residence district, public school or public park; s9 (condition): having an overall length of twenty-four feet or more; s10 (condition): or an unladen weight in excess of eight thousand pounds; s12 (exception, lifts_duty: negated): (B) The provisions of Subsection (A) do not apply to a commercial vehicle that is; s13 (exception, lifts_duty: negated): (1) Parked in front of property from which or to which goods or passengers are being picked up or delivered; s15 (exception, lifts_duty: negated): or (2) Being used in conjunction with the performance of service, repair, construction or similar essential use within the immediate neighborhood -/
def applicability : Formula :=
  .and isSubject
    (.and listedKind
      (.and (.or longEnough heavyEnough)
        (.and onStreet
          (.and (.asm "asm.within_city_limits")
            (.and (.asm "asm.street_adjacent_to_residence_school_or_park")
              (.and (.not permittedBySign) (.not subsectionB)))))))

/-- Obligation: s4 (obligation): stand, park or store; s14 (standard): but only for that period of time during which goods or passengers are being expeditiously loaded or unloaded -/
def obligation : Formula := .not (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])

def rule : Rule :=
  { id := "LVMC_11_52_305_A"
    laws := ["LVMC-11-52-305-A"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.within_city_limits", "asm.street_adjacent_to_residence_school_or_park", "asm.street_adjacent_to_residence_school_or_park"]
    intentions := []
    facts := ["fact.essential_work_nearby"]
    operationalizations :=
      [ { standard := "only for that period of time during which goods or passengers are being expeditiously loaded or unloaded"
          concepts := ["drv.motion.at_rest", "kin.time", "sig.door_open"]
          params := ["p.commercial_loading_dwell_time", "p.halt_speed_tolerance"]
          convention := "commercial curbside dwell time: the halt with a door open counts as expeditious loading or unloading only while the time since the vehicle came to rest (Term.sinceRise of drv.motion.at_rest, read from kin.time) is at most the dwell time of a curbside delivery or collection taken from urban freight dwell-time studies"
          surrogate := false } ]
    residues := ["'this Section' is LVMC 11.52.305; the only other provision of it supplied to the corpus is subsection (B), which this line carries in its own exception spans s12 to s15; no other node of the section exists in the corpus or the library, so the rest of the section is outside the corpus and nothing further is composed"]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_52_305_A
