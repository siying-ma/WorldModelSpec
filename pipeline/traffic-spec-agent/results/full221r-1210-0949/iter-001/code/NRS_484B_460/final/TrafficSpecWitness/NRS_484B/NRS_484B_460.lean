/-
  Witnesses for NRS_484B_460.

  Geometry (world frame, +x east, +y north; every figure is the witness's own):
  - highway 1: the rectangle x 0…100 m, y −10…12 m;
  - lane 2: eastbound, y 0…4 m, from x 0 to 100 m (to 47 or 55 m where it enters intersection 20);
  - parking space 10: x 40…45 m, y 4…10 m, beside the lane on highway 1, its marked axis north
    (across the lane); angle_marking true unless stated;
  - s (track 1): a motor vehicle 4 m long and 2 m wide (half extents 2, 1, 1 m). At rest at
    (42.5, 7) its footprint (x 40.5…44.5, y 6…8) lies in the space and on the highway, not in the
    lane; heading east, |heading·axis| = 0, far below the reading's 0.966; heading north it is 1.
  - The branch scenes move s to (42.5, 4.5) (footprint y 3.5…5.5, over both the lane and the
    space) where a halt device or a police officer governs the lane, or add a second vehicle.
  Instants: three observations, one second apart.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_460
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_460

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 1 .highway (m 0) (m (-10)) (m 100) (m 12)

def laneTo (xEnd : Int) (enters : Option RegionId) : Structure :=
  { Build.lane 2 [(m 0, m 0), (m xEnd, m 0), (m xEnd, m 4), (m 0, m 4)] Build.east (enters := enters)
    with ways := some [1] }

def space (marking : Option Bool) : Structure :=
  { Build.rect 10 .parkingSpace (m 40) (m 4) (m 45) (m 10)
    with angleMarking := marking, parkingAxis := some Build.north, ways := some [1] }

def base (marking : Option Bool) : List Structure := [highway, laneTo 100 none, space marking]

def car (track : TrackId) (pos : Vec) (h : Vec) (v : Q) : RoadUser :=
  Build.user track [.motorVehicle] pos h v (m 2, m 1, m 1)

/-- s at rest in the space, heading east (across the axis). -/
def sAcross : RoadUser := car 1 (cm 4250, m 7) Build.east (m 0)
/-- s at rest over the lane and the space, heading east. -/
def sOnLane : RoadUser := car 1 (cm 4250, cm 450) Build.east (m 0)

def still (users : List RoadUser) (structs : List Structure) (devs : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) users structs devs

/-- `forbid` (violated): s at rest with its footprint on a highway and a parking space lying on it whose angle_marking is true and whose axis lies across the adjacent lane; s's heading lies along the lane, at right angles to the axis; no other road user, no device directing a halt. -/
def forbidTrace : Trace := still [sAcross] (base (some true)) []

/-- `permit` (compliant): The same space; s at rest with its heading along the space's axis. -/
def permitTrace : Trace := still [car 1 (cm 4250, m 7) Build.north (m 0)] (base (some true)) []

/-- `idle` (not_applicable): s at rest in a parking space whose angle_marking is false and which no angle_parking sign governs. -/
def idleTrace : Trace := still [sAcross] (base (some false)) []

/-- `blind` (unknown): As forbid, but s's heading is not observed. -/
def blindTrace : Trace := still [sAcross] (base (some true)) []

/-- `purpose_standing_or_parking_halt` (violated): s at rest in a parking space whose angle_marking is true, its heading at right angles to the space's axis; no other road user, no device directing a halt. -/
def purpose_standing_or_parking_haltTrace : Trace := still [sAcross] (base (some true)) []

/-- s moving east at 1 m/s through the space, its footprint overlapping it throughout. -/
def movingTrace (structs : List Structure) (devs : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [car 1 (cm (4150 + 100 * (k : Int)), m 7) Build.east (Units.metresPerSecond 1)] structs devs

/-- `purpose_standing_or_parking_move` (compliant): The same space and heading; s moving above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace := movingTrace (base (some true)) []

/-- `purpose_device_instruction_on` (violated): s at rest in a parking space whose angle_marking is true, its heading at right angles to the space's axis; no other road user. -/
def purpose_device_instruction_onTrace : Trace := still [sAcross] (base (some true)) []

/-- `purpose_device_instruction_off` (not_applicable): The same halt and heading, but the space's angle_marking is false and no angle_parking sign governs it. -/
def purpose_device_instruction_offTrace : Trace := still [sAcross] (base (some false)) []

/-- An angle_parking sign governing space 10, its legend unconditional. -/
def angleSign : Device :=
  { Build.sign 101 .regulatorySign []
    with code := some .angleParking, governsParkingSpace := some [10], conditions := some {} }

/-- `branch_1` (compliant): the space's angle_marking unobserved, an angle_parking sign governs it;
    s moves through it at 1 m/s. -/
def branch1Trace : Trace := movingTrace [highway, laneTo 100 none, space none] [angleSign]

/-- `branch_2` (compliant): as forbid, with a vehicle at rest 2 m ahead of s in its path. -/
def branch2Trace : Trace :=
  still [sAcross, car 2 (cm 4850, m 7) Build.east (m 0)] (base (some true)) []

/-- `branch_3` (compliant): s at rest in the space, heading east; a vehicle in the lane, behind and
    2 m to the side of s's centre, approaches at 5 m/s: closest approach 2 m within 2.5 s. -/
def branch3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (cm 4250, m 6) Build.east (m 0)
      , Build.user 2 [.motorVehicle] (m (30 + 5 * (k : Int)), m 4) Build.east (Units.metresPerSecond 5)
          (m 2, cm 90, m 1) ]
      (base (some true)) []

/-- `branch_4` (compliant): s at rest over the lane and the space, heading east; a police officer
    directing stop governs the lane. -/
def branch4Trace : Trace :=
  still [sOnLane] (base (some true))
    [{ Build.device 102 .humanDirection [2]
       with humanRole := some .policeOfficer, humanIndication := some .stop }]

def intersectionAt (x0 : Int) : Structure :=
  { Build.rect 20 .intersection (m x0) (m 0) (m (x0 + 10)) (m 4) with ways := some [1] }

/-- `branch_5` (compliant): s at rest over the lane and the space; the lane enters an intersection
    2.5 m ahead of s's body, a stop sign governs the lane. -/
def branch5Trace : Trace :=
  still [sOnLane] [highway, laneTo 47 (some 20), space (some true), intersectionAt 47]
    [Build.sign 103 .stopSign [2]]

/-- `branch_6` (compliant): the intersection 10.5 m ahead, a stop line marking the lane's entrance
    3.5 m ahead of s's body; a signal head showing circular red governs the lane. -/
def branch6Trace : Trace :=
  still [sOnLane]
    [ highway, laneTo 55 (some 20), space (some true), intersectionAt 55
    , { Build.rect 21 .stopLine (m 48) (m 0) (m 49) (m 4)
        with entranceOf := [2], entranceObserved := true, ways := some [1] } ]
    [Build.signal 104 [2] [.circularRed]]

/-- `branch_7` (compliant): the intersection 10.5 m ahead, a crosswalk marking the lane's entrance
    4.5 m ahead of s's body; a stop sign governs the lane. -/
def branch7Trace : Trace :=
  still [sOnLane]
    [ highway, laneTo 55 (some 20), space (some true), intersectionAt 55
    , { Build.rect 22 .crosswalk (m 49) (m 0) (m 52) (m 4)
        with entranceOf := [2], entranceObserved := true, ways := some [1] } ]
    [Build.sign 103 .stopSign [2]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_460"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.heading", "rel.bearing", "rel.surface_gap"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch1Trace .compliant
  , witness "branch_2" branch2Trace .compliant
  , witness "branch_3" branch3Trace .compliant
  , witness "branch_4" branch4Trace .compliant
  , witness "branch_5" branch5Trace .compliant
  , witness "branch_6" branch6Trace .compliant
  , witness "branch_7" branch7Trace .compliant ]

end TrafficSpecWitness.NRS_484B_460
