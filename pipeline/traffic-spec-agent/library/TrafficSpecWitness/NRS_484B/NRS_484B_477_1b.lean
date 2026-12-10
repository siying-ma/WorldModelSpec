/-
  Witnesses for NRS_484B_477_1b.

  Geometry (world frame, +x east, +y north). The alley (region 10) runs east-west from x = -50 m to
  x = 50 m; a 20 cm road-edge strip lies beyond each side (11 on the north, i.e. s's left; 12 on the
  south, s's right). The narrow alley spans y = -2.5 m … 2.5 m. s (track 1) is a motor vehicle,
  5 m long and 2 m wide (half-extents 2.5 m × 1 m × 0.75 m), heading east at (0, 0): its body sides
  lie 1.5 m from each edge, below 10 ft (3.048 m). The wide alley of `idle` reaches y = 6 m on the
  left (5 m clear). `branch_1`/`branch_8` widen one side to 10 m and put a halted car (track 2)
  abreast at y = ±4 m: a 2 m lateral gap.
  Halt-exception branches: a car 2 m ahead in s's path (queue), a car 12 m behind closing at 5 m/s
  (closest approach within the horizon), and a junction where a lane (20) coincident with the alley
  enters an intersection (30): police direction, a stop sign with a stop line (40) 2.5 m ahead, a red
  signal with a crosswalk (41) 2.5 m ahead, and a stop sign with the intersection 3.5 m ahead.
  Every scene declares asm.in_business_district and asm.local_alley_ordinance false; 3 instants, 1 s
  apart. Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_477_1b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_477_1b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The declarations every scene makes. -/
def decl : List (AsmId × Bool) :=
  [("asm.in_business_district", false), ("asm.local_alley_ordinance", false)]

/-- A car heading east. -/
def car (track : TrackId) (x y : Q) (speed : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, y) Build.east speed (cm 250, m 1, cm 75)

/-- An alley between y = lo and y = hi, a road-edge strip beyond each side. -/
def alleyWith (lo hi : Q) : List Structure :=
  [ Build.rect 10 .alley (m (-50)) lo (m 50) hi
  , Build.rect 11 .roadEdge (m (-50)) hi (m 50) (Q.add hi (cm 20))
  , Build.rect 12 .roadEdge (m (-50)) (Q.sub lo (cm 20)) (m 50) lo ]

def narrowAlley : List Structure := alleyWith (cm (-250)) (cm 250)

def sAtRest : RoadUser := car 1 Q.zero Q.zero Q.zero

def alleyScene (t : Timestamp) (users : List RoadUser) (structs : List Structure)
    (devs : List Device := []) : Scene :=
  Build.scene t (some 1) users structs devs (assumptions := decl)

def static (users : List RoadUser) (structs : List Structure) (devs : List Device := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => alleyScene t users structs devs

/-- A lane coincident with the alley, entering intersection 30 where `enters`. -/
def laneC (enters : Option RegionId) : Structure :=
  Build.lane 20 [(m (-50), cm (-250)), (m 10, cm (-250)), (m 10, cm 250), (m (-50), cm 250)]
    Build.east (enters := enters)

def intersectionFrom (x0 : Q) : Structure := Build.rect 30 .intersection x0 (m (-10)) (m 30) (m 10)

/-- `forbid` (violated): The trace declares asm.in_business_district false and asm.local_alley_ordinance false; s at rest in an alley whose road edges on both sides lie closer to s's body than the stated width; no other road user, no device. -/
def forbidTrace : Trace := static [sAtRest] narrowAlley

/-- `permit` (compliant): The same narrow alley and declarations; s moving above p.halt_speed_tolerance. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    alleyScene t [car 1 (m (5 * (Int.ofNat k) - 5)) Q.zero (Units.metresPerSecond 5)] narrowAlley

/-- `idle` (not_applicable): The same declarations; s at rest in an alley whose road edge on its left lies farther from its body than the stated width, with no road user abreast. -/
def idleTrace : Trace := static [sAtRest] (alleyWith (cm (-250)) (m 6))

/-- `blind` (unknown): As forbid, but the road edges' boundaries are not observed. -/
def blindTrace : Trace := static [sAtRest] narrowAlley

/-- `branch_1` (violated): The same declarations; the alley's edge on s's left lies far from it, but another vehicle at rest abreast of s on its left leaves a lateral gap below the stated width, and the right edge lies near; s at rest. -/
def branch_1Trace : Trace :=
  static [sAtRest, car 2 Q.zero (m 4) Q.zero] (alleyWith (cm (-250)) (m 10))

/-- `purpose_standing_or_parking_halt` (violated): The trace declares asm.in_business_district false and asm.local_alley_ordinance false; s at rest in an alley whose road edges on both sides lie closer to s's body than the stated width; no other road user, no device. -/
def purpose_standing_or_parking_haltTrace : Trace := static [sAtRest] narrowAlley

/-- `purpose_standing_or_parking_move` (compliant): The same alley and declarations; s drives through above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    alleyScene t [car 1 (m (5 * (Int.ofNat k) - 5)) Q.zero (Units.metresPerSecond 5)] narrowAlley

/-- `branch_2` (compliant): forbid's alley; s halted 2 m behind a halted car in its path ahead (queue). -/
def branch_2Trace : Trace := static [sAtRest, car 2 (m 7) Q.zero Q.zero] narrowAlley

/-- `branch_3` (compliant): forbid's alley; a car 12 m behind closes on s at 5 m/s (conflict within the horizon). -/
def branch_3Trace : Trace :=
  static [sAtRest, car 2 (m (-12)) Q.zero (Units.metresPerSecond 5)] narrowAlley

/-- `branch_4` (compliant): forbid's alley over a lane s occupies; a police officer directs stop for that lane. -/
def branch_4Trace : Trace :=
  static [sAtRest] (narrowAlley ++ [laneC none])
    [{ Build.device 50 .humanDirection [20] with
        humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_5` (compliant): the lane enters an intersection 7.5 m ahead; a stop sign governs it and s halted 2.5 m short of the stop line marking its entrance. -/
def branch_5Trace : Trace :=
  static [sAtRest]
    (narrowAlley ++
      [ laneC (some 30), intersectionFrom (m 10)
      , { Build.rect 40 .stopLine (m 5) (cm (-250)) (cm 530) (cm 250) with
            entranceOf := [20], entranceObserved := true } ])
    [Build.sign 50 .stopSign [20]]

/-- `branch_6` (compliant): as branch_5 with a circular-red signal and a crosswalk 2.5 m ahead marking the entrance. -/
def branch_6Trace : Trace :=
  static [sAtRest]
    (narrowAlley ++
      [ laneC (some 30), intersectionFrom (m 10)
      , { Build.rect 41 .crosswalk (m 5) (cm (-250)) (m 8) (cm 250) with
            entranceOf := [20], entranceObserved := true } ])
    [Build.signal 50 [20] [.circularRed]]

/-- `branch_7` (compliant): a stop sign governs the lane; no mark, the intersection 3.5 m ahead of s's body. -/
def branch_7Trace : Trace :=
  static [sAtRest] (narrowAlley ++ [laneC (some 30), intersectionFrom (m 6)])
    [Build.sign 50 .stopSign [20]]

/-- `branch_8` (violated): mirror of branch_1: the right edge far, a halted car abreast on s's right 2 m away, the left edge near. -/
def branch_8Trace : Trace :=
  static [sAtRest, car 2 Q.zero (m (-4)) Q.zero] (alleyWith (m (-10)) (cm 250))

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_477_1b"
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
  , witness "branch_1" branch_1Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .violated ]

end TrafficSpecWitness.NRS_484B_477_1b
