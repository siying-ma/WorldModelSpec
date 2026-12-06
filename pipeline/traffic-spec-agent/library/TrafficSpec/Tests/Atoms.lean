import TrafficSpec.Core.Vocab.Atoms
import TrafficSpec.Core.Vocab.Params
import TrafficSpec.Core.Vocab.Primitives
namespace TrafficSpec.Tests
open TrafficSpec Units

-- Two cars on a straight road heading +x: a at the origin, b 20 m ahead, both 4.5 m × 1.8 m;
-- a pedestrian at (10, 3) with no kinematics beyond position; occupancy observed.
def car (id : Nat) (x : Int) (dir : Int) (v : Int) : RoadUser :=
  { track := id
    classes := some [.motorVehicle]
    kin := { position := some (metres x, metres 0)
             heading := some (Q.ofInt dir, Q.ofInt 0)
             velocity := some (metresPerSecond (dir * v), metres 0)
             speed := some (metresPerSecond v)
             extent := some (Q.mk' 225 100, Q.mk' 9 10, Q.mk' 3 4) } }
def ua : RoadUser := car 1 0 1 10
def ub : RoadUser := { car 2 20 1 8 with classes := some [.motorVehicle, .taxicab], sig := { turnIndicator := some .left, brakeLamp := some true } }
def uc : RoadUser := car 3 50 (-1) 12
def ped : RoadUser := { track := 4
                        classes := some [.pedestrian]
                        kin := { position := some (metres 10, metres 3) } }
def lane7 : Structure := { id := 7
                           kind := .lane
                           lane := some { direction := some (Q.ofInt 1, Q.ofInt 0), countInDirection := some 2, ordinalFromLeft := some 1 } }
def sig9 : Device := { id := 9, kind := .trafficSignal, indications := some [.circularRed], governs := [7] }
def scene0 : Scene := { t := 0
                        subject := some 1
                        users := [ua, ub, uc, ped]
                        structures := [lane7]
                        devices := [sig9]
                        occupancyObserved := [1, 2, 3, 4]
                        occupies := [(1, 7), (2, 7)]
                        env := { darkness := some false }
                        assumptions := [("asm.business_district", true)] }
def sceneUnobserved : Scene := { t := 0, users := [ua, ub] }

#guard ru_motor_vehicle scene0 1 = some true
#guard ru_taxicab scene0 1 = some false
#guard ru_taxicab scene0 2 = some true
#guard ru_pedestrian scene0 4 = some true
#guard ru_motor_vehicle scene0 99 = none                 -- unknown track
#guard ru_subject scene0 1 = some true
#guard ru_subject sceneUnobserved 1 = none              -- no subject declared
#guard (kin_speed scene0 2).map (Q.eq · (metresPerSecond 8)) = some true
#guard kin_speed scene0 4 = none                        -- the pedestrian's speed was not observed
#guard (rel_centre_distance scene0 1 2).map (Q.eq · (metres 20)) = some true
#guard (rel_centre_distance scene0 1 4).map (Q.lt · (metres 11)) = some true   -- √109 ≈ 10.44
#guard (rel_centre_distance scene0 1 4).map (Q.gt · (metres 10)) = some true
#guard (rel_surface_gap_longitudinal scene0 1 2).map (Q.eq · (Q.mk' 155 10)) = some true  -- 20 − 2·2.25
#guard rel_ahead_in_lane scene0 2 1 = some true          -- b is ahead of a in the shared lane
#guard rel_ahead_in_lane scene0 1 2 = some false
-- read along the lane's direction, never a road user's heading: back to back, only the one further along is ahead
def ue : RoadUser := car 5 (-5) (-1) 3
def sceneBackToBack : Scene := { scene0 with users := [ua, ue], occupancyObserved := [1, 5], occupies := [(1, 7), (5, 7)] }
#guard rel_ahead_in_lane sceneBackToBack 1 5 = some true
#guard rel_ahead_in_lane sceneBackToBack 5 1 = some false
#guard rel_ahead_in_lane { scene0 with structures := [{ lane7 with lane := lane7.lane.map fun l => { l with direction := none } }] } 2 1 = none
#guard rel_bearing_ahead scene0 1 2 = some true
#guard rel_bearing_left scene0 1 4 = some true           -- the pedestrian is to a's left
#guard rel_oncoming scene0 1 3 (Q.mk' 9 10) = some true  -- c heads −x toward a and closes
#guard rel_oncoming scene0 1 2 (Q.mk' 9 10) = some false
#guard rel_same_direction scene0 1 2 (Q.mk' 9 10) = some true
#guard rel_contact scene0 1 2 = some false
#guard rel_surface_gap scene0 1 4 = none                 -- the pedestrian has no extent
#guard rel_occupies scene0 1 7 = some true
#guard rel_occupies scene0 4 7 = some false
#guard rel_occupies sceneUnobserved 1 7 = none           -- occupancy not observed at all
#guard rel_occupies { scene0 with occupancyObserved := [1] } 2 7 = none   -- observed for track 1 only
#guard rel_occupies { scene0 with occupancyObserved := [1] } 1 7 = some true
-- control state of the subject's vehicle, the intersection its lane enters, a measured line of sight
def ctlCar : RoadUser := { ua with kin := { ua.kin with engineRunning := some false, gear := some 0, throttle := some Q.zero } }
def lane7in : Structure := { lane7 with lane := lane7.lane.map fun l => { l with entersIntersection := some 20 } }
def junction20 : Structure := { id := 20, kind := .intersection }
def sceneCtl : Scene := { scene0 with users := [ctlCar, ub, uc, ped], structures := [lane7in, junction20],
                                      relations := [{ a := 1, b := 3, visible := some false }] }
#guard kin_engine_running sceneCtl 1 = some false
#guard kin_gear sceneCtl 1 = some 0
#guard (kin_throttle sceneCtl 1).map Q.isZero = some true
#guard kin_engine_running sceneCtl 2 = none                 -- not observed on the other car
#guard st_lane_enters sceneCtl 7 = some (some 20)
#guard st_lane_enters scene0 7 = none
-- a vehicle that has begun to turn: no longer oncoming by its heading, still on the same approach
def turningCar : RoadUser := { ctlCar with kin := { ctlCar.kin with heading := some (Q.zero, Q.ofInt 1), velocity := some (metres 0, metresPerSecond 5) } }
def sceneTurning : Scene := { sceneCtl with users := [turningCar, ub, uc, ped] }
#guard rel_oncoming sceneCtl 1 3 (Q.mk' 9 10) = some true
#guard rel_oncoming sceneTurning 1 3 (Q.mk' 9 10) = some false
#guard (rel_occupies sceneTurning 1 7, st_lane_enters sceneTurning 7) = (some true, some (some 20))
#guard rel_visible sceneCtl 1 3 = some false
#guard rel_visible sceneCtl 1 2 = none                      -- never computed from kinematics
-- region geometry: distance to a boundary is zero inside, the nearest edge outside
def box : Structure := { id := 8, kind := .crosswalk, boundary := some [(metres 5, metres 1), (metres 6, metres 1), (metres 6, metres 3), (metres 5, metres 3)] }
def sceneBox : Scene := { scene0 with structures := [lane7, box] }
#guard (st_region_geometry_distance sceneBox 1 8).map (fun d => Q.gt d (Q.mk' 275 100) && Q.lt d (Q.mk' 276 100)) = some true   -- from the front-left corner (2.25, 0.9) of a's body to (5, 1)
#guard (footprint scene0 1).map (·.length) = some 4
#guard footprint scene0 4 = none                                                              -- no extent, no heading
#guard (st_region_geometry_distance sceneBox 4 8).map (Q.eq · Q.zero) = some false          -- the pedestrian at (10,3) is outside
#guard (st_region_geometry_distance sceneBox 4 8).map (Q.eq · (metres 4)) = some true       -- 4 m east of the (6,3) corner along the edge
#guard st_region_geometry_distance sceneBox 1 99 = none
-- a crest is a region of its own: its kind is read, and the distance to it as to any region
def crestPatch : Structure := { id := 9, kind := .crest, boundary := some [(metres 20, metres (-2)), (metres 22, metres (-2)), (metres 22, metres 2), (metres 20, metres 2)] }
def sceneCrest : Scene := { scene0 with structures := [lane7, crestPatch] }
#guard st_crest sceneCrest 9 = some true
#guard st_crest sceneCrest 7 = some false
#guard (st_region_geometry_distance sceneCrest 1 9).map (Q.gt · Q.zero) = some true
#guard StructureKind.ofString "crest" = some .crest
#guard (Geom.segmentDistance (metres 3, metres 4) (metres 0, metres 0) (metres 6, metres 0)) = metres 4
#guard (Geom.polygonDistance (Q.mk' 11 2, metres 2) [(metres 5, metres 1), (metres 6, metres 1), (metres 6, metres 3), (metres 5, metres 3)]) = some Q.zero
#guard st_lane scene0 7 = some true
#guard st_lane_adjacency_count scene0 7 = some 2
#guard st_intersection scene0 7 = some false
#guard st_intersection scene0 8 = none                   -- unknown region
#guard dev_traffic_signal_shows scene0 9 .circularRed = some true
#guard dev_traffic_signal_shows scene0 9 .circularGreen = some false
#guard dev_governs scene0 9 7 = some true
#guard dev_inoperative scene0 9 = none
#guard sig_turn_indicator scene0 2 = some .left
#guard sig_brake_lamp scene0 1 = none
#guard env_darkness scene0 = some false
#guard env_precipitation scene0 = none
#guard Scene.assumption scene0 "asm.business_district" = some true
#guard Scene.assumption scene0 "asm.school_day" = none
#guard AsmId.wellFormed "asm.school_day" = true
#guard AsmId.wellFormed "school_day" = false
#guard SignalIndication.ofString "green_arrow(left)" = some (.greenArrow .left)
#guard SignalIndication.toString (.flashingYellowArrow .right) = "flashing_yellow_arrow(right)"
#guard RoadUserClass.ofString "motor_vehicle" = some .motorVehicle
-- aggregates: a member class held, none held with all observed, none held with one unobserved
#guard ru_aggregate scene0 2 [.bus, .taxicab] = some true
#guard ru_aggregate scene0 1 [.bus, .taxicab] = some false
#guard ru_aggregate scene0 4 [.bus] = some false
#guard ru_aggregate { scene0 with users := scene0.users.map fun u => if u.track == 1 then { u with unobservedClasses := [.bus] } else u } 1 [.bus, .taxicab] = none
#guard ru_aggregate scene0 99 [.bus] = none
-- the reading finds an aggregate by its id, and only by it
#guard (({ aggregates := [{ id := "D-1::vehicle", included := ["ru.bus"] }] } : Reading).aggregate "D-1::vehicle").map (·.included) = some ["ru.bus"]
#guard (({ aggregates := [{ id := "D-1::vehicle", included := ["ru.bus"] }] } : Reading).aggregate "vehicle").isNone
-- overlap is exact over closed sets: shapes that cross with no vertex inside the other overlap,
-- shapes that only touch overlap, shapes apart do not
def barH : List Vec := [(Q.ofInt 0, Q.ofInt 4), (Q.ofInt 10, Q.ofInt 4), (Q.ofInt 10, Q.ofInt 6), (Q.ofInt 0, Q.ofInt 6)]
def barV : List Vec := [(Q.ofInt 4, Q.ofInt 0), (Q.ofInt 6, Q.ofInt 0), (Q.ofInt 6, Q.ofInt 10), (Q.ofInt 4, Q.ofInt 10)]
def beside : List Vec := [(Q.ofInt 10, Q.ofInt 4), (Q.ofInt 12, Q.ofInt 4), (Q.ofInt 12, Q.ofInt 6), (Q.ofInt 10, Q.ofInt 6)]
def apart : List Vec := [(Q.ofInt 11, Q.ofInt 4), (Q.ofInt 12, Q.ofInt 4), (Q.ofInt 12, Q.ofInt 6), (Q.ofInt 11, Q.ofInt 6)]
#guard Geom.polygonsOverlap barH barV
#guard !(barH.any (Geom.inPolygon · barV) || barV.any (Geom.inPolygon · barH))   -- the old vertex test missed it
#guard Geom.polygonsOverlap barH beside
#guard !Geom.polygonsOverlap barH apart
#guard CurbColour.ofString "purple" = none
-- a lane first from the left has no left neighbour, decidedly; its right one is not observed
#guard st_lane_left_of scene0 7 8 = some false
#guard st_lane_right_of scene0 7 8 = none
-- a lane ahead or behind on the same line, or a region observed not to be a lane, is no neighbour;
-- a lane whose place is not observed stays unknown, and a recorded neighbour decides
def sceneLine : Scene :=
  { t := 0, structures :=
    [ { id := 20, kind := .lane, lane := some { leadsTo := some [21] } }
    , { id := 21, kind := .lane, lane := some { leadsTo := some [] } }
    , { id := 22, kind := .shoulder }
    , { id := 23, kind := .lane }
    , { id := 24, kind := .lane, lane := some { leadsTo := some [20] } }
    , { id := 25, kind := .lane, lane := some { rightNeighbour := some 21, leadsTo := some [20] } }
    , { id := 26, kind := .shoulder, unobservedKinds := [.lane] } ] }
#guard st_lane_left_of sceneLine 20 21 = some false      -- ahead
#guard st_lane_right_of sceneLine 20 21 = some false
#guard st_lane_left_of sceneLine 21 20 = some false      -- behind
#guard st_lane_right_of sceneLine 20 24 = some false     -- behind, read from the other's list
#guard st_lane_left_of sceneLine 20 22 = some false      -- not a lane
#guard st_lane_right_of sceneLine 22 20 = some false
#guard st_lane_left_of sceneLine 20 23 = none            -- neither place nor relation observed
#guard st_lane_right_of sceneLine 23 21 = none
#guard st_lane_left_of sceneLine 20 26 = none            -- lane membership not observed
#guard st_lane_right_of sceneLine 20 99 = none           -- region absent
#guard st_lane_right_of sceneLine 25 21 = some true      -- the recorded neighbour decides
#guard st_lane_right_of sceneLine 25 20 = some false
-- a device whose governed regions the source does not observe governs none decidedly
#guard dev_governs scene0 9 7 = some true
#guard dev_governs { scene0 with devices := [{ sig9 with governs := [], governsObserved := false }] } 9 7 = none
-- an indicator observed off
#guard TurnIndicatorState.ofString "off" = some .off
#guard sig_turn_indicator { scene0 with users := [{ ub with sig := { turnIndicator := some .off } }] } 2 = some .off
#guard TurnIndicatorState.ofString "both" = some .both
#guard sig_turn_indicator { scene0 with users := [{ ub with sig := { turnIndicator := some .both, hazard := some true } }] } 2 = some .both
-- an arm observed giving no signal
#guard HandSignal.ofString "no_signal" = some .noSignal
#guard sig_hand_signal { scene0 with users := [{ ub with sig := { handSignal := some .noSignal } }] } 2 = some .noSignal
-- a strip region along the x axis between y0 and y1 (m), lying on way 100
def strip (rid : Nat) (y0 y1 : Int) : Structure :=
  { id := rid, kind := .medianOrDivider, ways := some [100]
    boundary := some [(metres (-50), metres y0), (metres 50, metres y0), (metres 50, metres y1), (metres (-50), metres y1)] }
-- the ways a region lies on
#guard st_on_way { scene0 with structures := [strip 20 3 5] } 20 = some [100]
#guard st_on_way scene0 7 = none
-- the view along a way from a road user
def viewer : RoadUser := { ua with sightAlongWay := some [(100, metres 80)] }
#guard st_sight_along_way { scene0 with users := [viewer] } 1 100 = some (metres 80)
#guard st_sight_along_way { scene0 with users := [viewer] } 1 101 = none
#guard st_sight_along_way scene0 1 100 = none
-- the side of a region from a road user at the origin heading +x: left positive, zero inside
def offsetOf (sts : List Structure) (u : RoadUser := ua) : QR :=
  (Primitives.prim_region_lateral_offset (Primitives.Ctx.mk' [{ scene0 with users := [u], structures := sts }] {}) 1 20)[0]!
def isOffset (r : QR) (q : Q) : Bool := match r with | .ok v => Q.isZero (Q.sub v q) | .error _ => false
#guard isOffset (offsetOf [strip 20 3 5]) (metres 3)
#guard isOffset (offsetOf [strip 20 (-5) (-3)]) (metres (-3))
#guard isOffset (offsetOf [strip 20 (-1) 1]) Q.zero
#guard !(offsetOf [strip 20 3 5] { ua with kin := { ua.kin with heading := none } }).toBool
-- equally near boundary points: their common lateral component, undefined where they differ, the
-- same whatever vertex the boundary starts from and in either direction
def region (rid : Nat) (pts : List (Int × Int)) : Structure :=
  { id := rid, kind := .medianOrDivider, boundary := some (pts.map fun (x, y) => (metres x, metres y)) }
def notch : List (Int × Int) := [(-5, 4), (-2, 4), (0, 7), (2, 4), (5, 4), (5, 10), (-5, 10)]   -- nearest at (±2, 4)
def around : List (Int × Int) := [(-5, 3), (4, 3), (4, -3), (-5, -3), (-5, -6), (7, -6), (7, 6), (-5, 6)]   -- nearest at (0, ±3)
def orders (pts : List (Int × Int)) : List (List (Int × Int)) :=
  [pts, pts.drop 3 ++ pts.take 3, pts.reverse, (pts.drop 2 ++ pts.take 2).reverse]
def isUndefined (r : QR) : Bool := match r with | .error (.undefined _) => true | _ => false
#guard (orders notch).all fun pts => isOffset (offsetOf [region 20 pts]) (metres 4)
#guard (orders around).all fun pts => isUndefined (offsetOf [region 20 pts])
-- a heading is read as a direction whatever its length: scaling every heading changes no reader
def scaleHeadings (k : Q) (s : Scene) : Scene :=
  { s with users := s.users.map fun u => { u with kin := { u.kin with heading := u.kin.heading.map fun (a, b) => (Q.mul k a, Q.mul k b) } } }
def tilted : Scene :=
  { scene0 with users := scene0.users.map fun u => if u.track == 1 then { u with kin := { u.kin with heading := some (Q.ofInt 3, Q.ofInt 4) } } else u }
def flag (b : Bool) : List Q := [if b then Q.ofInt 1 else Q.zero]
def headingReads (s : Scene) : List (Option (List Q)) :=
  [ (footprint s 1).map (·.flatMap fun (x, y) => [x, y]),
    (rel_surface_gap s 1 2).map (fun (x, y) => [x, y]),
    (rel_surface_gap s 1 3).map (fun (x, y) => [x, y]),
    (rel_ahead_in_lane s 2 1).map flag,
    (rel_oncoming s 1 3 (Q.mk' 9 10)).map flag,
    (rel_same_direction s 1 2 (Q.mk' 9 10)).map flag,
    ((Primitives.prim_region_lateral_offset (Primitives.Ctx.mk' [{ s with structures := s.structures ++ [strip 20 3 5] }] {}) 1 20)[0]!).toOption.map ([·]) ]
def sameReads (a b : List (Option (List Q))) : Bool :=
  a.length == b.length && (a.zip b).all fun
    | (some x, some y) => x.length == y.length && (x.zip y).all fun (p, q) => Q.eq p q
    | (none, none) => true
    | _ => false
#guard [scene0, tilted].all fun s => [Q.ofInt 2, Q.mk' 1 2, Q.mk' 1 10000000].all fun k => sameReads (headingReads s) (headingReads (scaleHeadings k s))
#guard (headingReads scene0).all (·.isSome)

-- A warning lamp is matched by one lamp showing every value named; unobserved lamps are unknown.
def lamps (ls : Option (List WarningLamp)) : Scene :=
  { t := 0, users := [{ track := 1, sig := { warningLamps := ls } }] }
def redRear : WarningLamp := { colour := .red, mode := .flashing, facing := .rear }
def whiteFront : WarningLamp := { colour := .white, mode := .flashing, facing := .front }
def redFront : WarningLamp := { colour := .red, mode := .flashing, facing := .front }
#guard sig_warning_lamp_facing (lamps (some [redRear, whiteFront])) 1 .red .flashing .front = some false
#guard sig_warning_lamp_facing (lamps (some [redRear])) 1 .red .flashing .front = some false
#guard sig_warning_lamp_facing (lamps none) 1 .red .flashing .front = none
#guard sig_warning_lamp_facing (lamps (some [redRear, redFront])) 1 .red .flashing .front = some true
#guard sig_warning_lamp_facing (lamps (some [redFront])) 1 .red .steady .front = some false
#guard sig_warning_lamp_shows (lamps (some [redRear, whiteFront])) 1 .red .flashing = some true

-- The duration limit of a device's legend conditions: unknown where the legend is not read or
-- states no duration.
def signed (cd : Option Conditions) : Scene := { t := 0, devices := [{ id := 5, kind := .zoneSign, conditions := cd }] }
#guard dev_zone_sign_duration_limit (signed (some { durationLimit := some (minutes 30) })) 5 = some (seconds 1800)
#guard dev_zone_sign_duration_limit (signed (some {})) 5 = none
#guard dev_zone_sign_duration_limit (signed none) 5 = none
#guard dev_zone_sign_duration_limit { t := 0, devices := [{ id := 5, kind := .regulatorySign, conditions := some { durationLimit := some (seconds 600) } }] } 5 = some (seconds 600)
#guard dev_zone_sign_duration_limit (signed none) 6 = none

-- Contact between a road user's body and a structure's outline: touching counts; no footprint or
-- no outline is unknown, never read from the reference point.
def square (id : Nat) (x0 y0 x1 y1 : Int) : Structure :=
  { id := id, kind := .obstruction, boundary := some [(metres x0, metres y0), (metres x1, metres y0), (metres x1, metres y1), (metres x0, metres y1)] }
-- car 1 at the origin heading +x: its body spans x ∈ [−2.25, 2.25], y ∈ [−0.9, 0.9]
def withStructure (st : Structure) : Scene := { scene0 with structures := [st] }
#guard rel_contact_structure (withStructure (square 30 1 0 3 2)) 1 30 = some true       -- overlapping
#guard rel_contact_structure (withStructure { square 30 0 0 0 0 with boundary := some [(Q.mk' 225 100, metres 0), (metres 4, metres 0), (metres 4, metres 1)] }) 1 30 = some true   -- a vertex on the body's front edge
#guard rel_contact_structure (withStructure (square 30 5 0 6 1)) 1 30 = some false      -- 2.75 m ahead
#guard rel_contact_structure (withStructure { square 30 5 0 6 1 with boundary := none }) 1 30 = none
#guard rel_contact_structure (withStructure { square 30 5 0 6 1 with boundary := some [] }) 1 30 = none
#guard rel_contact_structure (withStructure (square 30 1 0 3 2)) 1 31 = none            -- no such region
#guard rel_contact_structure (withStructure (square 30 1 0 3 2)) 4 30 = none            -- the pedestrian has no footprint
#guard rel_contact_structure (withStructure (square 30 9 2 11 4)) 4 30 = none           -- even with its point inside
#guard rel_contact_structure (withStructure { square 30 1 0 3 2 with kind := .fireHydrant }) 1 30 = some true
#guard rel_contact_structure (withStructure { square 30 1 0 3 2 with kind := .lane }) 1 30 = none          -- a place, not an object
#guard rel_contact_structure (withStructure { square 30 1 0 3 2 with kind := .sidewalk }) 1 30 = none
#guard rel_contact_structure (withStructure { square 30 1 0 3 2 with kind := .medianOrDivider }) 1 30 = none
#guard rel_contact_structure (withStructure { square 30 1 0 3 2 with kind := .lane, unobservedKinds := [.obstruction] }) 1 30 = none
end TrafficSpec.Tests
