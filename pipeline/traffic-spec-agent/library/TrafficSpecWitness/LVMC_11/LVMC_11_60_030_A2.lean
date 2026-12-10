/-
  Witnesses for LVMC_11_60_030_A2.

  Geometry (the witness's own figures, none in the rule): a highway region 10 spans x 0..100 m,
  y -3..7 m; lane 11 (eastbound) spans y 0..4 m, x 0..100 m in the plain scenes and x 0..60 m in the
  junction scenes, where it enters intersection 13 (x 60..80 m) and a pavement stop line 14
  (x 57..57.5 m) marks its entrance. Bus s (track 1): reference point (50, 2), heading east,
  half-extents 6 × 1.25 × 1.5 m, so its body spans x 44..56, y 0.75..3.25; at rest (0 m/s) unless
  stated. Curb zone 12 (permit): x 40..60, y 0..1, overlapping the bus body. The stop line lies 1 m
  ahead of the bus front (p.stop_point_tolerance 5 m). Three instants 1 s apart unless stated.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_60_030_A2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_60_030_A2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asmCity : List (AsmId × Bool) := [("asm.within_city_limits", true)]

def highway : Structure := Build.rect 10 .highway (m 0) (m (-3)) (m 100) (m 7)
def plainLane : Structure :=
  Build.lane 11 [(m 0, m 0), (m 100, m 0), (m 100, m 4), (m 0, m 4)] Build.east (entersNone := true)
def junctionLane : Structure :=
  Build.lane 11 [(m 0, m 0), (m 60, m 0), (m 60, m 4), (m 0, m 4)] Build.east (enters := some 13)
def intersection : Structure := Build.rect 13 .intersection (m 60) (m (-3)) (m 80) (m 7)
def stopLine : Structure :=
  { Build.rect 14 .stopLine (cm 5700) (m 0) (cm 5750) (m 4) with
      markedBy := some .pavement, entranceOf := [11], entranceObserved := true }
def loadingZone : Structure :=
  { Build.rect 12 .curbZone (m 40) (m 0) (m 60) (m 1) with curbKind := some .passengerLoading }

def plain : List Structure := [highway, plainLane]
def junction : List Structure := [highway, junctionLane, intersection, stopLine]

/-- The bus, door state given, at x (cm), speed (m/s), classes. -/
def bus (doors : Option (List DoorSide)) (xCm : Int := 5000) (speed : Q := m 0)
    (classes : List RoadUserClass := [.bus]) : RoadUser :=
  Build.withSignals
    (Build.user 1 classes (cm xCm, m 2) Build.east speed (m 6, cm 125, cm 150))
    (fun g => { g with doorsOpen := doors })

def doorOpen : Option (List DoorSide) := some [.curb]

def factsFalse : List DeclaredFact :=
  [ Build.fact "fact.route_terminus_at_region" [1] false [11]
  , Build.fact "fact.emergency_at_hand" [1] false ]

/-- A scene of the bus with door state, the given others, structures, devices and facts. -/
def scn (t : Timestamp) (users : List RoadUser) (structs : List Structure) (devs : List Device)
    (facts : List DeclaredFact := factsFalse) : Scene :=
  Build.scene t (some 1) users structs devs (assumptions := asmCity) (facts := facts)

/-- `forbid` (violated): s, a bus not listed ru.tour_or_shuttle_bus, is at rest in a lane of a highway with its curb door open, overlapping no curb zone; no other road user and no device is in the scene; the source declares fact.route_terminus_at_region false for s and that lane and fact.emergency_at_hand false for s; asm.within_city_limits declared. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => scn t [bus doorOpen] plain []

/-- `permit` (compliant): The same halt with the door open, s's footprint overlapping a curb zone of kind passenger_loading. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => scn t [bus doorOpen] (plain ++ [loadingZone]) []

/-- `idle` (not_applicable): s, a bus, is at rest in a lane with every door closed: no loading or unloading. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => scn t [bus (some [])] plain []

/-- `blind` (unknown): s, a bus, is at rest in a lane outside every curb zone, facts declared false, but its door state is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => scn t [bus none] plain []

/-- `branch_1` (compliant): s, a bus with its door open, is at rest in a lane 2 m behind another vehicle that is at rest in its path ahead (gap within p.queue_standstill_gap): the halt avoids conflict with other traffic and is no stop. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scn t [bus doorOpen, Build.user 2 [.motorVehicle] (m 61, m 2) Build.east (m 0) (m 3, m 1, m 1)]
      plain []

/-- `branch_2` (not_applicable): As forbid, but the source declares fact.emergency_at_hand true for s. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scn t [bus doorOpen] plain []
      [ Build.fact "fact.route_terminus_at_region" [1] false [11]
      , Build.fact "fact.emergency_at_hand" [1] true ]

/-- `branch_3` (compliant): as forbid, but the source declares the lane s occupies an origin or destination point of its route. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scn t [bus doorOpen] plain []
      [ Build.fact "fact.route_terminus_at_region" [1] true [11]
      , Build.fact "fact.emergency_at_hand" [1] false ]

/-- `branch_4` (compliant): as forbid, but a car closes on s from behind at 6 m/s in its lane (centres meeting within p.conflict_horizon); it is not in s's path ahead. Instants 0.2 s apart. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 200) fun k t =>
    scn t [bus doorOpen,
           Build.user 2 [.motorVehicle] (Q.add (m 34) (Q.mul (cm 120) (Q.ofInt k)), m 2) Build.east
             (m 6) (m 2, m 1, m 1)]
      plain []

/-- `branch_5` (compliant): as forbid, but a police officer directing stop governs s's lane. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scn t [bus doorOpen] plain
      [{ Build.device 20 .humanDirection [11] with
          humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_6` (compliant): s, door open, halted 1 m short of the stop line of its lane into an intersection governed by a stop sign. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scn t [bus doorOpen] junction [Build.sign 21 .stopSign [11]]

/-- `branch_7` (compliant): as branch_6, but a signal head showing circular red governs the lane instead of a stop sign. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scn t [bus doorOpen] junction [Build.signal 22 [11] [.circularRed]]

/-- `branch_8` (violated): as branch_6, but the signal head shows circular green: no device requires the halt. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scn t [bus doorOpen] junction [Build.signal 22 [11] [.circularGreen]]

/-- `branch_9` (compliant): as forbid, but a railway signal whose lights flash (gate up) governs s's lane. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scn t [bus doorOpen] plain
      [{ Build.device 23 .railwaySignalOrGate [11] with railLights := some .flashing, gate := some .up }]

/-- `branch_10` (compliant): as forbid, but a railway gate that is down (lights dark) governs s's lane. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scn t [bus doorOpen] plain
      [{ Build.device 23 .railwaySignalOrGate [11] with railLights := some .dark, gate := some .down }]

/-- `branch_11` (not_applicable): as forbid, but s is also a tour bus. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scn t [bus doorOpen (classes := [.bus, .tourOrShuttleBus])] plain []

/-- `purpose_standing_or_parking_halt` (violated): s, a bus not listed ru.tour_or_shuttle_bus, comes to rest in a lane of a highway with its curb door open, overlapping no curb zone, no other road user or device in the scene; terminus and emergency facts declared false; asm.within_city_limits declared. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => scn t [bus doorOpen] plain []

/-- `purpose_standing_or_parking_move` (compliant): The same bus in the same lane and situation, its curb door open, keeps moving at 3 m/s and never comes to rest. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn t [bus doorOpen (xCm := 4000 + 300 * (Int.ofNat k)) (speed := m 3)] plain []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_60_030_A2"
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
  , witness "blind" blindTrace (.unknown []) ["sig.door_open"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_60_030_A2
