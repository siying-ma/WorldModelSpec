/-
  Witnesses for NRS_484B_507_1.

  Geometry (the witness's own figures, none in the rule): an eastbound lane (region 1) spanning
  x ∈ [-50, 60] m, y ∈ [0, 7] m; a freight_loading curb zone (region 2) along its curb side,
  x ∈ [0, 20] m, y ∈ [0, 3] m. The subject s (track 1) is a car (half extents 2.25 × 0.9 × 0.75 m)
  centred on y = 1.5 m, heading east, at rest on the zone at x = 10 m (footprint x ∈ [7.75, 12.25]).
  The truck (track 2, half extents 4 × 1.25 × 1.5 m) halts behind the zone at x = -6 m, footprint
  x ∈ [-10, -2]: off the zone, s in its path ahead, a body gap of 9.75 m (reach 15 m).
  Instants: 1 s spacing for the short scenes, 10 s or 30 s for the door scenes, every lookback
  window (60 s, 1200 s) adequately sampled (gaps at most half the window).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_507_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_507_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def hoursId : AsmId := "asm.freight_loading_zone_hours_in_effect"
def factId : FactId := "fact.transporting_materials"
def hours : List (AsmId × Bool) := [(hoursId, true)]

/-- The eastbound lane, curb side included. -/
def laneL : Structure :=
  Build.lane 1 [(m (-50), m 0), (m 60, m 0), (m 60, m 7), (m (-50), m 7)] Build.east

/-- The freight curb loading zone. -/
def zoneZ : Structure :=
  { Build.rect 2 .curbZone (m 0) (m 0) (m 20) (m 3) with curbKind := some .freightLoading }

def carHalf : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- The subject car at `x` on y = 1.5 m, heading east, with the doors listed open. -/
def car (x : Q) (speed : Q) (doors : List DoorSide) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (x, cm 150) Build.east speed carHalf)
    fun g => { g with doorsOpen := some doors }

/-- A truck halted at `x` on y = 1.5 m, heading east. -/
def truckAt (x : Q) : RoadUser :=
  Build.withSignals (Build.user 2 [.truck] (x, cm 150) Build.east Q.zero (m 4, cm 125, cm 150))
    fun g => { g with doorsOpen := some [] }

/-- The truck halted behind the zone (footprint x ∈ [-10, -2]). -/
def truck : RoadUser := truckAt (m (-6))

/-- A car at rest on the zone with every door closed, alone, devices as given. -/
def haltedScene (t : Timestamp) (others : List RoadUser) (devices : List Device) : Scene :=
  Build.scene t (some 1) (car (m 10) Q.zero [] :: others) [laneL, zoneZ] devices
    (assumptions := hours)

/-- `forbid` (violated): A car comes to rest on a freight_loading curb zone with every door closed and stays there; no other road user is in the scene, no device governs its region, and the trace declares the zone's hours in effect: it is halted where the rule forbids, with no exception, so the rule is decided with s alone. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => haltedScene t [] []

/-- `permit` (compliant): A delivery van, declared fact.transporting_materials, comes to rest on the freight_loading curb zone, opens its curb-side door at once and leaves after a few minutes; hours declared; no other road user: the halt is an expeditious delivery halt. -/
def permitTrace : Trace :=
  Build.trace 8 0 (Units.seconds 30) fun k t =>
    let s :=
      if k == 0 then car (m 6) (Units.metresPerSecond 2) []
      else if k ≤ 6 then car (m 10) Q.zero [.curb]
      else car (m 12) (Units.metresPerSecond 2) []
    Build.scene t (some 1) [s] [laneL, zoneZ] [] (assumptions := hours)
      (facts := [Build.fact factId [1] true])

/-- `idle` (not_applicable): A car comes to rest at a curb with no curb zone; hours declared: the rule does not apply. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m 10) Q.zero []] [laneL] [] (assumptions := hours)

/-- `blind` (unknown): As forbid, but whether the car's footprint overlaps the curb zone is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_halt` (violated): A car on the freight_loading curb zone, hours declared, comes to rest there with every door closed and stays; no other road user, no directing device: the halt is the standing the words forbid. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): In the same situation the car drives along the freight_loading curb zone without coming to rest: it does not stand or park there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (m (8 + 2 * (k : Int))) (Units.metresPerSecond 2) []] [laneL, zoneZ] []
      (assumptions := hours)

/-- The passenger stop of branches 1–4: arrives at 2 m/s, rests at x = 10 m from 10 s to 40 s with
    the curb door open from 10 s to 30 s, leaves at 50 s. -/
def passengerCar (k : Nat) : RoadUser :=
  if k == 0 then car (m 8) (Units.metresPerSecond 2) []
  else if k ≤ 3 then car (m 10) Q.zero [.curb]
  else if k == 4 then car (m 10) Q.zero []
  else car (m 12) (Units.metresPerSecond 2) []

def passengerTrace (others : List RoadUser) (facts : List DeclaredFact) : Trace :=
  Build.trace 6 0 (Units.seconds 10) fun k t =>
    Build.scene t (some 1) (passengerCar k :: others) [laneL, zoneZ] [] (assumptions := hours)
      (facts := facts)

/-- `branch_1` (compliant): A car declared not transporting materials (fact.transporting_materials false) comes to rest on the freight_loading curb zone, opens its curb-side door for half a minute to let a passenger alight and drives off; no other road user; hours declared: a temporary passenger stop that interferes with no one. -/
def branch_1Trace : Trace := passengerTrace [] [Build.fact factId [1] false]

/-- `branch_2` (violated): As branch_1, but a halted truck declared fact.transporting_materials stands in the lane just behind the zone, off it, with the car in its path ahead a few metres away: the passenger stop interferes with a materials vehicle waiting to enter the zone, and the car itself is not on a delivery. -/
def branch_2Trace : Trace :=
  passengerTrace [truck] [Build.fact factId [1] false, Build.fact factId [2] true]

/-- `branch_3` (compliant): As branch_2, but the truck behind is declared not transporting materials (fact.transporting_materials false): it is no vehicle used for the transportation of materials, so the passenger stop interferes with none. -/
def branch_3Trace : Trace :=
  passengerTrace [truck] [Build.fact factId [1] false, Build.fact factId [2] false]

/-- `branch_4` (compliant): As branch_2, but the car on the zone is itself declared fact.transporting_materials and unloads through its open door within the dwell: its halt is an expeditious delivery under subsection 1, whatever waits behind. -/
def branch_4Trace : Trace :=
  passengerTrace [truck] [Build.fact factId [1] true, Build.fact factId [2] true]

/-- `branch_5` (compliant): the car halts on the zone, doors closed, held by a car at rest directly
    ahead with 1.5 m between the bodies: the halt avoids conflict with traffic (queue). -/
def branch_5Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun _k t =>
    haltedScene t [Build.user 3 [.motorVehicle] (m 16, cm 150) Build.east Q.zero carHalf] []

/-- `branch_6` (compliant): the car halts on the zone, doors closed, while a cyclist rides west in
    the lane towards it, 2 m to its side, its centre passing within 2 m within 2 s: the halt avoids
    conflict with traffic (closest approach). -/
def branch_6Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    haltedScene t
      [Build.user 4 [.bicycle] (m (20 - 5 * (k : Int)), cm 350) Build.west (Units.metresPerSecond 5)
        (cm 90, cm 30, cm 90)] []

/-- `branch_7` (compliant): the car halts on the zone, doors closed, as a police officer governing
    the lane directs it to stop. -/
def branch_7Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun _k t =>
    haltedScene t []
      [{ Build.device 1 .humanDirection [1] with
          humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_8` (compliant): the car halts on the zone, doors closed, at a stop sign governing the lane. -/
def branch_8Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun _k t =>
    haltedScene t [] [Build.sign 2 .stopSign [1]]

/-- `branch_9` (compliant): the car halts on the zone, doors closed, at a circular red signal
    governing the lane. -/
def branch_9Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun _k t =>
    haltedScene t [] [Build.signal 3 [1] [.circularRed]]

/-- `branch_10` (compliant): the car halts on the zone, doors closed, as a railway signal governing
    the lane flashes, its gate up. -/
def branch_10Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun _k t =>
    haltedScene t []
      [{ Build.device 4 .railwaySignalOrGate [1] with railLights := some .flashing, gate := some .up }]

/-- `branch_11` (compliant): the car halts on the zone, doors closed, as a railway gate governing
    the lane is down, its lights dark. -/
def branch_11Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun _k t =>
    haltedScene t []
      [{ Build.device 4 .railwaySignalOrGate [1] with railLights := some .dark, gate := some .down }]

/-- `branch_12` (compliant): as branch_2, but the materials truck stands on the zone itself behind
    the car (footprint x ∈ [-1, 7], overlapping the zone): it is not waiting to enter the zone, so the
    passenger stop interferes with none. -/
def branch_12Trace : Trace :=
  passengerTrace [truckAt (m 3)] [Build.fact factId [1] false, Build.fact factId [2] true]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_507_1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some ((τ.head?.map (·.t)).getD 0, (τ.getLast?.map (·.t)).getD 0)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .compliant ]

end TrafficSpecWitness.NRS_484B_507_1
