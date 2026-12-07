/-
  NRS_484B_363_1 — NRS-484B-363-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b0 (boilerplate): 1.
    s1 (subject): A person
    o1 (obligation): shall not drive a motor vehicle at a speed in excess of 15 miles per hour
    c1 (condition): in an area designated as a school zone
    xa (exception): except: (a) On a day on which school is not in session
    xb (exception): (b) During the period from a half hour after school is no longer in operation to a half hour before school is next in operation
    xc1 (exception): (c) If the zone is designated by an operational speed limit beacon
    xc2 (exception): during the hours when the pupils of the school are in class
    xc3 (exception): and the yellow lights of the speed limit beacon are not flashing in the manner which indicates that the speed limit is in effect
    xd1 (exception): or (d) If the zone is not designated by an operational speed limit beacon
    xd2 (exception): during the times when the sign designating the school zone indicates that the speed limit is not in effect
    d9 (definitional): 9. As used in this section, “speed limit beacon” means a device which is used in conjunction with a sign and equipped with two or more yellow lights that flash alternately to indicate when the speed limit in a school zone or school crossing zone is in effect

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    o1: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle', 'kin.speed'], derived []
    c1: atoms ['dev.zone_sign', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    xc1: atoms ['dev.speed_limit_beacon', 'dev.governs', 'st.travel_region'], derived []
    xc3: atoms ['dev.speed_limit_beacon'], derived []
    xd1: atoms ['dev.speed_limit_beacon', 'dev.governs'], derived []
    xd2: atoms ['dev.zone_sign', 'prim.conditions_hold', 'dev.governs'], derived []
    d9: atoms ['dev.speed_limit_beacon'], derived []

  Literals the text states (each written through its Units constructor):
    o1: 15 mph — 15 miles per hour

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    s1: ru_subject s, conjoined in the applicability (s is the road user judged).
    o1: the binder s, classed by ru_aggregate DEF-NRS-484A-130::motor_vehicle; the duty is
      kin_speed s ≤ 15 mph (Units.mph 15, m/s) — "in excess of" is violated strictly above.
    c1: existsRegion travel_region r, existsDevice zone_sign z: z's kind is school, z is not an
      end sign, z governs r, s occupies r.
    xa, xb: the assumptions declared false lift the duty: applicability carries the assumption.
    xc1–xc3: some speed_limit_beacon governs r ∧ asm.pupils_in_class_hours ∧ every beacon
      governing r is not flashing — negated in the applicability.
    xd1–xd2: no speed_limit_beacon governs r ∧ ¬ prim_conditions_hold z s — negated.
    The exceptions are inside the quantifiers over r and z, as the record's applicability reads.
    No choice beyond the record's reading was made.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_363_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-- The quantified travel region, zone sign and beacon. -/
def vR : Arg := .var "r"
def vZ : Arg := .var "z"
def vB : Arg := .var "b"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- c1: z is a school zone sign, not an end sign, governing r, and s's footprint overlaps r. -/
def schoolZone : Formula :=
  .and (.atom "dev_zone_sign_kind" [vZ, .lit "school"] [])
    (.and (.not (.atom "dev_zone_sign_end" [vZ] []))
      (.and (.atom "dev_governs" [vZ, vR] []) (.atom "rel_occupies" [vS, vR] [])))

/-- xc1 / xd1: some speed limit beacon governs r. -/
def beaconGoverns : Formula :=
  .existsDevice (.lit "speed_limit_beacon") "b" (.atom "dev_governs" [vB, vR] [])

/-- xc3: no beacon governing r is flashing. -/
def noBeaconFlashing : Formula :=
  .forallDevice (.lit "speed_limit_beacon") "b"
    (.implies (.atom "dev_governs" [vB, vR] [])
      (.not (.atom "dev_speed_limit_beacon_flashing" [vB] [])))

/-- (a): the trace declares the observations on a day school is not in session. -/
def excA : Formula := .not (.asm "asm.school_session_day")

/-- (b): the trace declares the observations outside the half-hour operating period. -/
def excB : Formula := .not (.asm "asm.school_operation_half_hour_period")

/-- (c): xc1 ∧ xc2 ∧ xc3. -/
def excC : Formula :=
  .and beaconGoverns (.and (.asm "asm.pupils_in_class_hours") noBeaconFlashing)

/-- (d): xd1 ∧ xd2 — no beacon governs r and z's conditions do not hold for s. -/
def excD : Formula :=
  .and (.not beaconGoverns) (.not (.derived "prim_conditions_hold" [vZ, vS] []))

/-- Applicability: for some travel region r and school zone sign z governing it that s occupies,
    none of the exceptions (a)–(d) holds (each lifts_duty, negated). -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] []) <|
  .existsRegion (.lit "travel_region") "r"
    (.existsDevice (.lit "zone_sign") "z"
      (.and schoolZone
        (.and (.not excA)
          (.and (.not excB)
            (.and (.not excC) (.not excD))))))

/-- Obligation: o1 — s's speed is at most 15 miles per hour. -/
def obligation : Formula :=
  .cmp (.measure "kin_speed" [vS]) .le (.lit (Units.mph 15) .metrePerSecond)

def rule : Rule :=
  { id := "NRS_484B_363_1"
    laws := ["NRS-484B-363-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.school_session_day", "asm.school_operation_half_hour_period", "asm.pupils_in_class_hours"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_363_1
