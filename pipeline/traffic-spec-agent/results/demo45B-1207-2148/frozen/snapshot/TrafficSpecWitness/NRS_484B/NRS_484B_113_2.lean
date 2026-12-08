/-
  Witnesses for NRS_484B_113_2.

  Geometry (the witness's own figures, none of them in the rule): an intersection `i` (region 10)
  spans x ∈ [0, 20] m, y ∈ [-10, 10] m; the roadway `r` (region 11) approaches it from the east,
  x ∈ [20, 100] m, y ∈ [-5, 5] m. Track 1 is a car (motor vehicle) of half-extent 2.5 × 1 × 0.75 m.
  Three observations at 0, 1000, 2000 ms.

  - forbid: x points east and moves west at 4 m/s (backing, far beyond the 0.1 m/s resolution);
    its centre at x = 30, 26, 22 m, so its rear (centre − 2.5 m) reaches 19.5 m at 2000 ms: it
    enters i there while backing. The assumption is not declared.
  - permit: x points west and moves west at 4 m/s, same centres: it enters i forward at 2000 ms.
  - idle: as forbid but mid-block, centre at x = 60, 56, 52 m: no intersection, no crosswalk.
  - blind: forbid with kin.velocity masked: backing is unknown at the entry.
  - branch_1: no intersection; a marked mid-block crosswalk `c` (region 12) at x ∈ [40, 44] m;
    x backs west from centre 50, 47, 44 m, rear 47.5, 44.5, 41.5 m: on the crosswalk at 2000 ms.
  - branch_2: asm.inside_city_limits true; x inside i throughout (centre (12, 0), (10.07, −0.52),
    (8.34, −1.52) m), its heading 0°, 15°, 30° from east, backing at 2 m/s against its heading
    with a yaw rate of 15 deg/s (resolution 2 deg/s).
  - branch_3: branch_2 with asm.inside_city_limits false; x was in i from the first observation
    (it entered forward before the recording), so it enters no intersection in the trace.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_113_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_113_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1

def carExtent : Q × Q × Q := (cm 250, m 1, cm 75)

def intersectionI : Structure := Build.rect 10 .intersection (m 0) (m (-10)) (m 20) (m 10)
def roadwayR : Structure := Build.rect 11 .roadway (m 20) (m (-5)) (m 100) (m 5)
def crosswalkC : Structure :=
  { Build.rect 12 .crosswalk (m 40) (m (-5)) (m 44) (m 5) with marked := some true }
def roadwayMid : Structure := Build.rect 13 .roadway (m 0) (m (-5)) (m 100) (m 5)

/-- A car pointing east and moving west (backing) at `v` m/s, with yaw rate `yaw` deg/s. -/
def backingCar (x : Q) (v : Int) (yaw : Int) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (x, m 0) Build.east (Units.metresPerSecond v) carExtent)
    fun k => { k with velocity := some (Build.scale Build.west (Units.metresPerSecond v))
                      yawRate := some (Units.degrees yaw) }

/-- A car pointing west and moving west (forward) at `v` m/s. -/
def forwardCar (x : Q) (v : Int) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (x, m 0) Build.west (Units.metresPerSecond v) carExtent)
    fun k => { k with yawRate := some (Units.degrees 0) }

def kx (start step : Int) (k : Nat) : Q := m (start - step * Int.ofNat k)

def r5 (n : Int) : Q := Units.ratio n 100000

/-- Headings at 0°, 15°, 30° (counter-clockwise from east), to five decimals. -/
def swingHeading : Nat → Vec
  | 0 => (r5 100000, r5 0)
  | 1 => (r5 96593, r5 25882)
  | _ => (r5 86603, r5 50000)

/-- Centres: each step is the velocity at the scene (−2 m/s along its heading) over 1 s. -/
def swingPos : Nat → Vec
  | 0 => (r5 1200000, r5 0)
  | 1 => (r5 1006814, r5 (-51764))
  | _ => (r5 833608, r5 (-151764))

/-- A car backing at 2 m/s inside the intersection while yawing left at 15 deg/s. -/
def swingCar (k : Nat) : RoadUser :=
  Build.withKin
    (Build.user 1 [.motorVehicle] (swingPos k) (swingHeading k) (Units.metresPerSecond 2) carExtent)
    fun kin => { kin with velocity := some (Build.scale (swingHeading k) (Units.metresPerSecond (-2)))
                          yawRate := some (Units.degrees 15) }

/-- `forbid` (violated): x (a car) moves backward along a roadway and its footprint begins to overlap intersection i at an observation where drv.motion.backing holds. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ backingCar (kx 30 4 k) 4 0 ]
      [ intersectionI, roadwayR ]
      [ ]

/-- `permit` (compliant): x drives forward into intersection i (velocity along its heading). -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ forwardCar (kx 30 4 k) 4 ]
      [ intersectionI, roadwayR ]
      [ ]

/-- `idle` (not_applicable): x backs along a roadway mid-block, its footprint overlapping no intersection and no crosswalk. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ backingCar (kx 60 4 k) 4 0 ]
      [ intersectionI, roadwayR ]
      [ ]

/-- `blind` (unknown): As forbid, but x's kin.velocity is not observed at the entry. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): x backs over a marked mid-block crosswalk: its footprint overlaps the crosswalk while backing. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ backingCar (kx 50 3 k) 3 0 ]
      [ roadwayMid, crosswalkC ]
      [ ]

/-- `branch_2` (violated): asm.inside_city_limits declared true; x, already inside intersection i, backs while its yaw rate is well above the resolution, swinging around the corner. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ swingCar k ]
      [ intersectionI, roadwayR ]
      [ ]
      (assumptions := [("asm.inside_city_limits", true)])

/-- `branch_3` (not_applicable): As branch_2 but the reading declares asm.inside_city_limits false, and x entered i forward earlier: no situation (a)-(c) holds. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ swingCar k ]
      [ intersectionI, roadwayR ]
      [ ]
      (assumptions := [("asm.inside_city_limits", false)])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_113_2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    window := some (0, 2000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.velocity"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_113_2
