/-
  Witnesses for NRS_484B_440_1_o1.

  Geometry (world frame, +x east, +y north; metres):
  - highway 10: x 0..140, y -12..12.
  - roadway 11: x 0..100, y -4..4, on highway 10.
  - shoulder 12 (paved): x 0..100, y -7..-4, on highway 10, south of the eastbound half.
  - s (track 1): a motor vehicle, half-extents 2.5 × 1 × 0.75, heading east at y = -2, so its body
    spans y -3..-1: 1 m from the shoulder (refuge reach 3.5 m), on the roadway and the highway.
  - The device scenes add lane 13 (x 0..100, y -4..0, eastbound, entering intersection 14),
    intersection 14 (x 100..115, y -10..10), stop line 15 (x 98..98.5) or crosswalk 16 (x 98..100),
    each recorded as marking lane 13; s halts at x = 95 (front at 97.5).
  - Three observations one second apart; no lookback.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_440_1_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_440_1_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asmDistrict : String := "asm.in_business_or_residence_district"

def highway : Structure := Build.rect 10 .highway (m 0) (m (-12)) (m 140) (m 12)
def roadway : Structure := { Build.rect 11 .roadway (m 0) (m (-4)) (m 100) (m 4) with ways := some [10] }
def shoulder : Structure :=
  { Build.rect 12 .shoulder (m 0) (m (-7)) (m 100) (m (-4)) with ways := some [10], paved := some true }
def rural : List Structure := [highway, roadway, shoulder]

def lane13 : Structure :=
  { Build.lane 13 [(m 0, m (-4)), (m 100, m (-4)), (m 100, m 0), (m 0, m 0)] Build.east (enters := some 14)
    with ways := some [10] }
def junction : Structure := { Build.rect 14 .intersection (m 100) (m (-10)) (m 115) (m 10) with ways := some [10] }
def stopLine : Structure :=
  { Build.rect 15 .stopLine (m 98) (m (-4)) (cm 9850) (m 0) with
    entranceOf := [13], entranceObserved := true, ways := some [10] }
def crosswalk : Structure :=
  { Build.rect 16 .crosswalk (m 98) (m (-8)) (m 100) (m 8) with
    entranceOf := [13], entranceObserved := true, marked := some true, ways := some [10] }
def approach : List Structure := rural ++ [lane13, junction]

/-- The subject vehicle at `x` (y = -2), heading east at `speed`. -/
def vehicleS (x : Q) (speed : Q) (disabled : Option Bool := some false) : RoadUser :=
  { Build.user 1 [.motorVehicle] (x, m (-2)) Build.east speed (cm 250, m 1, cm 75) with disabled := disabled }

def sceneAt (t : Timestamp) (users : List RoadUser) (structures : List Structure)
    (devices : List Device) (inDistrict : Bool := false) : Scene :=
  Build.scene t (some 1) users structures devices (assumptions := [(asmDistrict, inDistrict)])

/-- s at rest at x = 50 on the rural roadway, not disabled, outside any district. -/
def haltedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneAt t [vehicleS (m 50) Q.zero] rural []

/-- `forbid` (violated): Outside any district (assumption declared false), s is at rest on the roadway of a rural highway with a paved shoulder of the same highway beside it within the refuge reach; s is not disabled; no other road user and no directing device is in the scene. -/
def forbidTrace : Trace := haltedTrace

/-- `permit` (compliant): Same scene; s drives along the roadway without halting. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneAt t [vehicleS (m (20 + 15 * (k : Int))) (Units.metresPerSecond 15)] rural []

/-- `idle` (not_applicable): Same scene with the assumption that the scene lies in a business or residence district declared true. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneAt t [vehicleS (m 50) Q.zero] rural [] (inDistrict := true)

/-- `blind` (unknown): s is at rest on the roadway with a shoulder at hand, and whether it is disabled is not recorded. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneAt t [vehicleS (m 50) Q.zero (disabled := none)] rural []

/-- `branch_1` (compliant): s is at rest on the roadway behind another vehicle at rest in its path ahead within the standstill gap (halt to avoid conflict). The other vehicle's rear is 2 m ahead of s's front. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneAt t
      [ vehicleS (m 50) Q.zero
      , Build.user 2 [.motorVehicle] (m 57, m (-2)) Build.east Q.zero (cm 250, m 1, cm 75) ]
      rural []

/-- `branch_2` (not_applicable): s is at rest on the roadway and recorded disabled. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneAt t [vehicleS (m 50) Q.zero (disabled := some true)] rural []

/-- `branch_3` (compliant): s at rest; a pedestrian crosses northward 2 m ahead of s's centre at
    1.5 m/s, its centre reaching 2 m of s's within the conflict horizon, never in s's path at the
    first two observations (halt to avoid conflict, approach limb). -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneAt t
      [ vehicleS (m 50) Q.zero
      , Build.user 2 [.pedestrian] (m 52, cm (-600 + 150 * (k : Int))) Build.north (Units.ratio 3 2)
          (cm 30, cm 30, cm 90) ]
      rural []

/-- `branch_4` (compliant): s at rest; a police officer directs stop for the roadway s occupies. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneAt t [vehicleS (m 50) Q.zero] rural
      [ { Build.device 30 .humanDirection [11] with
          humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_5` (compliant): s at rest 0.5 m short of the stop line of its lane, governed by a stop sign. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneAt t [vehicleS (m 95) Q.zero] (approach ++ [stopLine])
      [ Build.sign 31 .stopSign [13] ]

/-- `branch_6` (compliant): s at rest 0.5 m short of the crosswalk marking its lane, the lane's signal showing circular red. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneAt t [vehicleS (m 95) Q.zero] (approach ++ [crosswalk])
      [ Build.signal 32 [13] [.circularRed] ]

/-- The westbound approach on the far side of the junction, with its own stop line and crosswalk:
    neither marks lane 13. -/
def westLane : Structure :=
  { Build.lane 19 [(m 115, m 0), (m 140, m 0), (m 140, m 4), (m 115, m 4)] Build.west (enters := some 14)
    with ways := some [10] }
def westStopLine : Structure :=
  { Build.rect 17 .stopLine (m 115) (m 0) (cm 11550) (m 4) with
    entranceOf := [19], entranceObserved := true, ways := some [10] }
def westCrosswalk : Structure :=
  { Build.rect 18 .crosswalk (m 116) (m (-8)) (m 118) (m 8) with
    entranceOf := [19], entranceObserved := true, marked := some true, ways := some [10] }

/-- `branch_7` (compliant): s at rest 2.5 m short of the intersection, no stop line or crosswalk recorded as marking its lane (those of the far approach mark only that approach), a railway signal with flashing lights, gate up, governing its lane. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneAt t [vehicleS (m 95) Q.zero] (approach ++ [westLane, westStopLine, westCrosswalk])
      [ { Build.device 33 .railwaySignalOrGate [13] with railLights := some .flashing, gate := some .up } ]

/-- `branch_9` (violated): s at rest 0.5 m short of a stop line in lane 13, which enters the
    intersection; the roadway beneath is recorded as an approach segment too, and only the roadway
    carries a stop sign and the line. The lane decides: no device governs it, so the halt is not excepted. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneAt t [vehicleS (m 95) Q.zero]
      [ highway
      , { roadway with lane := some { entersIntersection := some 14 } }
      , shoulder, lane13, junction
      , { stopLine with entranceOf := [11] } ]
      [ Build.sign 31 .stopSign [11] ]

/-- `branch_8` (compliant): as branch_7, the railway lights dark and the gate down. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneAt t [vehicleS (m 95) Q.zero] approach
      [ { Build.device 33 .railwaySignalOrGate [13] with railLights := some .dark, gate := some .down } ]

/-- `purpose_standing_or_parking_halt` (violated): The forbid scene: s at rest on the roadway with a shoulder at hand, outside any district, not disabled. -/
def purpose_standing_or_parking_haltTrace : Trace := haltedTrace

/-- `purpose_standing_or_parking_move` (compliant): The same situation with s moving along the roadway at an urban speed. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneAt t [vehicleS (m (40 + 11 * (k : Int))) (Units.metresPerSecond 11)] rural []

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
  , witness "blind" blindTrace (.unknown []) ["ru.disabled"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_440_1_o1
