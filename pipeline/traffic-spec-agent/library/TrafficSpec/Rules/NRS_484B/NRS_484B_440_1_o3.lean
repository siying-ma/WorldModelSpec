/-
  NRS_484B_440_1_o3 — NRS-484B-440-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (boilerplate): 1.
    a2 (condition): Upon any highway
    a3 (condition): outside of a business or residence district
    a4 (subject): no person
    a5 (sibling): shall stop, park or leave standing
    a6 (subject): any vehicle
    a7 (sibling): whether attended or unattended
    a8 (condition): upon the paved or main-traveled part of the highway
    a9 (sibling): when it is practicable to stop, park or so leave such vehicle off such part of the highway
    a10 (boilerplate): but in every event
    a11 (sibling): an unobstructed width of the highway opposite a standing vehicle shall be left
    a12 (sibling): for the free passage of other vehicles
    a13 (obligation): and a clear view of such stopped vehicles shall be available from a distance of 200 feet in each direction
    a14 (condition): upon such highway
    a15 (boilerplate): 2.
    a16 (exception): This section shall not apply to the driver of any vehicle which is disabled while on the paved or main-traveled portion of a highway
    a17 (exception): in such manner and to such extent that it is impossible to avoid stopping and temporarily leaving such disabled vehicle in such position

  Elements (span → atoms, derived):
    a2: atoms ['rel.occupies', 'st.highway'], derived []
    a4: atoms ['ru.subject'], derived []
    a6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a8: atoms ['rel.occupies', 'st.roadway', 'st.on_way'], derived []
    a13: atoms ['st.sight_distance', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'dev.human_direction', 'dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry', 'st.intersection', 'st.lane_enters'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    a14: atoms ['rel.occupies', 'st.highway'], derived []
    a16: atoms ['ru.disabled', 'rel.occupies', 'st.roadway', 'st.on_way', 'st.highway'], derived []
    a17: atoms ['ru.disabled'], derived []

  Literals the text states (each written through its Units constructor):
    a13: 200 ft — 200 feet

  How each span is written:
    a6: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    a4: `ru_subject s` (the person read through the vehicle's conduct, the record's observable
        reading).
    a2, a8, a14: s's footprint overlaps a roadway `r` (`rel_occupies`, region kind `roadway`) that
        lies on a highway `h` (`st_on_way r h`, region kind `highway`) whose extent s's footprint
        also overlaps (`rel_occupies s h`).
    a3: `asm.in_business_or_residence_district` read false.
    a16, a17 (lifts_duty): negated in the applicability — s recorded disabled (`ru_disabled`)
        while its footprint overlaps a roadway lying on a highway.
    a13, "such stopped vehicles": s at rest (`drv_motion_at_rest`, p.halt_speed_tolerance), the
        halt being none DEF-NRS-484A-260 excepts, each exception negated in the applicability:
        (i) a road user o other than s, of the traffic aggregate, in s's path ahead
            (`drv_interaction_in_path_ahead s o`) at a body gap (`rel_surface_gap s o`, the gap's
            length) at most p.queue_standstill_gap, or whose centre approaches s's within
            p.conflict_horizon (`prim_closest_approach_within`) to a closest-approach distance
            below p.conflict_clearance (`prim_closest_approach_distance`);
        (ii) a human direction device whose role is police_officer and whose indication is stop
            governing a travel region s overlaps;
        (iii) a stop sign, or a traffic signal head showing circular_red, red_arrow (any
            direction) or flashing_red, governing a travel region c s overlaps; c entering an
            intersection i (`st_lane_enters c i`); s overlapping neither i nor a crosswalk marking
            c's entrance (`st_entrance_of`); s within p.stop_point_tolerance
            (`st_region_geometry_distance`) of a stop line or a crosswalk marking c's entrance, or
            of i.
    a13, the duty: for every roadway r s overlaps that lies on a highway h s overlaps (the
        applicability's whole selection of the place, repeated), `st_sight_distance r` is at least
        the literal 200 feet (`Units.feet 200`).

  Choices the record left open:
    - a13 (narrowing, reading): "the sight distance at s's place" is read on the roadway s stands
      on (the region the source's `sightDistance` is recorded for), at every such roadway s
      overlaps on the highway, not on the highway region as a whole.
    - red_arrow carries a direction in the enumeration; the record names red_arrow without one, so
      every direction (left, right, straight, u_turn) is read.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_440_1_o3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's literal: 200 feet. -/
def twoHundredFeet : Term := .lit (Units.feet 200) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- a13 "stopped": s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- a2, a8, a14: s's footprint on a roadway lying on a highway s stands on. -/
def onRoadwayOfHighway : Formula :=
  .existsRegion (.lit "roadway") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsRegion (.lit "highway") "h"
        (.and (.atom "st_on_way" [.var "r", .var "h"] [])
          (.atom "rel_occupies" [vS, .var "h"] []))))

/-- a3: outside a business or residence district (the assumption read false). -/
def outsideDistricts : Formula := .not (.asm "asm.in_business_or_residence_district")

/-- a16, a17: s recorded disabled while on a roadway lying on a highway. -/
def disabledOnRoadway : Formula :=
  .and (.atom "ru_disabled" [vS] [])
    (.existsRegion (.lit "roadway") "rd"
      (.and (.atom "rel_occupies" [vS, .var "rd"] [])
        (.existsRegion (.lit "highway") "hd"
          (.atom "st_on_way" [.var "rd", .var "hd"] []))))

/-- DEF-NRS-484A-260 exception: a halt necessary to avoid conflict with other traffic. -/
def conflictWithTraffic : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.and (.atom "ru_aggregate" [.var "o", .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
              .lt pConflictClearance)))))

/-- DEF-NRS-484A-260 exception: in compliance with a police officer's direction to stop. -/
def policeStop : Formula :=
  .existsDevice (.lit "human_direction") "dp"
    (.and (.atom "dev_human_direction_role" [.var "dp", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "dp", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "rp"
          (.and (.atom "rel_occupies" [vS, .var "rp"] [])
            (.atom "dev_governs" [.var "dp", .var "rp"] [])))))

/-- A stop sign, or a signal head showing a red indication, governing carrier `c`. -/
def stopDeviceGoverns : Formula :=
  .or
    (.existsDevice (.lit "stop_sign") "ds"
      (.atom "dev_governs" [.var "ds", .var "c"] []))
    (.existsDevice (.lit "traffic_signal") "dt"
      (.and (.atom "dev_governs" [.var "dt", .var "c"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var "dt", .lit "circular_red"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(left)"] [])
            (.or (.atom "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(right)"] [])
              (.or (.atom "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(straight)"] [])
                (.or (.atom "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(u_turn)"] [])
                  (.atom "dev_traffic_signal_shows" [.var "dt", .lit "flashing_red"] []))))))))

/-- s at the stop point of carrier `c`'s entrance into intersection `i`: overlapping neither `i`
    nor a crosswalk marking c's entrance, within the stop-point tolerance of a stop line or a
    crosswalk marking c's entrance, or of `i`. -/
def atStopPoint : Formula :=
  .and (.not (.atom "rel_occupies" [vS, .var "i"] []))
    (.and
      (.not (.existsRegion (.lit "crosswalk") "wo"
        (.and (.atom "st_entrance_of" [.var "wo", .var "c"] [])
          (.atom "rel_occupies" [vS, .var "wo"] []))))
      (.or
        (.existsRegion (.lit "stop_line") "l"
          (.and (.atom "st_entrance_of" [.var "l", .var "c"] [])
            (.cmp (.measure "st_region_geometry_distance" [vS, .var "l"]) .le pStopPointTolerance)))
        (.or
          (.existsRegion (.lit "crosswalk") "w"
            (.and (.atom "st_entrance_of" [.var "w", .var "c"] [])
              (.cmp (.measure "st_region_geometry_distance" [vS, .var "w"]) .le pStopPointTolerance)))
          (.cmp (.measure "st_region_geometry_distance" [vS, .var "i"]) .le pStopPointTolerance))))

/-- DEF-NRS-484A-260 exception: in compliance with an official traffic-control device. -/
def deviceStop : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.and stopDeviceGoverns
        (.existsRegion (.lit "intersection") "i"
          (.and (.atom "st_lane_enters" [.var "c", .var "i"] [])
            atStopPoint))))

/-- Applicability: a2 (condition): Upon any highway; a3 (condition): outside of a business or residence district; a8 (condition): upon the paved or main-traveled part of the highway; a14 (condition): upon such highway; a16 (exception, lifts_duty: negated): This section shall not apply to the driver of any vehicle which is disabled while on the paved or main-traveled portion of a highway; a17 (exception, lifts_duty: negated): in such manner and to such extent that it is impossible to avoid stopping and temporarily leaving such disabled vehicle in such position -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and atRest
      (.and onRoadwayOfHighway
        (.and outsideDistricts
          (.and (.not disabledOnRoadway)
            (.and (.not conflictWithTraffic)
              (.and (.not policeStop)
                (.not deviceStop)))))))

/-- Obligation: a13 (obligation): and a clear view of such stopped vehicles shall be available from a distance of 200 feet in each direction -/
def obligation : Formula :=
  .forallRegion (.lit "roadway") "r"
    (.implies
      (.and (.atom "rel_occupies" [vS, .var "r"] [])
        (.existsRegion (.lit "highway") "h"
          (.and (.atom "st_on_way" [.var "r", .var "h"] [])
            (.atom "rel_occupies" [vS, .var "h"] []))))
      (.cmp (.measure "st_sight_distance" [.var "r"]) .ge twoHundredFeet))

def rule : Rule :=
  { id := "NRS_484B_440_1_o3"
    laws := ["NRS-484B-440-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.in_business_or_residence_district"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings :=
      [ { span := "a13"
          why := "the sight distance at s's place is read as the st.sight_distance the source records for each roadway s's footprint overlaps on the highway it stands on, not for the highway region as a whole"
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_440_1_o3
