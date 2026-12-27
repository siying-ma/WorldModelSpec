/-
  NRS_484B_450_1a — NRS-484B-450-1a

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
    h10 (boilerplate): (a)
    h11 (exception): Except as otherwise provided in subsection 3
    h12 (condition): on a sidewalk
    h13 (boilerplate): 3.
    h14 (exception): A person may park a bicycle, an electric bicycle or an electric scooter on a sidewalk provided that the bicycle, electric bicycle or electric scooter does not impede the normal and reasonable movement of pedestrians on the sidewalk

  Elements (span → atoms, derived):
    h2: atoms ['ru.subject'], derived []
    h3: atoms [], derived ['drv.motion.at_rest']
    h4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    h5: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    h7: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    h8: atoms ['dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    h12: atoms ['rel.occupies', 'st.sidewalk'], derived []

  How each span is written:
    h2, h4: class `ru_aggregate s DEF-NRS-484A-320::vehicle`; `ru_subject s` in the applicability.
    h12: some sidewalk `w` with `rel_occupies s w` (condition).
    h3: obligation `¬ drv_motion_at_rest(s; p.halt_speed_tolerance)` — stop, stand and park all
        read as the halt.
    h5 (lifts_duty, negated): some other road user `o` of DEF-NRS-484A-285::traffic either in s's
        path ahead (`drv_interaction_in_path_ahead s o`) with `rel_surface_gap s o` (the distance)
        ≤ p.queue_standstill_gap, or approaching (`prim_closest_approach_within s o; horizon`) with
        `prim_closest_approach_distance` < p.conflict_clearance.
    h6 (lifts_duty, negated): `requiredBy .halt "s"`.
    h7 (lifts_duty, negated): a `human_direction` device with role police_officer and indication
        stop governing a travel region s occupies.
    h8 (lifts_duty, negated): a stop sign, or a traffic signal showing circular_red, red_arrow(any
        direction) or flashing_red, governing a travel region `c` s occupies that enters an
        intersection `i` (`st_lane_enters c i`), with the lane-first guard of `st.lane_enters`
        (`st_lane c`, or no lane s occupies enters `i`; the gate requires this guard, and it reads
        `st_lane`, which the node does not list), and s's body within p.stop_point_tolerance
        (`st_region_geometry_distance`) of a stop line or crosswalk recorded as marking `c`
        (`st_entrance_of`), or of `i` where neither is recorded.
    h11, h14: residues (scope none), not written.
  No choice beyond the record was made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Quantifier variables: `w` a sidewalk, `o` another road user, `d` a device, `r`/`c` a travel
    region the subject occupies, `i` the intersection `c` enters, `l` a mark (stop line or crosswalk). -/
def vO : Arg := .var "o"
def vW : Arg := .var "w"
def vD : Arg := .var "d"
def vR : Arg := .var "r"
def vC : Arg := .var "c"
def vI : Arg := .var "i"
def vL : Arg := .var "l"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- h2: the road user judged. -/
def isSubject : Formula := .atom "ru_subject" [vS] []

/-- h12: s's footprint overlaps a sidewalk. -/
def onSidewalk : Formula :=
  .existsRegion (.lit "sidewalk") "w" (.atom "rel_occupies" [vS, vW] [])

/-- h5: a road user of the traffic aggregate in s's path ahead within the standstill gap, or
    approaching s within the conflict horizon to a centre distance below the conflict clearance. -/
def conflictWithTraffic : Formula :=
  .existsUser "o"
    (.and (.not (.same vO vS))
      (.and (.atom "ru_aggregate" [vO, .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, vO] [])
                (.cmp (.measure "rel_surface_gap" [vS, vO]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon])
                      .lt pConflictClearance)))))

/-- h6: a halt some rule of the library requires of s. -/
def requiredByLaw : Formula := .requiredBy .halt "s"

/-- h7: a police officer's direction `stop` governing a travel region s occupies. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [vD, .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "rel_occupies" [vS, vR] [])
                (.atom "dev_governs" [vD, vR] [])))))

/-- s's body within the stop-point tolerance of a region. -/
def nearRegion (x : Arg) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, x]) .le pStopPointTolerance

/-- A mark of kind `k` recorded as marking carrier `c`'s entrance. -/
def marks (k : String) (body : Formula) : Formula :=
  .existsRegion (.lit k) "l" (.and (.atom "st_entrance_of" [vL, vC] []) body)

/-- h8: s at the halting place of carrier `c` into intersection `i`: within tolerance of the stop
    line or crosswalk recorded as marking `c`, or of `i` where none is recorded. -/
def atHaltingPlace : Formula :=
  .or (marks "stop_line" (nearRegion vL))
    (.or (marks "crosswalk" (nearRegion vL))
      (.and (.not (marks "stop_line" .tt))
        (.and (.not (marks "crosswalk" .tt))
              (nearRegion vI))))

/-- The lane-first guard of `st.lane_enters`: carrier `c` is a lane, or s occupies no lane that
    enters `i` (a roadway beneath an occupied approach lane is no approach carrier). -/
def laneFirst : Formula :=
  .or (.atom "st_lane" [vC] [])
    (.not (.existsRegion (.lit "lane") "k"
      (.and (.atom "rel_occupies" [vS, .var "k"] [])
            (.atom "st_lane_enters" [.var "k", vI] []))))

/-- h8: device `d` governs an approach carrier s occupies into an intersection, s at its halting place. -/
def governsApproach : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, vC] [])
      (.and (.atom "dev_governs" [vD, vC] [])
        (.existsRegion (.lit "intersection") "i"
          (.and (.atom "st_lane_enters" [vC, vI] [])
            (.and laneFirst atHaltingPlace)))))

/-- h8: a head displaying circular red, a red arrow or flashing red. -/
def showsRed : Formula :=
  .or (.atom "dev_traffic_signal_shows" [vD, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(u_turn)"] [])
               (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] [])))))

/-- h8: a halt in compliance with a stop sign or a red signal head. -/
def deviceHalt : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" governsApproach)
      (.existsDevice (.lit "traffic_signal") "d" (.and showsRed governsApproach))

/-- Applicability: h12 (condition), h2 (subject); h5, h6, h7, h8 (exceptions, lifts_duty: negated).
    h11 and h14 are residues (scope none): they concern no vehicle this rule binds. -/
def applicability : Formula :=
  .and isSubject
    (.and onSidewalk
      (.and (.not conflictWithTraffic)
        (.and (.not requiredByLaw)
          (.and (.not policeDirection)
                (.not deviceHalt)))))

/-- Obligation: h3 (obligation): shall not stop, stand or park — s is not at rest. -/
def obligation : Formula :=
  .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

def rule : Rule :=
  { id := "NRS_484B_450_1a"
    laws := ["NRS-484B-450-1a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["Subsection 3 lets a person park a bicycle, an electric bicycle or an electric scooter; DEF-NRS-484A-320 leaves out devices moved by human power, electric bicycles and electric scooters, so none of them is a vehicle this rule binds, and the duty is the same whether or not these words hold.", "The permission concerns a bicycle, an electric bicycle or an electric scooter, none of which is a vehicle under DEF-NRS-484A-320 (it leaves out devices moved by human power, electric bicycles and electric scooters): the duty on a vehicle is the same whether or not these words hold."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    purposes := [.standingOrParking]
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_450_1a
