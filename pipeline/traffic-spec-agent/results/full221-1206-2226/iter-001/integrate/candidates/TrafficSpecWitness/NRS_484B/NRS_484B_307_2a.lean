/-
  Witnesses for NRS_484B_307_2a.

  Geometry (metres, +x east, +y north), the same map in every scene:
  - intersection x (region 10): the square (-10,-10)–(10,10);
  - approach lane c (region 11): northbound, x ∈ [0,4], y ∈ [-60,-14], entering x;
  - crosswalk k (region 12): x ∈ [-10,10], y ∈ [-14,-10], marking the entrance of c;
  - approach lane c2 (region 13): southbound, x ∈ [-8,-4], y ∈ [10,60], entering x.
  Devices: head g (20) governing c, pedestrian head (21) directing the crossing of k, head g2 (22)
  governing c2. Bodies: the vehicle s (track 1) half 2.4 × 0.9 m; the other road user o (track 2),
  a pedestrian half 0.3 × 0.3 m or a vehicle half 2.4 × 0.9 m. Scenes every 0.5 s, three of them.

  forbid: s on c at y = -30, -27.5, -25 moving north at 10 m/s, no deceleration; o walks east at
  2 m/s in k from (-2,-12): their centres close to about 0.4 m some 1.8 s (then 1.3, 0.8 s) ahead,
  well inside the pedestrian horizon and below the pedestrian clearance.
  branch_1: s at rest at (2,-14.5) on c; o crosses k as in forbid, closest approach 2.5 m within 2 s.
  branch_2: as forbid, the pedestrian head shows dont_walk_steady while o is in k.
  branch_3: s enters x from c and turns left (heading west at (0,-4) at the last scene, 8 m/s);
  vehicle o, from c2 on its own green, is within x at (-6,2) moving south at 8 m/s: the centres
  meet 0.75 s ahead.
  The pedestrian-signal rule of `setMembers` is the device-instruction rule `lawful` ranges over.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_2a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_2a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 240, cm 90, cm 75)
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

def intersectionX : Structure := Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10)
def laneC : Structure :=
  Build.lane 11 [(m 0, m (-60)), (m 4, m (-60)), (m 4, m (-14)), (m 0, m (-14))] Build.north (enters := some 10)
def crosswalkK : Structure :=
  { Build.rect 12 .crosswalk (m (-10)) (m (-14)) (m 10) (m (-10)) with
      entranceOf := [11], entranceObserved := true }
def laneC2 : Structure :=
  Build.lane 13 [(m (-8), m 10), (m (-4), m 10), (m (-4), m 60), (m (-8), m 60)] Build.south (enters := some 10)

def structures : List Structure := [intersectionX, laneC, crosswalkK, laneC2]

def headG (shows : List SignalIndication) : Device := Build.signal 20 [11] shows
def pedHead (st : PedSignalState) : Device :=
  { Build.device 21 .pedestrianSignal [] with governsCrossing := some [12], pedState := some st }
def headG2 : Device := Build.signal 22 [13] [.circularGreen]

def devicesWith (shows : List SignalIndication) (st : PedSignalState) : List Device :=
  [headG shows, pedHead st, headG2]

def car (track : TrackId) (pos : Vec) (heading : Vec) (speed : Q) : RoadUser :=
  Build.withKin (Build.user track [.motorVehicle] pos heading speed carExtent)
    fun k => { k with accelLongitudinal := some Q.zero }

def walker (k : Nat) : RoadUser :=
  Build.user 2 [.pedestrian] (m (-2 + (k : Int)), m (-12)) Build.east (Units.metresPerSecond 2) pedExtent

/-- s on c, approaching x at 10 m/s with no deceleration. -/
def approaching (k : Nat) : RoadUser :=
  car 1 (m 2, Q.add (m (-30)) (Q.mul (Q.ofInt (k : Int)) (cm 500))) Build.north (Units.metresPerSecond 10)

def forbidScene (devices : List Device) (k : Nat) (t : Timestamp) : Scene :=
  Build.scene t (some 1) [approaching k, walker k] structures devices

/-- `forbid` (violated): head g governing approach lane c of intersection x shows circular_green alone; s (vehicle) on c moves toward x at urban speed with no deceleration; pedestrian o walks in crosswalk k that marks the entrance of an approach lane of x, under a pedestrian head showing walk, so o complies with the device-instruction rules engaged for it; s's closest approach to o falls within p.pedestrian_crossing_conflict_horizon to below p.pedestrian_crossing_conflict_clearance. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    forbidScene (devicesWith [.circularGreen] .walk) k t

/-- `permit` (compliant): head g governing approach lane c of intersection x shows circular_green alone; s enters x from c and passes through; no other road user is in the scene. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m 2, Q.add (m (-16)) (Q.mul (Q.ofInt (k : Int)) (cm 500))) Build.north (Units.metresPerSecond 10) ]
      structures (devicesWith [.circularGreen] .walk)

/-- `idle` (not_applicable): head g governing approach lane c shows circular_red; s on c moves toward x. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1) [approaching k] structures (devicesWith [.circularRed] .dontWalkSteady)

/-- `blind` (unknown): as in forbid, but which travel regions head g governs is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): as in forbid, but s is at rest on c, its speed below p.halt_speed_tolerance, while o crosses. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m 2, cm (-1450)) Build.north Q.zero, walker k ]
      structures (devicesWith [.circularGreen] .walk)

/-- `branch_2` (compliant): as in forbid, but o entered crosswalk k while its pedestrian head showed dont_walk_steady and stays in k, violating a device-instruction rule engaged for it: o is not lawfully within the crosswalk and s owes it no yield under this duty. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    forbidScene (devicesWith [.circularGreen] .dontWalkSteady) k t

/-- s's path in branch_3: on c, at the edge of x, then turning left within x. -/
def turningS : Nat → RoadUser
  | 0 => car 1 (m 2, m (-14)) Build.north (Units.metresPerSecond 8)
  | 1 => car 1 (m 2, m (-10)) Build.north (Units.metresPerSecond 8)
  | _ => car 1 (m 0, m (-4)) Build.west (Units.metresPerSecond 8)

/-- `branch_3` (violated): head g shows circular_green alone; s turns left within x, having entered x from c; vehicle o, which entered x from the opposite approach on its own circular green, is within x; s's closest approach to o falls within p.conflict_horizon to below p.conflict_clearance and s keeps its speed. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ turningS k
      , car 2 (m (-6), m (10 - 4 * (k : Int))) Build.south (Units.metresPerSecond 8) ]
      structures (devicesWith [.circularGreen] .walk)

/-- `purpose_device_instruction_on` (violated): as in forbid: head g showing circular_green alone governs s's approach lane and s moves into conflict with lawful pedestrian o in the adjacent crosswalk. -/
def purpose_device_instruction_onTrace : Trace := forbidTrace

/-- `purpose_device_instruction_off` (not_applicable): the same scenes as purpose_device_instruction_on with no traffic signal head in the scene. -/
def purpose_device_instruction_offTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t => forbidScene [] k t

/-- The device-instruction rule `lawful` ranges over in these witnesses: a pedestrian in a crosswalk
    whose crossing a pedestrian head directs is not there while the head shows dont_walk_steady. -/
def pedSignalRule : Rule :=
  let occ (r : String) : Formula := .atom "rel_occupies" [.var "p", .var r] []
  let directs : Formula := .atom "dev_governs_crossing" [.var "h", .var "q"] []
  { id := "witness_pedestrian_signal_dont_walk"
    laws := []
    binders := [ { name := "p", cls := .atom "ru_aggregate" [.var "p", .lit "DEF-NRS-484A-165::pedestrian"] [] } ]
    applicability :=
      .existsDevice (.lit "pedestrian_signal") "h"
        (.existsRegion (.lit "crosswalk") "q" (.and directs (occ "q")))
    obligation :=
      .forallDevice (.lit "pedestrian_signal") "h"
        (.forallRegion (.lit "crosswalk") "q"
          (.implies (.and directs (occ "q"))
            (.not (.atom "dev_pedestrian_signal_state" [.var "h", .lit "dont_walk_steady"] []))))
    purposes := [.deviceInstruction] }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_2a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [pedSignalRule] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_2a
