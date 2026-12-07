/-
  NRS_484B_363_2 — NRS-484B-363-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b0 (boilerplate): 2.
    s1 (subject): A person
    o1 (obligation): shall not drive a motor vehicle at a speed in excess of 25 miles per hour
    c1 (condition): in an area designated as a school crossing zone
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
    o1: 25 mph — 25 miles per hour

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_363_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    s1: `ru_subject s` in the applicability: s is the road user judged.
    o1: class of s is `ru_aggregate s DEF-NRS-484A-130::motor_vehicle`; the obligation is
        `kin_speed s ≤ 25 mph` (the literal through `Units.mph`, compared in m/s): "in excess of"
        is strict, so a speed equal to the figure complies.
    c1: for some travel region r (`existsRegion travel_region`) and zone sign z
        (`existsDevice zone_sign`): `dev_zone_sign_kind z school_crossing`, not
        `dev_zone_sign_end z`, `dev_governs z r`, `rel_occupies s r`.
    xa: lifts_duty, negated: `asm.school_session_day` must hold.
    xb: lifts_duty, negated: `asm.school_operation_half_hour_period` must hold.
    xc1–xc3 (exception (c)), negated: some speed limit beacon b governs r, and
        `asm.pupils_in_class_hours`, and no beacon b2 governing r is flashing
        (`dev_speed_limit_beacon_flashing`).
    xd1–xd2 (exception (d)), negated: no speed limit beacon governs r, and some zone sign z2 of
        kind school, not an end sign, governs r with `prim_conditions_hold z2 s` false.
    The exceptions (c) and (d) speak of the selected region r, so they sit inside the
    quantifier over r and z, as the applicability text states ("for some such r and z none of
    the exceptions holds").
    d9: the meaning of `dev.speed_limit_beacon`; nothing further is written for it.
  No reading of my own is chosen: `narrowings` is empty.
-/

def vR : Arg := .var "r"
def vZ : Arg := .var "z"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- c1: z is a school crossing zone sign, not an end sign, governing r, which s occupies. -/
def crossingZone : Formula :=
  .and (.atom "dev_zone_sign_kind" [vZ, .lit "school_crossing"] [])
    (.and (.not (.atom "dev_zone_sign_end" [vZ] []))
      (.and (.atom "dev_governs" [vZ, vR] [])
        (.atom "rel_occupies" [vS, vR] [])))

/-- xc1: some speed limit beacon governs r. -/
def beaconGoverns : Formula :=
  .existsDevice (.lit "speed_limit_beacon") "b" (.atom "dev_governs" [.var "b", vR] [])

/-- Exception (c): xc1, xc2 and xc3 — a beacon governs r, pupils are in class, and no beacon
    governing r is flashing. -/
def exceptionC : Formula :=
  .and beaconGoverns
    (.and (.asm "asm.pupils_in_class_hours")
      (.not (.existsDevice (.lit "speed_limit_beacon") "b2"
        (.and (.atom "dev_governs" [.var "b2", vR] [])
          (.atom "dev_speed_limit_beacon_flashing" [.var "b2"] [])))))

/-- Exception (d): xd1 and xd2 — no beacon governs r, and a school zone sign governing r
    indicates that the limit is not in effect (its conditions do not hold for s). -/
def exceptionD : Formula :=
  .and (.not beaconGoverns)
    (.existsDevice (.lit "zone_sign") "z2"
      (.and (.atom "dev_zone_sign_kind" [.var "z2", .lit "school"] [])
        (.and (.not (.atom "dev_zone_sign_end" [.var "z2"] []))
          (.and (.atom "dev_governs" [.var "z2", vR] [])
            (.not (.derived "prim_conditions_hold" [.var "z2", vS] []))))))

/-- Applicability: c1 (condition): in an area designated as a school crossing zone; xa (exception, lifts_duty: negated): except: (a) On a day on which school is not in session; xb (exception, lifts_duty: negated): (b) During the period from a half hour after school is no longer in operation to a half hour before school is next in operation; xc1 (exception, lifts_duty: negated): (c) If the zone is designated by an operational speed limit beacon; xc2 (exception, lifts_duty: negated): during the hours when the pupils of the school are in class; xc3 (exception, lifts_duty: negated): and the yellow lights of the speed limit beacon are not flashing in the manner which indicates that the speed limit is in effect; xd1 (exception, lifts_duty: negated): or (d) If the zone is not designated by an operational speed limit beacon; xd2 (exception, lifts_duty: negated): during the times when the sign designating the school zone indicates that the speed limit is not in effect -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and (.asm "asm.school_session_day")
      (.and (.asm "asm.school_operation_half_hour_period")
        (.existsRegion (.lit "travel_region") "r"
          (.existsDevice (.lit "zone_sign") "z"
            (.and crossingZone
              (.and (.not exceptionC) (.not exceptionD)))))))

/-- The text's literal: 25 miles per hour, in m/s. -/
def limit25 : Term := .lit (Units.mph 25) .metrePerSecond

/-- Obligation: o1 (obligation): shall not drive a motor vehicle at a speed in excess of 25 miles per hour -/
def obligation : Formula := .cmp (.measure "kin_speed" [vS]) .le limit25

def rule : Rule :=
  { id := "NRS_484B_363_2"
    laws := ["NRS-484B-363-2"]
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

end TrafficSpec.Rules.NRS_484B_363_2
