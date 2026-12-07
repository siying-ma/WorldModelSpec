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
    xa: atoms ['ru.child'], derived []
    xd1: atoms ['dev.speed_limit_beacon', 'dev.governs'], derived []
    xd3: atoms ['dev.speed_limit_beacon'], derived []
    xe1: atoms ['dev.speed_limit_beacon', 'dev.governs'], derived []
    xe2: atoms ['dev.zone_sign', 'prim.conditions_hold', 'dev.governs'], derived []
    d9: atoms ['dev.speed_limit_beacon'], derived []

  How each is written.
    s1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the binder's class.
    occasion (window boundary, window p.u_turn_window): under way U = |kin_yaw_rate s| >
      p.yaw_rate_resolution. A span read `some_moment` is `onceWithin time W s (U ∧ φ)`; one read
      `throughout` is `¬ onceWithin time W s (U ∧ ¬φ)`, conjoined, as the record's applicability
      states, with φ at the judged observation itself.
    c1: a zone pair (r, z): r ranges over the travel regions, z over the zone signs, z of kind
      school or school_crossing, not an end sign, z governing r. In the applicability s's footprint
      overlaps r at the observation or at some under-way observation of the window (some_moment);
      in the obligation the pair is re-bound with the same selection and the same exceptions (d),
      (e), and the overlap is read at some under-way observation of the window.
    xa: no road user of class ru.child in the scene at the observation and throughout the
      under-way observations of the window; speaks of the whole scene, so it stays in the
      applicability outside the zone selection.
    xb, xc: the trace's assumptions asm.school_session_day, asm.school_operation_half_hour_period,
      the exception holding where the trace declares them false: the applicability requires them.
    xd1/xd2/xd3: some speed limit beacon governs r (read at the observation), the trace declares
      asm.pupils_in_class_hours, and no beacon governing r flashes, at the observation and
      throughout the turn. Speaks of the selected region: carried, negated, inside the selection in
      both formulas.
    xe1/xe2: no speed limit beacon governs r (at the observation), and prim_conditions_hold of z for
      s is false at the observation and throughout the turn. Inside the selection, negated.
    o1: violated where drv_motion_turns_to_opposite_direction(s; p.u_turn_window,
      p.u_turn_heading_min) rises and a zone pair, selected and not excepted, was overlapped at some
      under-way observation of the window.
    d9: what dev.speed_limit_beacon denotes; no formula of its own.
  No choice beyond the record's was made: no narrowing is declared.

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
def vB : Arg := .var "b"
def vC : Arg := .var "c"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- The occasion's under-way formula: s's heading is changing (kin.yaw_rate above the resolution). -/
def underWay : Formula :=
  .cmp (.abs (.measure "kin_yaw_rate" [vS])) .gt pYawRateResolution

/-- A span read `some_moment` over the turn's window. -/
def someMoment (φ : Formula) : Formula :=
  .onceWithin .time pUTurnWindow "s" (.and underWay φ)

/-- A span read `throughout` the turn's window: no under-way observation where it fails. -/
def throughout (φ : Formula) : Formula :=
  .not (.onceWithin .time pUTurnWindow "s" (.and underWay (.not φ)))

/-- o1: the turn to the opposite direction (DEF-NRS-484B-077). -/
def turn : Formula :=
  .derived "drv_motion_turns_to_opposite_direction" [vS] [pUTurnWindow, pUTurnHeadingMin]

/-- c1: z is a school or school crossing zone sign, not an end sign, governing r. -/
def zonePair : Formula :=
  .and (.or (.atom "dev_zone_sign_kind" [vZ, .lit "school"] [])
            (.atom "dev_zone_sign_kind" [vZ, .lit "school_crossing"] []))
    (.and (.not (.atom "dev_zone_sign_end" [vZ] []))
          (.atom "dev_governs" [vZ, vR] []))

/-- c1: s's footprint overlaps r. -/
def occupiesR : Formula := .atom "rel_occupies" [vS, vR] []

/-- xd1 / xe1: some speed limit beacon governs r. -/
def beaconGoverns : Formula :=
  .existsDevice (.lit "speed_limit_beacon") "b" (.atom "dev_governs" [vB, vR] [])

/-- xd3 (negated): some beacon governing r is flashing. -/
def beaconFlashing : Formula :=
  .existsDevice (.lit "speed_limit_beacon") "b"
    (.and (.atom "dev_governs" [vB, vR] []) (.atom "dev_speed_limit_beacon_flashing" [vB] []))

/-- Exception (d): xd1, xd2, xd3. -/
def exceptionD : Formula :=
  .and beaconGoverns
    (.and (.asm "asm.pupils_in_class_hours")
      (.and (.not beaconFlashing) (throughout (.not beaconFlashing))))

/-- xe2: the zone sign z's conditions hold for s. -/
def conditionsHold : Formula := .derived "prim_conditions_hold" [vZ, vS] []

/-- Exception (e): xe1, xe2. -/
def exceptionE : Formula :=
  .and (.not beaconGoverns)
    (.and (.not conditionsHold) (throughout (.not conditionsHold)))

/-- xa: a child is present in the scene. -/
def childPresent : Formula := .existsUser "c" (.atom "ru_child" [vC] [])

/-- Exception (a): no children present, at the observation and throughout the turn. -/
def exceptionA : Formula :=
  .and (.not childPresent) (throughout (.not childPresent))

/-- Applicability: c1 (condition): in an area designated as a school zone or school crossing zone; xa (exception, lifts_duty: negated): except: (a) When there are no children present; xb (exception, lifts_duty: negated): (b) On a day on which school is not in session; xc (exception, lifts_duty: negated): (c) During the period from a half hour after school is no longer in operation to a half hour before school is next in operation; xd1 (exception, lifts_duty: negated): (d) If the zone is designated by an operational speed limit beacon; xd2 (exception, lifts_duty: negated): during the hours when the pupils of the school are in class; xd3 (exception, lifts_duty: negated): and the yellow lights of the speed limit beacon are not flashing in the manner which indicates that the speed limit is in effect; xe1 (exception, lifts_duty: negated): or (e) If the zone is not designated by an operational speed limit beacon; xe2 (exception, lifts_duty: negated): during the times when the sign designating the school zone or school crossing zone indicates that the speed limit is not in effect -/
def applicability : Formula :=
  .and (.asm "asm.school_session_day")
    (.and (.asm "asm.school_operation_half_hour_period")
      (.and (.not exceptionA)
        (.existsRegion (.lit "travel_region") "r"
          (.existsDevice (.lit "zone_sign") "z"
            (.and zonePair
              (.and (.or occupiesR (someMoment occupiesR))
                (.and (.not exceptionD) (.not exceptionE))))))))

/-- Obligation: o1 (obligation): shall not make a U-turn -/
def obligation : Formula :=
  .not (.and (.rises turn)
    (.existsRegion (.lit "travel_region") "r"
      (.existsDevice (.lit "zone_sign") "z"
        (.and zonePair
          (.and (someMoment occupiesR)
            (.and (.not exceptionD) (.not exceptionE)))))))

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
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_363_3
