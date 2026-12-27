/-
  NRS_484B_477_1a — NRS-484B-477-1a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (boilerplate): 1.
    e0 (exception): Unless otherwise provided by ordinance of the local authority having jurisdiction
    s1 (subject): a person
    o1 (obligation): shall not: (a) Stop, stand or park
    s2 (subject): a vehicle
    t1 (trigger): within an alley
    t2 (trigger): in a business district
    e1 (exception): except for the expeditious loading or unloading of goods

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    o1: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'dev.stop_sign', 'dev.traffic_signal', 'st.lane_enters', 'st.entrance_of', 'st.stop_line', 'st.crosswalk', 'st.intersection', 'st.region_geometry'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t1: atoms ['rel.occupies', 'st.alley'], derived []
    e1: atoms ['sig.door_open', 'kin.time'], derived ['drv.motion.at_rest']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_477_1a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCommercialLoadingDwellTime : Term := .param "p.commercial_loading_dwell_time"
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.

  s1: s is the trace's subject (`ru_subject`), in the applicability.
  s2 (class of s): `ru_aggregate s DEF-NRS-484A-320::vehicle`.
  t1: some region of kind `alley` that s's footprint overlaps (`rel_occupies`).
  t2: `asm.in_business_district` declared true.
  e0 (lifts_duty): `asm.local_alley_ordinance` not declared true (negated in the applicability;
      unknown where the trace declares it neither way).
  o1: s is not at rest (`drv_motion_at_rest` with p.halt_speed_tolerance), or one of the
      exceptions DEF-NRS-484A-260 attaches to "stop" holds at the observation:
      - conflict with traffic: some road user o other than s, of the traffic aggregate, in s's
        path ahead (`drv_interaction_in_path_ahead`) with the surface gap (distance) at most
        p.queue_standstill_gap, or whose centre approaches s's within p.conflict_horizon
        (`prim_closest_approach_within`) to a closest-approach centre distance below
        p.conflict_clearance (`prim_closest_approach_distance`);
      - a human direction of role police_officer with indication stop governing a travel region
        s occupies;
      - an approach carrier c (a travel region) s occupies that enters an intersection i
        (`st_lane_enters c i`), governed (`dev_governs d c`) by a stop sign or by a signal head
        showing circular_red, red_arrow (any direction), flashing_red or circular_yellow; s does
        not occupy i; and s's body lies within p.stop_point_tolerance
        (`st_region_geometry_distance`) of a stop line or a crosswalk recorded as marking c's
        entrance (`st_entrance_of`), or, where no stop line and no crosswalk is recorded as
        marking c (decided only where the marks' entrances are observed), of i itself.
  e1 (meets_duty, beside the duty): s at rest with a door open (`sig_door_open`, either side)
      and the time since s last came to rest (`sinceRise` of the at-rest reading, kin.time) at
      most p.commercial_loading_dwell_time.

  Choice the record left open (declared as a narrowing on o1): the device's control of the
  intersection the carrier enters is read through the device's governance of that approach
  carrier (dev.governs: "control of an intersection is read through a governed carrier that
  enters it"); a device recorded as governing only the intersection region is not read.
-/

def vO : Arg := .var "o"
def vC : Arg := .var "c"
def vI : Arg := .var "i"
def vD : Arg := .var "d"
def vL : Arg := .var "l"
def vW : Arg := .var "w"
def vR : Arg := .var "r"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: e0 (exception, lifts_duty: negated): Unless otherwise provided by ordinance of the local authority having jurisdiction; t1 (trigger): within an alley; t2 (trigger): in a business district -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
  (.and (.existsRegion (.lit "alley") "a" (.atom "rel_occupies" [vS, .var "a"] []))
    (.and (.asm "asm.in_business_district")
      (.not (.asm "asm.local_alley_ordinance"))))

/-- s at rest (DEF-NRS-484A-255 through drv.motion.at_rest). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- e1: expeditious loading or unloading, read through a door open during the halt and the time
    since the halt began. -/
def loading : Formula :=
  .and atRest
    (.and (.atom "sig_door_open" [vS] [])
      (.cmp (.sinceRise atRest) .le pCommercialLoadingDwellTime))

/-- DEF-NRS-484A-260 exception: necessary to avoid conflict with other traffic. -/
def conflict : Formula :=
  .existsUser "o"
    (.and (.not (.same vO vS))
      (.and (.atom "ru_aggregate" [vO, .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, vO] [])
            (.cmp (.measure "rel_surface_gap" [vS, vO]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon])
              .lt pConflictClearance)))))

/-- DEF-NRS-484A-260 exception: in compliance with the directions of a police officer. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [vD, .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "rel_occupies" [vS, vR] [])
            (.atom "dev_governs" [vD, vR] [])))))

/-- A signal head `d` displays one of the indications requiring a halt at the entrance. -/
def haltIndication : Formula :=
  .or (.atom "dev_traffic_signal_shows" [vD, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(u_turn)"] [])
            (.or (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] [])
              (.atom "dev_traffic_signal_shows" [vD, .lit "circular_yellow"] []))))))

/-- The approach carrier `c` is governed by a stop sign or by a signal head displaying a halt. -/
def governedApproach : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [vD, vC] []))
    (.existsDevice (.lit "traffic_signal") "d"
      (.and (.atom "dev_governs" [vD, vC] []) haltIndication))

/-- s's body lies within the stop-point tolerance of the mark of `c`'s entrance, or of the
    intersection `i` where `c`'s marks are observed and none is recorded. -/
def atEntranceMark : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "l"
      (.and (.atom "st_entrance_of" [vL, vC] [])
        (.cmp (.measure "st_region_geometry_distance" [vS, vL]) .le pStopPointTolerance)))
    (.or
      (.existsRegion (.lit "crosswalk") "w"
        (.and (.atom "st_entrance_of" [vW, vC] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, vW]) .le pStopPointTolerance)))
      (.and (.not (.existsRegion (.lit "stop_line") "l" (.atom "st_entrance_of" [vL, vC] [])))
        (.and (.not (.existsRegion (.lit "crosswalk") "w" (.atom "st_entrance_of" [vW, vC] [])))
          (.cmp (.measure "st_region_geometry_distance" [vS, vI]) .le pStopPointTolerance))))

/-- The lane-first guard of st.lane_enters: the carrier `c` is a lane, or s occupies no lane that
    enters `i`. -/
def approachGuard : Formula :=
  .or (.atom "st_lane" [vC] [])
    (.not (.existsRegion (.lit "lane") "n"
      (.and (.atom "rel_occupies" [vS, .var "n"] [])
        (.atom "st_lane_enters" [.var "n", vI] []))))

/-- DEF-NRS-484A-260 exception: in compliance with an official traffic-control device. -/
def deviceHalt : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, vC] [])
      (.existsRegion (.lit "intersection") "i"
        (.and (.atom "st_lane_enters" [vC, vI] [])
          (.and approachGuard
          (.and governedApproach
            (.and (.not (.atom "rel_occupies" [vS, vI] []))
              atEntranceMark))))))

/-- Obligation: o1 (obligation): shall not: (a) Stop, stand or park; e1 (exception, meets_duty: beside the duty): except for the expeditious loading or unloading of goods -/
def obligation : Formula :=
  .or (.not atRest)
    (.or loading
      (.or conflict
        (.or policeDirection deviceHalt)))

def rule : Rule :=
  { id := "NRS_484B_477_1a"
    laws := ["NRS-484B-477-1a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.local_alley_ordinance", "asm.in_business_district"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "o1"
          why := "The device exception's control of the intersection is read through the device's governance of the approach carrier s occupies (dev.governs: control of an intersection is read through a governed carrier that enters it); a device recorded as governing only the intersection region is not read."
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_477_1a
