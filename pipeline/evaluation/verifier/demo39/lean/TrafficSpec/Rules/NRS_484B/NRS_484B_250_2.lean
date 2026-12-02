/-
  NRS_484B_250_2 — NRS-484B-250-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 2. When
    s2 (trigger): two vehicles enter an intersection from different highways
    s3 (standard): at approximately the same time
    s4 (subject): the driver of the vehicle
    s5 (condition): on the left
    s6 (obligation): shall yield
    s7 (standard): the right-of-way
    s8 (condition): to the vehicle on the right
    s9 (boilerplate): 5.
    s10 (reference): Except as otherwise provided in subsection 4 [NRS-484B-250-4]
    s11 (exception): this section does not apply at intersections controlled by official traffic-control devices
    s12 (exception): or to vehicles approaching each other from opposite directions
    s13 (exception): when the driver of one of the vehicles
    s14 (exception): is intending to
    s15 (exception): or is making a left turn

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.on_way', 'st.highway', 'st.travel_region'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['rel.bearing'], derived []
    s6: atoms ['rel.occupies', 'st.intersection'], derived []
    s8: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.bearing'], derived []
    s11: atoms ['dev.governs', 'dev.traffic_signal', 'dev.stop_sign', 'dev.yield_sign', 'dev.lane_control_signal', 'dev.pedestrian_signal', 'dev.crossing_warning_signal', 'dev.speed_limit_beacon', 'dev.speed_limit_sign', 'dev.regulatory_sign', 'dev.zone_sign', 'dev.railway_signal_or_gate', 'dev.temporary_traffic_control', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived []
    s12: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.lane_enters', 'st.travel_region'], derived ['drv.road.opposed_directions']
    s13: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s15: atoms [], derived ['drv.motion.left_turn']

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    s10: NRS_484B_250_4_o1 disjoint map {'ego': 'ego'} — witnesses no_effect_1_target, no_effect_1_node
    s10: NRS_484B_250_4_o2 disjoint map {'ego': 'ego'} — witnesses no_effect_2_target, no_effect_2_node

  How each is written:
    s4, binder class: ru_aggregate(ego, DEF-NRS-484A-320::vehicle).
    s2 (ego): at the judged observation the ego enters intersection x from carrier c: c is a travel
      region with st_lane_enters(c, x); rel_occupies(ego, x) rises here, and `since` reads the
      observation before (x unoccupied there, c occupied). The other vehicle o (ru_aggregate, not
      the ego) has a carrier co with st_lane_enters(co, x); 'different highways' is a highway h
      with st_on_way(co, h) and not st_on_way(c, h).
    s3 (operationalization 1): o's own entry into x from co (same form as the ego's) at some
      observation of the p.simultaneous_arrival_window behind (`not holdsFor not`), or o occupies
      co and not x with st_region_geometry_distance(o, x) <= kin_speed(o) * the window.
    s5, s8: rel_bearing(ego, o, right).
    s11 (lifts_duty, negated): some travel region r that is x itself or a carrier entering x
      (st_lane_enters) is governed (dev_governs) by a device of one of the twelve listed sign,
      signal and temporary-device kinds; dev.human_direction is not read.
    s12-s15 (lifts_duty, negated, one exception): drv_road_opposed_directions(c, co) with
      p.opposed_direction_tolerance, and (the ego or o declares int.left_turn at x at the judged
      observation, or drv_motion_left_turn of the ego or o with p.turn_window,
      p.left_turn_min_angle, p.left_turn_max_angle).
    s6, s7 (operationalization 2): the obligation re-binds x, c (with the device exception) and
      every o, co with the whole selection above, and requires for each that not
      (prim_closest_approach_within(ego, o, p.yield_conflict_horizon) and
       prim_closest_approach_distance(ego, o, p.yield_conflict_horizon) < p.yield_conflict_clearance).
    Choices the record left open: none beyond the form; the device exception is per intersection
    and the opposite-direction exception per pair, so both are part of the re-bound selection.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_2

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pLeftTurnMaxAngle : Term := .param "p.left_turn_max_angle"
def pLeftTurnMinAngle : Term := .param "p.left_turn_min_angle"
def pOpposedDirectionTolerance : Term := .param "p.opposed_direction_tolerance"
def pSimultaneousArrivalWindow : Term := .param "p.simultaneous_arrival_window"
def pTurnWindow : Term := .param "p.turn_window"
def pYieldConflictClearance : Term := .param "p.yield_conflict_clearance"
def pYieldConflictHorizon : Term := .param "p.yield_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- The admitted aggregate of s2, s4, s8, s12, s13. -/
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"

/-- A disjunction of a non-empty list. -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- rel.occupies: road user `u`'s footprint overlaps region `r`. -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []

/-- st.lane_enters: carrier `c` is an approach to intersection `x`. -/
def approachTo (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []

/-- st.on_way: region `r` lies on highway `h`. -/
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []

/-- s2: road user `u` enters `x` from `c` here: its footprint overlaps `x` now and did not at the
    observation before, at which it occupied `c` (the `since` reaches that observation exactly,
    because `x` was not occupied there). -/
def entersFrom (u x c : String) : Formula :=
  .and (.rises (occ u x)) (.since (occ u x) (.and (occ u c) (.not (occ u x))))

/-- s2: the ego enters `x` from carrier `c`, an approach to `x`. -/
def egoEntry : Formula :=
  .and (approachTo "c" "x") (entersFrom "ego" "x" "c")

/-- s11: the device kinds of a sign, a signal or a temporary device (dev.human_direction is none). -/
def deviceKinds : List String :=
  [ "traffic_signal", "stop_sign", "yield_sign", "lane_control_signal", "pedestrian_signal"
  , "crossing_warning_signal", "speed_limit_beacon", "speed_limit_sign", "regulatory_sign"
  , "zone_sign", "railway_signal_or_gate", "temporary_traffic_control" ]

/-- s11: some device of the listed kinds governs region `r` (dev.governs). -/
def governedBy (r : String) : Formula :=
  anyOf (deviceKinds.map fun k => .existsDevice (.lit k) "d" (.atom "dev_governs" [.var "d", .var r] []))

/-- s11: `x` is controlled by an official traffic-control device: a device governs `x` itself or a
    carrier entering `x` (st.lane_enters, over st.travel_region). -/
def controlled : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.or (.same (.var "r") (.var "x")) (approachTo "r" "x")) (governedBy "r"))

/-- s2 'from different highways': a highway on which `o`'s carrier `co` lies and the ego's `c` does not. -/
def differentHighways : Formula :=
  .existsRegion (.lit "highway") "h" (.and (onWay "co" "h") (.not (onWay "c" "h")))

/-- s3 (operationalization 1): `o` arrives at approximately the same time as the ego's entry: it
    entered `x` from `co` within the window behind, or, still on `co` and not in `x`, its ground
    distance to `x` is at most its speed times the window. -/
def arrivesTogether : Formula :=
  .or (.not (.holdsFor .time pSimultaneousArrivalWindow "ego" (.not (entersFrom "o" "x" "co"))))
      (.and (occ "o" "co")
        (.and (.not (occ "o" "x"))
          (.cmp (.measure "st_region_geometry_distance" [.var "o", .var "x"]) .le
                (.mul (.measure "kin_speed" [.var "o"]) pSimultaneousArrivalWindow))))

/-- s5, s8: `o` lies on the ego's right (rel.bearing, lateral component to the right). -/
def onRight : Formula := .atom "rel_bearing" [vEgo, .var "o", .lit "right"] []

/-- s13-s15: the ego or `o` intends a left turn at `x` (int.left_turn) or is making one
    (drv.motion.left_turn). -/
def leftTurning : Formula :=
  anyOf
    [ .intent "int.left_turn" vEgo (.var "x")
    , .intent "int.left_turn" (.var "o") (.var "x")
    , .derived "drv_motion_left_turn" [vEgo] [pTurnWindow, pLeftTurnMinAngle, pLeftTurnMaxAngle]
    , .derived "drv_motion_left_turn" [.var "o"] [pTurnWindow, pLeftTurnMinAngle, pLeftTurnMaxAngle] ]

/-- s12-s15: the pair approaches from opposite directions (the carriers' designated directions,
    drv.road.opposed_directions) while one of them intends or makes a left turn. -/
def excepted : Formula :=
  .and (.derived "drv_road_opposed_directions" [.var "c", .var "co"] [pOpposedDirectionTolerance])
       leftTurning

/-- The selection of the other vehicle `o` and its carrier `co`, given `x` and the ego's `c`. -/
def otherSelected : Formula :=
  .and (.not (.same (.var "o") vEgo))
    (.and (.atom "ru_aggregate" [.var "o", .lit aggVehicle] [])
      (.and (approachTo "co" "x")
        (.and differentHighways
          (.and arrivesTogether
            (.and onRight (.not excepted))))))

/-- s7 (operationalization 2): a conflict: the centres approach within the horizon at a centre
    distance below the clearance. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vEgo, .var "o"] [pYieldConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vEgo, .var "o"] [pYieldConflictHorizon]) .lt
             pYieldConflictClearance)

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit aggVehicle] []

/-- Applicability: s2 (trigger): two vehicles enter an intersection from different highways; s5 (condition): on the left; s8 (condition): to the vehicle on the right; s11 (exception, lifts_duty: negated): this section does not apply at intersections controlled by official traffic-control devices; s12 (exception, lifts_duty: negated): or to vehicles approaching each other from opposite directions; s13 (exception, lifts_duty: negated): when the driver of one of the vehicles; s14 (exception, lifts_duty: negated): is intending to; s15 (exception, lifts_duty: negated): or is making a left turn -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (.and egoEntry
        (.and (.not controlled)
          (.existsUser "o" (.existsRegion (.lit "travel_region") "co" otherSelected)))))

/-- Obligation: s3 (standard): at approximately the same time; s6 (obligation): shall yield; s7 (standard): the right-of-way -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.implies (.and egoEntry (.not controlled))
        (.forallUser "o" (.forallRegion (.lit "travel_region") "co"
          (.implies otherSelected (.not conflict))))))

def rule : Rule :=
  { id := "NRS_484B_250_2"
    laws := ["NRS-484B-250-2"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations :=
      [ { standard := "at approximately the same time"
          concepts := ["kin.speed", "rel.occupies", "st.lane_enters", "st.region_geometry"]
          params := ["p.simultaneous_arrival_window"]
          convention := "follow-up headway at unsignalized intersections: two entries are at approximately the same time where o's footprint first overlapped x (rel.occupies) within the window before the ego's entry, or o, still on its carrier entering x (st.lane_enters), is at a ground distance to x (st.region_geometry) at most its speed (kin.speed) times the window, so that its arrival differs from the ego's by no more than the window"
          surrogate := false }
      , { standard := "the right-of-way"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.yield_conflict_horizon", "p.yield_conflict_clearance"]
          convention := "traffic-conflict technique: the right-of-way (DEF-NRS-484A-210) is owed where the vehicles approach 'under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other', read as a predicted closest approach of the two centres under constant velocities within the time-to-collision horizon at a centre distance below the near-contact clearance of passenger-car design vehicles"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_250_2
