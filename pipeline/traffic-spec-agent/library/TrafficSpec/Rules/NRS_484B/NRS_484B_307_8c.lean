/-
  NRS_484B_307_8c — NRS-484B-307-8c

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (boilerplate): 8.
    c2 (trigger): Where the signal is a steady red signal alone
    c3 (boilerplate): (c)
    c4 (condition): After complying with the requirement to stop
    c5 (subject): vehicular traffic
    c6 (condition): facing such a signal
    c7 (condition): and situated on the extreme right of the highway
    c8 (condition): may proceed into the intersection
    c9 (condition): for a right turn
    c10 (condition): only when the intersecting highway is two-directional or one-way to the right
    c11 (boilerplate): or
    c12 (subject): vehicular traffic
    c13 (condition): facing such a signal
    c14 (condition): and situated on the extreme left of a one-way highway
    c15 (condition): may proceed into the intersection
    c16 (condition): for a left turn
    c17 (condition): only when the intersecting highway is one-way to the left
    c18 (boilerplate): but
    c19 (obligation): must yield the right-of-way to pedestrians and other traffic proceeding as directed by the signal at the intersection

  Elements (span → atoms, derived):
    c2: atoms ['dev.governs', 'dev.traffic_signal', 'rel.occupies', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    c4: atoms ['dev.governs', 'dev.traffic_signal', 'prim.region_offset_along', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_direction', 'st.lane_enters', 'st.region_geometry', 'st.stop_line'], derived ['drv.motion.at_rest']
    c5: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c6: atoms ['dev.governs', 'dev.traffic_signal', 'rel.occupies', 'st.lane_enters', 'st.travel_region'], derived []
    c7: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency', 'st.lane_enters'], derived []
    c8: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    c10: atoms ['st.highway', 'st.intersection', 'st.lane_direction', 'st.median_or_divider', 'st.on_way', 'st.one_way_roadway'], derived []
    c12: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c13: atoms ['dev.governs', 'dev.traffic_signal', 'rel.occupies', 'st.lane_enters', 'st.travel_region'], derived []
    c14: atoms ['rel.occupies', 'st.highway', 'st.lane', 'st.lane_adjacency', 'st.lane_enters', 'st.on_way', 'st.one_way_roadway'], derived []
    c15: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    c17: atoms ['st.highway', 'st.intersection', 'st.lane_direction', 'st.on_way', 'st.one_way_roadway'], derived []
    c19: atoms ['dev.governs', 'dev.traffic_signal', 'kin.accel_longitudinal', 'prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.occupies', 'ru.aggregate=DEF-NRS-484A-165::pedestrian', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.motion.at_rest']

  How each span is written.
    c5/c12  `clsS`: both admitted aggregates of the subject, conjoined.
    c2/c6/c13  `redAlone c`: some traffic-signal head governs the approach carrier c (the trigger's
            "the signal"), and every head governing c shows circular_red and none of the other
            spellings of the indication enumeration (the "alone"). The approach carrier c is
            quantified over lanes entering x (`st_lane_enters`): both turn branches of the record
            require c to be a lane, so "lanes first" over `travel_region` selects the same carriers.
    c8/c15  `located c x`: s occupies c while c's heads show the red alone, or s is in x at every
            observation since it entered x (`drv_position_enters_region`) at an observation at which
            c's heads showed the red alone. That s came into x from c is carried by `halted`: s has
            occupied c or x at every observation since its halt on c.
    c4      `halted c x`: since an observation at which s was at rest (`drv_motion_at_rest`,
            p.halt_speed_tolerance) on c while c's heads showed the red alone, at c's governing mark
            (`markOK`), s has occupied c or x at every observation. The mark is the stop line
            recorded as marking c (`st_entrance_of`); where none does, the crosswalk so recorded;
            where neither, the edge of x. At the mark: the reference point short of it along c's
            direction (`prim_region_offset_along` > 0), the body within p.stop_point_tolerance of it
            (`st_region_geometry_distance`), the footprint off the mark and off x.
    c7      ordinal of c equals the count of lanes of its direction (`st_lane_adjacency`).
    c9/c16  the declared intentions `int.right_turn` / `int.left_turn` of s at x, at the judged
            observation.
    c10     a highway h that x lies on and c does not (`st_on_way`) on which no one-way roadway and no
            median or divider lies, or on which a one-way roadway lies whose designated direction is to
            the right of c's: cross product of the unit directions (`st_lane_direction`) below zero.
    c14     s's footprint overlaps a one-way roadway lying on a highway c lies on, and c is the leftmost
            lane: no lane is c's left neighbour of the same direction (`st_lane_adjacency` with side
            `left`). The record reads this as "a lane of ordinal 1"; the node declares no literal 1,
            and the contract of `st.lane_adjacency` makes a lane of ordinal 1 exactly the lane with no
            left neighbour (false on the left of a lane of ordinal 1; a recorded neighbour decides).
    c17     as c10, a one-way roadway on h whose direction is to the left of c's (cross product above
            zero).
    c19     `yields x`: s at rest (p.halt_speed_tolerance), or decelerating at least
            p.conflict_response_deceleration (`kin_accel_longitudinal` at most its negative), or no
            conflict: no pedestrian (DEF-NRS-484A-165) whose centre approaches s's within
            p.pedestrian_crossing_conflict_horizon to below p.pedestrian_crossing_conflict_clearance,
            and no other road user of the traffic aggregate that occupies a carrier entering x, or is
            in x since the last observation at which it was on such a carrier and not in x, that
            carrier governed by a head showing circular_green or a green arrow (the carrier taken
            lanes first, as `st.lane_enters` states: a lane, or another kind while the road user
            occupies no lane entering x), approaching s within
            p.conflict_horizon to below p.conflict_clearance. The obligation re-states the whole
            selection of x and c (`sel`) and requires `yields x` for every selected pair.
    case turn_on_red (permits): `when` is the yielding condition (no conflict unless s is at rest or
            decelerating), `shown` is s in x since its entry into x, for a selected x.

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
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre
def zeroRatio : Term := .lit Q.zero .ratio

-- ---------------------------------------------------------------------------------------------
-- Leaves
-- ---------------------------------------------------------------------------------------------
def allOf : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (allOf rest)

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []
def laneEnters (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
def shows (d i : String) : Formula := .atom "dev_traffic_signal_shows" [.var d, .lit i] []
def entranceOf (l c : String) : Formula := .atom "st_entrance_of" [.var l, .var c] []
def aggregate (u id : String) : Formula := .atom "ru_aggregate" [.var u, .lit id] []

def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
def entersRegion (u r : String) : Formula := .derived "drv_position_enters_region" [.var u, .var r] []

def arrowDirs : List String := ["left", "right", "straight", "u_turn"]
def arrows (colour : String) : List String := arrowDirs.map fun d => s!"{colour}({d})"

/-- Every indication other than circular_red. -/
def otherIndications : List String :=
  ["circular_green", "circular_yellow", "flashing_red", "flashing_yellow", "dark", "unknown"]
    ++ arrows "green_arrow" ++ arrows "yellow_arrow" ++ arrows "red_arrow" ++ arrows "flashing_yellow_arrow"

/-- The green indications: circular_green or a green arrow. -/
def greenIndications : List String := ["circular_green"] ++ arrows "green_arrow"

/-- c2/c6/c13: some head governs carrier `c`, and every head governing it shows circular_red alone. -/
def redAlone (c : String) : Formula :=
  .and (.existsDevice (.lit "traffic_signal") "dh" (governs "dh" c))
       (.forallDevice (.lit "traffic_signal") "da"
          (.implies (governs "da" c)
             (.and (shows "da" "circular_red") (.not (anyOf (otherIndications.map (shows "da")))))))

/-- The reference point short of region `r` along carrier `c`'s direction. -/
def shortOf (r c : String) : Formula :=
  .cmp (.quantity "prim_region_offset_along" [vS, .var r, .var c] []) .gt zeroMetres
/-- The body within the stop-point tolerance of region `r`. -/
def nearTo (r : String) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, .var r]) .le pStopPointTolerance

/-- At mark `r` of carrier `c` before intersection `x`. -/
def atMark (r c x : String) : Formula :=
  allOf [shortOf r c, nearTo r, .not (occ "s" r), .not (occ "s" x)]

/-- At the edge of intersection `x`, approaching along `c`. -/
def atEdge (c x : String) : Formula :=
  allOf [shortOf x c, nearTo x, .not (occ "s" x)]

/-- c4: the governing mark of `c`: its stop line; where none, its crosswalk; where neither, x's edge. -/
def markOK (c x : String) : Formula :=
  .or (.existsRegion (.lit "stop_line") "sl" (.and (entranceOf "sl" c) (atMark "sl" c x)))
      (.and (.not (.existsRegion (.lit "stop_line") "sn" (entranceOf "sn" c)))
            (.or (.existsRegion (.lit "crosswalk") "cw" (.and (entranceOf "cw" c) (atMark "cw" c x)))
                 (.and (.not (.existsRegion (.lit "crosswalk") "cn" (entranceOf "cn" c))) (atEdge c x))))

/-- c4: s complied with the requirement to stop on `c` before `x`, and has stayed on `c` or in `x`. -/
def halted (c x : String) : Formula :=
  .since (.or (occ "s" c) (occ "s" x))
    (allOf [atRest, redAlone c, occ "s" c, markOK c x])

/-- c2/c6/c8/c13/c15: on `c` under the red alone, or in `x` since entering it under the red alone. -/
def located (c x : String) : Formula :=
  .or (.and (occ "s" c) (redAlone c))
      (.since (occ "s" x) (.and (entersRegion "s" x) (redAlone c)))

def dirX (r : String) : Term := .measure "st_lane_direction" [.var r, .lit "x"]
def dirY (r : String) : Term := .measure "st_lane_direction" [.var r, .lit "y"]
/-- Cross product of `c`'s direction with `o`'s: positive where `o` points to the left of `c`. -/
def crossDir (c o : String) : Term := .sub (.mul (dirX c) (dirY o)) (.mul (dirY c) (dirX o))

/-- c7/c9/c10: rightmost lane, right turn declared at x, intersecting highway two-directional or
    one-way to the right. -/
def rightTurn (c x : String) : Formula :=
  allOf
    [ .cmp (.measure "st_lane_adjacency_ordinal" [.var c]) .eq (.measure "st_lane_adjacency_count" [.var c])
    , .intent "int.right_turn" vS (.var x)
    , .existsRegion (.lit "highway") "h"
        (allOf [ onWay x "h", .not (onWay c "h"),
                 .or (.and (.not (.existsRegion (.lit "one_way_roadway") "ow" (onWay "ow" "h")))
                           (.not (.existsRegion (.lit "median_or_divider") "md" (onWay "md" "h"))))
                     (.existsRegion (.lit "one_way_roadway") "or"
                        (.and (onWay "or" "h") (.cmp (crossDir c "or") .lt zeroRatio))) ]) ]

/-- c14/c16/c17: leftmost lane of a one-way roadway, left turn declared at x, intersecting highway
    one-way to the left. -/
def leftTurn (c x : String) : Formula :=
  allOf
    [ .existsRegion (.lit "highway") "g"
        (.and (onWay c "g")
              (.existsRegion (.lit "one_way_roadway") "w" (.and (onWay "w" "g") (occ "s" "w"))))
    , .not (.existsRegion (.lit "lane") "ln" (.atom "st_lane_adjacency" [.var c, .lit "left", .var "ln"] []))
    , .intent "int.left_turn" vS (.var x)
    , .existsRegion (.lit "highway") "hl"
        (allOf [ onWay x "hl", .not (onWay c "hl"),
                 .existsRegion (.lit "one_way_roadway") "ol"
                   (.and (onWay "ol" "hl") (.cmp (crossDir c "ol") .gt zeroRatio)) ]) ]

/-- The whole selection of intersection `x` and approach lane `c`. -/
def sel (x c : String) : Formula :=
  allOf [laneEnters c x, located c x, halted c x, .or (rightTurn c x) (leftTurn c x)]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (aggregate "s" "DEF-NRS-484A-285::traffic") (aggregate "s" "DEF-NRS-484A-320::vehicle")

/-- Applicability: c2 (trigger): Where the signal is a steady red signal alone; c4 (condition): After complying with the requirement to stop; c6 (condition): facing such a signal; c7 (condition): and situated on the extreme right of the highway; c8 (condition): may proceed into the intersection; c9 (condition): for a right turn; c10 (condition): only when the intersecting highway is two-directional or one-way to the right; c13 (condition): facing such a signal; c14 (condition): and situated on the extreme left of a one-way highway; c15 (condition): may proceed into the intersection; c16 (condition): for a left turn; c17 (condition): only when the intersecting highway is one-way to the left -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" (.existsRegion (.lit "lane") "c" (sel "x" "c"))

/-- c19: a pedestrian in conflict with s. -/
def pedestrianConflict : Formula :=
  .existsUser "p"
    (allOf [ .not (.same (.var "p") vS)
           , aggregate "p" "DEF-NRS-484A-165::pedestrian"
           , .derived "prim_closest_approach_within" [vS, .var "p"] [pPedestrianCrossingConflictHorizon]
           , .cmp (.quantity "prim_closest_approach_distance" [vS, .var "p"] [pPedestrianCrossingConflictHorizon])
               .lt pPedestrianCrossingConflictClearance ])

/-- c19: carrier `k` governed by a head showing a green indication. -/
def greenOn (k : String) : Formula :=
  .existsDevice (.lit "traffic_signal") "dg"
    (.and (governs "dg" k) (anyOf (greenIndications.map (shows "dg"))))

/-- c19: road user `u` proceeds as directed by the signal at `x`: on a carrier entering x, or in x
    since the last observation at which it was on such a carrier and not in x, the carrier governed
    by a head showing green. -/
def proceedingOnGreen (u x : String) : Formula :=
  .existsRegion (.lit "travel_region") "k"
    (allOf [ laneEnters "k" x, greenOn "k",
             .or (.atom "st_lane" [.var "k"] [])
                 (.not (.existsRegion (.lit "lane") "lk" (.and (occ u "lk") (laneEnters "lk" x)))),
             .or (occ u "k") (.since (occ u x) (.and (occ u "k") (.not (occ u x)))) ])

/-- c19: other traffic proceeding as directed by the signal at `x`, in conflict with s. -/
def trafficConflict (x : String) : Formula :=
  .existsUser "u"
    (allOf [ .not (.same (.var "u") vS)
           , aggregate "u" "DEF-NRS-484A-285::traffic"
           , proceedingOnGreen "u" x
           , .derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon]
           , .cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
               .lt pConflictClearance ])

/-- c19: s yields at `x`: at rest, decelerating, or in conflict with no one it must yield to. -/
def yields (x : String) : Formula :=
  .or atRest
    (.or (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))
         (.not (.or pedestrianConflict (trafficConflict x))))

/-- Obligation: c19 (obligation): must yield the right-of-way to pedestrians and other traffic proceeding as directed by the signal at the intersection -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "lane") "c" (.implies (sel "x" "c") (yields "x")))

/-- Case turn_on_red: s proceeds into a selected x, under the yielding condition. -/
def turnOnRedShown : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "lane") "c"
      (.and (sel "x" "c") (.since (occ "s" "x") (entersRegion "s" "x"))))

def rule : Rule :=
  { id := "NRS_484B_307_8c"
    laws := ["NRS-484B-307-8c"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases := [ { name := "turn_on_red", kind := .permits, shown := turnOnRedShown, when := obligation } ]
    assumptions := []
    intentions := ["int.right_turn", "int.left_turn"]
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_8c
