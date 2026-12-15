/-
  NRS_484B_450_1b — NRS-484B-450-1b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    h1 (boilerplate): 1.
    h2 (subject): A person
    h3 (obligation): shall not stop, stand or park
    h4 (subject): a vehicle
    h5 (exception): except when necessary to avoid conflict with other traffic
    h6 (exception): or in compliance with law
    h7 (exception): or the directions of a police officer
    h8 (exception): or official traffic-control device
    h9 (boilerplate): in any of the following places
    h10 (boilerplate): (b)
    h11 (condition): In front of a public or private driveway

  Elements (span → atoms, derived):
    h2: atoms ['ru.subject'], derived []
    h3: atoms [], derived ['drv.motion.at_rest']
    h4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    h5: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    h7: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    h8: atoms ['dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    h11: atoms ['prim.region_gap_along', 'rel.occupies', 'st.driveway_or_alley_entrance', 'st.lane', 'st.region_geometry', 'st.travel_region'], derived []

  How each span is written:
    h4 (class): ru_aggregate s DEF-NRS-484A-320::vehicle.
    h2: ru_subject s, in the applicability.
    h11 (condition): the carrier c is a lane s occupies; only where s occupies no lane, another
      travel_region s occupies (the st.lane_direction / st.lane_enters lane-first guard). Some
      driveway_or_alley_entrance e of kind driveway, private_road or property (alley left out;
      the private attribute is not read, "public or private") has prim_region_gap_along(s, e, c) = 0
      and st_region_geometry_distance(s, e) ≤ p.curbside_feature_reach.
    h5 (lifts_duty, negated): some road user o ≠ s of DEF-NRS-484A-285::traffic either in s's path
      ahead (drv.interaction.in_path_ahead) with rel_surface_gap (the distance read) ≤
      p.queue_standstill_gap, or approaching s within p.conflict_horizon
      (prim_closest_approach_within) at a closest-approach centre distance < p.conflict_clearance.
    h6 (lifts_duty, negated): requiredBy halt s.
    h7 (lifts_duty, negated): a human_direction device of role police_officer and indication stop
      that governs a travel_region s occupies.
    h8 (lifts_duty, negated): an intersection i and an approach carrier c into it (a lane s occupies
      that enters i; another travel_region s occupies that enters i only where no lane s occupies
      enters i), governed by a stop sign or by a traffic signal showing circular_red, any red_arrow
      or flashing_red; s's body within p.stop_point_tolerance (ground distance) of a stop line or a
      crosswalk recorded (st_entrance_of) as marking c, or of i where neither is recorded for c.
    h3 (obligation): not drv.motion.at_rest(s, p.halt_speed_tolerance).
  No choice beyond the record's applicability was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1b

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

/-- Variables the formulas bind. -/
def vC : Arg := .var "c"
def vE : Arg := .var "e"
def vL : Arg := .var "l"
def vO : Arg := .var "o"
def vD : Arg := .var "d"
def vR : Arg := .var "r"
def vI : Arg := .var "i"
def vM : Arg := .var "m"

def occ (x r : Arg) : Formula := .atom "rel_occupies" [x, r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- h2: the subject is the road user judged. -/
def h2Subject : Formula := .atom "ru_subject" [vS] []

/-- h11: the entrance kinds the words admit (driveway, private_road, property; not alley). -/
def entranceAdmitted : Formula :=
  .or (.atom "st_driveway_or_alley_entrance_kind" [vE, .lit "driveway"] [])
    (.or (.atom "st_driveway_or_alley_entrance_kind" [vE, .lit "private_road"] [])
         (.atom "st_driveway_or_alley_entrance_kind" [vE, .lit "property"] []))

/-- h11: some admitted entrance `e` abreast of `s` along carrier `c`, within the curbside reach. -/
def inFrontOfEntrance (c : Arg) : Formula :=
  .existsRegion (.lit "driveway_or_alley_entrance") "e"
    (.and entranceAdmitted
      (.and (.cmp (.quantity "prim_region_gap_along" [vS, vE, c] []) .eq zeroMetres)
            (.cmp (.measure "st_region_geometry_distance" [vS, vE]) .le pCurbsideFeatureReach)))

/-- h11: the carrier is a lane `s` occupies, or, where it occupies no lane, another travel region. -/
def h11InFront : Formula :=
  .or (.existsRegion (.lit "lane") "c" (.and (occ vS vC) (inFrontOfEntrance vC)))
      (.and (.not (.existsRegion (.lit "lane") "l" (occ vS vL)))
            (.existsRegion (.lit "travel_region") "c" (.and (occ vS vC) (inFrontOfEntrance vC))))

/-- h5: a road user of the traffic aggregate in `s`'s path ahead within the standstill gap, or
    approaching `s` within the conflict horizon below the conflict clearance. -/
def h5Conflict : Formula :=
  .existsUser "o"
    (.and (.not (.same vO vS))
      (.and (.atom "ru_aggregate" [vO, .lit "DEF-NRS-484A-285::traffic"] [])
        (.or (.and (.derived "drv_interaction_in_path_ahead" [vS, vO] [])
                   (.cmp (.measure "rel_surface_gap" [vS, vO]) .le pQueueStandstillGap))
             (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
                   (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon]) .lt
                     pConflictClearance)))))

/-- h6: a halt some rule of the library requires of `s`. -/
def h6Law : Formula := .requiredBy .halt "s"

/-- h7: a police officer's stop direction governing a travel region `s` occupies. -/
def h7Police : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [vD, .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r" (.and (.atom "dev_governs" [vD, vR] []) (occ vS vR)))))

/-- h8: a head displaying circular red, a red arrow or flashing red. -/
def redHead : Formula :=
  .or (.atom "dev_traffic_signal_shows" [vD, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(u_turn)"] [])
               (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] [])))))

/-- h8: a stop sign, or a red head, governing carrier `c`. -/
def haltDevice (c : Arg) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [vD, c] []))
      (.existsDevice (.lit "traffic_signal") "d" (.and redHead (.atom "dev_governs" [vD, c] [])))

def withinStopTolerance (r : Arg) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, r]) .le pStopPointTolerance

/-- h8: `s` within the stop-point tolerance of the stop line or crosswalk recorded as marking `c`'s
    entrance, or of intersection `i` where none is recorded. -/
def atHaltPoint (c i : Arg) : Formula :=
  .or (.existsRegion (.lit "stop_line") "m" (.and (.atom "st_entrance_of" [vM, c] []) (withinStopTolerance vM)))
    (.or (.existsRegion (.lit "crosswalk") "m" (.and (.atom "st_entrance_of" [vM, c] []) (withinStopTolerance vM)))
      (.and (.not (.existsRegion (.lit "stop_line") "m" (.atom "st_entrance_of" [vM, c] [])))
        (.and (.not (.existsRegion (.lit "crosswalk") "m" (.atom "st_entrance_of" [vM, c] [])))
              (withinStopTolerance i))))

/-- h8: through approach carrier `c` into intersection `i`. -/
def haltApproach (c i : Arg) : Formula :=
  .and (occ vS c) (.and (.atom "st_lane_enters" [c, i] []) (.and (haltDevice c) (atHaltPoint c i)))

/-- h8: approach carriers taken lanes first, another travel region only where no occupied lane
    enters the intersection. -/
def h8Device : Formula :=
  .existsRegion (.lit "intersection") "i"
    (.or (.existsRegion (.lit "lane") "c" (haltApproach vC vI))
      (.and (.not (.existsRegion (.lit "lane") "l" (.and (occ vS vL) (.atom "st_lane_enters" [vL, vI] []))))
            (.existsRegion (.lit "travel_region") "c" (haltApproach vC vI))))

/-- Applicability: h5 (exception, lifts_duty: negated): except when necessary to avoid conflict with other traffic; h6 (exception, lifts_duty: negated): or in compliance with law; h7 (exception, lifts_duty: negated): or the directions of a police officer; h8 (exception, lifts_duty: negated): or official traffic-control device; h11 (condition): In front of a public or private driveway -/
def applicability : Formula :=
  .and h2Subject
    (.and h11InFront
      (.and (.not h5Conflict)
        (.and (.not h6Law)
          (.and (.not h7Police) (.not h8Device)))))

/-- Obligation: h3 (obligation): shall not stop, stand or park -/
def obligation : Formula := .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

def rule : Rule :=
  { id := "NRS_484B_450_1b"
    laws := ["NRS-484B-450-1b"]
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

end TrafficSpec.Rules.NRS_484B_450_1b
