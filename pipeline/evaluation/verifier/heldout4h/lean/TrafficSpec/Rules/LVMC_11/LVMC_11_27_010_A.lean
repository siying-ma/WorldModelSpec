/-
  LVMC_11_27_010_A — LVMC-11-27-010-A

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (obligation): (A) Except as otherwise provided in Subsection (B), it is unlawful to operate
    s2 (subject): a motorized vehicle
    s3 (condition): upon or within a right-of-way that
    s4 (condition): (1) Has been designated on an official trails plan as an equestrian trail, multi-use trail, or other trail not intended for use by motorized vehicles
    s5 (condition): (2) Has been dedicated to the City for use as such a trail
    s6 (condition): and (3) Has been posted with appropriate signs to indicate that motorized vehicles are prohibited
    s7 (exception): (B) The provisions of Subsection (A) do not apply to: (1) An emergency vehicle
    s8 (exception): (2) Any vehicle
    s9 (exception): that is being used in connection with maintenance of the right-of-way
    s10 (exception): or (3) Any motorized wheelchair or other device that is designed for and used by a mobility-impaired person

  Elements (span → atoms, derived):
    s1: atoms [], derived ['drv.motion.at_rest']
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.trailer'], derived []
    s3: atoms ['rel.occupies', 'st.travel_region'], derived []
    s4: atoms ['dev.zone_sign', 'dev.governs'], derived []
    s6: atoms ['dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold'], derived []
    s7: atoms ['ru.emergency_vehicle'], derived []
    s8: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s10: atoms ['ru.pedestrian'], derived []

  How each is written:
    s2: class of s = ru_aggregate(s, DEF-NRS-484A-320::vehicle) ∧ ¬ ru_trailer(s).
    s3: ∃ region r of kind travel_region with rel_occupies(s, r).
    s4: ∃ zone_sign z with dev_governs(z, r) ∧ dev_zone_sign_kind(z, trail).
    s5: asm.trails_dedicated_to_city, outside the region quantifier (a trace-wide assumption).
    s6: ∃ regulatory_sign d with dev_governs(d, r) ∧ code motor_vehicles_prohibited ∧
        prim_conditions_hold(d, s).
    s7, s10 (lifts_duty): ¬ ru_emergency_vehicle(s), ¬ ru_pedestrian(s), in the applicability.
    s8, s9 (lifts_duty): ¬ fact.maintenance_work_on_region(s, r), inside the selection of r, since
        it speaks of the selected region.
    s1: obligation drv_motion_at_rest(s; p.halt_speed_tolerance); it names no region, so the
        selection is not repeated there. Case on_posted_trail requires halt, shown = the same.
  No choice beyond the record's was made: no narrowings of this session.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_27_010_A

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vR : Arg := .var "r"
def vZ : Arg := .var "z"
def vD : Arg := .var "d"

/-- Class of `s` (s2): a vehicle of DEF-NRS-484A-320, and not a trailer ("motorized"). -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])
       (.not (.atom "ru_trailer" [vS] []))

/-- s4: a trail zone sign governs the region `r`. -/
def trailDesignated : Formula :=
  .existsDevice (.lit "zone_sign") "z"
    (.and (.atom "dev_governs" [vZ, vR] [])
          (.atom "dev_zone_sign_kind" [vZ, .lit "trail"] []))

/-- s6: a motor_vehicles_prohibited regulatory sign governs `r`, its conditions holding for `s`. -/
def motorVehiclesProhibitedPosted : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_governs" [vD, vR] [])
      (.and (.atom "dev_regulatory_sign_code" [vD, .lit "motor_vehicles_prohibited"] [])
            (.derived "prim_conditions_hold" [vD, vS] [])))

/-- s9 (lifts_duty, negated, of the selected region): `s` used in maintenance of `r`. -/
def maintenanceOfRegion : Formula :=
  .fact "fact.maintenance_work_on_region" [vS, vR]

/-- s3, s4, s6, s9: `s` occupies a travel region `r` posted as a trail closed to motor vehicles,
    and is not used in maintenance of that region. -/
def onPostedTrail : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, vR] [])
      (.and trailDesignated
        (.and motorVehiclesProhibitedPosted
              (.not maintenanceOfRegion))))

/-- Applicability: s3 (condition): upon or within a right-of-way that; s4 (condition): (1) Has been designated on an official trails plan as an equestrian trail, multi-use trail, or other trail not intended for use by motorized vehicles; s5 (condition): (2) Has been dedicated to the City for use as such a trail; s6 (condition): and (3) Has been posted with appropriate signs to indicate that motorized vehicles are prohibited; s7 (exception, lifts_duty: negated): (B) The provisions of Subsection (A) do not apply to: (1) An emergency vehicle; s8 (exception, lifts_duty: negated): (2) Any vehicle; s9 (exception, lifts_duty: negated): that is being used in connection with maintenance of the right-of-way; s10 (exception, lifts_duty: negated): or (3) Any motorized wheelchair or other device that is designed for and used by a mobility-impaired person -/
def applicability : Formula :=
  .and (.not (.atom "ru_emergency_vehicle" [vS] []))
    (.and (.not (.atom "ru_pedestrian" [vS] []))
      (.and (.asm "asm.trails_dedicated_to_city")
            onPostedTrail))

/-- Obligation: s1 (obligation): (A) Except as otherwise provided in Subsection (B), it is unlawful to operate -/
def obligation : Formula :=
  .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

def rule : Rule :=
  { id := "LVMC_11_27_010_A"
    laws := ["LVMC-11-27-010-A"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "on_posted_trail"
          kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
          when := .tt } ]
    purposes := [.deviceInstruction]
    assumptions := ["asm.trails_dedicated_to_city"]
    intentions := []
    facts := ["fact.maintenance_work_on_region"]
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_27_010_A
