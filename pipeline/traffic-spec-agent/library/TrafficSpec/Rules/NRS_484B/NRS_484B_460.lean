/-
  NRS_484B_460 — NRS-484B-460

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): Upon those highways which have official traffic-control devices permitting angle parking
    s1 (subject): a person
    o1 (obligation): shall not stop, stand or park
    s2 (subject): a vehicle
    e1 (exception): other than at the angle to the curb or edge of the highway indicated by such devices

  Elements (span → atoms, derived):
    t1: atoms ['st.highway', 'rel.occupies', 'st.on_way', 'st.parking_space', 'dev.regulatory_sign', 'dev.governs_parking_space', 'prim.conditions_hold'], derived []
    s1: atoms ['ru.subject'], derived []
    o1: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'dev.stop_sign', 'dev.traffic_signal', 'st.lane_enters', 'st.entrance_of', 'st.stop_line', 'st.crosswalk', 'st.intersection', 'st.region_geometry'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e1: atoms ['kin.heading', 'st.parking_space', 'rel.occupies', 'dev.regulatory_sign', 'dev.governs_parking_space'], derived []

  How each span is written:
    s1, s2 — the binder `s`: the subject of the scene (`ru_subject`) and a member of the admitted
      aggregate DEF-NRS-484A-320::vehicle (`ru_aggregate`).
    t1 — some highway region h (`existsRegion highway`) that s's footprint overlaps
      (`rel_occupies`), and on it (`st_on_way q h`) some parking space q that is either officially
      angle-marked (`st_parking_space_angle_marking`) or governed (`dev_governs_parking_space`) by a
      regulatory sign of code `angle_parking` whose conditions hold for s (`prim_conditions_hold`).
    o1 — the duty "not at rest" (`drv_motion_at_rest` with p.halt_speed_tolerance), with the
      exceptions of DEF-NRS-484A-260 carried whole beside it (the record's narrowing on o1):
        · conflict: another road user o of DEF-NRS-484A-285::traffic either in s's path ahead
          (`drv_interaction_in_path_ahead`) with the surface gap (`rel_surface_gap`, distance form)
          at most p.queue_standstill_gap, or approaching within p.conflict_horizon
          (`prim_closest_approach_within`) to a closest-approach centre distance
          (`prim_closest_approach_distance`) below p.conflict_clearance;
        · officer: a `human_direction` device of role police_officer and indication stop governing
          (`dev_governs`) a travel region s occupies;
        · device: s occupies a travel region c that enters (`st_lane_enters`) an intersection i s does
          not occupy, c taken lane-first as the st.lane_enters contract directs (c is a lane, or s
          occupies no lane entering i: `st_lane`, the gate's required guard); a stop sign, or a signal showing circular_red, any red_arrow(dir), flashing_red
          or circular_yellow, governs c or i (`dev_governs`: governance of the carrier, and beside it
          governance of the intersection itself, as the dev.governs contract reads it); and s's
          body is within p.stop_point_tolerance (`st_region_geometry_distance`) of a stop line or a
          crosswalk recorded as marking c's entrance (`st_entrance_of`), or, where every stop line
          and crosswalk is observed not to mark c, of i.
    e1 (meets_duty, beside the duty) — s again on a highway h (the applicability's selection of h,
      repeated), its footprint overlapping a parking space q lying on h whose indicated angle its
      heading matches: |heading · axis| ≥ p.parking_angle_heading_tolerance (`kin_heading`,
      `st_parking_space_axis`, both unit vectors), the axis being the indicated angle where q's
      angle_marking is true, or where an angle_parking sign whose conditions hold governs q and its
      legend states no angle, or an angle within p.parking_angle_resolution of q's angle attribute.
      Where such a sign governs q with a legend angle farther than that, and q's angle_marking is not
      true, the comparison through q is unknown: written as a `definedWhen` of `ff` that is undefined
      exactly there, joined by `or` to the match through q.

  Choices the record left open: the signal's `red_arrow` is spelled for each arrow direction (one
  enumeration, one leaf). No other choice; no narrowing of my own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_460

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pParkingAngleHeadingTolerance : Term := .param "p.parking_angle_heading_tolerance"
def pParkingAngleResolution : Term := .param "p.parking_angle_resolution"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vH : Arg := .var "h"
def vQ : Arg := .var "q"
def vD : Arg := .var "d"
def vO : Arg := .var "o"
def vG : Arg := .var "g"
def vR : Arg := .var "r"
def vC : Arg := .var "c"
def vI : Arg := .var "i"
def vM : Arg := .var "m"

def vehicleAggregate : String := "DEF-NRS-484A-320::vehicle"
def trafficAggregate : String := "DEF-NRS-484A-285::traffic"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit vehicleAggregate] [])

/-- `d` is an angle_parking regulatory sign governing parking space `q` whose conditions hold for s. -/
def angleSignFor (d q : Arg) : Formula :=
  .and (.atom "dev_regulatory_sign_code" [d, .lit "angle_parking"] [])
    (.and (.atom "dev_governs_parking_space" [d, q] [])
          (.derived "prim_conditions_hold" [d, vS] []))

/-- Parking space `q` is officially angle-marked, or governed by an angle_parking sign whose
    conditions hold (t1: the devices permitting angle parking). -/
def anglePermitted (q : Arg) : Formula :=
  .or (.atom "st_parking_space_angle_marking" [q] [])
      (.existsDevice (.lit "regulatory_sign") "d" (angleSignFor vD q))

/-- Applicability: t1 (trigger): Upon those highways which have official traffic-control devices permitting angle parking -/
def applicability : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "rel_occupies" [vS, vH] [])
      (.existsRegion (.lit "parking_space") "q"
        (.and (.atom "st_on_way" [vQ, vH] []) (anglePermitted vQ))))

-- ---------------------------------------------------------------------------------------------
-- e1: at the angle indicated by the devices
-- ---------------------------------------------------------------------------------------------

/-- The difference between sign `d`'s legend angle and space `q`'s angle attribute. -/
def legendDifference (d q : Arg) : Term :=
  .abs (.sub (.measure "dev_regulatory_sign_legend_angle" [d])
             (.measure "st_parking_space_angle" [q]))

/-- The sign's legend states no angle, or one within the resolution of the space's angle. -/
def legendMatches (d q : Arg) : Formula :=
  .or (.not (.atom "dev_regulatory_sign_legend_angle_stated" [d] []))
      (.cmp (legendDifference d q) .le pParkingAngleResolution)

/-- The sign's legend states an angle farther than the resolution from the space's angle. -/
def legendFar (d q : Arg) : Formula :=
  .and (.atom "dev_regulatory_sign_legend_angle_stated" [d] [])
       (.cmp (legendDifference d q) .gt pParkingAngleResolution)

/-- Space `q`'s axis is the angle of parking the devices indicate. -/
def angleIndicated (q : Arg) : Formula :=
  .or (.atom "st_parking_space_angle_marking" [q] [])
      (.existsDevice (.lit "regulatory_sign") "d"
        (.and (angleSignFor vD q) (legendMatches vD q)))

/-- q is not angle-marked, and an angle_parking sign whose conditions hold governs it with a legend
    angle farther than the resolution from q's angle: the comparison through q is unknown. -/
def angleContested (q : Arg) : Formula :=
  .and (.not (.atom "st_parking_space_angle_marking" [q] []))
       (.existsDevice (.lit "regulatory_sign") "d"
         (.and (angleSignFor vD q) (legendFar vD q)))

/-- s's heading lies along q's axis: |heading · axis| at least the tolerance. -/
def headingAlongAxis (q : Arg) : Formula :=
  .cmp (.abs (.add (.mul (.measure "kin_heading" [vS, .lit "x"])
                         (.measure "st_parking_space_axis" [q, .lit "x"]))
                   (.mul (.measure "kin_heading" [vS, .lit "y"])
                         (.measure "st_parking_space_axis" [q, .lit "y"]))))
       .ge pParkingAngleHeadingTolerance

/-- e1 through space q: at the indicated angle; unknown where q's indication is contested. -/
def atAngleThrough (q : Arg) : Formula :=
  .or (.and (angleIndicated q) (headingAlongAxis q))
      (.definedWhen (.not (angleContested q)) .ff)

/-- e1: s on a highway h, its footprint over a parking space lying on h, at the indicated angle. -/
def atIndicatedAngle : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "rel_occupies" [vS, vH] [])
      (.existsRegion (.lit "parking_space") "q"
        (.and (.atom "rel_occupies" [vS, vQ] [])
          (.and (.atom "st_on_way" [vQ, vH] []) (atAngleThrough vQ)))))

-- ---------------------------------------------------------------------------------------------
-- o1: the exceptions DEF-NRS-484A-260 attaches to a halt
-- ---------------------------------------------------------------------------------------------

/-- To avoid conflict with other traffic. -/
def avoidingConflict : Formula :=
  .existsUser "o"
    (.and (.not (.same vO vS))
      (.and (.atom "ru_aggregate" [vO, .lit trafficAggregate] [])
        (.or (.and (.derived "drv_interaction_in_path_ahead" [vS, vO] [])
                   (.cmp (.measure "rel_surface_gap" [vS, vO]) .le pQueueStandstillGap))
             (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
                   (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon])
                         .lt pConflictClearance)))))

/-- In compliance with the directions of a police officer. -/
def officerDirected : Formula :=
  .existsDevice (.lit "human_direction") "g"
    (.and (.atom "dev_human_direction_role" [vG, .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [vG, .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "rel_occupies" [vS, vR] [])
                (.atom "dev_governs" [vG, vR] [])))))

/-- Device `d` governs the approach carrier `c` or the intersection `i` it enters. -/
def governsApproach (d c i : Arg) : Formula :=
  .or (.atom "dev_governs" [d, c] []) (.atom "dev_governs" [d, i] [])

/-- A signal head displaying an indication requiring a halt. -/
def showsHalt (d : Arg) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [d, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(u_turn)"] [])
            (.or (.atom "dev_traffic_signal_shows" [d, .lit "flashing_red"] [])
                 (.atom "dev_traffic_signal_shows" [d, .lit "circular_yellow"] []))))))

/-- A stop sign or a signal showing a halt governs the approach. -/
def deviceRequiresHalt (c i : Arg) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" (governsApproach vD c i))
      (.existsDevice (.lit "traffic_signal") "d" (.and (showsHalt vD) (governsApproach vD c i)))

/-- s's body within the stop-point tolerance of region `r`. -/
def nearRegion (r : Arg) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, r]) .le pStopPointTolerance

/-- At the mark of carrier c's entrance: a stop line or crosswalk recorded as marking it, or the
    intersection where the carrier's marks are observed and none is recorded. -/
def atMark (c i : Arg) : Formula :=
  .or (.existsRegion (.lit "stop_line") "m"
        (.and (.atom "st_entrance_of" [vM, c] []) (nearRegion vM)))
    (.or (.existsRegion (.lit "crosswalk") "m"
           (.and (.atom "st_entrance_of" [vM, c] []) (nearRegion vM)))
         (.and (.and (.forallRegion (.lit "stop_line") "m" (.not (.atom "st_entrance_of" [vM, c] [])))
                     (.forallRegion (.lit "crosswalk") "m" (.not (.atom "st_entrance_of" [vM, c] []))))
               (nearRegion i)))

/-- The lane-first guard of st.lane_enters: carrier `c` is a lane, or s occupies no lane that enters
    intersection `i`, so a roadway or shoulder beneath an occupied lane is never read. -/
def laneFirst (c i : Arg) : Formula :=
  .or (.atom "st_lane" [c] [])
      (.not (.existsRegion (.lit "lane") "l"
        (.and (.atom "rel_occupies" [vS, .var "l"] [])
              (.atom "st_lane_enters" [.var "l", i] []))))

/-- In compliance with an official traffic-control device: halted on an approach a stop sign or a
    halting signal governs, before the intersection, at the mark of its entrance. -/
def deviceDirected : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, vC] [])
      (.existsRegion (.lit "intersection") "i"
        (.and (.atom "st_lane_enters" [vC, vI] [])
          (.and (laneFirst vC vI)
          (.and (.not (.atom "rel_occupies" [vS, vI] []))
            (.and (deviceRequiresHalt vC vI) (atMark vC vI)))))))

def haltExcepted : Formula :=
  .or avoidingConflict (.or officerDirected deviceDirected)

/-- Obligation: o1 (obligation): shall not stop, stand or park; e1 (exception, meets_duty: beside the duty): other than at the angle to the curb or edge of the highway indicated by such devices -/
def obligation : Formula :=
  .or (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
    (.or atIndicatedAngle haltExcepted)

def rule : Rule :=
  { id := "NRS_484B_460"
    laws := ["NRS-484B-460"]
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

end TrafficSpec.Rules.NRS_484B_460
