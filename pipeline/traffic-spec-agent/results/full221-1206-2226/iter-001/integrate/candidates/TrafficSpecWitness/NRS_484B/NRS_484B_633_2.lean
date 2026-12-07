/-
  Witnesses for NRS_484B_633_2.

  Geometry (the witness's own figures, nowhere in the rule): a highway region 100 spans
  x ∈ [-100, 100], y ∈ [-20, 20]; a bridge (elevated structure 101) spans x ∈ [-50, 50],
  y ∈ [-10, 10] and lies on highway 100 (`ways`); an eastbound lane 102 spans x ∈ [-100, 100],
  y ∈ [0, 4]. Speed limit sign 200 governs lane 102, kind structure_maximum, 25 mph. A car (track 1,
  half-extent 2 × 1 × 1 m) drives east at y = 2 over the bridge (x = -20, 0, 20 at 0, 1, 2 s), at
  45 mph (forbid) or 15 mph (permit). Branches: a speed limit beacon 201 governing the lane that is
  dark; the bridge recorded on no highway; the car on the governed lane short of the bridge; a
  bicycle in place of the car.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_633_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_633_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 100 .highway (m (-100)) (m (-20)) (m 100) (m 20)
def bridge : Structure :=
  { Build.rect 101 .elevatedStructure (m (-50)) (m (-10)) (m 50) (m 10) with ways := some [100] }
def bridgeNoWay : Structure :=
  { Build.rect 101 .elevatedStructure (m (-50)) (m (-10)) (m 50) (m 10) with ways := some [] }
def lane : Structure := Build.rect 102 .lane (m (-100)) (m 0) (m 100) (m 4)

def structureSign : Device := Build.speedLimit 200 [102] (Units.mph 25) .structureMaximum
def ordinarySign : Device := Build.speedLimit 200 [102] (Units.mph 25) .maximum
def darkBeacon : Device := { Build.device 201 .speedLimitBeacon [102] with flashing := some false }

def car (x : Int) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, m 2) Build.east speed (m 2, m 1, m 1)

def bike (x : Int) (speed : Q) : RoadUser :=
  Build.user 1 [.bicycle] (m x, m 2) Build.east speed (m 1, cm 30, m 1)

def crossing (mk : Int → Q → RoadUser) (x0 : Int) (speed : Q) (structures : List Structure)
    (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ mk (x0 + 20 * (k : Int)) speed ]
      structures
      devices

/-- `forbid` (violated): A car crosses a bridge lying on a highway; a structure_maximum speed limit sign governs the lane on the bridge; the car's speed exceeds the sign's value. -/
def forbidTrace : Trace :=
  crossing car (-20) (Units.mph 45) [highway, bridge, lane] [structureSign]

/-- `permit` (compliant): The same car crosses the bridge below the posted structure maximum. -/
def permitTrace : Trace :=
  crossing car (-20) (Units.mph 15) [highway, bridge, lane] [structureSign]

/-- `idle` (not_applicable): A car crosses a bridge on which no structure_maximum sign governs any lane. -/
def idleTrace : Trace :=
  crossing car (-20) (Units.mph 45) [highway, bridge, lane] [ordinarySign]

/-- `blind` (unknown): As in forbid, but the car's speed is not observed. -/
def blindTrace : Trace :=
  crossing car (-20) (Units.mph 45) [highway, bridge, lane] [structureSign]

/-- `branch_1` (not_applicable): as forbid, but a speed limit beacon governing the lane is dark:
    the structure limit is not in effect. -/
def branch1Trace : Trace :=
  crossing car (-20) (Units.mph 45) [highway, bridge, lane] [structureSign, darkBeacon]

/-- `branch_2` (not_applicable): as forbid, but the bridge is recorded as lying on no highway. -/
def branch2Trace : Trace :=
  crossing car (-20) (Units.mph 45) [highway, bridgeNoWay, lane] [structureSign]

/-- `branch_3` (not_applicable): as forbid, but the car is on the governed lane short of the bridge. -/
def branch3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (-90 + 2 * (k : Int)) (Units.mph 45) ]
      [highway, bridge, lane]
      [structureSign]

/-- `branch_4` (not_applicable): as forbid, but the road user is a bicycle, no vehicle of the aggregate. -/
def branch4Trace : Trace :=
  crossing bike (-20) (Units.mph 45) [highway, bridge, lane] [structureSign]

def laneB : Structure := Build.rect 103 .lane (m (-100)) (m (-4)) (m 100) (m 0)
def signA : Device := Build.speedLimit 200 [102] (Units.mph 50) .structureMaximum
def signB : Device := Build.speedLimit 202 [103] (Units.mph 25) .structureMaximum
def beaconB (on : Bool) : Device := { Build.device 201 .speedLimitBeacon [103] with flashing := some on }

/-- The car straddling lanes 102 and 103 (centred on their shared edge) at 35 mph. -/
def straddle (on : Bool) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (-20 + 20 * (k : Int)), m 0) Build.east (Units.mph 35)
          (m 2, m 1, m 1) ]
      [highway, bridge, lane, laneB]
      [signA, signB, beaconB on]

/-- `branch_5` (compliant): the car straddles lane 102 (structure maximum 50 mph, no beacon) and
    lane 103 (structure maximum 25 mph, its beacon dark) at 35 mph: only the 50 mph limit is in effect. -/
def branch5Trace : Trace := straddle false

/-- `branch_6` (violated): as branch_5, but lane 103's beacon is flashing: its 25 mph limit is in
    effect and the car exceeds it. -/
def branch6Trace : Trace := straddle true

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_633_2"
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
  , witness "branch_1" branch1Trace .notApplicable
  , witness "branch_2" branch2Trace .notApplicable
  , witness "branch_3" branch3Trace .notApplicable
  , witness "branch_4" branch4Trace .notApplicable
  , witness "branch_5" branch5Trace .compliant
  , witness "branch_6" branch6Trace .violated ]

end TrafficSpecWitness.NRS_484B_633_2
