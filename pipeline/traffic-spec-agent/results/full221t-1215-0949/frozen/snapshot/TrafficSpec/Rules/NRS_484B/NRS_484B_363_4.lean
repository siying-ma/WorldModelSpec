/-
  NRS_484B_363_4 — NRS-484B-363-4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (subject): 4. The driver of a vehicle
    b2 (obligation): shall not overtake and pass
    b3 (condition): another vehicle traveling in the same direction
    b4 (trigger): in an area designated as a school zone or school crossing zone
    b5 (boilerplate): except:
    b6 (exception): (a) On a day on which the school is not in session;
    b7 (exception): (b) During the period from a half hour after school is no longer in operation to a half hour before school is next in operation;
    b8 (exception): (c) If the zone is designated by an operational speed limit beacon,
    b9 (exception): during the hours when the pupils of the school are in class
    b10 (exception): and the yellow lights of the speed limit beacon are not flashing in the manner which indicates that the speed limit is in effect;
    b11 (exception): or (d) If the zone is not designated by an operational speed limit beacon,
    b12 (exception): during the times when the sign designating the school zone or school crossing zone indicates that the speed limit is not in effect.
    b13 (definitional): 9. As used in this section, “speed limit beacon” means a device which is used in conjunction with a sign and equipped with two or more yellow lights that flash alternately to indicate when the speed limit in a school zone or school crossing zone is in effect.

  Elements (span → atoms, derived):
    b1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b2: atoms [], derived ['drv.interaction.draws_ahead_from_behind']
    b3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.same_direction'], derived ['drv.motion.at_rest']
    b4: atoms ['dev.zone_sign', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    b8: atoms ['dev.speed_limit_beacon', 'dev.governs', 'st.travel_region'], derived []
    b10: atoms ['dev.speed_limit_beacon'], derived []
    b11: atoms ['dev.speed_limit_beacon', 'dev.governs'], derived []
    b12: atoms ['dev.zone_sign', 'dev.governs'], derived ['prim.conditions_hold']
    b13: atoms ['dev.speed_limit_beacon'], derived []

  How each span is written:
    b1: class of s = ru_aggregate s "DEF-NRS-484A-320::vehicle".
    b4: some travel region z (st_travel_region) that s occupies (rel_occupies) and that a zone sign
        (dev_zone_sign) of kind school or school_crossing governs (dev_governs). z is the one zone
        variable the exceptions (c) and (d) read.
    b6 (a): lifts_duty; the duty requires asm.school_session_day declared true (false → exception).
    b7 (b): lifts_duty; requires asm.school_operation_half_hour_period declared true.
    b8–b10 (c): negated in the applicability: some beacon (dev_speed_limit_beacon) governs z, and
        asm.pupils_in_class_hours, and every beacon governing z has flashing false.
    b11–b12 (d): negated: no beacon governs z, and for every school/school_crossing zone sign
        governing z, prim_conditions_hold(sign, s) is false.
    b2/b3 obligation: for every other road user b of the vehicle aggregate, not at rest
        (drv_motion_at_rest, p.halt_speed_tolerance) and heading the same way as s
        (rel_same_direction, p.following_heading_tolerance), drv_interaction_draws_ahead_from_behind
        (s, b) does not hold. The obligation is judged at the observation the applicability is
        judged, so the passing event is read while s is in the zone.
  No choice beyond the record's was made: no narrowings of my own.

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

def aggVehicle : Arg := .lit "DEF-NRS-484A-320::vehicle"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, aggVehicle] []

/-- b4/b12: device `d` is a school or school_crossing zone sign governing the travel region `z`. -/
def schoolSignOn (d z : String) : Formula :=
  .and (.atom "dev_zone_sign" [.var d] [])
    (.and (.atom "dev_governs" [.var d, .var z] [])
      (.or (.atom "dev_zone_sign_kind" [.var d, .lit "school"] [])
           (.atom "dev_zone_sign_kind" [.var d, .lit "school_crossing"] [])))

/-- b8/b11: device `d` is a speed limit beacon governing the travel region `z`. -/
def beaconOn (d z : String) : Formula :=
  .and (.atom "dev_speed_limit_beacon" [.var d] []) (.atom "dev_governs" [.var d, .var z] [])

/-- Exception (c), b8–b10: some beacon governs `z`, the pupils' class hours are declared, and every
    beacon governing `z` is not flashing. -/
def exceptionC (z : String) : Formula :=
  .and (.existsDevice (.lit "speed_limit_beacon") "c1" (beaconOn "c1" z))
    (.and (.asm "asm.pupils_in_class_hours")
      (.forallDevice (.lit "speed_limit_beacon") "c2"
        (.implies (beaconOn "c2" z) (.not (.atom "dev_speed_limit_beacon_flashing" [.var "c2"] [])))))

/-- Exception (d), b11–b12: no beacon governs `z`, and the conditions of every school or
    school_crossing zone sign governing `z` do not hold for `s`. -/
def exceptionD (z : String) : Formula :=
  .and (.not (.existsDevice (.lit "speed_limit_beacon") "d1" (beaconOn "d1" z)))
    (.forallDevice (.lit "zone_sign") "d2"
      (.implies (schoolSignOn "d2" z) (.not (.derived "prim_conditions_hold" [.var "d2", vS] []))))

/-- Applicability: b3 (condition): another vehicle traveling in the same direction; b4 (trigger): in an area designated as a school zone or school crossing zone; b6 (exception, lifts_duty: negated): (a) On a day on which the school is not in session;; b7 (exception, lifts_duty: negated): (b) During the period from a half hour after school is no longer in operation to a half hour before school is next in operation;; b8 (exception, lifts_duty: negated): (c) If the zone is designated by an operational speed limit beacon,; b9 (exception, lifts_duty: negated): during the hours when the pupils of the school are in class; b10 (exception, lifts_duty: negated): and the yellow lights of the speed limit beacon are not flashing in the manner which indicates that the speed limit is in effect;; b11 (exception, lifts_duty: negated): or (d) If the zone is not designated by an operational speed limit beacon,; b12 (exception, lifts_duty: negated): during the times when the sign designating the school zone or school crossing zone indicates that the speed limit is not in effect. -/
def applicability : Formula :=
  .and (.asm "asm.school_session_day")
    (.and (.asm "asm.school_operation_half_hour_period")
      (.existsRegion (.lit "travel_region") "z"
        (.and (.atom "st_travel_region" [.var "z"] [])
          (.and (.atom "rel_occupies" [vS, .var "z"] [])
            (.and (.existsDevice (.lit "zone_sign") "a1" (schoolSignOn "a1" "z"))
              (.and (.not (exceptionC "z")) (.not (exceptionD "z"))))))))

/-- Obligation: b2 (obligation): shall not overtake and pass; b3: another vehicle traveling in the
    same direction (not at rest, headings aligned). -/
def obligation : Formula :=
  .forallUser "b"
    (.implies
      (.and (.not (.same (.var "b") vS))
        (.and (.atom "ru_aggregate" [.var "b", aggVehicle] [])
          (.and (.not (.derived "drv_motion_at_rest" [.var "b"] [pHaltSpeedTolerance]))
            (.atom "rel_same_direction" [vS, .var "b"] [pFollowingHeadingTolerance]))))
      (.not (.derived "drv_interaction_draws_ahead_from_behind" [vS, .var "b"] [])))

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
