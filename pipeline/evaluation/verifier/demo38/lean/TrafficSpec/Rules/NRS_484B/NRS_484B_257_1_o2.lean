/-
  NRS_484B_257_1_o2 — NRS-484B-257-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (exception): Except when traffic is being controlled by a police officer or a traffic-control signal:
    d2 (trigger): When proper signs have been erected,
    d3 (subject): the driver of a vehicle
    d4 (sibling): shall stop or yield at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, then at the point nearest the intersection where the driver has a view of approaching traffic on the through highway.
    e1 (condition): After having stopped or, in the event of a yield sign, slowed or stopped,
    e2 (obligation): the driver shall yield
    e3 (standard): the right-of-way
    e4 (condition): to other vehicles which have entered the intersection from such through highway
    e5 (condition): or which are approaching so closely on such through highway
    e6 (standard): as to constitute an immediate hazard
    e7 (condition): during the time such driver is moving across or within the intersection.

  Elements (span → atoms, derived):
    d1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.traffic_signal', 'dev.inoperative', 'dev.governs', 'st.lane_enters', 'rel.occupies', 'st.intersection', 'st.lane', 'st.roadway'], derived []
    d2: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters', 'rel.occupies', 'st.intersection', 'st.lane', 'st.roadway'], derived []
    d3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e1: atoms ['kin.accel_longitudinal', 'dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'prim.region_offset_along', 'st.region_geometry', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.lane_direction', 'st.sight_along_way', 'st.on_way', 'st.highway', 'rel.occupies', 'st.lane_enters', 'st.lane', 'st.roadway', 'st.intersection'], derived ['drv.motion.at_rest', 'drv.position.enters_region']
    e2: atoms [], derived ['drv.motion.at_rest']
    e4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.on_way', 'st.highway', 'st.lane', 'st.roadway'], derived ['drv.position.enters_region']
    e5: atoms ['rel.occupies', 'st.lane_enters', 'st.on_way', 'st.highway', 'st.lane', 'st.roadway'], derived []
    e7: atoms ['rel.occupies', 'st.intersection'], derived []

  How each span is written:
    d3: the binder's class, ru_aggregate DEF-NRS-484A-320::vehicle.
    e7: an intersection `i` the subject occupies continuously since its latest entry
        (`since (rel_occupies ego i) (enters_region ego i ∧ …)`); the carrier `c` (a lane or a
        roadway segment, one quantifier per kind) is one entering `i` (st_lane_enters) that the
        subject occupied, short of `i`, at the observation before that entry.
    d2: at that entry a stop sign or a yield sign governs `c` (dev_governs).
    e1/d4: the act, found on `c`: the subject stayed on `c` short of `i` from the act to the entry.
        The act is at the place and is a halt (drv.motion.at_rest), or, where a yield sign and no
        stop sign governs `c`, a slowing (kin_accel_longitudinal below −p.decel_resolution). The
        place: a stop line marking `c`'s entrance (st_entrance_of) with the body within
        p.stop_point_tolerance of it; where no stop line marks it, a crosswalk marking it, not
        occupied, ahead along `c`'s direction (prim_region_offset_along > 0) with the body within
        the tolerance; where neither marks it, the body within the tolerance of the intersection
        with a sight along the through highway (st_sight_along_way) of at least
        p.stop_view_sight_distance.
    through highway: a highway `h` that `i` lies on and `c` does not (st_on_way).
    d1 (lifts_duty): negated in the applicability, read at the judged observation: the subject's
        traffic (ru_aggregate DEF-NRS-484A-285::traffic) controlled by a human direction of role
        police_officer, or a traffic signal neither inoperative nor showing dark, governing `i` or
        `c`. It speaks of the subject's traffic, not of which intersection is selected, so the
        obligation does not repeat it.
    e4: another vehicle that occupies `i` continuously since its latest entry, having occupied, at
        the observation before that entry, a carrier `c2` entering `i` that lies on `h`.
    e5/e6: another vehicle occupying such a `c2` and in conflict with the subject.
    e2/e3: for each vehicle owed precedence, the subject at rest or not in conflict with it; the
        obligation repeats the whole selection of `i`, `c` and `h`.
    e3/e6 conflict: prim_closest_approach_within (horizon p.right_of_way_horizon) and
        prim_closest_approach_distance below p.right_of_way_clearance.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDecelResolution : Term := .param "p.decel_resolution"
def pRightOfWayClearance : Term := .param "p.right_of_way_clearance"
def pRightOfWayHorizon : Term := .param "p.right_of_way_horizon"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"
def pStopViewSightDistance : Term := .param "p.stop_view_sight_distance"

def zeroMetres : Term := .lit Q.zero .metre

/-! Variables: `i` the intersection, `c` the carrier the subject entered it from, `h` the through
    highway, `v` a vehicle owed precedence, `c2` its carrier, `s` a stop line, `w` a crosswalk,
    `d` a device. -/

def v (n : String) : Arg := .var n

/-- A road user's footprint overlaps a region (rel.occupies). -/
def occ (x r : String) : Formula := .atom "rel_occupies" [v x, v r] []
/-- Region `r` lies on highway `h` (st.on_way). -/
def onWay (r h : String) : Formula := .atom "st_on_way" [v r, v h] []
/-- Carrier `c` is an approach to intersection `i` (st.lane_enters). -/
def laneEnters (c i : String) : Formula := .atom "st_lane_enters" [v c, v i] []
/-- Device `d` governs region `r` (dev.governs). -/
def governs (d r : String) : Formula := .atom "dev_governs" [v d, v r] []
/-- Stop line or crosswalk `m` marks carrier `c`'s entrance (st.entrance_of). -/
def entranceOf (m c : String) : Formula := .atom "st_entrance_of" [v m, v c] []
/-- Ground distance from the subject's body to region `r` (st.region_geometry). -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vEgo, v r]
/-- Membership of DEF-NRS-484A-320 "vehicle". -/
def isVehicle (x : String) : Formula := .atom "ru_aggregate" [v x, .lit "DEF-NRS-484A-320::vehicle"] []
/-- The subject at rest (drv.motion.at_rest). -/
def egoAtRest : Formula := .derived "drv_motion_at_rest" [vEgo] [pSpeedResolution]
/-- Road user `x` enters region `r` at the observation (drv.position.enters_region). -/
def entersRegion (x r : String) : Formula := .derived "drv_position_enters_region" [v x, v r] []

/-- A carrier: a lane or a roadway segment. -/
def someCarrier (c : String) (φ : Formula) : Formula :=
  .or (.existsRegion (.lit "lane") c φ) (.existsRegion (.lit "roadway") c φ)

/-- e3/e6: the conflict criterion. Under constant velocities the centres of the subject and `x`
    reach their closest approach within the horizon, at a centre distance below the clearance. -/
def conflict (x : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [vEgo, v x] [pRightOfWayHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vEgo, v x] [pRightOfWayHorizon]) .lt
             pRightOfWayClearance)

/-- d2: a stop sign or a yield sign governs carrier `c`. -/
def signGoverns (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" (governs "d" c))
      (.existsDevice (.lit "yield_sign") "d" (governs "d" c))

/-- e1: the act. A halt; or, where only a yield sign governs `c` (a yield sign and no stop sign),
    a slowing: longitudinal acceleration below minus the deceleration resolution. -/
def actMotion (c : String) : Formula :=
  .or egoAtRest
    (.and (.and (.existsDevice (.lit "yield_sign") "d" (governs "d" c))
                (.forallDevice (.lit "stop_sign") "d" (.not (governs "d" c))))
          (.cmp (.measure "kin_accel_longitudinal" [vEgo]) .lt (.neg pDecelResolution)))

/-- d4 (carried in e1): the place. At a stop line marking `c`'s entrance (body within the stop-point
    tolerance of it); where there is none, before entering a crosswalk marking that entrance (not
    occupying it, the crosswalk ahead along `c`'s direction, body within the tolerance of it); where
    there is none either, at the point nearest the intersection (body within the tolerance of it)
    with a view along the through highway of at least the stop-view sight distance. -/
def place (i c h : String) : Formula :=
  let stopLine : Formula := .existsRegion (.lit "stop_line") "s"
    (.and (entranceOf "s" c) (.cmp (distTo "s") .le pStopPointTolerance))
  let noStopLine : Formula := .forallRegion (.lit "stop_line") "s" (.not (entranceOf "s" c))
  let crosswalk : Formula := .existsRegion (.lit "crosswalk") "w"
    (.and (.and (entranceOf "w" c) (.not (occ "ego" "w")))
          (.and (.cmp (.quantity "prim_region_offset_along" [vEgo, v "w", v c] []) .gt zeroMetres)
                (.cmp (distTo "w") .le pStopPointTolerance)))
  let noCrosswalk : Formula := .forallRegion (.lit "crosswalk") "w" (.not (entranceOf "w" c))
  let viewPoint : Formula :=
    .and (.cmp (distTo i) .le pStopPointTolerance)
         (.cmp (.measure "st_sight_along_way" [vEgo, v h]) .ge pStopViewSightDistance)
  .or stopLine (.or (.and noStopLine crosswalk) (.and (.and noStopLine noCrosswalk) viewPoint))

/-- On carrier `c`, not yet in intersection `i`. -/
def onApproach (i c : String) : Formula := .and (occ "ego" c) (.not (occ "ego" i))

/-- d2, e1, e7: the subject occupies `i` continuously since its latest entry; at that entry a stop
    or yield sign governed `c`; at the observation before it the subject was on `c`, and it had
    stayed on `c`, short of `i`, since its act at the place. -/
def selection (i c h : String) : Formula :=
  .and (laneEnters c i)
    (.since (occ "ego" i)
      (.and (.and (entersRegion "ego" i) (signGoverns c))
            (.since (occ "ego" i)
              (.since (onApproach i c)
                (.and (onApproach i c) (.and (place i c h) (actMotion c)))))))

/-- The through highway: one intersection `i` lies on and the subject's carrier `c` does not. -/
def through (i c h : String) : Formula := .and (onWay i h) (.not (onWay c h))

/-- d1: traffic controlled by a police officer, or by an operating traffic-control signal (not
    inoperative, not dark), governing the intersection or the subject's carrier. -/
def controlled (i c : String) : Formula :=
  let gov : Formula := .or (governs "d" i) (governs "d" c)
  .and (.atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-285::traffic"] [])
    (.or (.existsDevice (.lit "human_direction") "d"
            (.and (.atom "dev_human_direction_role" [v "d", .lit "police_officer"] []) gov))
         (.existsDevice (.lit "traffic_signal") "d"
            (.and (.and (.not (.atom "dev_inoperative" [v "d"] []))
                        (.not (.atom "dev_traffic_signal_shows" [v "d", .lit "dark"] [])))
                  gov)))

/-- e4: `x` occupies `i` continuously since its latest entry, and at the observation before that
    entry it was on `c2`. -/
def enteredFrom (x i c2 : String) : Formula :=
  .since (occ x i)
    (.and (entersRegion x i)
          (.since (occ x i) (.and (occ x c2) (.not (occ x i)))))

/-- e4/e5: `x`, a vehicle other than the subject, is owed precedence: on a carrier `c2` entering `i`
    that lies on the through highway `h`, it has entered `i` from `c2`, or it occupies `c2` and is
    so close as to be an immediate hazard. -/
def owed (x i h : String) : Formula :=
  .and (.and (isVehicle x) (.not (.same (v x) vEgo)))
    (someCarrier "c2"
      (.and (.and (laneEnters "c2" i) (onWay "c2" h))
            (.or (enteredFrom x i "c2") (.and (occ x "c2") (conflict x)))))

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := isVehicle "ego"

/-- Applicability: d1 (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer or a traffic-control signal:; d2 (trigger): When proper signs have been erected,; e1 (condition): After having stopped or, in the event of a yield sign, slowed or stopped,; e4 (condition): to other vehicles which have entered the intersection from such through highway; e5 (condition): or which are approaching so closely on such through highway; e7 (condition): during the time such driver is moving across or within the intersection. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "i"
    (.existsRegion (.lit "highway") "h"
      (.and (someCarrier "c"
              (.and (.and (selection "i" "c" "h") (through "i" "c" "h"))
                    (.not (controlled "i" "c"))))
            (.existsUser "v" (owed "v" "i" "h"))))

/-- Obligation: e2 (obligation): the driver shall yield; e3 (standard): the right-of-way; e6 (standard): as to constitute an immediate hazard -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "i"
    (.forallRegion (.lit "highway") "h"
      (.implies (someCarrier "c" (.and (selection "i" "c" "h") (through "i" "c" "h")))
        (.forallUser "v"
          (.implies (owed "v" "i" "h") (.or egoAtRest (.not (conflict "v")))))))

def rule : Rule :=
  { id := "NRS_484B_257_1_o2"
    laws := ["NRS-484B-257-1"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "the right-of-way: precedence where the two approach \"under such circumstances of direction, speed and proximity as to give rise to the danger of a crash\" (DEF-NRS-484A-210)"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.right_of_way_horizon", "p.right_of_way_clearance"]
          convention := "Time-to-collision conflict criterion of the traffic conflict technique: conflict where, under constant velocities, the centres of the subject and the other reach their closest approach within the horizon (prim.closest_approach_within) at a centre distance below the clearance (prim.closest_approach_distance); direction, speed and proximity enter through the velocities and positions read."
          surrogate := false }
      , { standard := "approaching so closely as to constitute an immediate hazard"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.right_of_way_horizon", "p.right_of_way_clearance"]
          convention := "The same time-to-collision conflict criterion: an approaching vehicle on the through highway is an immediate hazard where, under constant velocities, its centre and the subject's reach their closest approach within the horizon at a centre distance below the clearance; its speed and distance enter through the primitives."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_257_1_o2
