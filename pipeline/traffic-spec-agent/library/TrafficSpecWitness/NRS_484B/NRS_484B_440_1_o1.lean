/-
  Witnesses for NRS_484B_440_1_o1.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - A highway (region 10) from x = -200 m to 200 m, y = -3 m to 10 m. On it an eastbound roadway
    (11) at y = 0..7 m, a lane (12) at y = 0..3.5 m, and a shoulder (13) at y = -3..0 m, each
    recording that it lies on the highway (`ways`).
  - s (track 1), a motor vehicle 4.5 m long and 2 m wide, at (0, 2) heading east: its body spans
    x = -2.25..2.25, y = 1..3, so the shoulder lies 1 m from it (reach 3.5 m) and it overlaps the
    highway, the roadway and the lane, never the shoulder. Recorded not disabled unless stated.
  - The approach witnesses (branch_5 to branch_9) end the lane, roadway and shoulder at an
    intersection (30) the lane enters; a stop line (31) and crosswalks (32) record the lane as the
    carrier whose entrance they mark. Distances from s's front (x = 2.25) are 0.75 m to the near mark
    and at least 6.75 m to the farther ones (tolerance 5 m).
  - Instants: three, 1 s apart (0.5 s for the oncoming-conflict witness).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_440_1_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_440_1_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def rectPts (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

/-- The subject: a motor vehicle at (x, 2) heading east. -/
def sUser (x : Q) (speed : Q) (disabled : Bool := false) : RoadUser :=
  { Build.user 1 [.motorVehicle] (x, m 2) Build.east speed (cm 225, m 1, cm 75) with
    disabled := some disabled }

def mk (t : Timestamp) (users : List RoadUser) (structs : List Structure) (devs : List Device)
    (inDistrict : Bool := false) : Scene :=
  Build.scene t (some 1) users structs devs
    (assumptions := [("asm.in_business_or_residence_district", inDistrict)])

def highwayR : Structure := Build.rect 10 .highway (m (-200)) (m (-3)) (m 200) (m 10)

/-- An open rural road with a shoulder beside the roadway. -/
def openRoad : List Structure :=
  [ highwayR
  , { Build.rect 11 .roadway (m (-200)) (m 0) (m 200) (m 7) with ways := some [10] }
  , { Build.lane 12 (rectPts (m (-200)) (m 0) (m 200) (cm 350)) Build.east with ways := some [10] }
  , { Build.rect 13 .shoulder (m (-200)) (m (-3)) (m 200) (m 0) with ways := some [10] } ]

/-- The same road with no shoulder: the highway ends at the roadway's edge. -/
def noShoulderRoad : List Structure :=
  [ Build.rect 10 .highway (m (-200)) (m 0) (m 200) (m 10)
  , { Build.rect 11 .roadway (m (-200)) (m 0) (m 200) (m 7) with ways := some [10] }
  , { Build.lane 12 (rectPts (m (-200)) (m 0) (m 200) (cm 350)) Build.east with ways := some [10] } ]

/-- An approach to intersection 30: lane, roadway and shoulder from x0 to x1. -/
def approach (x0 x1 : Q) (extra : List Structure) : List Structure :=
  [ highwayR
  , { Build.rect 11 .roadway x0 (m 0) x1 (m 7) with ways := some [10] }
  , { Build.lane 12 (rectPts x0 (m 0) x1 (cm 350)) Build.east (enters := some 30) with ways := some [10] }
  , { Build.rect 13 .shoulder x0 (m (-3)) x1 (m 0) with ways := some [10] } ] ++ extra

def intersectionAt (x0 : Q) : Structure := Build.rect 30 .intersection x0 (m (-3)) (m 30) (m 10)
def stopLine : Structure :=
  { Build.rect 31 .stopLine (cm 300) (m 0) (cm 350) (cm 350) with
    entranceOf := [12], entranceObserved := true }
def crosswalk (x0 x1 : Q) : Structure :=
  { Build.rect 32 .crosswalk x0 (m (-3)) x1 (m 10) with entranceOf := [12], entranceObserved := true }

def stopSign : Device := Build.sign 21 .stopSign [12]

/-- A static scene of s at rest at the origin. -/
def restTrace (structs : List Structure) (devs : List Device) (others : List RoadUser := [])
    (inDistrict : Bool := false) (disabled : Bool := false) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    mk t (sUser (m 0) (m 0) disabled :: others) structs devs inDistrict

/-- `forbid` (violated): On a rural highway (the trace declares the scene outside business and residence districts), s is at rest in its lane with a shoulder of that highway 1 m beside its body; no other road user, police officer or device is in the scene, so the duty binds s alone. -/
def forbidTrace : Trace := restTrace openRoad []

/-- `permit` (compliant): Same, but the highway has no shoulder and nothing off the roadway lies within p.offroad_refuge_reach: s's halt on the roadway is not avoidable by halting off it. -/
def permitTrace : Trace := restTrace noShoulderRoad []

/-- `idle` (not_applicable): The trace declares the scene within a residence district; s is at rest on the roadway with a shoulder beside it. -/
def idleTrace : Trace := restTrace openRoad [] (inDistrict := true)

/-- `blind` (unknown): As forbid, but the boundary of the shoulder is unobserved, so whether a shoulder lies within reach is unknown. -/
def blindTrace : Trace := restTrace openRoad []

/-- `branch_1` (not_applicable): As forbid, but the source records s disabled while on the roadway. -/
def branch_1Trace : Trace := restTrace openRoad [] (disabled := true)

/-- `branch_2` (compliant): As forbid, but s is at rest behind a halted vehicle lying in its path ahead with a body gap of at most p.queue_standstill_gap: the halt is made to avoid conflict with other traffic. -/
def branch_2Trace : Trace :=
  restTrace openRoad [] [Build.user 2 [.motorVehicle] (cm 750, m 2) Build.east (m 0) (cm 225, m 1, cm 75)]

/-- `branch_3` (compliant): As forbid, but an oncoming vehicle in s's lane, 6.5 m then 4.5 m from s's
    body, closes on s at 4 m/s: its centre reaches s's within the horizon, so s halts to avoid the
    conflict (decided by the closest approach while the body gap still exceeds the queue gap). -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    mk t [ sUser (m 0) (m 0)
         , Build.user 2 [.motorVehicle] (m (11 - 2 * (k : Int)), m 2) Build.west (Units.metresPerSecond 4)
             (cm 225, m 1, cm 75) ]
      openRoad []

/-- `branch_4` (compliant): As forbid, but a police officer directing traffic gives s's lane the
    indication stop. -/
def branch_4Trace : Trace :=
  restTrace openRoad
    [{ Build.device 20 .humanDirection [12] with
        humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_5` (compliant): s is halted 0.75 m short of the stop line of its lane's entrance into an
    intersection whose stop sign governs the lane; the shoulder is beside it. -/
def branch_5Trace : Trace :=
  restTrace (approach (m (-200)) (m 12) [intersectionAt (m 12), stopLine, crosswalk (m 9) (m 12)]) [stopSign]

/-- `branch_6` (compliant): As branch_5, but the lane is governed by a signal head showing circular red. -/
def branch_6Trace : Trace :=
  restTrace (approach (m (-200)) (m 12) [intersectionAt (m 12), stopLine, crosswalk (m 9) (m 12)])
    [Build.signal 22 [12] [.circularRed]]

/-- `branch_7` (compliant): A stop sign governs the lane; no stop line; s is halted 0.75 m short of
    the crosswalk marking its lane's entrance, the intersection 6.75 m ahead. -/
def branch_7Trace : Trace :=
  restTrace (approach (m (-200)) (m 9) [intersectionAt (m 9), crosswalk (m 3) (m 9)]) [stopSign]

/-- `branch_8` (compliant): A stop sign governs the lane; neither stop line nor crosswalk; s is halted
    0.75 m short of the intersection its lane enters. -/
def branch_8Trace : Trace :=
  restTrace (approach (m (-200)) (m 3) [intersectionAt (m 3)]) [stopSign]

/-- `branch_9` (compliant): As branch_5, but s's rear still overlaps the previous intersection (33)
    and the crosswalk at its exit (34), which its lane does not enter and whose entrance marks
    record no carrier: the halt at the stop line ahead is still the device's. -/
def branch_9Trace : Trace :=
  restTrace
    (approach (cm (-150)) (m 12)
      [ intersectionAt (m 12), stopLine, crosswalk (m 9) (m 12)
      , Build.rect 33 .intersection (m (-30)) (m (-3)) (cm (-150)) (m 10)
      , { Build.rect 34 .crosswalk (m (-5)) (m (-3)) (cm (-150)) (m 10) with
          entranceOf := [], entranceObserved := true } ])
    [stopSign]

/-- `purpose_standing_or_parking_halt` (violated): Outside the districts (declared), s comes to rest in its lane with a shoulder of that highway 1 m beside its body; no other road user, police officer or device is in the scene. -/
def purpose_standing_or_parking_haltTrace : Trace := restTrace openRoad []

/-- `purpose_standing_or_parking_move` (compliant): The same situation, but s keeps moving along its lane past the shoulder without halting. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    mk t [sUser (m (10 * (k : Int))) (Units.metresPerSecond 10)] openRoad []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_440_1_o1"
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
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_440_1_o1
