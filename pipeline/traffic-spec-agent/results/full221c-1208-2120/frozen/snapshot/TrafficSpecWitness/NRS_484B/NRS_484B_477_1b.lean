/-
  Witnesses for NRS_484B_477_1b.

  Geometry (every figure here is the witness's own and appears nowhere in the rule):
  - s (track 1), a motor vehicle, half-extents 2.25 m × 0.90 m × 0.75 m, reference point at the
    origin, heading east; its body spans x ∈ [-2.25, 2.25], y ∈ [-0.90, 0.90].
  - The alley (region 10) runs east–west between two road edges (regions 11 left, 12 right), thin
    strips 0.10 m wide. In the base scene each edge lies 1.0 m from s's body (y = ±1.90), so the
    width left on either side is 1.0 m, well below 10 feet (3.048 m).
  - Wide variants put one edge 0.3 m from s's body and the other 4.0 m (beyond 10 feet).
  - Another road user (track 2) has the same half-extents.
  - A lane 13 coincides with the alley where a device must govern the travel region s occupies;
    where s halts at a stop line, lane 13 enters intersection 14 (x ∈ [8, 20]) through stop
    line 15 (x ∈ [5.0, 5.3], 2.75 m ahead of s's front).
  - Three observations 1 s apart.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_477_1b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_477_1b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def halfCar : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- s at `x` on the alley's axis, heading east at `speed`. -/
def sAt (x : Q) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, Q.zero) Build.east speed halfCar

/-- Another motor vehicle at `(x, y)`, heading east at `speed`. -/
def other (x y : Q) (speed : Q) : RoadUser :=
  Build.user 2 [.motorVehicle] (x, y) Build.east speed halfCar

def asmWith (ordinance business : Bool) : List (AsmId × Bool) :=
  [("asm.local_ordinance_on_alley_halting", ordinance), ("asm.in_business_district", business)]

def asmFalse : List (AsmId × Bool) := asmWith false false

/-- A way of kind `k` (region 10) between a left edge `l` m and a right edge `r` m (in cm) from
    s's body side, running from x = -30 m to x = `xEnd`. -/
def way (k : StructureKind) (l r : Int) (xEnd : Q) : List Structure :=
  let yl := cm (90 + l)
  let yr := cm (-(90 + r))
  [ Build.rect 10 k (m (-30)) yr xEnd yl
  , Build.rect 11 .roadEdge (m (-30)) yl xEnd (Q.add yl (cm 10))
  , Build.rect 12 .roadEdge (m (-30)) (Q.sub yr (cm 10)) xEnd yr ]

/-- The base alley: edges 1.0 m from s's body on each side. -/
def alley : List Structure := way .alley 100 100 (m 30)

/-- A lane coinciding with the base alley. -/
def laneOnAlley : Structure :=
  Build.lane 13 [(m (-30), cm (-190)), (m 30, cm (-190)), (m 30, cm 190), (m (-30), cm 190)] Build.east

/-- The approach: alley and lane 13 end at x = 8 m, where lane 13 enters intersection 14; stop
    line 15 marks the entrance. -/
def approach : List Structure :=
  way .alley 100 100 (m 8) ++
  [ Build.lane 13 [(m (-30), cm (-190)), (m 8, cm (-190)), (m 8, cm 190), (m (-30), cm 190)] Build.east
      (enters := some 14)
  , Build.rect 14 .intersection (m 8) (m (-10)) (m 20) (m 10)
  , { Build.rect 15 .stopLine (m 5) (cm (-190)) (cm 530) (cm 190) with
        entranceOf := [13], entranceObserved := true } ]

/-- A scene of three observations, s's position and speed given per observation. -/
def sceneTrace (users : Nat → List RoadUser) (structures : List Structure) (devices : List Device)
    (asms : List (AsmId × Bool) := asmFalse) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (users k) structures devices (assumptions := asms)

def halted : Nat → List RoadUser := fun _ => [sAt Q.zero Q.zero]
def driving : Nat → List RoadUser := fun k => [sAt (m (3 * (k : Int))) (Units.metresPerSecond 3)]

/-- `forbid` (violated): s, a vehicle, is at rest with its doors closed, its footprint overlapping an alley; the trace declares asm.local_ordinance_on_alley_halting and asm.in_business_district false; road edges lie 1.0 m from its body on its left and 1.0 m on its right; no other road user is in the scene. -/
def forbidTrace : Trace := sceneTrace halted alley []

/-- `permit` (compliant): As forbid (road edges 1.0 m from s's body on each side, so less than 10 feet is left), but s drives along the alley at 3 m/s: it neither stops, stands nor parks there. -/
def permitTrace : Trace := sceneTrace driving alley []

/-- `idle` (not_applicable): s is at rest on a roadway whose footprint overlaps no alley, road edges 1.0 m on either side; assumptions declared false. -/
def idleTrace : Trace := sceneTrace halted (way .roadway 100 100 (m 30)) []

/-- `blind` (unknown): As forbid, but the road edges' geometry is not observed, so the width left beside s cannot be measured. -/
def blindTrace : Trace := sceneTrace halted alley []

/-- `purpose_standing_or_parking_halt` (violated): s, a vehicle, is at rest with its doors closed in an alley, the trace declaring asm.local_ordinance_on_alley_halting and asm.in_business_district false, road edges 1.0 m from its body on each side, no other road user in the scene. -/
def purpose_standing_or_parking_haltTrace : Trace := sceneTrace halted alley []

/-- `purpose_standing_or_parking_move` (compliant): As purpose_standing_or_parking_halt, but s drives along the alley at 3 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace := sceneTrace driving alley []

/-- `branch_1` (violated): s is at rest 0.3 m from the left road edge and 4.0 m from the right one, and another vehicle (a member of traffic) is at rest abreast of s on its right with a lateral gap of 2.0 m between the bodies, so neither side leaves 10 feet; assumptions declared false. -/
def branch_1Trace : Trace :=
  sceneTrace (fun _ => [sAt Q.zero Q.zero, other Q.zero (cm (-380)) Q.zero])
    (way .alley 30 400 (m 30)) []

/-- `branch_2` (not_applicable): As forbid, but the trace declares asm.in_business_district true: the alley is not an 'other' alley. -/
def branch_2Trace : Trace := sceneTrace halted alley [] (asmWith false true)

/-- `branch_3` (compliant): As forbid, but a police officer (dev.human_direction role police_officer, indication stop) governs the travel region s overlaps: the halt is in compliance with the officer's directions. -/
def branch_3Trace : Trace :=
  sceneTrace halted (alley ++ [laneOnAlley])
    [{ Build.device 20 .humanDirection [13] with
        humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_4` (not_applicable): As forbid, but s is at rest 0.3 m from the left road edge and 4.0 m from the right one (more than 10 feet); no other road user is in the scene: the halt leaves at least 10 feet of the alley's width available, so the condition of the prohibition does not hold. -/
def branch_4Trace : Trace := sceneTrace halted (way .alley 30 400 (m 30)) []

/-- `branch_5` (compliant): As forbid, but another vehicle is at rest 2.0 m ahead of s in its path: s is held in place to avoid conflict with other traffic. -/
def branch_5Trace : Trace :=
  sceneTrace (fun _ => [sAt Q.zero Q.zero, other (cm 650) Q.zero Q.zero]) alley []

/-- `branch_6` (compliant): s at rest, left edge 0.3 m and right edge 2.5 m from its body; another
    vehicle comes up from behind at 4 m/s, 2.0 m to the right of s's centre line, its centre
    passing s's within the conflict horizon at 2.0 m: s halts to avoid conflict with it. -/
def branch_6Trace : Trace :=
  sceneTrace (fun k => [sAt Q.zero Q.zero, other (m (-10 + 4 * (k : Int))) (m (-2)) (Units.metresPerSecond 4)])
    (way .alley 30 250 (m 30)) []

/-- `branch_7` (compliant): s at rest in the alley on lane 13, 2.75 m short of the stop line that
    marks the lane's entrance into intersection 14; a stop sign governs lane 13. -/
def branch_7Trace : Trace :=
  sceneTrace halted approach [Build.sign 21 .stopSign [13]]

/-- `branch_8` (compliant): as branch_7, but a traffic signal showing circular red governs lane 13
    and there is no stop sign. -/
def branch_8Trace : Trace :=
  sceneTrace halted approach [Build.signal 22 [13] [.circularRed]]

/-- `branch_9` (compliant): as forbid, with lane 13 on the alley governed by a railway gate that is
    down (its lights dark). -/
def branch_9Trace : Trace :=
  sceneTrace halted (alley ++ [laneOnAlley])
    [{ Build.device 23 .railwaySignalOrGate [13] with railLights := some .dark, gate := some .down }]

/-- `branch_10` (compliant): as branch_9, but the railway lights flash and the gate is up. -/
def branch_10Trace : Trace :=
  sceneTrace halted (alley ++ [laneOnAlley])
    [{ Build.device 23 .railwaySignalOrGate [13] with railLights := some .flashing, gate := some .up }]

/-- `branch_11` (violated): s at rest 4.0 m from the left road edge and 0.3 m from the right one;
    another vehicle at rest abreast of s on its left with a lateral gap of 2.0 m: neither side
    leaves 10 feet. -/
def branch_11Trace : Trace :=
  sceneTrace (fun _ => [sAt Q.zero Q.zero, other Q.zero (cm 380) Q.zero])
    (way .alley 400 30 (m 30)) []

/-- `branch_12` (not_applicable): as forbid, but the trace declares
    asm.local_ordinance_on_alley_halting true: a local ordinance provides otherwise. -/
def branch_12Trace : Trace := sceneTrace halted alley [] (asmWith true false)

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
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_477_1b
