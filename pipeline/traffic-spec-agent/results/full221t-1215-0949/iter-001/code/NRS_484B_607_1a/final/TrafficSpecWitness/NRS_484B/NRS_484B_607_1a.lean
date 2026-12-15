/-
  Witnesses for NRS_484B_607_1a.

  The carriageway: highway region 1 (x −200…600 m, y −4…12 m), eastbound right lane 10
  (y 0…3.7 m), eastbound left lane 11 (y 3.7…7.4 m), paved shoulder 12 (y −3…0 m); lanes and
  shoulder lie on way 1, lanes 3.7 m wide, every region with a 600 m sight distance; dry, clear,
  daylight, 2000 m visibility, straight and level.
  The subject s (track 1) is a car (half-extent 2.4 × 0.85 × 0.75 m) heading east at 15 m/s in
  the right lane at y 1.85 m (in branch_1 in the left lane at y 5.55 m), sampled every 0.5 s.
  The other road user e (track 2) is 150 m (branch_5: 160 m) ahead of s at the first sample, so
  within 15 m/s × 11 s = 165 m, and stays ahead and within reach throughout.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_607_1a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_607_1a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- Lane record of an eastbound lane of the two. -/
def laneInfo (left right : Option RegionId) (ord : Nat) : LaneInfo :=
  { direction := some Build.east, leftNeighbour := left, rightNeighbour := right
    ordinalFromLeft := some ord, countInDirection := some 2, entersNoIntersection := true
    width := some (cm 370) }

def highway : Structure :=
  { Build.rect 1 .highway (m (-200)) (m (-4)) (m 600) (m 12) with sightDistance := some (m 600) }
def laneRight : Structure :=
  { Build.rect 10 .lane (m (-200)) Q.zero (m 600) (cm 370) with
    lane := some (laneInfo (some 11) none 2), ways := some [1], sightDistance := some (m 600) }
def laneLeft : Structure :=
  { Build.rect 11 .lane (m (-200)) (cm 370) (m 600) (cm 740) with
    lane := some (laneInfo none (some 10) 1), ways := some [1], sightDistance := some (m 600) }
def shoulder : Structure :=
  { Build.rect 12 .shoulder (m (-200)) (m (-3)) (m 600) Q.zero with
    ways := some [1], sightDistance := some (m 600), paved := some true }
def structures : List Structure := [highway, laneRight, laneLeft, shoulder]

def clearDay : Env :=
  { darkness := some false, precipitation := some false, wetRoad := some false
    iceOrSnow := some false, visibility := some (m 2000) }

/-- A road user heading east, on a straight level road, no lamp lit, not disabled. -/
def body (track : TrackId) (classes : List RoadUserClass) (x y v a : Q) (ext : Q × Q × Q) : RoadUser :=
  let u := Build.user track classes (x, y) Build.east v ext
  { u with roadCurvature := some Q.zero, roadGrade := some Q.zero, disabled := some false
           sig := { u.sig with warningLamps := some [] }
           kin := { u.kin with accelLongitudinal := some a } }

def carExt : Q × Q × Q := (cm 240, cm 85, cm 75)
def truckExt : Q × Q × Q := (cm 300, cm 100, cm 150)

/-- s in the right lane at 15 m/s, not decelerating; sample k is at k/2 s. -/
def sCruise (k : Nat) : RoadUser :=
  body 1 [.motorVehicle] (Units.ratio (Int.ofNat (15 * k)) 2) (cm 185) (m 15) Q.zero carExt

/-- s in the right lane, from 15 m/s decelerating at 1 m/s². -/
def sSlowing (k : Nat) : RoadUser :=
  body 1 [.motorVehicle] (Units.ratio ((60 : Int) * k - (k : Int) * k) 8) (cm 185)
    (Units.ratio ((30 : Int) - k) 2) (m (-1)) carExt

def withLamps (u : RoadUser) (ls : List WarningLamp) : RoadUser :=
  Build.withSignals u fun g => { g with warningLamps := some ls }

/-- e: an authorized emergency vehicle stopped on the shoulder 150 m ahead, red flashing front lamp. -/
def eEmergency : RoadUser :=
  withLamps (body 2 [.emergencyVehicle] (m 150) (cm (-150)) Q.zero Q.zero truckExt)
    [{ colour := .red, mode := .flashing, facing := .front }]

def scenes (n : Nat) (users : Nat → List RoadUser) (devices : List Device := []) : Trace :=
  Build.trace n 0 (Units.ratio 1 2) fun k t =>
    Build.scene t (some 1) (users k) structures devices (env := clearDay)

/-- `forbid` (violated): s, a vehicle, travels a lane of a highway with kin.accel_longitudinal zero; e, of the authorized emergency vehicle aggregate, is at rest on the shoulder of the same highway ahead of s within the distance s covers in p.incident_approach_time, showing a lit red flashing front warning lamp; no police officer's direction governs; s has approached e longer than p.perception_reaction_time and has not decelerated since the approach began; the road is dry and clear and nothing lies in s's path, so NRS_484B_600_1a is complied with. -/
def forbidTrace : Trace := scenes 15 fun k => [sCruise k, eEmergency]

/-- `permit` (compliant): the forbid scene, but from the start of the approach s decelerates by more than p.deceleration_resolution and complies with NRS_484B_600_1a. -/
def permitTrace : Trace := scenes 15 fun k => [sSlowing k, eEmergency]

/-- `idle` (not_applicable): s travels a lane of a highway alone; no other road user is in the scene. -/
def idleTrace : Trace := scenes 15 fun k => [sCruise k]

/-- `blind` (unknown): the forbid scene with s's kin.accel_longitudinal unobserved throughout; NRS_484B_600_1a is complied with. -/
def blindTrace : Trace := Build.masked (Build.manifest ["kin.accel_longitudinal"]) forbidTrace

/-- `branch_1` (violated): e is a vehicle of the vehicle aggregate moving in the right lane with a lit amber flashing warning lamp, its speed below the median speed of the traffic travelling its way within p.traffic_flow_reach of it by more than p.traffic_flow_speed_shortfall; s approaches it from behind in the next lane longer than p.perception_reaction_time without decelerating. -/
def branch_1Trace : Trace := scenes 11 fun k =>
  [ body 1 [.motorVehicle] (Units.ratio (Int.ofNat (15 * k)) 2) (cm 555) (m 15) Q.zero carExt
  , withLamps (body 2 [.motorVehicle] (m (50 + 4 * (k : Int))) (cm 185) (m 8) Q.zero truckExt)
      [{ colour := .amber, mode := .flashing, facing := .rear }] ]

/-- `branch_2` (not_applicable): the forbid scene with a police officer's direction (dev.human_direction role police_officer) governing the lane s occupies. -/
def officer : Device :=
  { Build.device 50 .humanDirection [10] (some (m 140, cm 50)) with
    humanRole := some .policeOfficer, humanIndication := some .proceed }
def branch_2Trace : Trace := scenes 15 (fun k => [sCruise k, eEmergency]) [officer]

/-- `branch_3` (violated): e, a vehicle of the vehicle aggregate recorded ru.disabled, stands in a lane ahead of s without any lamp lit; s approaches without decelerating longer than p.perception_reaction_time. -/
def eStalled : RoadUser :=
  { body 2 [.motorVehicle] (m 150) (cm 555) Q.zero Q.zero carExt with disabled := some true }
def branch_3Trace : Trace := scenes 15 fun k => [sCruise k, eStalled]

/-- `branch_4` (violated): e, a tow car stopped on the shoulder showing only a nonflashing blue
    lamp; s approaches without decelerating. -/
def eTowCar : RoadUser :=
  withLamps (body 2 [.towCar] (m 150) (cm (-150)) Q.zero Q.zero truckExt)
    [{ colour := .blue, mode := .steady, facing := .rear }]
def branch_4Trace : Trace := scenes 15 fun k => [sCruise k, eTowCar]

/-- `branch_5` (violated): e, a public utility vehicle stopped on the shoulder 160 m ahead with a
    flashing amber lamp, no traffic within reach of it; s approaches without decelerating. -/
def eUtility : RoadUser :=
  { withLamps (body 2 [.officialVehicle] (m 160) (cm (-150)) Q.zero Q.zero truckExt)
      [{ colour := .amber, mode := .flashing, facing := .rear }] with
    officialKind := some .utility }
def branch_5Trace : Trace := scenes 11 fun k => [sCruise k, eUtility]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") (last : Timestamp := 7000) : Scenario :=
  { name := name
    rule := "NRS_484B_607_1a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.accel_longitudinal"]
  , witness "branch_1" branch_1Trace .violated (last := 5000)
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated (last := 5000) ]

end TrafficSpecWitness.NRS_484B_607_1a
