/-
  Witnesses for NRS_484B_477_1b.

  Geometry (every figure here is the witness's own and appears nowhere in the rule): an alley runs
  east–west along the x axis; s (track 1) is a car with half-extents 2.5 m × 1 m × 0.75 m at the
  origin heading east, its body covering y ∈ [-1, 1]. Road edges are thin strips (0.2 m) along the
  alley on either side; their distance from s's body sets each side's room. 10 ft is 3.048 m:
  narrow sides leave 1.0 m or 0.3 m, wide ones 4.0 m. Another road user (track 2) is a car of the
  same size. Scenes are 1 s apart, three instants (two, 0.5 s apart, in the conflict branch).
  Region ids: 100 alley, 101 left edge, 102 right edge, 103 roadway, 104 lane, 105 intersection,
  106 stop line.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_477_1b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_477_1b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def half : Q × Q × Q := (cm 250, m 1, cm 75)

/-- A car with its doors closed. -/
def car (track : TrackId) (classes : List RoadUserClass) (x y : Q) (h : Vec) (v : Q) : RoadUser :=
  Build.withSignals (Build.user track classes (x, y) h v half) fun g => { g with doorsOpen := some [] }

/-- s at rest at the origin, or driving east at 3 m/s (at 3k m at instant k). -/
def sAtRest : RoadUser := car 1 [.motorVehicle] (m 0) (m 0) Build.east (m 0)
def sMoving (k : Nat) : RoadUser :=
  car 1 [.motorVehicle] (m (3 * Int.ofNat k)) (m 0) Build.east (Units.metresPerSecond 3)

def asms (business : Bool) : List (AsmId × Bool) :=
  [("asm.local_ordinance_on_alley_halting", false), ("asm.in_business_district", business)]

/-- An alley strip between `yLo` and `yHi`, with road edges 0.2 m wide just outside it. -/
def alleyWith (x1 yLo yHi : Q) : List Structure :=
  [ Build.rect 100 .alley (m (-50)) yLo x1 yHi
  , Build.rect 101 .roadEdge (m (-50)) yHi x1 (Q.add yHi (cm 20))
  , Build.rect 102 .roadEdge (m (-50)) (Q.sub yLo (cm 20)) x1 yLo ]

/-- forbid geometry: edges 1.0 m from s's body on each side. -/
def narrowAlley : List Structure := alleyWith (m 50) (m (-2)) (m 2)
/-- permit geometry: left edge 0.3 m, right edge 4.0 m from s's body. -/
def leftNarrowAlley : List Structure := alleyWith (m 50) (m (-5)) (cm 130)
/-- mirror: left edge 4.0 m, right edge 0.3 m from s's body. -/
def rightNarrowAlley : List Structure := alleyWith (m 50) (cm (-130)) (m 5)

/-- A roadway over the narrow alley: a travel region s occupies. -/
def roadway : Structure := Build.rect 103 .roadway (m (-50)) (m (-2)) (m 50) (m 2)

def sceneOf (t : Timestamp) (users : List RoadUser) (sts : List Structure) (devs : List Device)
    (business : Bool := false) : Scene :=
  Build.scene t (some 1) users sts devs (assumptions := asms business)

def still (users : List RoadUser) (sts : List Structure) (devs : List Device := [])
    (business : Bool := false) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneOf t users sts devs business

/-- `forbid` (violated): s, a vehicle, is at rest with its doors closed, its footprint overlapping an alley; the trace declares asm.local_ordinance_on_alley_halting and asm.in_business_district false; road edges lie 1.0 m from its body on its left and 1.0 m on its right; no other road user is in the scene. -/
def forbidTrace : Trace := still [sAtRest] narrowAlley

/-- `permit` (compliant): As forbid, but s is at rest 0.3 m from the left road edge and 4.0 m from the right one (more than 10 feet); no other road user is in the scene. -/
def permitTrace : Trace := still [sAtRest] leftNarrowAlley

/-- `idle` (not_applicable): s is at rest on a roadway whose footprint overlaps no alley, road edges 1.0 m on either side; assumptions declared false. -/
def idleTrace : Trace :=
  still [sAtRest]
    [ roadway
    , Build.rect 101 .roadEdge (m (-50)) (m 2) (m 50) (cm 220)
    , Build.rect 102 .roadEdge (m (-50)) (cm (-220)) (m 50) (m (-2)) ]

/-- `blind` (unknown): As forbid, but the road edges' geometry is not observed, so the width left beside s cannot be measured. -/
def blindTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_halt` (violated): s, a vehicle, is at rest with its doors closed in an alley, the trace declaring asm.local_ordinance_on_alley_halting and asm.in_business_district false, road edges 1.0 m from its body on each side, no other road user in the scene. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): As purpose_standing_or_parking_halt, but s drives along the alley at 3 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneOf t [sMoving k] narrowAlley []

/-- `branch_1` (violated): As permit, but another vehicle (a member of traffic) is at rest abreast of s on its right with a lateral gap of 2.0 m between the bodies, so neither side leaves 10 feet. -/
def branch_1Trace : Trace :=
  still [sAtRest, car 2 [.motorVehicle] (m 0) (m (-4)) Build.east (m 0)] leftNarrowAlley

/-- `branch_2` (not_applicable): As forbid, but the trace declares asm.in_business_district true: the alley is not an 'other' alley. -/
def branch_2Trace : Trace := still [sAtRest] narrowAlley (business := true)

/-- `branch_3` (compliant): As forbid, but a police officer (dev.human_direction role police_officer, indication stop) governs the travel region s overlaps: the halt is in compliance with the officer's directions. -/
def branch_3Trace : Trace :=
  still [sAtRest] (narrowAlley ++ [roadway])
    [ { Build.device 1 .humanDirection [103] with
          humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_4` (compliant): As forbid, but s moves along the alley at 3 m/s. -/
def branch_4Trace : Trace := purpose_standing_or_parking_moveTrace

/-- `branch_5` (compliant): As forbid, but another vehicle is at rest 2.0 m ahead of s in its path: s is held in a queue. -/
def branch_5Trace : Trace :=
  still [sAtRest, car 2 [.motorVehicle] (m 7) (m 0) Build.east (m 0)] narrowAlley

/-- `branch_6` (compliant): As forbid, but another vehicle drives north at 3 m/s towards s's side, its centre reaching s's within 2 s: s halts to avoid the conflict. -/
def branch_6Trace : Trace :=
  Build.trace 2 0 (Units.milliseconds 500) fun k t =>
    sceneOf t
      [ sAtRest
      , car 2 [.motorVehicle] (m 0) (Q.add (m (-6)) (Q.mul (cm 150) (Q.ofInt (Int.ofNat k))))
          Build.north (Units.metresPerSecond 3) ]
      narrowAlley []

/-- The approach geometry: the alley and its lane end at x = 4 m where an intersection begins; a
    stop line 0.5 m ahead of s's front marks the lane's entrance. -/
def approach : List Structure :=
  alleyWith (m 4) (m (-2)) (m 2) ++
  [ Build.lane 104 [(m (-50), m (-2)), (m 4, m (-2)), (m 4, m 2), (m (-50), m 2)] Build.east
      (enters := some 105)
  , Build.rect 105 .intersection (m 4) (m (-10)) (m 20) (m 10)
  , { Build.rect 106 .stopLine (m 3) (m (-2)) (cm 330) (m 2) with
        entranceOf := [104], entranceObserved := true } ]

/-- `branch_7` (compliant): As forbid, but s is at rest at the stop line of its lane's approach into an intersection, the lane governed by a stop sign. -/
def branch_7Trace : Trace :=
  still [sAtRest] approach [Build.sign 2 .stopSign [104]]

/-- `branch_8` (compliant): As branch_7, but the lane is governed by a traffic signal showing circular red. -/
def branch_8Trace : Trace :=
  still [sAtRest] approach [Build.signal 3 [104] [.circularRed]]

/-- `branch_9` (compliant): As forbid, but a railway signal with flashing lights (gate up) governs the roadway s overlaps. -/
def branch_9Trace : Trace :=
  still [sAtRest] (narrowAlley ++ [roadway])
    [ { Build.device 4 .railwaySignalOrGate [103] with railLights := some .flashing, gate := some .up } ]

/-- `branch_10` (compliant): As branch_9, but the railway lights are dark and the gate is down. -/
def branch_10Trace : Trace :=
  still [sAtRest] (narrowAlley ++ [roadway])
    [ { Build.device 4 .railwaySignalOrGate [103] with railLights := some .dark, gate := some .down } ]

/-- `branch_11` (not_applicable): mirror of permit: s at rest 4.0 m from the left road edge and 0.3 m from the right one. -/
def branch_11Trace : Trace := still [sAtRest] rightNarrowAlley

/-- `branch_12` (violated): As branch_11, but another vehicle is at rest abreast of s on its left with a lateral gap of 2.0 m. -/
def branch_12Trace : Trace :=
  still [sAtRest, car 2 [.motorVehicle] (m 0) (m 4) Build.east (m 0)] rightNarrowAlley

/-- `branch_13` (not_applicable): As branch_1, but the other vehicle drives east at 3 m/s: a member of traffic in motion does not narrow the width. -/
def branch_13Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ sAtRest
      , car 2 [.motorVehicle] (m (3 * Int.ofNat k)) (m (-4)) Build.east (Units.metresPerSecond 3) ]
      leftNarrowAlley []

/-- `branch_14` (not_applicable): As branch_1, but the body at rest on s's right carries no class of traffic. -/
def branch_14Trace : Trace :=
  still [sAtRest, car 2 [] (m 0) (m (-4)) Build.east (m 0)] leftNarrowAlley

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
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .notApplicable
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .notApplicable
  , witness "branch_14" branch_14Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_477_1b
