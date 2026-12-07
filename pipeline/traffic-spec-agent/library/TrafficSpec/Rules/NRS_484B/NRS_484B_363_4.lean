/-
  NRS_484B_363_4 — NRS-484B-363-4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b0 (boilerplate): 4.
    s1 (subject): The driver of a vehicle
    o1 (obligation): shall not overtake and pass another vehicle traveling in the same direction
    c1 (condition): in an area designated as a school zone or school crossing zone
    xa (exception): except: (a) On a day on which the school is not in session
    xb (exception): (b) During the period from a half hour after school is no longer in operation to a half hour before school is next in operation
    xc1 (exception): (c) If the zone is designated by an operational speed limit beacon
    xc2 (exception): during the hours when the pupils of the school are in class
    xc3 (exception): and the yellow lights of the speed limit beacon are not flashing in the manner which indicates that the speed limit is in effect
    xd1 (exception): or (d) If the zone is not designated by an operational speed limit beacon
    xd2 (exception): during the times when the sign designating the school zone or school crossing zone indicates that the speed limit is not in effect
    d9 (definitional): 9. As used in this section, “speed limit beacon” means a device which is used in conjunction with a sign and equipped with two or more yellow lights that flash alternately to indicate when the speed limit in a school zone or school crossing zone is in effect

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    o1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.same_direction'], derived ['drv.interaction.passes_from_behind', 'drv.motion.at_rest']
    c1: atoms ['dev.zone_sign', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    xc1: atoms ['dev.speed_limit_beacon', 'dev.governs', 'st.travel_region'], derived []
    xc3: atoms ['dev.speed_limit_beacon'], derived []
    xd1: atoms ['dev.speed_limit_beacon', 'dev.governs'], derived []
    xd2: atoms ['dev.zone_sign', 'prim.conditions_hold', 'dev.governs'], derived []
    d9: atoms ['dev.speed_limit_beacon'], derived []

  How each span is written:
    s1: the class of s is ru_aggregate(s, DEF-NRS-484A-320::vehicle).
    c1: some travel region r (existsRegion travel_region) and some zone sign z (existsDevice
        zone_sign) with rel_occupies(s, r), dev_zone_sign_kind(z) school or school_crossing,
        not dev_zone_sign_end(z), dev_governs(z, r).
    xa, xb, xc2: the declared assumptions, read as the record states (the rule applies where the
        session-day and operating-period assumptions are declared true; xc2 is a conjunct of (c)).
    xc1 ∧ xc2 ∧ xc3 (exception c): some speed limit beacon w governs r, asm.pupils_in_class_hours,
        and every beacon governing r is not flashing; negated in the applicability.
    xd1 ∧ xd2 (exception d): no speed limit beacon governs r and prim_conditions_hold(z, s) is
        false; negated in the applicability. Exceptions (c) and (d) are read per (r, z) pair, inside
        the quantifiers, as the record's applicability states.
    o1: no road user b other than s, of the aggregate, not at rest (drv_motion_at_rest with
        p.halt_speed_tolerance), that s passes from behind (drv_interaction_passes_from_behind with
        p.following_heading_tolerance); rel.same_direction is read through that concept.
    d9: what dev.speed_limit_beacon denotes; no formula of its own.
  No choice beyond the record's was made: no narrowings of this session.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_363_4

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vB : Arg := .var "b"
def vR : Arg := .var "r"
def vZ : Arg := .var "z"
def vW : Arg := .var "w"

def vehicleAggregate : String := "DEF-NRS-484A-320::vehicle"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit vehicleAggregate] []

/-- c1: z is a school or school-crossing zone sign, not an end sign, governing r. -/
def schoolZoneSign : Formula :=
  .and (.or (.atom "dev_zone_sign_kind" [vZ, .lit "school"] [])
            (.atom "dev_zone_sign_kind" [vZ, .lit "school_crossing"] []))
    (.and (.not (.atom "dev_zone_sign_end" [vZ] []))
          (.atom "dev_governs" [vZ, vR] []))

/-- Some speed limit beacon governs r (xc1; negated for xd1). -/
def beaconGoverns : Formula :=
  .existsDevice (.lit "speed_limit_beacon") "w" (.atom "dev_governs" [vW, vR] [])

/-- xc3: no beacon governing r is flashing. -/
def noBeaconFlashing : Formula :=
  .forallDevice (.lit "speed_limit_beacon") "w"
    (.implies (.atom "dev_governs" [vW, vR] [])
              (.not (.atom "dev_speed_limit_beacon_flashing" [vW] [])))

/-- Exception (c): xc1 ∧ xc2 ∧ xc3. -/
def exceptionC : Formula :=
  .and beaconGoverns (.and (.asm "asm.pupils_in_class_hours") noBeaconFlashing)

/-- Exception (d): xd1 ∧ xd2. -/
def exceptionD : Formula :=
  .and (.not beaconGoverns) (.not (.derived "prim_conditions_hold" [vZ, vS] []))

/-- Applicability: c1 (condition): in an area designated as a school zone or school crossing zone; xa (exception, lifts_duty: negated): except: (a) On a day on which the school is not in session; xb (exception, lifts_duty: negated): (b) During the period from a half hour after school is no longer in operation to a half hour before school is next in operation; xc1 (exception, lifts_duty: negated): (c) If the zone is designated by an operational speed limit beacon; xc2 (exception, lifts_duty: negated): during the hours when the pupils of the school are in class; xc3 (exception, lifts_duty: negated): and the yellow lights of the speed limit beacon are not flashing in the manner which indicates that the speed limit is in effect; xd1 (exception, lifts_duty: negated): or (d) If the zone is not designated by an operational speed limit beacon; xd2 (exception, lifts_duty: negated): during the times when the sign designating the school zone or school crossing zone indicates that the speed limit is not in effect -/
def applicability : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.existsDevice (.lit "zone_sign") "z"
      (.and (.atom "rel_occupies" [vS, vR] [])
        (.and schoolZoneSign
          (.and (.asm "asm.school_session_day")
            (.and (.asm "asm.school_operation_half_hour_period")
              (.and (.not exceptionC) (.not exceptionD)))))))

/-- Obligation: o1 (obligation): shall not overtake and pass another vehicle traveling in the same direction -/
def obligation : Formula :=
  .not (.existsUser "b"
    (.and (.not (.same vB vS))
      (.and (.atom "ru_aggregate" [vB, .lit vehicleAggregate] [])
        (.and (.not (.derived "drv_motion_at_rest" [vB] [pHaltSpeedTolerance]))
          (.derived "drv_interaction_passes_from_behind" [vS, vB] [pFollowingHeadingTolerance])))))

def rule : Rule :=
  { id := "NRS_484B_363_4"
    laws := ["NRS-484B-363-4"]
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

end TrafficSpec.Rules.NRS_484B_363_4
