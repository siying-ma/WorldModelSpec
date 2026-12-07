/-
  Witnesses for NRS_484B_560_7a.

  Geometry (every figure the witness's own): an eastbound lane (region 1, y −1.75…1.75 m) along +x;
  a railroad level crossing (region 2) spans x 0…6 m, y −5…5 m. The subject car (track 1) is
  4.5 m long and 1.8 m wide (half-extents 2.25, 0.9, 0.75). On the crossing it stands at x = 3
  (body 0.75…5.25). A queued car (track 2) stands with its body 2 m ahead (centre x = 9.5).
  In the device scenes the lane ends at x = 14 and enters an intersection (region 3, x 14…34);
  a stop line (region 4, x 9…9.3) marks the lane's entrance, 3.75 m ahead of the subject's body.
  Static scenes are three observations 0.2 s apart; `permit` is nine observations 0.5 s apart.
  Values of the reading: halt tolerance 0.1 m/s, standstill gap 4 m, throttle resolution 0.05,
  conflict horizon 3 s, conflict clearance 2.5 m, stop-point tolerance 5 m; 15 ft = 4.572 m.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_560_7a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_560_7a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- The eastbound lane, running through (no intersection in the scene). -/
def laneThrough : Structure :=
  Build.lane 1 [(m (-100), cm (-175)), (m 100, cm (-175)), (m 100, cm 175), (m (-100), cm 175)] Build.east

/-- The eastbound lane ending at x = 14 and entering intersection 3. -/
def laneToX : Structure :=
  Build.lane 1 [(m (-100), cm (-175)), (m 14, cm (-175)), (m 14, cm 175), (m (-100), cm 175)] Build.east
    (enters := some 3)

def crossing : Structure :=
  { Build.rect 2 .railwayCrossing (m 0) (m (-5)) (m 6) (m 5) with crossingKind := some .railroad }

def junction : Structure := Build.rect 3 .intersection (m 14) (m (-10)) (m 34) (m 10)

def stopLine : Structure :=
  { Build.rect 4 .stopLine (m 9) (cm (-175)) (cm 930) (cm 175) with
      entranceOf := [1], entranceObserved := true, markedBy := some .pavement }

def baseStructures : List Structure := [laneThrough, crossing]
def deviceStructures : List Structure := [laneToX, crossing, junction, stopLine]

/-- A car of track `id` at (x, y), heading `h`, at `v` m/s. -/
def car (id : TrackId) (x y : Q) (h : Vec) (v : Q) : RoadUser :=
  Build.user id [.motorVehicle] (x, y) h v carExtent

def withThrottle (u : RoadUser) (q : Q) : RoadUser := Build.withKin u fun k => { k with throttle := some q }

/-- The subject at rest on the crossing. -/
def subjectOnCrossing : RoadUser := car 1 (m 3) Q.zero Build.east Q.zero
/-- The queued car, its body 2 m ahead of the subject's. -/
def queued : RoadUser := car 2 (cm 950) Q.zero Build.east Q.zero

def staticTrace (users : List RoadUser) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.milliseconds 200) fun _k t => Build.scene t (some 1) users structures devices

/-- `forbid` (violated): A car enters a railroad crossing and comes to rest with its body over the rails, held 2 m behind a queued car in its path on the far side. -/
def forbidTrace : Trace := staticTrace [subjectOnCrossing, queued] baseStructures []

/-- The final position of the permit car: its rear 20 ft past the crossing's far edge. -/
def permitStop : Q := Q.add (m 6) (Q.add (Units.feet 20) (cm 225))

/-- `permit` (compliant): The car crosses the railroad crossing at 8 m/s without halting until its body is 20 ft past it. -/
def permitTrace : Trace :=
  Build.trace 9 0 (Units.milliseconds 500) fun k t =>
    let s :=
      if k ≤ 5 then car 1 (Q.add (m (-10)) (m (4 * k))) Q.zero Build.east (Units.metresPerSecond 8)
      else if k == 6 then car 1 (Q.sub permitStop (m 1)) Q.zero Build.east (Units.metresPerSecond 4)
      else car 1 permitStop Q.zero Build.east Q.zero
    let ahead := car 2 (Q.add permitStop (cm 650)) Q.zero Build.east Q.zero
    Build.scene t (some 1) [s, ahead] baseStructures []

/-- `idle` (not_applicable): The car is at rest 30 m before the crossing behind a queue. -/
def idleTrace : Trace :=
  staticTrace [car 1 (m (-30)) Q.zero Build.east Q.zero, car 2 (cm (-2350)) Q.zero Build.east Q.zero]
    baseStructures []

/-- `blind` (unknown): As forbid, but the car's speed is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): The car comes to rest on the crossing with no road user ahead, throttle input 0.4, not moving. -/
def branch_1Trace : Trace :=
  staticTrace [withThrottle subjectOnCrossing (Units.ratio 2 5)] baseStructures []

def police : Device :=
  { Build.device 10 .humanDirection [1] with humanRole := some .policeOfficer, humanIndication := some .stop }

/-- `branch_2` (compliant): The car comes to rest on the crossing behind a queued car 2 m ahead, at the stop direction of a police officer governing its lane. -/
def branch_2Trace : Trace := staticTrace [subjectOnCrossing, queued] baseStructures [police]

/-- `branch_3` (compliant): The car stands on the crossing, the car ahead 12 m away, no throttle: no insufficient space holds it. -/
def branch_3Trace : Trace :=
  staticTrace [withThrottle subjectOnCrossing Q.zero, car 2 (cm 1950) Q.zero Build.east Q.zero]
    baseStructures []

/-- `branch_4` (compliant): The car stands on the crossing, a car 2 m ahead but 3.5 m to its left (not in its path), no throttle. -/
def branch_4Trace : Trace :=
  staticTrace [withThrottle subjectOnCrossing Q.zero, car 2 (cm 950) (cm 350) Build.east Q.zero]
    baseStructures []

/-- `branch_5` (compliant): As forbid, with a car closing on the subject from behind at 5 m/s (closest approach 0 m within 3 s): the halt avoids a conflict. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 200) fun k t =>
    Build.scene t (some 1)
      [subjectOnCrossing, queued, car 3 (Q.add (m (-10)) (m k)) Q.zero Build.east (Units.metresPerSecond 5)]
      baseStructures []

/-- `branch_6` (violated): As forbid, with an oncoming car passing 3.5 m to the side at 8 m/s (closest approach 3.5 m): no conflict. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 200) fun k t =>
    Build.scene t (some 1)
      [subjectOnCrossing, queued, car 4 (Q.sub (m 15) (cm (160 * k))) (cm 350) Build.west (Units.metresPerSecond 8)]
      baseStructures []

/-- `branch_7` (compliant): The car stands on the crossing behind a queued car, 3.75 m short of the stop line of its lane's entrance into an intersection, the lane governed by a stop sign. -/
def branch_7Trace : Trace :=
  staticTrace [subjectOnCrossing, queued] deviceStructures [Build.sign 11 .stopSign [1]]

/-- `branch_8` (compliant): As branch_7, the lane governed by a signal head showing circular red. -/
def branch_8Trace : Trace :=
  staticTrace [subjectOnCrossing, queued] deviceStructures [Build.signal 12 [1] [.circularRed]]

/-- `branch_9` (violated): As branch_7, the lane governed by a signal head showing circular green. -/
def branch_9Trace : Trace :=
  staticTrace [subjectOnCrossing, queued] deviceStructures [Build.signal 12 [1] [.circularGreen]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_560_7a"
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
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .violated ]

end TrafficSpecWitness.NRS_484B_560_7a
