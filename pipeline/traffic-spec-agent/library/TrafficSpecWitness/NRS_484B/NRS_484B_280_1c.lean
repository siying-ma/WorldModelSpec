/-
  Witnesses for NRS_484B_280_1c.

  Geometry (the witness's own figures; none appears in the rule):
  - The car (track 1, motor vehicle, half-extent 2.3 × 0.9 m) drives east along y = 0.
  - The pedestrian (track 2, half-extent 0.3 × 0.3 m) stands at (20, −1.5): with the car moving east
    at 10 m/s from x = 0 the centres come to 1.5 m of each other (below the 3 m clearance) within
    2 s (inside the 3 s horizon); the bodies never touch (car's edge at y = −0.9, pedestrian's at −1.2).
  - Places: a crosswalk x ∈ [18, 22], y ∈ [−6, 6] (forbid, permit, idle); a highway x ∈ [−50, 50],
    y ∈ [−10, 5] (blind, branch_1); a transit stop x ∈ [18, 24], y ∈ [−8, −5], 3.2 m from the
    pedestrian's body (branch_2); a bus or a transit vehicle at rest at (20, −3.5), 0.45 m from the
    pedestrian's body, curb door open (branch_3, branch_4); a lane x ∈ [−50, 50], y ∈ [−2, 2]
    governed by a school zone sign (branch_5).
  - Instants every 0.5 s.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_280_1c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_280_1c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mm (n : Int) : Q := Units.millimetres n

-- Binders ↦ tracks: s ↦ 1

def dt : Q := Units.milliseconds 500

/-- The car at `x` (east of origin, on y = 0) with speed and longitudinal acceleration. -/
def car (pos : Vec) (speed accel : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] pos Build.east speed (cm 230, cm 90, cm 75))
    (fun k => { k with accelLongitudinal := some accel })

/-- The pedestrian, heading north. -/
def ped (pos : Vec) (speed : Q) : RoadUser :=
  Build.user 2 [.pedestrian] pos Build.north speed (cm 30, cm 30, cm 90)

/-- A public transport vehicle at rest with its curb door open. -/
def transitVehicle (classes : List RoadUserClass) : RoadUser :=
  Build.withSignals (Build.user 3 classes (m 20, cm (-350)) Build.east Q.zero (m 6, cm 125, cm 150))
    (fun g => { g with doorsOpen := some [.curb] })

def visibleRel (v : Bool) : MeasuredRelation :=
  Build.relation 1 2 (fun r => { r with visible := some v })

def crosswalk : Structure := Build.rect 100 .crosswalk (m 18) (m (-6)) (m 22) (m 6)
def highway : Structure := Build.rect 101 .highway (m (-50)) (m (-10)) (m 50) (m 5)
def transitStop : Structure := Build.rect 102 .transitStop (m 18) (m (-8)) (m 24) (m (-5))
def schoolLane : Structure := Build.rect 103 .lane (m (-50)) (m (-2)) (m 50) (m 2)
def schoolSign : Device := Build.zoneSign 200 [103] .school false (some {})

/-- The conflict scene: car at 10 m/s, not braking, toward the standing pedestrian, at a place. -/
def conflictTrace (vis : Bool) (extra : List RoadUser) (structs : List Structure) (devs : List Device) : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.withRelations
      (Build.scene t (some 1)
        ([ car (m (5 * (k : Int)), Q.zero) (Units.metresPerSecond 10) Q.zero
         , ped (m 20, cm (-150)) Q.zero ] ++ extra)
        structs devs)
      [visibleRel vis]

/-- `forbid` (violated): A pedestrian visible from the car stands at a crosswalk and steps into the roadway; their centres are predicted to come within 1 m in 2 s and the car neither brakes nor halts. -/
def forbidTrace : Trace := conflictTrace true [] [crosswalk] []

def permitPos : List Int := [0, 3625, 6500, 8625, 10000, 10625]       -- mm
def permitSpeed : List Int := [8000, 6500, 5000, 3500, 2000, 500]    -- mm/s

/-- `permit` (compliant): Same scene, the car brakes at 3 m/s^2 and halts before the crosswalk. -/
def permitTrace : Trace :=
  Build.trace 6 0 dt fun k t =>
    Build.withRelations
      (Build.scene t (some 1)
        [ car (mm (permitPos.getD k 0), Q.zero) (Units.micrometresPerSecond (permitSpeed.getD k 0 * 1000))
            (Units.metresPerSecondSq (-3))
        , ped (m 20, cm (-150)) Q.zero ]
        [crosswalk] [])
      [visibleRel true]

/-- `idle` (not_applicable): The only pedestrian is hidden from the car behind a building (not visible). -/
def idleTrace : Trace := conflictTrace false [] [crosswalk] []

/-- `blind` (unknown): A pedestrian near the roadway is in conflict with the moving car, but whether it is visible from the car is not observed. -/
def blindTrace : Trace := conflictTrace true [] [highway] []

/-- branch_1 (violated): the pedestrian is on a highway only (no other place); the car does not respond. -/
def branch1Trace : Trace := conflictTrace true [] [highway] []

/-- branch_2 (violated): the pedestrian is 3.2 m from a transit stop only; the car does not respond. -/
def branch2Trace : Trace := conflictTrace true [] [transitStop] []

/-- branch_3 (violated): the pedestrian is boarding a bus (door open, 0.45 m away); no other place. -/
def branch3Trace : Trace := conflictTrace true [transitVehicle [.bus]] [] []

/-- branch_4 (violated): the pedestrian is boarding an RTC transit vehicle (not a bus); no other place. -/
def branch4Trace : Trace := conflictTrace true [transitVehicle [.transitBus]] [] []

/-- branch_5 (violated): the pedestrian is in a lane governed by a school zone sign; no other place. -/
def branch5Trace : Trace := conflictTrace true [] [schoolLane] [schoolSign]

/-- branch_6 (compliant): the car is at rest; the pedestrian walks north across a crosswalk ahead of it,
    centres predicted to come to 2.5 m; the car's rest is the response. -/
def branch6Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.withRelations
      (Build.scene t (some 1)
        [ car (Q.zero, Q.zero) Q.zero Q.zero
        , ped (cm 250, mm (-3750 + 750 * (k : Int))) (Units.micrometresPerSecond 1500000) ]
        [Build.rect 104 .crosswalk (cm 50) (m (-6)) (cm 450) (m 6)] [])
      [visibleRel true]

/-- branch_7 (violated): the car at rest touches a pedestrian standing on a crosswalk (contact). -/
def branch7Trace : Trace :=
  Build.trace 3 0 dt fun _k t =>
    Build.withRelations
      (Build.scene t (some 1)
        [ car (Q.zero, Q.zero) Q.zero Q.zero
        , ped (cm 250, cm (-100)) Q.zero ]
        [Build.rect 104 .crosswalk (cm 50) (m (-6)) (cm 450) (m 6)] [])
      [visibleRel true]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_280_1c"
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
  , witness "blind" blindTrace (.unknown []) ["rel.visible"]
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .violated
  , witness "branch_3" branch3Trace .violated
  , witness "branch_4" branch4Trace .violated
  , witness "branch_5" branch5Trace .violated
  , witness "branch_6" branch6Trace .compliant
  , witness "branch_7" branch7Trace .violated ]

end TrafficSpecWitness.NRS_484B_280_1c
