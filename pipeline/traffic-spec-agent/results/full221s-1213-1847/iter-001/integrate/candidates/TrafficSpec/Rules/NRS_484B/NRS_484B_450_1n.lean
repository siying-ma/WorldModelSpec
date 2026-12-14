/-
  NRS_484B_450_1n — NRS-484B-450-1n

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
    b3 (boilerplate): (n)
    c1 (condition): Except as otherwise provided in subsection 2
    t1 (trigger): within 5 feet of a public or private driveway
    b4 (boilerplate): and
    b5 (boilerplate): 2.
    e5 (exception): The provisions of paragraph (n) of subsection 1 do not apply to a person operating a vehicle of the United States Postal Service
    e6 (exception): if the vehicle is being operated for the official business of the United States Postal Service

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    o1: atoms [], derived ['drv.motion.at_rest']
    e1: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    e3: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    e4: atoms ['dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    t1: atoms ['st.driveway_or_alley_entrance', 'st.region_geometry'], derived []
    e5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.official_vehicle'], derived []

  Literals the text states (each written through its Units constructor):
    t1: 5 ft — 5 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    s1, s2: the class of `s` is `ru_subject s` and `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    t1: some region of kind `driveway_or_alley_entrance` whose kind attribute is driveway,
        private_road or property (alley left out, as the record states; the private attribute is not
        read) lies within `Units.feet 5` of s's body (`st_region_geometry_distance`, zero on overlap).
    c1: residue, nothing written.
    e5, e6 (lifts_duty): in the applicability, negated: s carries `ru_official_vehicle`, its kind is
        postal, and the source declares `fact.on_official_business` of s. The class atom is read
        beside the kind so a vehicle with no official class decides the exception false.
    o1: `drv_motion_at_rest s` with `p.halt_speed_tolerance`, negated: the duty is met by not being
        at rest; each meets_duty exception is joined beside it with `or`.
    e1: some road user o other than s (`not (same o s)`) of the traffic aggregate, either in s's path
        ahead (`drv_interaction_in_path_ahead s o`) with `rel_surface_gap s o` at most
        `p.queue_standstill_gap`, or approaching within `p.conflict_horizon`
        (`prim_closest_approach_within`) to a closest-approach centre distance below
        `p.conflict_clearance` (`prim_closest_approach_distance`).
    e2: `requiredBy .halt "s"`.
    e3: some `human_direction` device of role police_officer and indication stop that governs a
        `travel_region` s occupies.
    e4: some `travel_region` c s occupies and some `intersection` i with `st_lane_enters c i`, s not
        occupying i; a stop sign, or a traffic signal showing circular_red, red_arrow (any direction),
        flashing_red or circular_yellow, governs c or i (`dev.governs`: control of the intersection is
        read through the governed carrier, beside the intersection itself); and s's body lies within
        `p.stop_point_tolerance` of a stop line or crosswalk recorded as marking c's entrance
        (`st_entrance_of m c`), or, where every stop line and crosswalk of the scene is decided not to
        mark c, of the intersection i.
        The carrier is ranged over `travel_region` as the record names it, with the lane-first guard
        the `st.lane_enters` contract prescribes (`st_lane c`, or no lane s occupies enters i).
  Choices the text did not dictate: none beyond the record's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1n

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Quantifier variables. -/
def vE : Arg := .var "e"
def vO : Arg := .var "o"
def vH : Arg := .var "h"
def vR : Arg := .var "r"
def vC : Arg := .var "c"
def vI : Arg := .var "i"
def vD : Arg := .var "d"
def vM : Arg := .var "m"

/-- The ground distance from s's body to a region. -/
def distTo (r : Arg) : Term := .measure "st_region_geometry_distance" [vS, r]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- t1: the entrance kinds the words "public or private driveway" read. -/
def entranceKindRead : Formula :=
  .or (.atom "st_driveway_or_alley_entrance_kind" [vE, .lit "driveway"] [])
    (.or (.atom "st_driveway_or_alley_entrance_kind" [vE, .lit "private_road"] [])
      (.atom "st_driveway_or_alley_entrance_kind" [vE, .lit "property"] []))

/-- t1: within 5 feet of such an entrance. -/
def nearDriveway : Formula :=
  .existsRegion (.lit "driveway_or_alley_entrance") "e"
    (.and entranceKindRead (.cmp (distTo vE) .le (.lit (Units.feet 5) .metre)))

/-- e5, e6: a postal vehicle operated on official business. -/
def postalOnBusiness : Formula :=
  .and (.atom "ru_official_vehicle" [vS] [])
    (.and (.atom "ru_official_vehicle_kind" [vS, .lit "postal"] [])
      (.fact "fact.on_official_business" [vS]))

/-- Applicability: c1 (condition): Except as otherwise provided in subsection 2; t1 (trigger): within 5 feet of a public or private driveway; e5 (exception, lifts_duty: negated): The provisions of paragraph (n) of subsection 1 do not apply to a person operating a vehicle of the United States Postal Service; e6 (exception, lifts_duty: negated): if the vehicle is being operated for the official business of the United States Postal Service -/
def applicability : Formula :=
  .and nearDriveway (.not postalOnBusiness)

/-- o1: s at rest. -/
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

/-- e2: in compliance with law. -/
def requiredByLaw : Formula := .requiredBy .halt "s"

/-- e3: the directions of a police officer. -/
def officerDirects : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [vH, .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [vH, .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [vH, vR] []) (.atom "rel_occupies" [vS, vR] [])))))

/-- e4: device `d` governs the carrier `c` or the intersection `i` it enters. -/
def governsApproach : Formula :=
  .or (.atom "dev_governs" [vD, vC] []) (.atom "dev_governs" [vD, vI] [])

/-- e4: a signal indication requiring a halt. -/
def signalShowsHalt : Formula :=
  .or (.atom "dev_traffic_signal_shows" [vD, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(u_turn)"] [])
            (.or (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] [])
              (.atom "dev_traffic_signal_shows" [vD, .lit "circular_yellow"] []))))))

/-- e4: a device instruction to halt on the approach. -/
def deviceInstructsHalt : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" governsApproach)
    (.existsDevice (.lit "traffic_signal") "d" (.and governsApproach signalShowsHalt))

/-- e4: s's body at the mark of c's entrance, or at the intersection where none is recorded. -/
def atEntranceMark : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "m"
      (.and (.atom "st_entrance_of" [vM, vC] []) (.cmp (distTo vM) .le pStopPointTolerance)))
    (.or
      (.existsRegion (.lit "crosswalk") "m"
        (.and (.atom "st_entrance_of" [vM, vC] []) (.cmp (distTo vM) .le pStopPointTolerance)))
      (.and (.forallRegion (.lit "stop_line") "m" (.not (.atom "st_entrance_of" [vM, vC] [])))
        (.and (.forallRegion (.lit "crosswalk") "m" (.not (.atom "st_entrance_of" [vM, vC] [])))
          (.cmp (distTo vI) .le pStopPointTolerance))))

/-- e4: the lane-first guard of `st.lane_enters` on carrier `c` entering `i`: `c` is a lane, or `s`
    occupies no lane that enters `i`. -/
def laneFirst : Formula :=
  .or (.atom "st_lane" [vC] [])
    (.not (.existsRegion (.lit "lane") "l"
      (.and (.atom "rel_occupies" [vS, .var "l"] []) (.atom "st_lane_enters" [.var "l", vI] []))))

/-- e4: in compliance with an official traffic-control device. -/
def deviceCompliance : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, vC] [])
      (.existsRegion (.lit "intersection") "i"
        (.and (.atom "st_lane_enters" [vC, vI] [])
          (.and laneFirst
          (.and (.not (.atom "rel_occupies" [vS, vI] []))
            (.and deviceInstructsHalt atEntranceMark))))))

/-- Obligation: o1 (obligation): shall not stop, stand or park; e1 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; e2 (exception, meets_duty: beside the duty): or in compliance with law; e3 (exception, meets_duty: beside the duty): or the directions of a police officer; e4 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or avoidConflict (.or requiredByLaw (.or officerDirects deviceCompliance)))

def rule : Rule :=
  { id := "NRS_484B_450_1n"
    laws := ["NRS-484B-450-1n"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := ["fact.on_official_business"]
    operationalizations := []
    residues := ["The words only point to subsection 2 of this same line, whose exception this node carries on its own spans e5 and e6; they add no condition of their own, so the duty is the same whether or not they are read."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_450_1n
