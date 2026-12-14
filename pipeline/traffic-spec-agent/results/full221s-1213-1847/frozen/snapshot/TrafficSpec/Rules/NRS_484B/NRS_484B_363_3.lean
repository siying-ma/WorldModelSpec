/-
  NRS_484B_363_3 — NRS-484B-363-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b0 (boilerplate): 3.
    s1 (subject): The driver of a vehicle
    o1 (obligation): shall not make a U-turn
    c1 (condition): in an area designated as a school zone or school crossing zone
    xa (exception): except: (a) When there are no children present
    xb (exception): (b) On a day on which school is not in session
    xc (exception): (c) During the period from a half hour after school is no longer in operation to a half hour before school is next in operation
    xd1 (exception): (d) If the zone is designated by an operational speed limit beacon
    xd2 (exception): during the hours when the pupils of the school are in class
    xd3 (exception): and the yellow lights of the speed limit beacon are not flashing in the manner which indicates that the speed limit is in effect
    xe1 (exception): or (e) If the zone is not designated by an operational speed limit beacon
    xe2 (exception): during the times when the sign designating the school zone or school crossing zone indicates that the speed limit is not in effect
    d9 (definitional): 9. As used in this section, “speed limit beacon” means a device which is used in conjunction with a sign and equipped with two or more yellow lights that flash alternately to indicate when the speed limit in a school zone or school crossing zone is in effect

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    o1: atoms [], derived ['drv.motion.turns_to_opposite_direction']
    c1: atoms ['dev.zone_sign', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    xa: atoms ['ru.child', 'rel.occupies', 'st.highway', 'st.on_way', 'dev.governs', 'st.travel_region', 'prim.region_gap_along'], derived []
    xd1: atoms ['dev.speed_limit_beacon', 'dev.governs'], derived []
    xd3: atoms ['dev.speed_limit_beacon'], derived []
    xe1: atoms ['dev.speed_limit_beacon', 'dev.governs'], derived []
    xe2: atoms ['dev.zone_sign', 'prim.conditions_hold', 'dev.governs'], derived []
    d9: atoms ['dev.speed_limit_beacon'], derived []

  How each span is written:
    s1  ru_aggregate(s, DEF-NRS-484A-320::vehicle).
    o1  rises(drv_motion_turns_to_opposite_direction(s; p.u_turn_window, p.u_turn_heading_min)):
        judged once, at the turn's recognition.
    occasion  under way U = |kin_yaw_rate(s)| > p.yaw_rate_resolution; some_moment φ =
        onceWithin(time, p.u_turn_window, s, U ∧ φ); throughout φ =
        ¬onceWithin(time, p.u_turn_window, s, U ∧ ¬φ) (rule 6b).
    c1  ∃ travel_region r, ∃ zone_sign z: kind(z) ∈ {school, school_crossing} ∧ ¬end(z) ∧
        governs(z, r); in the applicability rel_occupies(s, r) now or some_moment, as the record's
        applicability states; in the obligation, re-bound with the same selection, some_moment.
    xa  child present in the zone of z: ∃ user c, ru_child(c) ∧ ∃ highway w, rel_occupies(c, w) ∧
        ∃ travel_region r2, governs(z, r2) ∧ st_on_way(r2, w) ∧ prim_region_gap_along(c, r2, r2)
        = 0. Exception = none present now ∧ throughout.
    xb, xc  the assumptions asm.school_session_day, asm.school_operation_half_hour_period,
        required true (the exception not holding).
    xd1 ∃ speed_limit_beacon governing r (at the observation); xd2 asm.pupils_in_class_hours;
    xd3 every beacon governing r not flashing, now ∧ throughout.
    xe1 no beacon governs r; xe2 ¬prim_conditions_hold(z, s), now ∧ throughout.
    d9  carried by dev.speed_limit_beacon (the device kind quantified over).
  Exceptions (a), (d), (e) speak of the zone pair, so they sit inside the pair's quantifiers in
  both formulas (rule 3c); (b), (c) are trace-wide and stay in the applicability.
  No reading of my own was chosen: narrowings is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_363_3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"
def pUTurnWindow : Term := .param "p.u_turn_window"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

def vR : Arg := .var "r"
def vZ : Arg := .var "z"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Occasion, under way: |kin.yaw_rate| of s above p.yaw_rate_resolution. -/
def underWay : Formula := .cmp (.abs (.measure "kin_yaw_rate" [vS])) .gt pYawRateResolution

/-- o1: the turn to the opposite direction (DEF-NRS-484B-077), by the accepted concept. -/
def uTurn : Formula :=
  .derived "drv_motion_turns_to_opposite_direction" [vS] [pUTurnWindow, pUTurnHeadingMin]

/-- A span read `some_moment` over the occasion's window (rule 6b). -/
def someMoment (φ : Formula) : Formula := .onceWithin .time pUTurnWindow "s" (.and underWay φ)

/-- A span read `throughout` over the occasion's window (rule 6b). -/
def throughout (φ : Formula) : Formula :=
  .not (.onceWithin .time pUTurnWindow "s" (.and underWay (.not φ)))

/-- c1, the zone pair: z a zone sign of kind school or school_crossing, not an end sign,
    governing the travel region r. -/
def zonePair : Formula :=
  .and (.or (.atom "dev_zone_sign_kind" [vZ, .lit "school"] [])
            (.atom "dev_zone_sign_kind" [vZ, .lit "school_crossing"] []))
    (.and (.not (.atom "dev_zone_sign_end" [vZ] []))
          (.atom "dev_governs" [vZ, vR] []))

/-- c1: s's footprint overlaps r. -/
def inZone : Formula := .atom "rel_occupies" [vS, vR] []

/-- xa: a child present in the zone of z — a road user of class child whose footprint overlaps a
    highway region w on which a travel region r2 governed by z lies, its body abreast of r2 along
    r2's designated direction (gap along zero). -/
def childPresent : Formula :=
  .existsUser "c"
    (.and (.atom "ru_child" [.var "c"] [])
      (.existsRegion (.lit "highway") "w"
        (.and (.atom "rel_occupies" [.var "c", .var "w"] [])
          (.existsRegion (.lit "travel_region") "r2"
            (.and (.atom "dev_governs" [vZ, .var "r2"] [])
              (.and (.atom "st_on_way" [.var "r2", .var "w"] [])
                (.cmp (.quantity "prim_region_gap_along" [.var "c", .var "r2", .var "r2"] [])
                  .eq zeroMetres)))))))

/-- xa (lifts_duty): no child present, at the observation and throughout the turn. -/
def excA : Formula := .and (.not childPresent) (throughout (.not childPresent))

/-- xd1 / xe1: a speed limit beacon governs r (read at the observation). -/
def beaconGoverns : Formula :=
  .existsDevice (.lit "speed_limit_beacon") "bd" (.atom "dev_governs" [.var "bd", vR] [])

/-- xd3: no beacon governing r is flashing. -/
def noBeaconFlashing : Formula :=
  .forallDevice (.lit "speed_limit_beacon") "bf"
    (.implies (.atom "dev_governs" [.var "bf", vR] [])
      (.not (.atom "dev_speed_limit_beacon_flashing" [.var "bf"] [])))

/-- (d) (lifts_duty): beacon zone (xd1), pupils in class (xd2), lights not flashing at the
    observation and throughout the turn (xd3). -/
def excD : Formula :=
  .and beaconGoverns
    (.and (.asm "asm.pupils_in_class_hours")
      (.and noBeaconFlashing (throughout noBeaconFlashing)))

/-- xe2: the zone sign's conditions hold for s. -/
def signInEffect : Formula := .derived "prim_conditions_hold" [vZ, vS] []

/-- (e) (lifts_duty): no beacon (xe1), the sign's conditions not holding at the observation and
    throughout the turn (xe2). -/
def excE : Formula :=
  .and (.not beaconGoverns)
    (.and (.not signInEffect) (throughout (.not signInEffect)))

/-- The pair-scoped exceptions (a), (d), (e), none holding. -/
def noPairException : Formula := .and (.not excA) (.and (.not excD) (.not excE))

/-- Applicability: (b), (c) not holding (trace-wide assumptions); some zone pair (r, z) whose
    region s overlaps at the observation or at an under-way observation of the window (c1,
    some_moment), with none of (a), (d), (e) holding for it. -/
def applicability : Formula :=
  .and (.asm "asm.school_session_day")
    (.and (.asm "asm.school_operation_half_hour_period")
      (.existsRegion (.lit "travel_region") "r"
        (.existsDevice (.lit "zone_sign") "z"
          (.and zonePair
            (.and (.or inZone (someMoment inZone)) noPairException)))))

/-- Obligation: o1 — not violated unless the turn is recognized here (rises) while, for a zone
    pair re-bound with the applicability's whole selection and none of (a), (d), (e) holding,
    s overlapped r at an under-way observation of the window. -/
def obligation : Formula :=
  .not (.and (.rises uTurn)
    (.existsRegion (.lit "travel_region") "r"
      (.existsDevice (.lit "zone_sign") "z"
        (.and zonePair (.and (someMoment inZone) noPairException)))))

def rule : Rule :=
  { id := "NRS_484B_363_3"
    laws := ["NRS-484B-363-3"]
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

end TrafficSpec.Rules.NRS_484B_363_3
