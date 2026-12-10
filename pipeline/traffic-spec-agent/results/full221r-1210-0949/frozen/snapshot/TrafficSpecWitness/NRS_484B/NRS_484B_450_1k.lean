/-
  Witnesses for NRS_484B_450_1k.

  Geometry (every figure is the witness's own and appears nowhere in the rule): a highway (10)
  x ∈ [-100, 100], y ∈ [-12, 8]; eastbound lanes L1 (11) y ∈ [0, 3.5] and L2 (12) y ∈ [3.5, 7].
  s (track 1) is a car (half-extents 2.25 × 0.9 × 0.75 m) heading east in L1 with its reference
  point at y = 1.75, so its left side runs at y = 2.65. The excavation (20) lies on the highway in
  L2, x ∈ [-3, 3], y ∈ [3.65, 5]: 1 m of clear width beside s (the run's free passage width is 3 m).
  `idle` puts the excavation at y ∈ [-10, -7.15] across the way: 8 m clear. `branch_1` puts s at
  x = 43, 37.75 m beyond the excavation along L1. Exception branches add a queued car (2 m gap), a
  car closing from behind at 4 m/s (closest approach within 3 s), a flagger or a police officer
  directing stop on L1, or a stop sign / red signal on L1 entering an intersection (30) with a stop
  line (31) or crosswalk (32) 3.75 m ahead of s's front, or the intersection itself 3.75 m ahead.
  `branch_9` replaces the lanes by a directed roadway (13) with no lane regions.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1k
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1k

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- A car heading east. -/
def car (track : TrackId) (x y : Q) (speed : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, y) Build.east speed carExtent

def rectPts (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def highway : Structure := Build.rect 10 .highway (m (-100)) (m (-12)) (m 100) (m 8)

/-- Lane L1, ending at `xEnd`, entering intersection `enters` where given. -/
def laneL1 (xEnd : Q) (enters : Option RegionId := none) : Structure :=
  { Build.lane 11 (rectPts (m (-100)) (m 0) xEnd (cm 350)) Build.east (enters := enters) with
    ways := some [10] }

def laneL2 (xEnd : Q) : Structure :=
  { Build.lane 12 (rectPts (m (-100)) (cm 350) xEnd (m 7)) Build.east with ways := some [10] }

/-- The excavation in L2, 1 m clear of s's side. -/
def excavationNear : Structure :=
  { Build.rect 20 .obstruction (m (-3)) (cm 365) (m 3) (m 5) with
    obstructionKind := some .excavation, ways := some [10] }

/-- The excavation across the way, 8 m clear of s's side. -/
def excavationFar : Structure :=
  { Build.rect 20 .obstruction (m (-3)) (m (-10)) (m 3) (cm (-715)) with
    obstructionKind := some .excavation, ways := some [10] }

def baseStructures : List Structure :=
  [highway, laneL1 (m 100), laneL2 (m 100), excavationNear]

/-- s at rest abreast the excavation, alone, with the given structures and devices. -/
def standingTrace (structures : List Structure) (devices : List Device := [])
    (others : Nat → List RoadUser := fun _ => []) (dt : Q := Units.seconds 1) : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1) (car 1 (m 0) (cm 175) (m 0) :: others k) structures devices

/-- A small rule the requiredBy of s6 ranges over in every witness: a flagger directing stop on a
    travel region the road user occupies requires it to halt. -/
def flaggerStop : Rule :=
  { id := "W_flagger_stop"
    laws := []
    binders := [{ name := "s", cls := .tt }]
    applicability :=
      .existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_human_direction_role" [.var "d", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                    (.atom "rel_occupies" [.var "s", .var "r"] [])))))
    obligation := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance")
    cases :=
      [ { name := "flagger_stop", kind := .requires .halt
          shown := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance") } ] }

/-- `forbid` (violated): s, a car, stands in its lane abreast an excavation on the same highway, 1 m of clear width between its side and the excavation; no other road user is in the scene and no device or officer directs it: the duty binds s alone and it is violated. -/
def forbidTrace : Trace := standingTrace baseStructures

/-- `permit` (compliant): s drives past the excavation at 5 m/s with the same 1 m clearance: not at rest. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (Q.add (m (-5)) (Q.mul (m 5) (Q.ofInt k))) (cm 175) (Units.metresPerSecond 5) ]
      baseStructures []

/-- `idle` (not_applicable): s stands opposite the excavation across a wide highway, 8 m of clear width between them: the halt would not obstruct traffic. -/
def idleTrace : Trace :=
  standingTrace [highway, laneL1 (m 100), laneL2 (m 100), excavationFar]

/-- `blind` (unknown): As in forbid, but the source records no outline for the excavation: whether s is abreast it and the width left are unknown. -/
def blindTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_halt` (violated): The forbid situation: s comes to rest abreast the excavation, leaving too narrow a passage, and stays there, no exception holding: it stands at the place, violated. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same situation with s creeping forward past the excavation, faster than the halt tolerance: it neither stops, stands nor parks there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (Q.add (m (-1)) (Q.ofInt k)) (cm 175) (Units.metresPerSecond 1) ]
      baseStructures []

/-- `branch_1` (not_applicable): s stands 40 m beyond the excavation along its lane: not alongside or opposite it. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ car 1 (m 43) (cm 175) (m 0) ] baseStructures []

/-- `branch_2` (compliant): As in forbid, with s halted 2 m behind a halted car directly in its path ahead, held in the queue at the works: halted to avoid conflict with other traffic. -/
def branch_2Trace : Trace :=
  standingTrace baseStructures [] (fun _ => [car 2 (cm 650) (cm 175) (m 0)])

/-- `branch_3` (compliant): s stands abreast the excavation while a car closes on it from behind at 4 m/s, centres meeting within 3 s: halted to avoid conflict with other traffic. -/
def branch_3Trace : Trace :=
  standingTrace baseStructures []
    (fun k => [car 2 (Q.add (m (-11)) (Q.mul (m 2) (Q.ofInt k))) (cm 175) (Units.metresPerSecond 4)])
    (Units.milliseconds 500)

/-- A human directing stop on L1, of a role. -/
def director (role : HumanRole) : Device :=
  { Build.device 50 .humanDirection [11] with humanRole := some role, humanIndication := some .stop }

/-- `branch_4` (compliant): a flagger at the works directs s to stop on L1: a halt the library requires (in compliance with law). -/
def branch_4Trace : Trace := standingTrace baseStructures [director .flagger]

/-- `branch_5` (compliant): a police officer directs s to stop on L1: in compliance with the officer's directions. -/
def branch_5Trace : Trace := standingTrace baseStructures [director .policeOfficer]

def intersectionAt (x0 : Q) : Structure :=
  { Build.rect 30 .intersection x0 (m (-12)) (Q.add x0 (m 12)) (m 8) with ways := some [10] }

/-- `branch_6` (compliant): a stop sign governs L1, which enters an intersection 9.75 m ahead; s halts 3.75 m before the stop line marking L1's entrance. -/
def branch_6Trace : Trace :=
  standingTrace
    [ highway, laneL1 (m 12) (some 30), laneL2 (m 12), excavationNear, intersectionAt (m 12)
    , { Build.rect 31 .stopLine (m 6) (m 0) (cm 630) (cm 350) with
          entranceOf := [11], entranceObserved := true, ways := some [10] } ]
    [ Build.sign 51 .stopSign [11] ]

/-- `branch_7` (compliant): a signal head showing circular red governs L1, which enters an intersection 7.75 m ahead; s halts 3.75 m before the crosswalk marking L1's entrance. -/
def branch_7Trace : Trace :=
  standingTrace
    [ highway, laneL1 (m 6) (some 30), laneL2 (m 6), excavationNear, intersectionAt (m 10)
    , { Build.rect 32 .crosswalk (m 6) (m (-12)) (m 10) (m 8) with
          entranceOf := [11], entranceObserved := true, ways := some [10] } ]
    [ Build.signal 52 [11] [.circularRed] ]

/-- `branch_8` (compliant): a stop sign governs L1, which enters an intersection whose edge lies 3.75 m ahead of s; no line or crosswalk is marked. -/
def branch_8Trace : Trace :=
  standingTrace
    [ highway, laneL1 (m 6) (some 30), laneL2 (m 6), excavationNear, intersectionAt (m 6) ]
    [ Build.sign 51 .stopSign [11] ]

/-- `branch_9` (violated): no lane regions; s stands on a directed roadway abreast the excavation, 1 m clear: violated. -/
def branch_9Trace : Trace :=
  standingTrace
    [ highway
    , { Build.rect 13 .roadway (m (-100)) (m 0) (m 100) (m 7) with
          lane := some { direction := some Build.east }, ways := some [10] }
    , excavationNear ]

/-- `branch_10` (not_applicable): s stands in L1 astride a bicycle path (14) crossing the road
    northward, 2.75 m short of an excavation lying in L1 ahead (x ∈ [5, 8], y ∈ [1, 2.5]): along
    the lane it occupies s is not abreast the excavation; the crossing path, a carrier of another
    direction, is not read where s occupies a lane. -/
def branch_10Trace : Trace :=
  standingTrace
    [ highway, laneL1 (m 100), laneL2 (m 100)
    , { Build.rect 14 .bicycleLaneOrPath (m (-1)) (m (-12)) (m 1) (m 8) with
          lane := some { direction := some Build.north }, ways := some [10] }
    , { Build.rect 20 .obstruction (m 5) (m 1) (m 8) (cm 250) with
          obstructionKind := some .excavation, ways := some [10] } ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1k"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [flaggerStop] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_450_1k
