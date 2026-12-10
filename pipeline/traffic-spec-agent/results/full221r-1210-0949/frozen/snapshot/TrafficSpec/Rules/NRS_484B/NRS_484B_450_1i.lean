/-
  NRS_484B_450_1i — NRS-484B-450-1i

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): A person
    s3 (obligation): shall not stop, stand or park
    s4 (subject): a vehicle
    s5 (exception): except when necessary to avoid conflict with other traffic
    s6 (exception): or in compliance with law
    s7 (exception): or the directions of a police officer
    s8 (exception): or official traffic-control device
    s9 (boilerplate): in any of the following places:
    s10 (boilerplate): (i)
    s11 (condition): Within 50 feet of the nearest rail of a railroad

  Elements (span → atoms, derived):
    s2: atoms ['ru.subject'], derived []
    s3: atoms [], derived ['drv.motion.at_rest']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s7: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s8: atoms ['dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region', 'st.railway_track'], derived []
    s11: atoms ['st.railway_track', 'st.region_geometry'], derived []

  Literals the text states (each written through its Units constructor):
    s11: 50 ft — 50 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    s4  class of s: ru_aggregate s "DEF-NRS-484A-320::vehicle".
    s2  ru_subject s, conjoined in the applicability (the class keeps the class element alone).
    s11 some region t of kind railway_track with st_railway_track_kind t railroad and
        st_region_geometry_distance s t ≤ 50 ft (Units.feet 50).
    s3  the duty is `not (drv_motion_at_rest s p.halt_speed_tolerance)`; each meets_duty exception
        is joined beside it with `or`.
    s5  some road user u, not s, of DEF-NRS-484A-285::traffic, either in s's path ahead
        (drv_interaction_in_path_ahead s u) with rel_surface_gap s u (the distance read) ≤
        p.queue_standstill_gap, or prim_closest_approach_within s u p.conflict_horizon with
        prim_closest_approach_distance s u p.conflict_horizon < p.conflict_clearance.
    s6  requiredBy halt s.
    s7  some device of kind human_direction with role police_officer and indication stop governs
        a travel_region s occupies.
    s8  (a) a travel_region c that a stop_sign governs, or a traffic_signal governs while showing
        circular_red, red_arrow(any of left/right/straight/u_turn) or flashing_red; s occupies c;
        c enters an intersection x (st_lane_enters c x); s does not occupy x; and s's distance
        to a stop_line or crosswalk l with st_entrance_of l c, or to x, is ≤ p.stop_point_tolerance.
        The two devices are written as alternatives on one carrier so the place is stated once.
        (b) a railway_signal_or_gate with lights flashing, or gate lowering/down/raising,
        governs a travel_region s occupies, and no railway_track of kind railroad is occupied by s.
  Choices the text left open: none narrowed. "red_arrow" is written as its four direction
  spellings, which together are every red arrow. The st.lane_enters guard (a lane before a
  roadway as approach carrier) is not written: the record ranges c over travel regions and
  claims no st.lane atom to tell a lane apart.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1i

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- s11: the literal 50 feet. -/
def fiftyFeet : Term := .lit (Units.feet 50) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Ground distance from s's body outline to region `r` (st.region_geometry). -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- A railway track region `t` of kind railroad (s11: "other than streetcars"). -/
def isRailroad (t : String) : Formula := .atom "st_railway_track_kind" [.var t, .lit "railroad"] []

/-- s2 + s11: s is the judged road user, and some railroad track lies within 50 ft of its body. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "railway_track") "t"
      (.and (isRailroad "t") (.cmp (distTo "t") .le fiftyFeet)))

/-- s3: s at rest (stop, stand or park: any halt). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s5: some other road user u of the traffic aggregate either holds s in place directly ahead
    (in s's path ahead, body gap at most the queue standstill gap), or approaches s within the
    conflict horizon to a closest-approach centre distance below the conflict clearance. -/
def avoidConflict : Formula :=
  .existsUser "u"
    (.and (.not (.same (.var "u") vS))
      (.and (.atom "ru_aggregate" [.var "u", .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
                (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
                  .lt pConflictClearance)))))

/-- s6: some rule of the library requires s to halt here. -/
def inComplianceWithLaw : Formula := .requiredBy .halt "s"

/-- s7: a police officer directs stop, governing a travel region s's footprint overlaps. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "hr"
          (.and (.atom "dev_governs" [.var "h", .var "hr"] [])
                (.atom "rel_occupies" [vS, .var "hr"] [])))))

/-- A signal head displaying a red indication: circular_red, a red arrow, or flashing_red. -/
def showsRed (d : String) : Formula :=
  let sh := fun (i : String) => Formula.atom "dev_traffic_signal_shows" [.var d, .lit i] []
  .or (sh "circular_red")
    (.or (sh "red_arrow(left)")
      (.or (sh "red_arrow(right)")
        (.or (sh "red_arrow(straight)")
          (.or (sh "red_arrow(u_turn)") (sh "flashing_red")))))

/-- s8, railroad device: lights flashing, or gate lowering, down or raising, governing a travel
    region s occupies, with s's footprint on no railroad track. -/
def railwayDevice : Formula :=
  .and
    (.existsDevice (.lit "railway_signal_or_gate") "g"
      (.and
        (.or (.atom "dev_railway_signal_or_gate_lights" [.var "g", .lit "flashing"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "lowering"] [])
            (.or (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "down"] [])
                 (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "raising"] []))))
        (.existsRegion (.lit "travel_region") "gr"
          (.and (.atom "dev_governs" [.var "g", .var "gr"] [])
                (.atom "rel_occupies" [vS, .var "gr"] [])))))
    (.not (.existsRegion (.lit "railway_track") "rt"
      (.and (isRailroad "rt") (.atom "rel_occupies" [vS, .var "rt"] []))))

/-- s8, the halting device and the place its halt is made: a stop sign, or a signal head showing
    red, governs a carrier `c` s occupies; `c` enters an intersection `x` s does not occupy; and
    s's body is within the stop-point tolerance of a stop line or crosswalk marking c's entrance,
    or of x itself. The two devices are alternatives on the same carrier, so the place is written
    once. -/
def haltPlace : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and
      (.or (.existsDevice (.lit "stop_sign") "ss" (.atom "dev_governs" [.var "ss", .var "c"] []))
           (.existsDevice (.lit "traffic_signal") "ts"
              (.and (showsRed "ts") (.atom "dev_governs" [.var "ts", .var "c"] []))))
      (.and (.atom "rel_occupies" [vS, .var "c"] [])
        (.existsRegion (.lit "intersection") "x"
          (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
            (.and (.not (.atom "rel_occupies" [vS, .var "x"] []))
              (.or
                (.existsRegion (.lit "stop_line") "l"
                  (.and (.atom "st_entrance_of" [.var "l", .var "c"] [])
                        (.cmp (distTo "l") .le pStopPointTolerance)))
                (.or
                  (.existsRegion (.lit "crosswalk") "w"
                    (.and (.atom "st_entrance_of" [.var "w", .var "c"] [])
                          (.cmp (distTo "w") .le pStopPointTolerance)))
                  (.cmp (distTo "x") .le pStopPointTolerance))))))))

/-- s8: an official traffic-control device whose instruction is a halt here. -/
def deviceDirection : Formula := .or haltPlace railwayDevice

/-- Obligation: s3 (obligation): shall not stop, stand or park; s5 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s6 (exception, meets_duty: beside the duty): or in compliance with law; s7 (exception, meets_duty: beside the duty): or the directions of a police officer; s8 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or avoidConflict
      (.or inComplianceWithLaw
        (.or policeDirection deviceDirection)))

def rule : Rule :=
  { id := "NRS_484B_450_1i"
    laws := ["NRS-484B-450-1i"]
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

end TrafficSpec.Rules.NRS_484B_450_1i
