/-
  Witnesses for NRS_484B_607_1a.

  Geometry (every figure here is the witness's own and appears nowhere in the rule): a straight
  highway (region 100) running east, x from -200 m to 400 m, y from -10 m to 10 m; two eastbound
  lanes on it, the left lane 101 (y 0..4 m) and the right lane 102 (y -4..0 m), each 4 m wide, and
  a paved shoulder 103 (y -7..-4 m) to the right; every region lies on highway 100 and records a
  sight distance of 300 m. Dry road, daylight, no precipitation, visibility 2000 m, straight and
  level. Bodies: half-length 2.3 m, half-width 0.9 m. Instants every 0.5 s from 0 to 4 s.

  s (track 1) is a motor vehicle; e (track 2) the road user it comes up to; o (track 3) another
  vehicle of the traffic in branch_1. Against the reading: approach horizon 11 s (s at 10 m/s
  reaches 110 m, at 15 m/s 165 m, at 12 m/s 132 m), perception-reaction time 1.5 s, deceleration
  resolution 0.3 m/s² (the permit scene brakes at 1 m/s²), halt tolerance 0.1 m/s, traffic flow
  reach 60 m, speed shortfall 2.2 m/s (branch_1: e at 5 m/s against a flow at 15 m/s).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_607_1a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_607_1a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def hwId : RegionId := 100
def laneLId : RegionId := 101
def laneRId : RegionId := 102
def shoulderId : RegionId := 103

def onWay (st : Structure) : Structure :=
  { st with ways := some [hwId], sightDistance := some (m 300), paved := some true }

def highway : Structure :=
  { Build.rect hwId .highway (m (-200)) (m (-10)) (m 400) (m 10) with sightDistance := some (m 300) }

def laneL : Structure :=
  let l := Build.lane laneLId [(m (-200), m 0), (m 400, m 0), (m 400, m 4), (m (-200), m 4)] Build.east
    (right := some laneRId) (ordinal := some 1) (count := some 2) (entersNone := true)
  onWay { l with lane := l.lane.map fun li => { li with width := some (m 4) } }

def laneR : Structure :=
  let l := Build.lane laneRId [(m (-200), m (-4)), (m 400, m (-4)), (m 400, m 0), (m (-200), m 0)] Build.east
    (left := some laneLId) (ordinal := some 2) (count := some 2) (entersNone := true)
  onWay { l with lane := l.lane.map fun li => { li with width := some (m 4) } }

def shoulder : Structure :=
  onWay (Build.rect shoulderId .shoulder (m (-200)) (m (-7)) (m 400) (m (-4)))

def structures : List Structure := [highway, laneL, laneR, shoulder]

def env : Env :=
  { darkness := some false, precipitation := some false, wetRoad := some false
    iceOrSnow := some false, visibility := some (m 2000) }

/-- An eastbound vehicle body with its lamps, its stall record and its longitudinal acceleration. -/
def veh (track : TrackId) (classes : List RoadUserClass) (x y v accel : Q)
    (lamps : List WarningLamp) (disabled : Bool) : RoadUser :=
  let u := Build.user track classes (x, y) Build.east v (cm 230, cm 90, cm 80)
  { u with disabled := some disabled, roadCurvature := some Q.zero, roadGrade := some Q.zero
           kin := { u.kin with accelLongitudinal := some accel }
           sig := { u.sig with warningLamps := some lamps } }

def redFront : WarningLamp := { colour := .red, mode := .flashing, facing := .front }
def amberRear : WarningLamp := { colour := .amber, mode := .flashing, facing := .rear }
def blueSteady : WarningLamp := { colour := .blue, mode := .steady, facing := .rear }

def half : Q := Units.milliseconds 500

/-- s at 10 m/s in the right lane, x = 5 m per step, never braking. -/
def sCruise (k : Nat) : RoadUser :=
  veh 1 [.motorVehicle] (Q.ofInt (5 * k)) (m (-2)) (Units.metresPerSecond 10) Q.zero [] false

/-- s braking at 1 m/s² from 10 m/s: x = 5k − k²/8, v = 10 − k/2. -/
def sBraking (k : Nat) : RoadUser :=
  veh 1 [.motorVehicle] (Q.mk' (40 * k - k * k) 8) (m (-2)) (Q.mk' (20 - k) 2)
    (Units.metresPerSecondSq (-1)) [] false

/-- The authorized emergency vehicle, at rest on the shoulder 90 m down the road, red flashing lamp to the front. -/
def aev : RoadUser :=
  veh 2 [.emergencyVehicle] (m 90) (cm (-550)) Q.zero Q.zero [redFront] false

def mkScene (t : Timestamp) (users : List RoadUser) (devices : List Device := []) : Scene :=
  Build.scene t (some 1) users structures devices (env := env)

/-- `forbid` (violated): s, a vehicle, travels a lane of a highway with kin.accel_longitudinal zero; e, of the authorized emergency vehicle aggregate, is at rest on the shoulder of the same highway ahead of s within the distance s covers in p.incident_approach_time, showing a lit red flashing front warning lamp; no police officer's direction governs; s has approached e longer than p.perception_reaction_time and has not decelerated since the approach began; the road is dry and clear and nothing lies in s's path, so NRS_484B_600_1a is complied with. -/
def forbidTrace : Trace :=
  Build.trace 9 0 half fun k t => mkScene t [sCruise k, aev]

/-- `permit` (compliant): the forbid scene, but from the start of the approach s decelerates by more than p.deceleration_resolution and complies with NRS_484B_600_1a. -/
def permitTrace : Trace :=
  Build.trace 9 0 half fun k t => mkScene t [sBraking k, aev]

/-- `idle` (not_applicable): s travels a lane of a highway alone; no other road user is in the scene. -/
def idleTrace : Trace :=
  Build.trace 9 0 half fun k t => mkScene t [sCruise k]

/-- `blind` (unknown): the forbid scene with s's kin.accel_longitudinal unobserved throughout; NRS_484B_600_1a is complied with. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): e is a vehicle of the vehicle aggregate moving in the right lane with a lit amber flashing warning lamp, its speed below the median speed of the traffic travelling its way within p.traffic_flow_reach of it by more than p.traffic_flow_speed_shortfall; s approaches it from behind in the next lane longer than p.perception_reaction_time without decelerating. -/
def branch_1Trace : Trace :=
  Build.trace 9 0 half fun k t =>
    mkScene t
      [ veh 1 [.motorVehicle] (Q.mk' (15 * k) 2) (m 2) (Units.metresPerSecond 15) Q.zero [] false
      , veh 2 [.motorVehicle] (Q.add (m 50) (Q.mk' (5 * k) 2)) (m (-2)) (Units.metresPerSecond 5) Q.zero [amberRear] false
      , veh 3 [.motorVehicle] (Q.add (m 65) (Q.mk' (15 * k) 2)) (m (-2)) (Units.metresPerSecond 15) Q.zero [] false ]

/-- `branch_2` (not_applicable): the forbid scene with a police officer's direction (dev.human_direction role police_officer) governing the lane s occupies. -/
def branch_2Trace : Trace :=
  Build.trace 9 0 half fun k t =>
    mkScene t [sCruise k, aev]
      [ { Build.device 200 .humanDirection [laneRId] (some (m 120, m (-8))) with
            humanRole := some .policeOfficer, humanIndication := some .slow } ]

/-- `branch_3` (violated): e, a vehicle of the vehicle aggregate recorded ru.disabled, stands in a lane ahead of s without any lamp lit; s approaches without decelerating longer than p.perception_reaction_time. -/
def branch_3Trace : Trace :=
  Build.trace 9 0 half fun k t =>
    mkScene t [sCruise k, veh 2 [.motorVehicle] (m 100) (m (-2)) Q.zero Q.zero [] true]

-- `branch_4` (violated): e, a tow car, at rest on the shoulder showing only a steady blue lamp;
-- s approaches without decelerating (limb (b), the nonflashing blue light).
def branch_4Trace : Trace :=
  Build.trace 9 0 half fun k t =>
    mkScene t [sCruise k, veh 2 [.towCar] (m 90) (cm (-550)) Q.zero Q.zero [blueSteady] false]

-- `branch_5` (violated): e, a utility vehicle, at rest on the shoulder with a flashing amber
-- lamp, no traffic within the flow reach of it; s at 12 m/s comes up to it without decelerating
-- (limb (h), stopped).
def branch_5Trace : Trace :=
  Build.trace 9 0 half fun k t =>
    mkScene t
      [ veh 1 [.motorVehicle] (Q.ofInt (6 * k)) (m (-2)) (Units.metresPerSecond 12) Q.zero [] false
      , { veh 2 [.officialVehicle] (m 125) (cm (-550)) Q.zero Q.zero [amberRear] false with
            officialKind := some .utility } ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_607_1a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 4000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.accel_longitudinal"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated ]

end TrafficSpecWitness.NRS_484B_607_1a
