/-
  Witnesses for NRS_484B_307_3a.

  Geometry (metres, +x east, +y north; one observation per second):
  - intersection X (10): the square [0,20] × [0,20].
  - lane map: eastbound approach lane 11, [-50,0] × [2,6], entering X; southbound approach lane 12,
    [2,8] × [24,60], entering X; crosswalk 13, [0,20] × [20,24], recorded as marking lane 12's
    entrance.
  - roadway map (branch_6, branch_7): eastbound approach roadway segment 20, [-50,0] × [0,6], recorded
    as entering X; westbound lane 21, [-50,0] × [6,12], recorded as entering no intersection; lane 12.
  - signal head g (1) governs the subject's approach carrier; it shows circular_red at the first
    observation and circular_green with green_arrow(left) from the second (the display rises there),
    except in `idle` (circular_green alone) and `branch_1` (the combination throughout).
  - s (1) is a motor vehicle, half-extents 2.25 × 1 m; o (2) a motor vehicle of the same size, or a
    pedestrian (half-extents 0.3 × 0.3 m) in branch_3.
  Margins against the reading (horizons 3 s; clearances 2.5 m vehicle, 3 m pedestrian; deceleration
  1.5 m/s²; halt tolerance 0.1 m/s): conflicts are at closest-approach time ≤ 2.6 s and centre
  distance ≤ 2 m; non-conflicts have closest approach beyond 3.4 s or a distance of 6 m or more.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_3a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_3a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def X : RegionId := 10
def laneE : RegionId := 11
def laneS : RegionId := 12
def cwN : RegionId := 13
def roadE : RegionId := 20
def laneW : RegionId := 21
def headId : DeviceId := 1

def pt (x y : Int) : Vec := (cm x, cm y)

def intersection : Structure := Build.rect X .intersection (m 0) (m 0) (m 20) (m 20)
def laneEast : Structure :=
  Build.lane laneE [(m (-50), m 2), (m 0, m 2), (m 0, m 6), (m (-50), m 6)] Build.east (enters := some X)
def laneSouth : Structure :=
  Build.lane laneS [(m 2, m 24), (m 8, m 24), (m 8, m 60), (m 2, m 60)] Build.south (enters := some X)
def crosswalkN : Structure :=
  { Build.rect cwN .crosswalk (m 0) (m 20) (m 20) (m 24) with
      entranceOf := [laneS], entranceObserved := true, marked := some true }
def roadEast : Structure :=
  { Build.rect roadE .roadway (m (-50)) (m 0) (m 0) (m 6) with
      lane := some { direction := some Build.east, entersIntersection := some X } }
def laneWest : Structure :=
  Build.lane laneW [(m (-50), m 6), (m 0, m 6), (m 0, m 12), (m (-50), m 12)] Build.west (entersNone := true)

def laneMap : List Structure := [intersection, laneEast, laneSouth, crosswalkN]
def roadMap : List Structure := [intersection, roadEast, laneWest, laneSouth]

def onShows : List SignalIndication := [.circularGreen, .greenArrow .left]
def redShows : List SignalIndication := [.circularRed]

/-- g governing `carrier`: red at the first observation, the combination after. -/
def head (carrier : RegionId) (k : Nat) : Device :=
  Build.signal headId [carrier] (if k = 0 then redShows else onShows)

def vehicle (track : TrackId) (pos heading : Vec) (speed accel : Q) : RoadUser :=
  Build.withKin (Build.user track [.motorVehicle] pos heading speed (cm 225, m 1, cm 75))
    (fun kk => { kk with accelLongitudinal := some accel })

def pedestrian (track : TrackId) (pos : Vec) : RoadUser :=
  Build.user track [.pedestrian] pos Build.north Q.zero (cm 30, cm 30, cm 90)

def pick (xs : List Vec) (k : Nat) : Vec := xs.getD k (pt 0 0)
def pickH (xs : List Vec) (k : Nat) : Vec := xs.getD k Build.east

/-- s approaching on lane 11 at 7 m/s, o stopped within X in its path. -/
def approachScene (accel : Q) (k : Nat) (t : Timestamp) (shows : List SignalIndication := []) : Scene :=
  Build.scene t (some 1)
    [ vehicle 1 (pick [pt (-2700) 400, pt (-2000) 400, pt (-1300) 400] k) Build.east (Units.metresPerSecond 7) accel
    , vehicle 2 (pt 400 400) Build.east Q.zero Q.zero ]
    laneMap
    [ if shows.isEmpty then head laneE k else Build.signal headId [laneE] shows ]

/-- `forbid` (violated): head g governing s's approach lane changes to circular_green with green_arrow(left) while vehicle o is within x; o remains within x; s enters and, at 7 m/s with kin.accel_longitudinal 0, approaches o within p.conflict_horizon to below p.conflict_clearance -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => approachScene Q.zero k t

/-- `permit` (compliant): as forbid, but s halts on its approach lane until o clears x -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ vehicle 1 (pt (-600) 400) Build.east Q.zero Q.zero
      , vehicle 2 (pt 400 400) Build.east Q.zero Q.zero ]
      laneMap
      [ head laneE k ]

/-- `idle` (not_applicable): head g governing s's approach lane displays circular_green alone, with no arrow -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => approachScene Q.zero k t [.circularGreen]

/-- `blind` (unknown): as forbid, but s's kin.accel_longitudinal is not observed -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): g shows circular_green with green_arrow(left) and s turns left through x with no other road user in the scene -/
def branch_1Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ vehicle 1 (pick [pt (-800) 400, pt (-100) 400, pt 600 800, pt 900 1500] k)
          (pickH [Build.east, Build.east, Build.north, Build.north] k) (Units.metresPerSecond 5) Q.zero ]
      laneMap
      [ Build.signal headId [laneE] onShows ]

/-- `branch_2` (compliant): as forbid, but o entered x only after g's display rose -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ vehicle 1 (pick [pt (-2700) 400, pt (-2000) 400, pt (-1300) 400] k) Build.east (Units.metresPerSecond 7) Q.zero
      , vehicle 2 (pick [pt 400 (-800), pt 400 (-300), pt 400 400] k) Build.north
          (if k < 2 then Units.metresPerSecond 5 else Q.zero) Q.zero ]
      laneMap
      [ head laneE k ]

/-- `branch_3` (violated): pedestrian o is in a crosswalk marking an entrance into x when g's display rises and stays there; s turning within x at 5 m/s without deceleration approaches o within p.pedestrian_crossing_conflict_horizon to below p.pedestrian_crossing_conflict_clearance -/
def branch_3Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ vehicle 1 (pick [pt (-600) 400, pt (-100) 400, pt 400 500, pt 800 900, pt 1000 1400] k)
          (pickH [Build.east, Build.east, Build.north, Build.north, Build.north] k) (Units.metresPerSecond 5) Q.zero
      , pedestrian 2 (pt 1000 2200) ]
      laneMap
      [ head laneE k ]

/-- `branch_4` (compliant): s at rest on its approach lane while vehicle o, within x since the display
    rose, passes westward 1.8 m from s's centre line within the horizon: the halt is the yielding. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ vehicle 1 (pt (-400) 400) Build.east Q.zero Q.zero
      , vehicle 2 (pick [pt 1600 580, pt 1100 580, pt 600 580] k) Build.west (Units.metresPerSecond 5) Q.zero ]
      laneMap
      [ head laneE k ]

/-- `branch_5` (compliant): as forbid, but s decelerates at 3 m/s². -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => approachScene (Units.metresPerSecondSq (-3)) k t

/-- `branch_6` (violated): as forbid, but s's approach carrier is a roadway segment recorded as
    entering x (s also overlaps a westbound lane that enters no intersection). -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ vehicle 1 (pick [pt (-2700) 550, pt (-2000) 550, pt (-1300) 550] k) Build.east (Units.metresPerSecond 7) Q.zero
      , vehicle 2 (pt 400 550) Build.east Q.zero Q.zero ]
      roadMap
      [ head roadE k ]

/-- `branch_7` (violated): s enters x from the roadway segment as the display rises, turns north
    within x at 5 m/s and approaches vehicle o, within x since the rise, to 2 m within 1.4 s. -/
def branch_7Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ vehicle 1 (pick [pt (-600) 550, pt (-100) 550, pt 400 650, pt 800 1000] k)
          (pickH [Build.east, Build.east, Build.north, Build.north] k) (Units.metresPerSecond 5) Q.zero
      , vehicle 2 (pt 1000 1700) Build.east Q.zero Q.zero ]
      roadMap
      [ head roadE k ]

def witness (name : String) (τ : Trace) (expected : Verdict) (last : Timestamp)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_3a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated 2000
  , witness "permit" permitTrace .compliant 2000
  , witness "idle" idleTrace .notApplicable 2000
  , witness "blind" blindTrace (.unknown []) 2000 ["kin.accel_longitudinal"]
  , witness "branch_1" branch_1Trace .compliant 3000
  , witness "branch_2" branch_2Trace .compliant 2000
  , witness "branch_3" branch_3Trace .violated 4000
  , witness "branch_4" branch_4Trace .compliant 2000
  , witness "branch_5" branch_5Trace .compliant 2000
  , witness "branch_6" branch_6Trace .violated 2000
  , witness "branch_7" branch_7Trace .violated 3000 ]

end TrafficSpecWitness.NRS_484B_307_3a
