/-
  Witnesses for NRS_484B_503.

  Geometry (the witness's own figures, none of them in the rule): x east, y north, metres.
  A passenger_loading curb zone (region 30) spans x 0..48, y -2..1.5. The subject s (track 1, a
  motor vehicle, half-extent 2.5 × 1 × 0.75) heads east with its centre at (45, 2), so its footprint
  x 42.5..47.5, y 1..3 overlaps the zone. Every scene declares
  asm.passenger_loading_zone_hours_in_effect; s's doors are observed (closed unless stated).
  Device scenes add a lane (region 10, x 0..L, y 0..4, east) entering an intersection (region 20),
  with a stop line (21) or a crosswalk (22) marking lane 10's entrance at x 50, so s's front is
  2.5 m from the mark and 12.5 m from the intersection (or 1.5 m from the intersection where no
  mark is built). Other road users (track 2) stand 2 m ahead in s's path, or pass alongside.
  Reading values: halt tolerance 0.1 m/s, passenger time 60 s, queue gap 4 m, clearance 2.5 m,
  horizon 3 s, stop-point tolerance 5 m.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_503
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_503

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asmOn : List (AsmId × Bool) := [("asm.passenger_loading_zone_hours_in_effect", true)]

def body : Q × Q × Q := (cm 250, m 1, cm 75)

/-- The subject at `x` (centre), y = 2, heading east, with the given speed and open doors. -/
def sUser (x : Q) (speed : Q) (doors : List DoorSide) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (x, m 2) Build.east speed body)
    (fun g => { g with doorsOpen := some doors })

def other (x y : Q) (speed : Q) : RoadUser :=
  Build.user 2 [.motorVehicle] (x, y) Build.east speed body

def zone : Structure :=
  { Build.rect 30 .curbZone (m 0) (m (-2)) (m 48) (cm 150) with curbKind := some .passengerLoading }

def farZone : Structure :=
  { Build.rect 30 .curbZone (m 100) (m (-2)) (m 148) (cm 150) with curbKind := some .passengerLoading }

def lane (xEnd : Int) : Structure :=
  Build.lane 10 [(m 0, m 0), (m xEnd, m 0), (m xEnd, m 4), (m 0, m 4)] Build.east (enters := some 20)

def isect (x0 : Int) : Structure := Build.rect 20 .intersection (m x0) (m (-10)) (m (x0 + 20)) (m 14)

def scn (t : Timestamp) (users : List RoadUser) (structs : List Structure) (devs : List Device) : Scene :=
  Build.scene t (some 1) users structs devs (assumptions := asmOn)

/-- s at rest at (45, 2), doors closed, at 0, 20, …, 80 s (spacing within half the passenger time,
    so the window ahead is adequately sampled). -/
def haltTrace : Trace :=
  Build.trace 5 0 (Units.seconds 20) fun _k t =>
    scn t [sUser (m 45) Q.zero []] [zone] []

/-- `forbid` (violated): The trace declares asm.passenger_loading_zone_hours_in_effect; s at rest overlapping a passenger_loading curb zone, every door closed throughout, the halt longer than p.door_open_passenger_time; no other road user, no device. -/
def forbidTrace : Trace := haltTrace

/-- `permit` (compliant): The same zone and declaration; s at rest with a curb-side door open, the halt begun a short while ago. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    if k == 0 then scn t [sUser (m 43) (Units.metresPerSecond 2) []] [zone] []
    else scn t [sUser (m 45) Q.zero [.curb]] [zone] []

/-- `idle` (not_applicable): s at rest overlapping no passenger_loading curb zone. -/
def idleTrace : Trace :=
  Build.trace 5 0 (Units.seconds 20) fun _k t =>
    scn t [sUser (m 45) Q.zero []] [farZone] []

/-- `blind` (unknown): As forbid, but s's speed is not observed. -/
def blindTrace : Trace := haltTrace

/-- `purpose_standing_or_parking_halt` (violated): as forbid. -/
def purpose_standing_or_parking_haltTrace : Trace := haltTrace

/-- `purpose_standing_or_parking_move` (compliant): The same zone and declaration; s drives past above p.halt_speed_tolerance (0.25 m/s, centre at x 20, 25, …, 40). -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 5 0 (Units.seconds 20) fun k t =>
    scn t [sUser (m (20 + 5 * Int.ofNat k)) (cm 25) []] [zone] []

/-- `branch_1` (violated): s at rest with a curb door open throughout, at 0, 20, …, 80 s: by 80 s the
    halt has lasted longer than the passenger time. -/
def branch1Trace : Trace :=
  Build.trace 5 0 (Units.seconds 20) fun _k t =>
    scn t [sUser (m 45) Q.zero [.curb]] [zone] []

/-- `branch_2` (compliant): another vehicle at rest 2 m ahead in s's path holds s in place. -/
def branch2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scn t [sUser (m 45) Q.zero [], other (m 52) (m 2) Q.zero] [zone] []

/-- `branch_3` (violated): the vehicle in s's path stands 10.5 m ahead, beyond the queue gap. -/
def branch3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scn t [sUser (m 45) Q.zero [], other (m 60) (m 2) Q.zero] [zone] []

/-- `branch_4` (compliant): a vehicle passes alongside at 5 m/s, 2 m to the side, closest approach
    within 2.8, 1.8, 0.8 s. -/
def branch4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn t [sUser (m 45) Q.zero [], other (m (31 + 5 * Int.ofNat k)) (m 4) (Units.metresPerSecond 5)] [zone] []

/-- `branch_5` (violated): as branch_4, but 4 m to the side: the closest approach exceeds the clearance. -/
def branch5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn t [sUser (m 45) Q.zero [], other (m (31 + 5 * Int.ofNat k)) (m 6) (Units.metresPerSecond 5)] [zone] []

/-- `branch_6` (violated): as branch_4, but 100 m behind: no closest approach within the horizon. -/
def branch6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn t [sUser (m 45) Q.zero [], other (m (-55 + 5 * Int.ofNat k)) (m 4) (Units.metresPerSecond 5)] [zone] []

def police : Device :=
  { Build.device 40 .humanDirection [10] with
      humanRole := some .policeOfficer, humanIndication := some .stop }

/-- `branch_7` (compliant): a police officer directs the lane s occupies to stop. -/
def branch7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scn t [sUser (m 45) Q.zero []] [zone, lane 50, isect 60] [police]

def stopLine : Structure :=
  { Build.rect 21 .stopLine (m 50) (m 0) (m 51) (m 4) with entranceOf := [10], entranceObserved := true }

def crosswalk : Structure :=
  { Build.rect 22 .crosswalk (m 50) (m 0) (m 53) (m 4) with entranceOf := [10], entranceObserved := true }

/-- `branch_8` (compliant): a stop sign governs s's lane; s halts 2.5 m short of the stop line marking it. -/
def branch8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scn t [sUser (m 45) Q.zero []] [zone, lane 50, stopLine, isect 60] [Build.sign 41 .stopSign [10]]

/-- `branch_9` (compliant): a signal showing circular red governs s's lane; s halts 2.5 m short of the
    crosswalk marking it. -/
def branch9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scn t [sUser (m 45) Q.zero []] [zone, lane 50, crosswalk, isect 60] [Build.signal 42 [10] [.circularRed]]

/-- `branch_10` (compliant): a signal flashing red governs s's lane; no mark; s halts 1.5 m short of
    the intersection. -/
def branch10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scn t [sUser (m 45) Q.zero []] [zone, lane 49, isect 49] [Build.signal 42 [10] [.flashingRed]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_503"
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
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .compliant
  , witness "branch_3" branch3Trace .violated
  , witness "branch_4" branch4Trace .compliant
  , witness "branch_5" branch5Trace .violated
  , witness "branch_6" branch6Trace .violated
  , witness "branch_7" branch7Trace .compliant
  , witness "branch_8" branch8Trace .compliant
  , witness "branch_9" branch9Trace .compliant
  , witness "branch_10" branch10Trace .compliant ]

end TrafficSpecWitness.NRS_484B_503
