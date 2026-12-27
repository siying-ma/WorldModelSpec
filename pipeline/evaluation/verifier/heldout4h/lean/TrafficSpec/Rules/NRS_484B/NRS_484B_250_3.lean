/-
  NRS_484B_250_3 — NRS-484B-250-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 3.
    s2 (trigger): When two vehicles enter an intersection
    s3 (standard): at approximately the same time,
    s4 (condition): one vehicle traveling on a highway which ends at the intersection
    s5 (condition): and the other vehicle traveling on a through highway,
    s6 (subject): the driver of the vehicle on the highway which ends at the intersection
    s7 (obligation): shall yield the right-of-way to the other vehicle.
    s8 (boilerplate): 5.
    s9 (reference): Except as otherwise provided in subsection 4 [NRS-484B-250-4],
    s10 (exception): this section does not apply at intersections controlled by official traffic-control devices
    s11 (exception): or to vehicles approaching each other from opposite directions,
    s12 (exception): when the driver of one of the vehicles
    s13 (exception): is intending to
    s14 (exception): or is making a left turn.

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    s4: atoms ['st.highway', 'st.on_way', 'st.lane_enters', 'st.lane', 'st.travel_region', 'st.lane_connectivity', 'st.lane_direction', 'rel.occupies'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'st.highway', 'st.on_way', 'st.lane_enters', 'rel.occupies', 'st.intersection'], derived ['drv.road.priority_way_at']
    s6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s7: atoms ['kin.accel_longitudinal', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    s10: atoms ['dev.governs', 'dev.stop_sign', 'dev.yield_sign', 'dev.traffic_signal', 'st.lane_enters', 'st.travel_region'], derived []
    s11: atoms ['st.lane_enters', 'st.lane_direction', 'rel.occupies', 'st.lane', 'st.travel_region'], derived []
    s12: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'sig.turn_indicator', 'sig.hand_signal'], derived []
    s14: atoms [], derived ['drv.motion.heading_change_since_entry']

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    s9: NRS_484B_250_4_o1 disjoint map {'s': 's'} — witnesses no_effect_1_target, no_effect_1_node
    s9: NRS_484B_250_4_o2 disjoint map {'s': 's'} — witnesses no_effect_2_target, no_effect_2_node
    s9: NRS_484B_250_4_o3 disjoint map {'s': 's'} — witnesses no_effect_3_target, no_effect_3_node

  How each span is written:
    One `selection x v` (intersection x, other road user v) is stated once and read twice: the
    applicability is "some x and some v satisfy it"; the obligation is "for every x and v that
    satisfy it and are in conflict with s, s yields" (the record's "for every such v").
    s2/s3: s overlaps x and has at every observation since its entry (`since (rel_occupies s x)`);
      at that entry (drv.position.enters_region), v enters x within p.simultaneous_entry_time
      behind (`onceWithin`) or ahead (`within`): entries no more than that far apart.
    s4: the entry is from carrier c1 lying on highway h1: at the observation before the entry, s
      outside x occupied c1, an approach into x (st.lane_enters), lanes first (c1 a lane, or no
      lane s occupies enters x). h1 ends at x: no lane of h1 entering x leads (st.lane_connectivity)
      directly, or through a lane it leads into, into a lane of h1 whose direction (st.lane_direction)
      has dot product at least p.following_heading_tolerance with its own. The record's "a lane
      overlapping x" is the lane the approach lane leads into: an approach lane ends at x's edge,
      so the lane it leads into begins there; no atom relates two regions' extents, and the record
      itself reads the relation through connectivity, way and entry.
    s5: v is a vehicle, not s, overlapping x or on an approach carrier into x (lanes first), and
      entered or enters x from carrier c2 lying on highway h2; h2 is a through highway: some
      intersection y lying on h2 at which drv.road.priority_way_at(y, h2) holds.
    s6: the class of s (vehicle aggregate).
    s7: conflict = prim.closest_approach_within(s, v, p.conflict_horizon) and the closest-approach
      centre distance below p.conflict_clearance; yielding = drv.motion.at_rest(s,
      p.halt_speed_tolerance) or kin.accel_longitudinal(s) at or below minus
      p.conflict_response_deceleration.
    s10 (lifts_duty, part of the selection of x): some travel region that is x itself or enters x is
      governed (dev.governs) by a device of kind stop_sign, yield_sign or traffic_signal.
    s11–s14 (lifts_duty, part of the selection of the pair): c1 and c2 opposed (dot product below
      minus p.oncoming_heading_tolerance) and: int.left_turn declared for s at x; or v's turn
      indicator left or hand signal left; or the heading change of s or of v since entering x
      (drv.motion.heading_change_since_entry, step p.heading_since_step_carla_scene_graph) at least
      p.turn_heading_min, read only where that road user has entered x.
    s9: no call (no_effect, disjoint); witnessed by no_effect_* beside NRS_484B_250_4_o1..o3.
  No narrowing is declared: every choice above is the record's own wording.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"
def pSimultaneousEntryTime : Term := .param "p.simultaneous_entry_time"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-- The admitted aggregate of the node's claims (s2, s5, s6, s12). -/
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"

/-- A road user of the vehicle aggregate. -/
def vehicle (u : String) : Formula := .atom "ru_aggregate" [.var u, .lit aggVehicle] []

/-- Footprint overlap (rel.occupies). -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []
/-- Carrier `c` is an approach to intersection `x` (st.lane_enters). -/
def entersX (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
/-- Region `r` lies on way `h` (st.on_way). -/
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []
/-- Lane `a` leads into lane `b` (st.lane_connectivity). -/
def conn (a b : String) : Formula := .atom "st_lane_connectivity" [.var a, .var b] []
/-- Region `c` is a lane (st.lane). -/
def isLane (c : String) : Formula := .atom "st_lane" [.var c] []

/-- drv.position.enters_region: `u`'s footprint overlaps `r` here and not at the observation before. -/
def entersRegion (u r : String) : Formula := .derived "drv_position_enters_region" [.var u, .var r] []

/-- The dot product of two carriers' designated directions (st.lane_direction, read normalised). -/
def dirDot (a b : String) : Term :=
  .add (.mul (.measure "st_lane_direction" [.var a, .lit "x"]) (.measure "st_lane_direction" [.var b, .lit "x"]))
       (.mul (.measure "st_lane_direction" [.var a, .lit "y"]) (.measure "st_lane_direction" [.var b, .lit "y"]))

/-- `c` is an approach carrier of road user `u` into intersection `x` at the observation, lanes
    first (st.lane_enters contract): `u` occupies `c`, `c` enters `x`, and `c` is a lane or `u`
    occupies no lane that enters `x`. `lv` names the inner lane variable. -/
def approachVia (u c x lv : String) : Formula :=
  .and (occ u c)
    (.and (entersX c x)
      (.or (isLane c)
           (.not (.existsRegion (.lit "lane") lv (.and (occ u lv) (entersX lv x))))))

/-- Road user `u` enters `x` here from carrier `c`: it enters `x` now (drv.position.enters_region),
    and at the observation before, outside `x`, `c` was its approach carrier into `x`. -/
def entryFrom (u x c lv : String) : Formula :=
  .and (entersRegion u x)
    (.since (entersRegion u x) (.and (approachVia u c x lv) (.not (occ u x))))

/-- s4: way `h1` ends at intersection `x`: no lane lying on `h1` that enters `x` leads, directly or
    through a lane it leads into, into a lane lying on `h1` whose designated direction is aligned
    with its own within p.following_heading_tolerance. -/
def endsAt (h1 x : String) : Formula :=
  .forallRegion (.lit "lane") "el"
    (.implies (.and (onWay "el" h1) (entersX "el" x))
      (.forallRegion (.lit "lane") "em"
        (.implies (.and (onWay "em" h1) (.cmp (dirDot "el" "em") .ge pFollowingHeadingTolerance))
          (.not (.or (conn "el" "em")
                     (.existsRegion (.lit "lane") "ek" (.and (conn "el" "ek") (conn "ek" "em"))))))))

/-- s5: way `h2` is a through highway: at some intersection `y` lying on it, it is the way with
    priority as the devices show it (drv.road.priority_way_at). -/
def throughHighway (h2 : String) : Formula :=
  .existsRegion (.lit "intersection") "y"
    (.and (onWay "y" h2) (.derived "drv_road_priority_way_at" [.var "y", .var h2] []))

/-- s10: `x` is controlled by a stop sign, a yield sign or a traffic signal head (any state)
    governing `x` itself or a carrier entering `x` (dev.governs read through st.lane_enters). -/
def controlled (x : String) : Formula :=
  .existsRegion (.lit "travel_region") "gc"
    (.and (.or (.same (.var "gc") (.var x)) (entersX "gc" x))
      (.or (.existsDevice (.lit "stop_sign") "gd" (.atom "dev_governs" [.var "gd", .var "gc"] []))
        (.or (.existsDevice (.lit "yield_sign") "gd" (.atom "dev_governs" [.var "gd", .var "gc"] []))
             (.existsDevice (.lit "traffic_signal") "gd" (.atom "dev_governs" [.var "gd", .var "gc"] [])))))

/-- s11: the approach carriers `c1` (of s) and `c2` (of v) are opposed: the dot product of their
    designated directions is below minus p.oncoming_heading_tolerance. -/
def opposed (c1 c2 : String) : Formula :=
  .cmp (dirDot c1 c2) .lt (.neg pOncomingHeadingTolerance)

/-- The heading change of `u` since it last entered `x`, read only where it has entered `x`. -/
def turnedLeft (u x : String) : Formula :=
  .and (.since .tt (entersRegion u x))
    (.cmp (.quantity "drv_motion_heading_change_since_entry" [.var u, .var x] [pHeadingSinceStepCarlaSceneGraph])
      .ge pTurnHeadingMin)

/-- s12–s14: the driver of one of the vehicles intends to or is making a left turn: s's declared
    intention int.left_turn at `x`; v's left turn indicator or left hand signal; or either's heading
    change since entering `x` at least p.turn_heading_min. -/
def leftTurn (x v : String) : Formula :=
  .or (.intent "int.left_turn" vS (.var x))
    (.or (.atom "sig_turn_indicator" [.var v, .lit "left"] [])
      (.or (.atom "sig_hand_signal" [.var v, .lit "left"] [])
        (.or (turnedLeft "s" x) (turnedLeft v x))))

/-- s2, s3, s4, s5: s overlaps `x` and has at every observation since it entered `x` from carrier
    `c1`; at that entry, v entered `x` from carrier `c2` within p.simultaneous_entry_time before or
    after it. -/
def entries (x c1 v c2 : String) : Formula :=
  .since (occ "s" x)
    (.and (entryFrom "s" x c1 "la")
      (.or (.onceWithin .time pSimultaneousEntryTime "s" (entryFrom v x c2 "lb"))
           (.within .time pSimultaneousEntryTime "s" (entryFrom v x c2 "lb"))))

/-- The whole selection of the intersection `x` and the other vehicle `v`, with the exceptions that
    exclude a pair (s10 of `x`; s11–s14 of the pair's approaches): stated once, read in the
    applicability and again in the obligation. -/
def selection (x v : String) : Formula :=
  .and (.not (.same (.var v) vS))
   (.and (vehicle v)
    (.and (.not (controlled x))
     (.and (.or (occ v x) (.existsRegion (.lit "travel_region") "c3" (approachVia v "c3" x "lc")))
      (.existsRegion (.lit "highway") "h1"
       (.and (endsAt "h1" x)
        (.existsRegion (.lit "highway") "h2"
         (.and (throughHighway "h2")
          (.existsRegion (.lit "travel_region") "c1"
           (.and (onWay "c1" "h1")
            (.existsRegion (.lit "travel_region") "c2"
             (.and (onWay "c2" "h2")
              (.and (entries x "c1" v "c2")
                    (.not (.and (opposed "c1" "c2") (leftTurn x v)))))))))))))))

/-- s7: v approaches s so as to give rise to the danger of a crash, by the traffic-conflict
    technique: the centres approach within p.conflict_horizon to below p.conflict_clearance. -/
def conflict (v : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var v] [pConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, .var v] [pConflictHorizon]) .lt pConflictClearance)

/-- s7: s grants precedence: at rest, or decelerating at p.conflict_response_deceleration or more. -/
def yields : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := vehicle "s"

/-- Applicability: s2 (trigger): When two vehicles enter an intersection; s4 (condition): one vehicle traveling on a highway which ends at the intersection; s5 (condition): and the other vehicle traveling on a through highway,; s10 (exception, lifts_duty: negated): this section does not apply at intersections controlled by official traffic-control devices; s11 (exception, lifts_duty: negated): or to vehicles approaching each other from opposite directions,; s12 (exception, lifts_duty: negated): when the driver of one of the vehicles; s13 (exception, lifts_duty: negated): is intending to; s14 (exception, lifts_duty: negated): or is making a left turn. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" (.existsUser "v" (selection "x" "v"))

/-- Obligation: s3 (standard): at approximately the same time,; s7 (obligation): shall yield the right-of-way to the other vehicle. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallUser "v" (.implies (.and (selection "x" "v") (conflict "v")) yields))

def rule : Rule :=
  { id := "NRS_484B_250_3"
    laws := ["NRS-484B-250-3"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations :=
      [ { standard := "at approximately the same time"
          concepts := ["drv.position.enters_region"]
          params := ["p.simultaneous_entry_time"]
          convention := "the reading's catalogued convention for simultaneous entry: two vehicles enter at approximately the same time where their entries into the intersection (drv.position.enters_region) lie no more than p.simultaneous_entry_time apart, \"The largest difference between two vehicles' entries into an intersection at which they enter at approximately the same time\""
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_250_3
