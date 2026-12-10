/-
  Witnesses for NRS_484B_627_2.

  Geometry (the witness's own figures): an eastbound roadway (region 20) x ∈ [-100, 10],
  y ∈ [0, 7]; its eastbound lane 21, y ∈ [0, 3.5], direction east, an approach into the
  intersection 30 (x ∈ [10, 30], y ∈ [-10, 17]). In the device-stop branches a stop line 31
  (x ∈ [8, 8.5]) marks the entrance of lane 21. A parking lot (parking space 60) lies at
  y ∈ [-45, -35], off any roadway.
  Cars: half-length 2.25 m, half-width 0.9 m; the truck: half-length 4 m, half-width 1.25 m.
  Instants every 0.5 s, three of them. The subject car (track 1) sits at y = 1.75 heading east.
  - forbid / blind: car 1 at rest at x = -20; follower (track 2) at 2 m/s, centre 10.5 m behind
    at first (surface gap 6, 5, 4 m against the bound 2·2 + 4 = 8 m); its closest approach to
    car 1 lies 5.25 s, 4.75 s, 4.25 s ahead (beyond the 3 s horizon).
  - permit: car 1 moves at 5 m/s, the follower as in forbid.
  - branch_4: follower at 10 m/s, gaps 16, 11, 6 m (bound 24 m), closest approach 0 m within
    2.05 s or less: a serious conflict.
  - purpose pair: follower at 1 m/s, gaps 3, 2.5, 2 m (bound 6 m); car 1 at rest, or at 5 m/s.
  The set member is a small rule requiring a vehicle to halt where a flagger's stop direction
  governs a travel region it overlaps.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_627_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_627_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def car : List RoadUserClass := [.motorVehicle]
def halfCar : Q × Q × Q := (cm 225, cm 90, cm 75)
def halfTruck : Q × Q × Q := (m 4, cm 125, cm 175)
def laneY : Q := cm 175

def dtStep : Q := Units.milliseconds 500

/-- Position along x at instant k for a body starting at x0 moving east at v. -/
def posAt (x0 v : Q) (k : Nat) : Q := Q.add x0 (Q.mul (Q.mul v dtStep) (Q.ofInt (Int.ofNat k)))

def roadway : Structure := Build.rect 20 .roadway (m (-100)) (m 0) (m 10) (m 7)
def lane : Structure :=
  Build.lane 21 [(m (-100), m 0), (m 10, m 0), (m 10, cm 350), (m (-100), cm 350)] Build.east
    (enters := some 30)
def intersection : Structure := Build.rect 30 .intersection (m 10) (m (-10)) (m 30) (m 17)
def stopLine : Structure :=
  { Build.rect 31 .stopLine (m 8) (m 0) (cm 850) (cm 350) with
      entranceOf := [21], entranceObserved := true, markedBy := some .pavement }
def parkingLot : Structure := Build.rect 60 .parkingSpace (m (-60)) (m (-45)) (m 20) (m (-35))

def roadMap : List Structure := [roadway, lane, intersection]
def roadMapWithLine : List Structure := [roadway, lane, intersection, stopLine]

/-- The subject car at x, speed v (rest where v = 0), on the lane line. -/
def subjectAt (x v : Q) : RoadUser := Build.user 1 car (x, laneY) Build.east v halfCar
/-- A follower car behind, starting at x0 and moving east at v. -/
def follower (x0 v : Q) (k : Nat) : RoadUser :=
  Build.user 2 car (posAt x0 v k, laneY) Build.east v halfCar

/-- A halted car at x with a follower at 2 m/s whose centre is 10.5 m behind at first. -/
def haltedWithFollower (x : Q) (structs : List Structure) (devs : List Device) : Trace :=
  Build.trace 3 0 dtStep fun k t =>
    Build.scene t (some 1)
      [ subjectAt x Q.zero, follower (Q.sub x (cm 1050)) (Units.metresPerSecond 2) k ]
      structs devs

/-- `forbid` (violated): A car halts in a lane of a roadway with free road ahead, no device or officer directing it, while a car behind it in the same lane approaches and reaches it within the following headway. -/
def forbidTrace : Trace := haltedWithFollower (m (-20)) roadMap []

/-- `permit` (compliant): The same car keeps moving along the roadway with the follower behind it. -/
def permitTrace : Trace :=
  Build.trace 3 0 dtStep fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 car (posAt (m (-20)) (Units.metresPerSecond 5) k, laneY) Build.east
          (Units.metresPerSecond 5) halfCar
      , follower (cm (-3050)) (Units.metresPerSecond 2) k ]
      roadMap []

/-- `idle` (not_applicable): A car halts in a parking lot off any roadway, a car behind it. -/
def idleTrace : Trace :=
  Build.trace 3 0 dtStep fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 car (m (-20), m (-40)) Build.east Q.zero halfCar
      , Build.user 2 car (posAt (cm (-3050)) (Units.metresPerSecond 2) k, m (-40)) Build.east
          (Units.metresPerSecond 2) halfCar ]
      (roadMap ++ [parkingLot]) []

/-- `blind` (unknown): As in forbid, but the halted car's speed is not observed. -/
def blindTrace : Trace := haltedWithFollower (m (-20)) roadMap []

/-- `branch_1` (compliant): As in forbid, but a police officer whose direction governs the car's lane shows stop. -/
def branch_1Trace : Trace :=
  haltedWithFollower (m (-20)) roadMap
    [ { Build.device 44 .humanDirection [21] with
          humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_2` (compliant): As in forbid, but a stopped truck lies in the car's path ahead at queue spacing. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 dtStep fun k t =>
    Build.scene t (some 1)
      [ subjectAt (m (-20)) Q.zero
      , follower (cm (-3050)) (Units.metresPerSecond 2) k
      -- truck rear 2 m ahead of the car's front: centre at -20 + 2.25 + 2 + 4
      , Build.user 3 [.truck] (cm (-1175), laneY) Build.east Q.zero halfTruck ]
      roadMap []

/-- `branch_3` (compliant): The car halts on the roadway with no road user anywhere behind it. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 dtStep fun _k t =>
    Build.scene t (some 1) [ subjectAt (m (-20)) Q.zero ] roadMap []

/-- `branch_4` (compliant): As in forbid, but the follower closes at 10 m/s: without the stop being held
    the two would be in a serious conflict, so the halt is necessary for safe operation. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 dtStep fun k t =>
    Build.scene t (some 1)
      [ subjectAt (m (-20)) Q.zero, follower (cm (-4050)) (Units.metresPerSecond 10) k ]
      roadMap []

/-- `branch_5` (compliant): The car halts at the stop line of its lane, which a stop sign governs, a follower behind it. -/
def branch_5Trace : Trace :=
  haltedWithFollower (m 4) roadMapWithLine [ Build.sign 40 .stopSign [21] ]

/-- `branch_6` (compliant): The car halts at the stop line of its lane, whose signal head shows circular red, a follower behind it. -/
def branch_6Trace : Trace :=
  haltedWithFollower (m 4) roadMapWithLine [ Build.signal 41 [21] [.circularRed] ]

/-- `branch_7` (compliant): As in forbid, but a railway signal governing the lane flashes its lights, the gate up. -/
def branch_7Trace : Trace :=
  haltedWithFollower (m (-20)) roadMap
    [ { Build.device 50 .railwaySignalOrGate [21] with railLights := some .flashing, gate := some .up } ]

/-- `branch_8` (compliant): As in forbid, but a railway gate governing the lane is down, its lights dark. -/
def branch_8Trace : Trace :=
  haltedWithFollower (m (-20)) roadMap
    [ { Build.device 50 .railwaySignalOrGate [21] with railLights := some .dark, gate := some .down } ]

/-- `branch_9` (compliant): As in forbid, but a flagger whose direction governs the lane shows stop: another rule requires the halt. -/
def branch_9Trace : Trace :=
  haltedWithFollower (m (-20)) roadMap
    [ { Build.device 45 .humanDirection [21] with
          humanRole := some .flagger, humanIndication := some .stop } ]

/-- The purpose pair: the follower at 1 m/s, centre 7.5 m behind car 1's starting point. -/
def purposeTrace (v : Q) : Trace :=
  Build.trace 3 0 dtStep fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 car (posAt (m (-20)) v k, laneY) Build.east v halfCar
      , follower (cm (-2750)) (Units.metresPerSecond 1) k ]
      roadMap []

/-- `purpose_standing_or_parking_halt` (violated): A car comes to rest and stays standing in a lane of a roadway with free road ahead, no device or officer directing it, while a car behind it in the same lane is held at standstill spacing behind it. -/
def purpose_standing_or_parking_haltTrace : Trace := purposeTrace Q.zero

/-- `purpose_standing_or_parking_move` (compliant): In the same situation, the car keeps driving along the lane instead of coming to rest, the car behind following it. -/
def purpose_standing_or_parking_moveTrace : Trace := purposeTrace (Units.metresPerSecond 5)

/-- The set member: a vehicle on a roadway must halt where a flagger's stop direction governs a
    travel region it overlaps. -/
def flaggerStop : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "flagger"] [])
      (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
            (.atom "rel_occupies" [.var "v", .var "r"] [])))))

def vAtRest : Formula :=
  .cmp (.measure "kin_speed" [.var "v"]) .le (.param "p.halt_speed_tolerance")

def flaggerMember : Rule :=
  { id := "SET_FLAGGER_STOP"
    laws := []
    binders := [ { name := "v", cls := .atom "ru_aggregate" [.var "v", .lit "DEF-NRS-484A-320::vehicle"] [] } ]
    applicability := .existsRegion (.lit "roadway") "w" (.atom "rel_occupies" [.var "v", .var "w"] [])
    obligation := .implies flaggerStop vAtRest
    cases := [ { name := "flagger_stop", kind := .requires .halt, shown := vAtRest, when := flaggerStop } ] }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_627_2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [flaggerMember] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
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

end TrafficSpecWitness.NRS_484B_627_2
