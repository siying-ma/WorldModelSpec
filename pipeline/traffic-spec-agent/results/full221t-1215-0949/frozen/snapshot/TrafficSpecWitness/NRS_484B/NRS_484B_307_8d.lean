/-
  Witnesses for NRS_484B_307_8d.

  Geometry (x east, y north, metres): intersection 100 is the rectangle x ∈ [-3.5, 3.5],
  y ∈ [0, 7]. The subject's approach carrier 1 (a northbound lane, or in branch_4 a northbound
  bicycle lane over a slip lane 5 that enters no intersection) runs x ∈ [0, 3.5], y ∈ [-60, -2],
  entering 100; crosswalk 20 lies between it and the intersection (y ∈ [-2, 0]); stop line 30
  (y ∈ [-3.3, -3]) marks carrier 1. Cross approaches: eastbound lane 3 (x ≤ -5.5, y ∈ [0, 3.5]) with
  crosswalk 23 and stop line 33 marking it; westbound bicycle lane 6 (x ≥ 5.5, y ∈ [3.5, 5]) over a
  westbound slip lane 7 (y ∈ [4.5, 8]) that enters no intersection; north crosswalk 22
  (y ∈ [7, 9]) marks nothing. Heads: 200 governs 1, 203 governs 3, 206 governs 6.

  The subject (track 1, half-length 1 m, half-width 0.4 m, centre at x = 1.75) arrives at t = 0 s
  (y = -8, 3 m/s) and halts from t = 1 s at y = -4.45 (front 0.15 m short of the stop line, 1.45 m
  short of the crosswalk, 3.45 m short of the intersection). Heads 203/206 show circular_green at
  t = 2, 3, 6, 7, 10, 11 s (rises at 2, 6, 10 s) and from 12.05 s on; head 200 shows circular_red
  alone throughout (circular_green in `idle`). From 12.05 s the scenes are 50 ms apart: the subject
  drives off at 2 m/s, its body leaves carrier 1 and touches the intersection between 13.75 s
  (y = -1.05) and 13.80 s (y = -0.95: the entry), then goes on at 4 m/s straight through (or, in
  branch_3, yaws at -90 deg/s for 1 s, a right turn of 90 degrees, and leaves eastward).

  Other road users (track 2, phase 2 only), each in conflict with the subject at the entry:
  1 a pedestrian on crosswalk 22 walking east at 1.5 m/s (closest approach ≈ 0 m after 2.24 s);
  2 a car on green lane 3 at 15 m/s (closest approach 0 m after 0.675 s), halting just after;
  3 a car inside the intersection at 3 m/s east (closest approach 0.23 m after 1.02 s), halting;
  4 a bicycle on green bicycle lane 6 (and slip lane 7) westbound at 6 m/s (closest approach
    0.87 m after 1.12 s), halting.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_8d
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_8d

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mm (n : Int) : Q := Units.millimetres n
def um (n : Int) : Q := Units.micrometres n

-- Binders ↦ tracks: s ↦ 1

def sx : Q := mm 1750

def withYaw (u : RoadUser) (yaw : Q) : RoadUser :=
  Build.withKin u fun k => { k with yawRate := some yaw }

def subj (cls : RoadUserClass) (pos hd : Vec) (v yaw : Q) : RoadUser :=
  withYaw (Build.user 1 [cls] pos hd v (m 1, cm 40, cm 70)) yaw

/-- The subject's approach carrier: a lane, or a bicycle lane recorded as a directed approach. -/
def carrier (bike : Bool) : Structure :=
  if bike then
    { Build.rect 1 .bicycleLaneOrPath (m 0) (m (-60)) (cm 350) (m (-2)) with
      lane := some { direction := some Build.north, entersIntersection := some 100 } }
  else
    Build.lane 1 [(m 0, m (-60)), (cm 350, m (-60)), (cm 350, m (-2)), (m 0, m (-2))] Build.north
      (enters := some 100)

def structs (bike stopLine crosswalk : Bool) : List Structure :=
  [ Build.rect 100 .intersection (cm (-350)) (m 0) (cm 350) (m 7)
  , carrier bike
  , Build.lane 3 [(m (-60), m 0), (cm (-550), m 0), (cm (-550), cm 350), (m (-60), cm 350)] Build.east
      (enters := some 100)
  , { Build.rect 6 .bicycleLaneOrPath (cm 550) (cm 350) (m 60) (m 5) with
      lane := some { direction := some Build.west, entersIntersection := some 100 } }
  , Build.lane 7 [(cm 550, cm 450), (m 60, cm 450), (m 60, m 8), (cm 550, m 8)] Build.west
      (entersNone := true)
  , { Build.rect 20 .crosswalk (cm (-350)) (m (-2)) (cm 350) (m 0) with
      entranceOf := (if crosswalk then [1] else []), entranceObserved := true }
  , { Build.rect 22 .crosswalk (cm (-350)) (m 7) (cm 350) (m 9) with entranceObserved := true }
  , { Build.rect 23 .crosswalk (cm (-550)) (m 0) (cm (-350)) (m 7) with
      entranceOf := [3], entranceObserved := true }
  , { Build.rect 33 .stopLine (cm (-680)) (m 0) (cm (-650)) (cm 350) with
      entranceOf := [3], entranceObserved := true } ]
  ++ (if stopLine then
        [{ Build.rect 30 .stopLine (m 0) (cm (-330)) (cm 350) (m (-3)) with
           entranceOf := [1], entranceObserved := true }]
      else [])
  ++ (if bike then
        [Build.lane 5 [(m 2, m (-60)), (cm 550, m (-60)), (cm 550, m (-2)), (m 2, m (-2))] Build.north
           (entersNone := true)]
      else [])

def devs (ownRed cross : Bool) : List Device :=
  [ Build.signal 200 [1] [if ownRed then .circularRed else .circularGreen]
  , Build.signal 203 [3] [if cross then .circularGreen else .circularRed]
  , Build.signal 206 [6] [if cross then .circularGreen else .circularRed] ]

/-- The subject in the 50 ms phase, scene `k` (the entry at k = 35). -/
def subjPhase2 (cls : RoadUserClass) (turn : Bool) (k : Nat) : RoadUser :=
  let d : Int := (k : Int) - 35
  if d < 0 then subj cls (sx, mm (-4450 + 100 * (k : Int))) Build.north (Units.metresPerSecond 2) Q.zero
  else if !turn then subj cls (sx, mm (-950 + 200 * d)) Build.north (Units.metresPerSecond 4) Q.zero
  else if d ≤ 20 then
    subj cls (um (1750000 + 7500 * d * d), um (-950000 + 7500 * (40 * d - d * d)))
      (Q.ofInt d, Q.ofInt (20 - d)) (Units.metresPerSecond 4)
      (if d = 0 then Q.zero else Units.degrees (-90))
  else subj cls (mm (4750 + 200 * (d - 20)), mm 2050) Build.east (Units.metresPerSecond 4) Q.zero

/-- The other road user of the 50 ms phase, scene `k`. -/
def otherUser (who : Nat) (k : Nat) : List RoadUser :=
  let d : Int := (k : Int) - 35
  match who with
  | 1 => [withYaw (Build.user 2 [.pedestrian] (mm (-1610 + 75 * d), m 8) Build.east
            (Units.micrometresPerSecond 1500000) (cm 30, cm 30, cm 90)) Q.zero]
  | 2 => [withYaw (Build.user 2 [.motorVehicle] (mm (if d ≤ 0 then -8375 + 750 * d else -8375), mm 1750)
            Build.east (if d ≤ 0 then Units.metresPerSecond 15 else Q.zero) (cm 230, cm 90, cm 80)) Q.zero]
  | 3 => [withYaw (Build.user 2 [.motorVehicle] (mm (if d ≤ 0 then -1500 + 150 * d else -1500), m 3)
            Build.east (if d ≤ 0 then Units.metresPerSecond 3 else Q.zero) (cm 230, cm 90, cm 80)) Q.zero]
  | 4 => [withYaw (Build.user 2 [.bicycle] (mm (if d ≤ 0 then 8000 - 300 * d else 8000), mm 4250)
            Build.west (if d ≤ 0 then Units.metresPerSecond 6 else Q.zero) (m 1, cm 30, cm 90)) Q.zero]
  | _ => []

/-- The trace: a 1 s phase (arrival, halt, three cross-green cycles), then a 50 ms phase (drive-off,
    entry at 13.80 s, passage). -/
def mkTrace (cls : RoadUserClass) (bike stopLine crosswalk ownRed turn asm : Bool) (who : Nat) : Trace :=
  let ss := structs bike stopLine crosswalk
  let asms : List (AsmId × Bool) := if asm then [("asm.no_turn_prohibiting_device", true)] else []
  let p1 := Build.trace 13 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [if k = 0 then subj cls (sx, m (-8)) Build.north (Units.metresPerSecond 3) Q.zero
       else subj cls (sx, mm (-4450)) Build.north Q.zero Q.zero]
      ss (devs ownRed ([2, 3, 6, 7, 10, 11].contains k)) (assumptions := asms)
  let p2 := Build.trace 82 12050 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1) (subjPhase2 cls turn k :: otherUser who k) ss (devs ownRed true)
      (assumptions := asms)
  p1 ++ p2

/-- `permit` (compliant): A motorcycle s halts at the stop line of its lane under a steady red; the heads of the cross approaches turn green, then red, more times than the count the literal gives while s's head stays red; with no pedestrian or cross traffic near, s proceeds straight through x. -/
def permitTrace : Trace := mkTrace .motorcycle false true true true false false 0

/-- `idle` (not_applicable): Same intersection; s's head shows circular_green and s proceeds straight through x. -/
def idleTrace : Trace := mkTrace .motorcycle false true true false false false 0

/-- `blind` (unknown): As permit, but the signal heads at x are unobserved. -/
def blindTrace : Trace := mkTrace .motorcycle false true true true false false 0

/-- branch_1 (compliant): a moped; no stop line marks its lane, the crosswalk does: it halts 1.45 m short of the crosswalk. -/
def branch1Trace : Trace := mkTrace .moped false false true true false false 0
/-- branch_2 (compliant): an electric scooter; neither a stop line nor a crosswalk marks its lane: it halts 3.45 m short of the intersection. -/
def branch2Trace : Trace := mkTrace .electricScooter false false false true false false 0
/-- branch_3 (compliant): a trimobile turns right through x (90 degrees); no other device prohibits the turn (assumption declared). -/
def branch3Trace : Trace := mkTrace .trimobile false true true true true true 0
/-- branch_4 (compliant): a bicycle on a bicycle-lane approach that also overlaps a slip lane entering no intersection. -/
def branch4Trace : Trace := mkTrace .bicycle true true true true false false 0
/-- branch_5 (not_applicable): a pedestrian on the far crosswalk is in conflict with s from its entry: s does not yield. -/
def branch5Trace : Trace := mkTrace .motorcycle false true true true false false 1
/-- branch_6 (not_applicable): a car on the green cross lane is in conflict with s at its entry. -/
def branch6Trace : Trace := mkTrace .motorcycle false true true true false false 2
/-- branch_7 (not_applicable): a car already in the intersection while the cross approach is green is in conflict with s at its entry. -/
def branch7Trace : Trace := mkTrace .motorcycle false true true true false false 3
/-- branch_8 (not_applicable): a bicycle on the green cross bicycle lane (over a slip lane entering no intersection) is in conflict with s at its entry. -/
def branch8Trace : Trace := mkTrace .motorcycle false true true true false false 4

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_8d"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"]
  , witness "branch_1" branch1Trace .compliant
  , witness "branch_2" branch2Trace .compliant
  , witness "branch_3" branch3Trace .compliant
  , witness "branch_4" branch4Trace .compliant
  , witness "branch_5" branch5Trace .notApplicable
  , witness "branch_6" branch6Trace .notApplicable
  , witness "branch_7" branch7Trace .notApplicable
  , witness "branch_8" branch8Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_8d
