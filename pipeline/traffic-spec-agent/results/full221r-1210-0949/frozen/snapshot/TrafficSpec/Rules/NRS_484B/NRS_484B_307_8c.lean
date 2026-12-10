/-
  NRS_484B_307_8c — NRS-484B-307-8c

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (trigger): 8. Where the signal is a steady red signal alone
    f2 (condition): (c) After complying with the requirement to stop
    f3 (subject): vehicular traffic
    f4 (condition): facing such a signal
    f5 (condition): and situated on the extreme right of the highway
    f6 (condition): may proceed into the intersection
    f7 (condition): for a right turn
    f8 (condition): only when the intersecting highway is two-directional or one-way to the right
    f9 (condition): or vehicular traffic facing such a signal and situated on the extreme left of a one-way highway may proceed into the intersection
    f10 (condition): for a left turn
    f11 (condition): only when the intersecting highway is one-way to the left
    f12 (obligation): but must yield the right-of-way
    f13 (condition): to pedestrians and other traffic
    f14 (condition): proceeding as directed by the signal at the intersection

  Elements (span → atoms, derived):
    f1: atoms ['dev.traffic_signal'], derived []
    f3: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f4: atoms ['dev.governs', 'rel.occupies', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    f5: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency', 'st.highway', 'st.on_way'], derived []
    f6: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.at_rest', 'drv.position.enters_region']
    f8: atoms ['st.highway', 'st.intersection', 'st.on_way', 'st.one_way_roadway', 'st.median_or_divider', 'st.lane_direction'], derived []
    f9: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle', 'dev.governs', 'rel.occupies', 'st.lane', 'st.lane_adjacency', 'st.lane_enters', 'st.one_way_roadway', 'st.on_way', 'st.intersection'], derived ['drv.motion.at_rest', 'drv.position.enters_region']
    f11: atoms ['st.highway', 'st.on_way', 'st.one_way_roadway', 'st.lane_direction'], derived []
    f12: atoms ['drv.motion.at_rest', 'kin.accel_longitudinal', 'prim.closest_approach_distance', 'prim.closest_approach_within'], derived []
    f13: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    f14: atoms ['dev.governs', 'dev.governs_crossing', 'dev.pedestrian_signal', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']

  Compositions (span → node, as, map):
    f2: NRS_484B_307_8a_o1 as compliance map {'s': 's'}

  How each span is written.
    f3: the class of `s` is both admitted aggregates (`ru_aggregate`, traffic and vehicle).
    f1/f4 (`steadyRedAlone c`): some traffic signal head governing the carrier `c` (`dev_governs`)
      shows circular_red and no traffic signal head governing `c` shows any other indication
      (every other spelling of `SignalIndication`). `c` is a lane (`st.lane`) that enters the
      intersection `x` (`st_lane_enters`): both alternatives (f5, f9) need a lane, since they read
      its ordinal or its left neighbour.
    f2: the halt event is `s` at rest (`drv_motion_at_rest`, p.halt_speed_tolerance) occupying `c`,
      its footprint not overlapping `x`, under steady red alone on `c`; `.since` that event, at every
      later observation, `NRS_484B_307_8a_o1` is complied with (`.rule`, s ↦ s) and `s` occupies
      `c` or `x`.
    f6: at the observation `s` is not at rest or occupies `x`; and steady red alone governs `c` now
      or governed it at the observation `s` entered `x` (`drv_position_enters_region`), `s` having
      occupied `x` since.
    f5: `c` lies on a highway `h0` (`st_on_way`) and is the rightmost lane of its direction:
      `st_lane_adjacency` ordinal equals its count.
    f7/f10: the declared intentions `int.right_turn` / `int.left_turn` of `s` at `x`, at the
      judged observation.
    f8: the intersecting highway `h` is a highway `x` lies on that `c` does not lie on; it is
      two-directional where no one-way roadway and no median or divider lies on it, one-way to the
      right where a one-way roadway on it has a direction to the right of `c`'s (2-D cross product
      of the unit directions, `st_lane_direction`, below zero).
    f9: `c` is leftmost: no lane is its left neighbour (`st_lane_adjacency` side `left`; by the
      atom's contract false for every lane exactly where the ordinal is 1 and no neighbour is
      recorded), and the highway `h0` it lies on carries a one-way roadway (`st_on_way`): see the
      doubt recorded in node_report.json (st.on_way relates a region to a highway, so "a lane lying
      on a one-way roadway" is read through the highway they share).
    f11: a one-way roadway on `h` whose direction is to the left of `c`'s (cross product above zero).
    f12–f14 (obligation): for every road user `o` other than `s` that is protected — a pedestrian
      (aggregate) whose footprint overlaps a crosswalk `w` at `x` (`st_entrance_of` a travel region
      entering `x`) or `x` itself, `w` being directed (`dev_governs_crossing`) by a pedestrian head
      showing walk or flashing don't-walk or a traffic head showing circular_green; or a member of
      the traffic aggregate occupying a travel region entering `x` governed by a head showing
      circular_green or a green arrow, or occupying `x` having entered it (`drv_position_enters_region`)
      while occupying such a carrier so governed — it is not the case that `s` and `o` approach
      within the horizon (`prim_closest_approach_within`) to a closest-approach distance below the
      clearance (`prim_closest_approach_distance`; the pedestrian parameters for a pedestrian, the
      conflict parameters otherwise) while `s` is neither at rest nor decelerating at least
      p.conflict_response_deceleration (`kin_accel_longitudinal` ≤ −that value).
    case turn_on_red (permits, f6): `when` is the obligation (s yields at every selected
      intersection), `shown` is the act of proceeding, `s` not at rest.
    3c: the obligation re-selects `x` and `c` with the applicability's whole selection (`selection`),
      every selected pair carrying the duty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_8c

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroRatio : Term := .lit Q.zero .ratio

def aggTraffic : String := "DEF-NRS-484A-285::traffic"
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggPedestrian : String := "DEF-NRS-484A-165::pedestrian"

def v (n : String) : Arg := .var n

/-- A disjunction of a list, with no trailing constant. -/
def disj : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (disj rest)

def member (u : String) (agg : String) : Formula := .atom "ru_aggregate" [v u, .lit agg] []
def occ (u r : String) : Formula := .atom "rel_occupies" [v u, v r] []
def governs (d r : String) : Formula := .atom "dev_governs" [v d, v r] []
def shows (d : String) (i : String) : Formula := .atom "dev_traffic_signal_shows" [v d, .lit i] []
def enters (r x : String) : Formula := .atom "st_lane_enters" [v r, v x] []
def onWay (r h : String) : Formula := .atom "st_on_way" [v r, v h] []

def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
def entersRegion (u r : String) : Formula := .derived "drv_position_enters_region" [v u, v r] []

def arrowDirs : List String := ["left", "right", "straight", "u_turn"]
def arrows (kind : String) : List String := arrowDirs.map fun d => kind ++ "(" ++ d ++ ")"

/-- Every indication other than circular_red. -/
def otherIndications : List String :=
  ["circular_green", "circular_yellow", "flashing_red", "flashing_yellow", "dark", "unknown"]
    ++ arrows "green_arrow" ++ arrows "yellow_arrow" ++ arrows "red_arrow" ++ arrows "flashing_yellow_arrow"

/-- The green indications: circular_green or a green arrow. -/
def greenIndications : List String := ["circular_green"] ++ arrows "green_arrow"

/-- f1/f4: steady red alone governs carrier `c`. `tag` keeps the device variables distinct. -/
def steadyRedAlone (c : String) (tag : String) : Formula :=
  let d := "d_red_" ++ tag
  let e := "d_any_" ++ tag
  .and (.existsDevice (.lit "traffic_signal") d (.and (governs d c) (shows d "circular_red")))
       (.forallDevice (.lit "traffic_signal") e
          (.implies (governs e c) (.not (disj (otherIndications.map (shows e))))))

/-- f2: the halt on `c` short of `x` under steady red alone. -/
def haltEvent (c x : String) : Formula :=
  .and atRest (.and (occ "s" c) (.and (.not (occ "s" x)) (steadyRedAlone c "halt")))

/-- f2: since that halt, the stop requirement complied with and `s` on `c` or in `x`. -/
def sinceHalt (c x : String) : Formula :=
  .since (.and (.rule "NRS_484B_307_8a_o1" [("s", "s")]) (.or (occ "s" c) (occ "s" x)))
         (haltEvent c x)

/-- f6: proceeding: not at rest, or in the intersection. -/
def proceeds (x : String) : Formula := .or (.not atRest) (occ "s" x)

/-- f1/f6: steady red alone governs `c` now, or governed it when `s` entered `x`. -/
def redNowOrAtEntry (c x : String) : Formula :=
  .or (steadyRedAlone c "now")
      (.since (occ "s" x) (.and (entersRegion "s" x) (steadyRedAlone c "entry")))

def dirComp (r : String) (k : String) : Term := .measure "st_lane_direction" [v r, .lit k]
/-- 2-D cross product of `c`'s and `r`'s directions: negative where `r` points to the right of `c`. -/
def cross (c r : String) : Term :=
  .sub (.mul (dirComp c "x") (dirComp r "y")) (.mul (dirComp c "y") (dirComp r "x"))

/-- f8/f11: a one-way roadway on `h` whose direction is to the right (`.lt`) or left (`.gt`) of `c`'s. -/
def oneWayToward (c h : String) (op : CmpOp) (r : String) : Formula :=
  .existsRegion (.lit "one_way_roadway") r (.and (onWay r h) (.cmp (cross c r) op zeroRatio))

/-- f8: two-directional (DEF-NRS-484B-073): no one-way roadway and no median or divider on `h`. -/
def twoDirectional (h : String) : Formula :=
  .and (.not (.existsRegion (.lit "one_way_roadway") "r_ow" (onWay "r_ow" h)))
       (.not (.existsRegion (.lit "median_or_divider") "m_md" (onWay "m_md" h)))

/-- f8/f11: the intersecting highway: one `x` lies on and `c` does not. -/
def intersecting (c x h : String) (body : Formula) : Formula :=
  .existsRegion (.lit "highway") h (.and (onWay x h) (.and (.not (onWay c h)) body))

/-- f5, f7, f8: the right-turn alternative. -/
def rightTurn (c x : String) : Formula :=
  .and (.cmp (.measure "st_lane_adjacency" [v c, .lit "ordinal"]) .eq
             (.measure "st_lane_adjacency" [v c, .lit "count"]))
       (.and (.intent "int.right_turn" vS (v x))
             (intersecting c x "h_r" (.or (twoDirectional "h_r") (oneWayToward c "h_r" .lt "r_rt"))))

/-- f9, f10, f11: the left-turn alternative, `h0` the highway `c` lies on. -/
def leftTurn (c x h0 : String) : Formula :=
  .and (.not (.existsRegion (.lit "lane") "l_left" (.atom "st_lane_adjacency" [v c, .lit "left", v "l_left"] [])))
       (.and (.existsRegion (.lit "one_way_roadway") "r_own" (onWay "r_own" h0))
             (.and (.intent "int.left_turn" vS (v x))
                   (intersecting c x "h_l" (oneWayToward c "h_l" .gt "r_lt"))))

/-- The whole selection of the approach lane `c` and the intersection `x`. -/
def selection (c x : String) : Formula :=
  .and (enters c x)
    (.and (sinceHalt c x)
      (.and (proceeds x)
        (.and (redNowOrAtEntry c x)
          (.existsRegion (.lit "highway") "h0"
            (.and (onWay c "h0") (.or (rightTurn c x) (leftTurn c x "h0")))))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .and (member "s" aggTraffic) (member "s" aggVehicle)

/-- Applicability: f1, f2, f4–f11. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" (.existsRegion (.lit "lane") "c" (selection "c" "x"))

/-- f14: a crosswalk directed by a head showing walk / flashing don't-walk, or circular_green. -/
def crossingDirected (w : String) : Formula :=
  .or (.existsDevice (.lit "pedestrian_signal") "d_ped"
        (.and (.atom "dev_governs_crossing" [v "d_ped", v w] [])
              (.or (.atom "dev_pedestrian_signal_state" [v "d_ped", .lit "walk"] [])
                   (.atom "dev_pedestrian_signal_state" [v "d_ped", .lit "dont_walk_flashing"] []))))
      (.existsDevice (.lit "traffic_signal") "d_xing"
        (.and (.atom "dev_governs_crossing" [v "d_xing", v w] []) (shows "d_xing" "circular_green")))

/-- f13/f14: a pedestrian on a directed crosswalk at `x`, or in `x`. -/
def protectedPedestrian (o x : String) : Formula :=
  .and (member o aggPedestrian)
    (.existsRegion (.lit "crosswalk") "w"
      (.and (.or (occ o "w") (occ o x))
        (.and (.existsRegion (.lit "travel_region") "k_cw" (.and (enters "k_cw" x) (.atom "st_entrance_of" [v "w", v "k_cw"] [])))
              (crossingDirected "w"))))

/-- f14: a head governing carrier `k` shows a green indication. -/
def greenOn (k : String) (tag : String) : Formula :=
  let d := "d_green_" ++ tag
  .existsDevice (.lit "traffic_signal") d (.and (governs d k) (disj (greenIndications.map (shows d))))

/-- f13/f14: other traffic on a green approach to `x`, or in `x` having entered it from one. -/
def protectedTraffic (o x : String) : Formula :=
  .and (member o aggTraffic)
    (.existsRegion (.lit "travel_region") "k"
      (.and (enters "k" x)
        (.or (.and (occ o "k") (greenOn "k" "on"))
             (.and (occ o x)
                   (.since (occ o x) (.and (entersRegion o x) (.and (occ o "k") (greenOn "k" "entry"))))))))

/-- f12: the conflict: approach within the horizon to below the clearance. -/
def conflict (o : String) : Formula :=
  .or (.and (member o aggPedestrian)
            (.and (.derived "prim_closest_approach_within" [vS, v o] [pPedestrianCrossingConflictHorizon])
                  (.cmp (.quantity "prim_closest_approach_distance" [vS, v o] [pPedestrianCrossingConflictHorizon])
                        .lt pPedestrianCrossingConflictClearance)))
      (.and (.not (member o aggPedestrian))
            (.and (.derived "prim_closest_approach_within" [vS, v o] [pConflictHorizon])
                  (.cmp (.quantity "prim_closest_approach_distance" [vS, v o] [pConflictHorizon])
                        .lt pConflictClearance)))

/-- f12: precedence granted: decelerating at least the response deceleration. -/
def slowing : Formula :=
  .cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration)

/-- f12–f14: yield to every protected road user at `x`. -/
def yieldAt (x : String) : Formula :=
  .forallUser "o"
    (.implies (.and (.not (.same (v "o") vS)) (.or (protectedPedestrian "o" x) (protectedTraffic "o" x)))
              (.not (.and (conflict "o") (.and (.not atRest) (.not slowing)))))

/-- Obligation: f12 (obligation): but must yield the right-of-way -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "lane") "c" (.implies (selection "c" "x") (yieldAt "x")))

def rule : Rule :=
  { id := "NRS_484B_307_8c"
    laws := ["NRS-484B-307-8c"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases := [ { name := "turn_on_red", kind := .permits, shown := .not atRest, when := obligation } ]
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := ["int.right_turn", "int.left_turn"]
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_8c
