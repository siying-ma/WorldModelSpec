/-
  Witnesses for NRS_484B_410_o1.

  Geometry (the witness's own figures, none in the rule): a highway region 100, x ∈ [-200, 200],
  y ∈ [-10, 10], carrying two eastbound lanes: 101 (y ∈ [-1.75, 1.75]) and 102 (y ∈ [1.75, 5.25]).
  Vehicles are 5 m × 2 m bodies heading east. `s` (track 1) stands at the origin of lane 101.
  Every trace has two observations, t = 0 ms and t = 1000 ms (window [0, 1000]): the first is the
  observation before the start, the second the start.

  The approaching vehicle (track 2) comes from behind in lane 101 at 15 m/s, 0.5 m left of `s`'s
  centre line: at t = 0 at x = -30 (closest approach in 2 s at 0.5 m centre distance, against a
  horizon of 3 s and a clearance of 2.5 m); at t = 1000 at x = -15 (still closing within 1.5 s at
  0.5 m whether `s` stands, creeps or drives off).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_410_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_410_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def hw : Structure := Build.rect 100 .highway (m (-200)) (m (-10)) (m 200) (m 10)
def laneA : Structure :=
  Build.lane 101 [(m (-200), cm (-175)), (m 200, cm (-175)), (m 200, cm 175), (m (-200), cm 175)] Build.east
def laneB : Structure :=
  Build.lane 102 [(m (-200), cm 175), (m 200, cm 175), (m 200, cm 525), (m (-200), cm 525)] Build.east
def road : List Structure := [hw, laneA, laneB]

/-- A fire-lane curb zone along the right edge of lane 101 around `s`. -/
def fireLane : Structure :=
  { Build.rect 103 .curbZone (m (-10)) (cm (-175)) (m 10) (cm (-75)) with curbKind := some .fireLane }

/-- An unconditional no-parking sign governing lane 101. -/
def noParkingSign : Device :=
  { Build.sign 10 .regulatorySign [101] with code := some .noParking, conditions := some {} }

def car (track : TrackId) (x y : Q) (v : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, y) Build.east v (cm 250, m 1, cm 75)

/-- `s` at `x` with speed `v`. -/
def sAt (x v : Q) : RoadUser := car 1 x Q.zero v

def ms (n : Int) : Q := Units.metresPerSecond n

def civil : Env := { civilTime := some { year := 2026, month := 6, day := 3, weekday := 2, minuteOfDay := 600 } }

/-- A two-observation trace: the scene before the start, then the start. -/
def two (u0 u1 : List RoadUser) (structs : List Structure := road) (devs : List Device := []) : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (if k == 0 then u0 else u1) structs devs (env := civil)

/-- The approaching vehicle, before and at the start. -/
def other0 : RoadUser := car 2 (m (-30)) (cm 50) (ms 15)
def other1 : RoadUser := car 2 (m (-15)) (cm 50) (ms 15)

/-- `forbid` (violated): s, a vehicle, at rest in a highway lane governed by no parking sign and on no curb zone; it accelerates to 2 m/s while another vehicle in the same lane approaches it from behind at 15 m/s, closest approach within 2 s at 0.5 m centre distance. -/
def forbidTrace : Trace :=
  two [sAt (m 0) Q.zero, other0] [sAt (m 1) (ms 2), other1]

/-- `permit` (compliant): s at rest on the highway starts and moves off with no other road user in the scene. -/
def permitTrace : Trace :=
  two [sAt (m 0) Q.zero] [sAt (m 1) (ms 2)]

/-- `idle` (not_applicable): s travels along the highway at 12 m/s throughout and is never at rest. -/
def idleTrace : Trace :=
  two [sAt (m 0) (ms 12)] [sAt (m 12) (ms 12)]

/-- `blind` (unknown): s, on the highway, has its speed unobserved, so whether it was at rest and whether it started are unknown; another vehicle approaches it closely. -/
def blindTrace : Trace :=
  Build.masked (Build.manifest ["kin.speed"]) forbidTrace

/-- `branch_1` (not_applicable): s was at rest in a travel region governed by a no_parking regulatory sign whose conditions hold, and starts while another vehicle approaches it closely. -/
def branch_1Trace : Trace :=
  two [sAt (m 0) Q.zero, other0] [sAt (m 1) (ms 2), other1] road [noParkingSign]

/-- `branch_2` (compliant): s at rest on the highway while another vehicle approaches it closely stays at rest throughout. -/
def branch_2Trace : Trace :=
  two [sAt (m 0) Q.zero, other0] [sAt (m 0) Q.zero, other1]

/-- `branch_3` (not_applicable): s was at rest on a fire-lane curb zone and starts while another vehicle approaches it closely. -/
def branch_3Trace : Trace :=
  two [sAt (m 0) Q.zero, other0] [sAt (m 1) (ms 2), other1] (road ++ [fireLane])

/-- `branch_4` (not_applicable): s was moving at 2 m/s and comes to rest while another vehicle approaches; it did not start. -/
def branch_4Trace : Trace :=
  two [sAt (m 0) (ms 2), other0] [sAt (m 1) Q.zero, other1]

/-- `branch_5` (not_applicable): s was at rest off the highway (y = 50 m) and starts while another vehicle approaches it closely. -/
def branch_5Trace : Trace :=
  two [car 1 (m 0) (m 50) Q.zero, car 2 (m (-30)) (m 50) (ms 15)]
    [car 1 (m 1) (m 50) (ms 2), car 2 (m (-15)) (m 50) (ms 15)]

/-- `branch_6` (violated): the other vehicle approached closely at the observation before the start and has stopped 21 m behind by the start; s starts at 2 m/s. -/
def branch_6Trace : Trace :=
  two [sAt (m 0) Q.zero, other0] [sAt (m 1) (ms 2), car 2 (m (-20)) (cm 50) Q.zero]

/-- `branch_7` (violated): no other road user at the observation before; at the start another vehicle approaches closely from behind while s moves off at 2 m/s. -/
def branch_7Trace : Trace :=
  two [sAt (m 0) Q.zero] [sAt (m 1) (ms 2), other1]

/-- `branch_8` (compliant): another vehicle approaches in the adjacent lane, 3.5 m to the left, closest-approach centre distance above the clearance; s starts at 2 m/s. -/
def branch_8Trace : Trace :=
  two [sAt (m 0) Q.zero, car 2 (m (-30)) (cm 350) (ms 15)]
    [sAt (m 1) (ms 2), car 2 (m (-15)) (cm 350) (ms 15)]

/-- `branch_9` (compliant): another vehicle ahead in the same lane drives away at 15 m/s; s starts at 2 m/s. -/
def branch_9Trace : Trace :=
  two [sAt (m 0) Q.zero, car 2 (m 30) Q.zero (ms 15)]
    [sAt (m 1) (ms 2), car 2 (m 45) Q.zero (ms 15)]

/-- `stop_unsafe_to_start_halt` (compliant): s, a vehicle, at rest on a highway lane governed by no parking sign and on no curb zone; at the previous observation another vehicle approached it within 2 s to a 0.5 m closest-approach centre distance; s stays at rest (kin.speed 0) at the observation. -/
def stop_unsafe_to_start_haltTrace : Trace :=
  two [sAt (m 0) Q.zero, other0] [sAt (m 0) Q.zero, other1]

/-- `stop_unsafe_to_start_drive` (violated): The same situation; at the observation s moves off at 3 m/s while the other vehicle still approaches it closely. -/
def stop_unsafe_to_start_driveTrace : Trace :=
  two [sAt (m 0) Q.zero, other0] [sAt (m 3) (ms 3), other1]

/-- `stop_unsafe_to_start_creep` (violated): The same situation; at the observation s creeps forward at 0.5 m/s, above p.halt_speed_tolerance, while the other vehicle still approaches it closely. -/
def stop_unsafe_to_start_creepTrace : Trace :=
  two [sAt (m 0) Q.zero, other0] [sAt (cm 50) (cm 50), other1]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_410_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 1000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "stop_unsafe_to_start_halt" stop_unsafe_to_start_haltTrace .compliant
  , witness "stop_unsafe_to_start_drive" stop_unsafe_to_start_driveTrace .violated
  , witness "stop_unsafe_to_start_creep" stop_unsafe_to_start_creepTrace .violated ]

end TrafficSpecWitness.NRS_484B_410_o1
