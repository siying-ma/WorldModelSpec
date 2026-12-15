/-
  NRS_484B_477_2 — NRS-484B-477-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (boilerplate): 2.
    s1 (subject): A person
    o1 (obligation): shall not stop, stand or park
    s2 (subject): a vehicle
    t1 (trigger): within an alley
    c1 (condition): in such position as to block the driveway or entrance to any abutting property

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    o1: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'dev.stop_sign', 'dev.traffic_signal', 'st.lane_enters', 'st.entrance_of', 'st.stop_line', 'st.crosswalk', 'st.intersection', 'st.region_geometry'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t1: atoms ['rel.occupies', 'st.alley'], derived []
    c1: atoms ['st.driveway_or_alley_entrance', 'st.region_geometry'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_477_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pCurbsideFeatureReach : Term := .param "p.curbside_feature_reach"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.

  s1 + s2 (subject): `s` is the judged road user (`ru_subject`) and a member of the admitted
    aggregate DEF-NRS-484A-320::vehicle (`ru_aggregate`); "a person" is read through the vehicle's
    controlled motion (the record's agency reading).
  t1 (trigger): some region of kind `alley` that `s` occupies (`rel_occupies`).
  c1 (condition): some region of kind `driveway_or_alley_entrance` whose kind attribute is
    driveway, private_road or property (the kind alley is left out, as the record says), and the
    ground distance from `s`'s body to it (`st_region_geometry_distance`, zero on overlap) at most
    p.curbside_feature_reach.
  o1 (obligation): `s` not at rest (`drv_motion_at_rest`, p.halt_speed_tolerance), or one of the
    exceptions DEF-NRS-484A-260 attaches to a stop, carried whole as the record states:
    (a) conflict with traffic: some road user `o` of DEF-NRS-484A-285::traffic other than `s`
        either in `s`'s path ahead (`drv_interaction_in_path_ahead`) with the surface gap
        (`rel_surface_gap`, distance form) at most p.queue_standstill_gap, or approaching within
        p.conflict_horizon (`prim_closest_approach_within`) to a closest-approach centre distance
        (`prim_closest_approach_distance`) below p.conflict_clearance;
    (b) a police officer's stop direction (`human_direction` device, role police_officer,
        indication stop) governing (`dev_governs`) a `travel_region` `s` occupies;
    (c) an official traffic-control device: a `travel_region` carrier `c` `s` occupies that enters
        (`st_lane_enters`) an intersection `i` `s` does not occupy, governed by a stop sign or by a
        signal head showing circular_red, red_arrow (any direction), flashing_red or
        circular_yellow, with `s`'s body within p.stop_point_tolerance of a stop line or a
        crosswalk recorded as marking `c`'s entrance (`st_entrance_of`), or, where every stop line
        and crosswalk is decidedly not recorded as marking `c`, of the intersection itself.
  The carrier is taken lane-first as the `st.lane_enters` contract requires: `c` is a lane, or no
  lane `s` occupies enters `i` (the gate's check requires this guard; it reads `st.lane`).
-/

def vO : Arg := .var "o"
def vA : Arg := .var "a"
def vE : Arg := .var "e"
def vC : Arg := .var "c"
def vI : Arg := .var "i"
def vD : Arg := .var "d"
def vG : Arg := .var "g"
def vR : Arg := .var "r"
def vM : Arg := .var "m"

def occ (x r : Arg) : Formula := .atom "rel_occupies" [x, r] []
def dist (x r : Arg) : Term := .measure "st_region_geometry_distance" [x, r]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- t1: within an alley. -/
def inAlley : Formula :=
  .existsRegion (.lit "alley") "a" (occ vS vA)

/-- c1: the body lies in front of a driveway or another entrance to abutting property. -/
def blocksEntrance : Formula :=
  .existsRegion (.lit "driveway_or_alley_entrance") "e"
    (.and (.or (.atom "st_driveway_or_alley_entrance_kind" [vE, .lit "driveway"] [])
            (.or (.atom "st_driveway_or_alley_entrance_kind" [vE, .lit "private_road"] [])
                 (.atom "st_driveway_or_alley_entrance_kind" [vE, .lit "property"] [])))
          (.cmp (dist vS vE) .le pCurbsideFeatureReach))

/-- Applicability: t1 (trigger): within an alley; c1 (condition): in such position as to block the driveway or entrance to any abutting property -/
def applicability : Formula := .and inAlley blocksEntrance

/-- DEF-NRS-484A-260 exception (a): conflict with other traffic. -/
def conflictWithTraffic : Formula :=
  .existsUser "o"
    (.and (.atom "ru_aggregate" [vO, .lit "DEF-NRS-484A-285::traffic"] [])
    (.and (.not (.same vO vS))
          (.or (.and (.derived "drv_interaction_in_path_ahead" [vS, vO] [])
                     (.cmp (.measure "rel_surface_gap" [vS, vO]) .le pQueueStandstillGap))
               (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
                     (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon])
                       .lt pConflictClearance)))))

/-- DEF-NRS-484A-260 exception (b): directions of a police officer. -/
def officerDirection : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
    (.and (.atom "dev_human_direction_indication" [vD, .lit "stop"] [])
          (.existsRegion (.lit "travel_region") "r"
            (.and (.atom "dev_governs" [vD, vR] []) (occ vS vR)))))

/-- A signal head `g` displaying a stop indication. -/
def showsStop : Formula :=
  .or (.atom "dev_traffic_signal_shows" [vG, .lit "circular_red"] [])
  (.or (.atom "dev_traffic_signal_shows" [vG, .lit "red_arrow(left)"] [])
  (.or (.atom "dev_traffic_signal_shows" [vG, .lit "red_arrow(right)"] [])
  (.or (.atom "dev_traffic_signal_shows" [vG, .lit "red_arrow(straight)"] [])
  (.or (.atom "dev_traffic_signal_shows" [vG, .lit "red_arrow(u_turn)"] [])
  (.or (.atom "dev_traffic_signal_shows" [vG, .lit "flashing_red"] [])
       (.atom "dev_traffic_signal_shows" [vG, .lit "circular_yellow"] []))))))

/-- A stop sign, or a signal head showing a stop indication, governs carrier `c`. -/
def deviceStopsCarrier : Formula :=
  .or (.existsDevice (.lit "stop_sign") "g" (.atom "dev_governs" [vG, vC] []))
      (.existsDevice (.lit "traffic_signal") "g" (.and (.atom "dev_governs" [vG, vC] []) showsStop))

/-- `s`'s body at the stop point of carrier `c` into intersection `i`. -/
def atStopPoint : Formula :=
  .or (.existsRegion (.lit "stop_line") "m"
        (.and (.atom "st_entrance_of" [vM, vC] []) (.cmp (dist vS vM) .le pStopPointTolerance)))
  (.or (.existsRegion (.lit "crosswalk") "m"
        (.and (.atom "st_entrance_of" [vM, vC] []) (.cmp (dist vS vM) .le pStopPointTolerance)))
       (.and (.forallRegion (.lit "stop_line") "m" (.not (.atom "st_entrance_of" [vM, vC] [])))
       (.and (.forallRegion (.lit "crosswalk") "m" (.not (.atom "st_entrance_of" [vM, vC] [])))
             (.cmp (dist vS vI) .le pStopPointTolerance))))

/-- The lane-first guard of the `st.lane_enters` contract: carrier `c` is a lane, or no lane `s`
    occupies enters intersection `i`. -/
def laneFirst : Formula :=
  .or (.atom "st_lane" [vC] [])
      (.not (.existsRegion (.lit "lane") "l"
        (.and (occ vS (.var "l")) (.atom "st_lane_enters" [.var "l", vI] []))))

/-- DEF-NRS-484A-260 exception (c): compliance with an official traffic-control device. -/
def deviceCompliance : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occ vS vC)
      (.existsRegion (.lit "intersection") "i"
        (.and (.atom "st_lane_enters" [vC, vI] [])
        (.and laneFirst
        (.and (.not (occ vS vI))
        (.and deviceStopsCarrier atStopPoint))))))

/-- Obligation: o1 (obligation): shall not stop, stand or park -/
def obligation : Formula :=
  .or (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
  (.or conflictWithTraffic
  (.or officerDirection deviceCompliance))

def rule : Rule :=
  { id := "NRS_484B_477_2"
    laws := ["NRS-484B-477-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_477_2
