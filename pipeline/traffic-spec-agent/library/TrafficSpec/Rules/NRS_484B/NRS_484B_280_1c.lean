/-
  NRS_484B_280_1c — NRS-484B-280-1c

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (boilerplate): 1.
    e2 (subject): A driver of a motor vehicle
    e3 (obligation): shall: (c) Exercise
    e4 (standard): proper caution
    e5 (trigger): upon observing
    e6 (trigger): a pedestrian
    e7 (condition): (1) On or near a highway, street or road
    e8 (condition): (2) At or near a bus stop or bench, shelter or transit stop for passengers of public mass transportation
    e9 (condition): or in the act of boarding a bus or other public transportation vehicle
    e10 (boilerplate): or
    e11 (condition): (3) In or near a school zone or a school crossing zone
    e12 (reference): marked in accordance with NRS 484B.363
    e13 (condition): or a marked or unmarked crosswalk

  Elements (span → atoms, derived):
    e2: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    e3: atoms ['kin.accel_longitudinal'], derived ['drv.motion.at_rest']
    e5: atoms ['rel.visible'], derived []
    e6: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    e7: atoms ['st.highway', 'st.region_geometry'], derived []
    e8: atoms ['st.transit_stop', 'st.region_geometry'], derived []
    e9: atoms ['ru.aggregate=DEF-NRS-484A-030::bus', 'ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.transit_bus', 'sig.door_open', 'rel.surface_gap'], derived []
    e11: atoms ['dev.zone_sign', 'dev.governs', 'st.travel_region', 'st.region_geometry'], derived []
    e13: atoms ['st.crosswalk', 'st.region_geometry'], derived []

  How each is written:
    e2  — binder class: `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
    e5  — `rel_visible s p` (b = the pedestrian visible from a = the subject).
    e6  — a road user `p` other than `s` (`not (same s p)`), `ru_aggregate p "DEF-NRS-484A-165::pedestrian"`.
    e7  — some `highway` region `h` with `st_region_geometry_distance p h ≤ p.pedestrian_vicinity_reach`.
    e8  — some `transit_stop` region with the same distance bound.
    e9  — some road user `b` of the bus aggregate, or of the vehicle aggregate carrying `ru_transit_bus`,
          showing a door open (`sig_door_open b`, either side) with `rel_surface_gap p b ≤ p.boarding_reach`
          (the distance read, no component).
    e11 — some `zone_sign` device `z` of kind `school` or `school_crossing` (`dev_zone_sign_kind`) that
          governs (`dev_governs`) some `travel_region` `g` with the pedestrian's distance to `g` within
          p.pedestrian_vicinity_reach. No `end` attribute and no hours condition are read (none in the words).
    e13 — some `crosswalk` region within p.pedestrian_vicinity_reach (marked or unmarked: the marked
          attribute is not read).
    e3/e4 — obligation, for every pedestrian selected as above (the whole selection is restated in the
          obligation): `not (rel_contact s p)`, and where `prim_closest_approach_within s p H` and
          `prim_closest_approach_distance s p H < p.pedestrian_crossing_conflict_clearance`
          (H = p.pedestrian_crossing_conflict_horizon), `drv_motion_at_rest s (p.halt_speed_tolerance)`
          or `kin_accel_longitudinal s ≤ −p.conflict_response_deceleration`.

  No choice beyond the record's was made; the record's own narrowings (agency, perception, status,
  e4's reading) are the plan's and are not restated.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_280_1c

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables. -/
def vP : Arg := .var "p"
def vB : Arg := .var "b"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pBoardingReach : Term := .param "p.boarding_reach"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"
def pPedestrianVicinityReach : Term := .param "p.pedestrian_vicinity_reach"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- The pedestrian's body within the vicinity reach of region `r`. -/
def nearRegion (r : String) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vP, .var r]) .le pPedestrianVicinityReach

/-- e7: on or near a highway, street or road. -/
def nearHighway : Formula := .existsRegion (.lit "highway") "h" (nearRegion "h")

/-- e8: at or near a bus stop or bench, shelter or transit stop. -/
def nearTransitStop : Formula := .existsRegion (.lit "transit_stop") "t" (nearRegion "t")

/-- e9: in the act of boarding a bus or other public transportation vehicle. -/
def boarding : Formula :=
  .existsUser "b"
    (.and
      (.or (.atom "ru_aggregate" [vB, .lit "DEF-NRS-484A-030::bus"] [])
           (.and (.atom "ru_aggregate" [vB, .lit "DEF-NRS-484A-320::vehicle"] [])
                 (.atom "ru_transit_bus" [vB] [])))
      (.and (.atom "sig_door_open" [vB] [])
            (.cmp (.measure "rel_surface_gap" [vP, vB]) .le pBoardingReach)))

/-- e11: in or near a school zone or a school crossing zone, read through its zone sign. -/
def nearSchoolZone : Formula :=
  .existsDevice (.lit "zone_sign") "z"
    (.and
      (.or (.atom "dev_zone_sign_kind" [.var "z", .lit "school"] [])
           (.atom "dev_zone_sign_kind" [.var "z", .lit "school_crossing"] []))
      (.existsRegion (.lit "travel_region") "g"
        (.and (.atom "dev_governs" [.var "z", .var "g"] []) (nearRegion "g"))))

/-- e13: in or near a marked or unmarked crosswalk. -/
def nearCrosswalk : Formula := .existsRegion (.lit "crosswalk") "c" (nearRegion "c")

/-- e5, e6 and the places of e7–e13: `p` is a pedestrian other than `s`, visible from `s`, at one of
    the places. -/
def pedestrianObserved : Formula :=
  .and (.not (.same vS vP))
    (.and (.atom "ru_aggregate" [vP, .lit "DEF-NRS-484A-165::pedestrian"] [])
      (.and (.atom "rel_visible" [vS, vP] [])
        (.or nearHighway
          (.or nearTransitStop
            (.or boarding
              (.or nearSchoolZone nearCrosswalk))))))

/-- Applicability: e5 (trigger): upon observing; e6 (trigger): a pedestrian; e7 (condition): (1) On or near a highway, street or road; e8 (condition): (2) At or near a bus stop or bench, shelter or transit stop for passengers of public mass transportation; e9 (condition): or in the act of boarding a bus or other public transportation vehicle; e11 (condition): (3) In or near a school zone or a school crossing zone; e13 (condition): or a marked or unmarked crosswalk -/
def applicability : Formula := .existsUser "p" pedestrianObserved

/-- e4: a predicted conflict between `s` and `p`. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vP] [pPedestrianCrossingConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vP] [pPedestrianCrossingConflictHorizon])
             .lt pPedestrianCrossingConflictClearance)

/-- e3/e4: the response — at rest, or braking at least at the response deceleration. -/
def response : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Obligation: e3 (obligation): shall: (c) Exercise; e4 (standard): proper caution -/
def obligation : Formula :=
  .forallUser "p"
    (.implies pedestrianObserved
      (.and (.not (.atom "rel_contact" [vS, vP] []))
            (.implies conflict response)))

def rule : Rule :=
  { id := "NRS_484B_280_1c"
    laws := ["NRS-484B-280-1c"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "proper caution"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within", "rel.contact"]
          params := ["p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance", "p.conflict_response_deceleration"]
          convention := "traffic-conflict technique for vehicle-pedestrian conflicts: toward an observed pedestrian at such a place, proper caution is shown by no contact and, where the vehicle and the pedestrian approach within p.pedestrian_crossing_conflict_horizon to below p.pedestrian_crossing_conflict_clearance, by a response, the vehicle at rest or braking at a deceleration of at least p.conflict_response_deceleration"
          surrogate := true } ]
    residues := ["NRS 484B.363 is not a line of this corpus; that the zone is marked is read through the zone sign the scene records (status reading on e11), and the conformity of the marking to that section is not checked."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := true
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_280_1c
