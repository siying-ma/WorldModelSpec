/-
  NRS_484B_450_1m — NRS-484B-450-1m

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (boilerplate): 1.
    s1 (subject): A person
    o1 (obligation): shall not stop, stand or park
    s2 (subject): a vehicle
    e1 (exception): except when necessary to avoid conflict with other traffic
    e2 (exception): or in compliance with law
    e3 (exception): or the directions of a police officer
    e4 (exception): or official traffic-control device
    b2 (boilerplate): in any of the following places:
    t1 (trigger): (m) Upon any bridge or other elevated structure or within a highway tunnel

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    o1: atoms [], derived ['drv.motion.at_rest']
    e1: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    e3: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    e4: atoms ['dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    t1: atoms ['rel.occupies', 'st.elevated_structure'], derived []

  How each span is written:
    s2: the class of `s` is membership of the aggregate DEF-NRS-484A-320::vehicle (`ru_aggregate`).
    s1: `ru_subject s` in the applicability (agency read through the vehicle's motion, the plan's
        observable reading).
    t1: the applicability: some region of kind elevated_structure that `s`'s footprint overlaps.
    o1: the duty is `¬ drv.motion.at_rest(s; p.halt_speed_tolerance)`; each exception (all
        meets_duty) is a disjunct beside it.
    e1: some road user `o` other than `s`, of the aggregate DEF-NRS-484A-285::traffic, either in
        `s`'s path ahead (drv.interaction.in_path_ahead) with the surface gap (rel.surface_gap read
        without a component: the distance) at most p.queue_standstill_gap, or approaching `s`'s
        centre within p.conflict_horizon (prim.closest_approach_within) to a closest-approach centre
        distance below p.conflict_clearance (prim.closest_approach_distance).
    e2: `.requiredBy .halt "s"` (rule_sets: required_by, conduct halt, who s).
    e3: some travel region `s` occupies is governed by a human_direction device of role
        police_officer and indication stop.
    e4: some travel region `c` `s` occupies enters (st.lane_enters) an intersection `i`; a stop
        sign, or a traffic signal showing circular_red, red_arrow(any direction), flashing_red or
        circular_yellow, governs `c` or `i`; `s` does not occupy `i`; and `s`'s body lies within
        p.stop_point_tolerance (st.region_geometry ground distance) of a stop line or a crosswalk
        recorded (st.entrance_of) as marking `c`'s entrance, or, where every stop line and every
        crosswalk of the scene is recorded as marking no entrance of `c`, of `i` itself.
        `red_arrow(dir)` is written as its four direction spellings, one leaf of one enumeration.
        The carrier carries st.lane_enters' lane-first guard (its contract, enforced by the gate):
        `c` is a lane, or no lane `s` occupies enters `i`; the guard reads `st_lane` and a `lane`
        quantifier, which the record's e4 element does not list (reported as a doubt).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1m

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables. -/
def vO : Arg := .var "o"
def vR : Arg := .var "r"
def vC : Arg := .var "c"
def vI : Arg := .var "i"
def vD : Arg := .var "d"
def vM : Arg := .var "m"
def vB : Arg := .var "b"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s1 (the subject) and t1: `s`'s footprint overlaps an elevated structure. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "elevated_structure") "b" (.atom "rel_occupies" [vS, vB] []))

/-- o1: `s` at rest (drv.motion.at_rest). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- e1: necessary to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "o"
    (.and (.not (.same vO vS))
      (.and (.atom "ru_aggregate" [vO, .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, vO] [])
            (.cmp (.measure "rel_surface_gap" [vS, vO]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon]) .lt
              pConflictClearance)))))

/-- e2: in compliance with law — some rule of the library requires `s` to halt here. -/
def requiredByLaw : Formula := .requiredBy .halt "s"

/-- e3: a police officer's direction to stop governs a travel region `s` occupies. -/
def policeDirection : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, vR] [])
      (.existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_governs" [vD, vR] [])
          (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
            (.atom "dev_human_direction_indication" [vD, .lit "stop"] [])))))

/-- e4: a signal head displays a stop indication of the record's list. -/
def signalShowsStop : Formula :=
  .or (.atom "dev_traffic_signal_shows" [vD, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(u_turn)"] [])
            (.or (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] [])
              (.atom "dev_traffic_signal_shows" [vD, .lit "circular_yellow"] []))))))

/-- e4: a stop sign, or a signal head showing a stop indication, governs carrier `c` or
    intersection `i`. -/
def deviceStops : Formula :=
  .or
    (.existsDevice (.lit "stop_sign") "d"
      (.or (.atom "dev_governs" [vD, vC] []) (.atom "dev_governs" [vD, vI] [])))
    (.existsDevice (.lit "traffic_signal") "d"
      (.and signalShowsStop
        (.or (.atom "dev_governs" [vD, vC] []) (.atom "dev_governs" [vD, vI] []))))

/-- e4: `s`'s body within the tolerance of the mark recorded for carrier `c`'s entrance, or of
    intersection `i` where every mark is recorded as marking none of `c`'s. -/
def atMark : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "m"
      (.and (.atom "st_entrance_of" [vM, vC] [])
        (.cmp (.measure "st_region_geometry_distance" [vS, vM]) .le pStopPointTolerance)))
    (.or
      (.existsRegion (.lit "crosswalk") "m"
        (.and (.atom "st_entrance_of" [vM, vC] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, vM]) .le pStopPointTolerance)))
      (.and (.forallRegion (.lit "stop_line") "m" (.not (.atom "st_entrance_of" [vM, vC] [])))
        (.and (.forallRegion (.lit "crosswalk") "m" (.not (.atom "st_entrance_of" [vM, vC] [])))
          (.cmp (.measure "st_region_geometry_distance" [vS, vI]) .le pStopPointTolerance))))

/-- e4: the lane-first guard of st.lane_enters — carrier `c` is a lane, or no lane `s` occupies
    enters intersection `i`. -/
def laneFirst : Formula :=
  .or (.atom "st_lane" [vC] [])
    (.not (.existsRegion (.lit "lane") "l"
      (.and (.atom "rel_occupies" [vS, .var "l"] []) (.atom "st_lane_enters" [.var "l", vI] []))))

/-- e4: in compliance with the stop instruction of an official traffic-control device. -/
def deviceCompliance : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, vC] [])
      (.existsRegion (.lit "intersection") "i"
        (.and (.atom "st_lane_enters" [vC, vI] [])
          (.and laneFirst
          (.and deviceStops
            (.and (.not (.atom "rel_occupies" [vS, vI] []))
              atMark))))))

/-- Obligation: o1 (obligation): shall not stop, stand or park; e1 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; e2 (exception, meets_duty: beside the duty): or in compliance with law; e3 (exception, meets_duty: beside the duty): or the directions of a police officer; e4 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or avoidConflict
      (.or requiredByLaw
        (.or policeDirection deviceCompliance)))

def rule : Rule :=
  { id := "NRS_484B_450_1m"
    laws := ["NRS-484B-450-1m"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_450_1m
