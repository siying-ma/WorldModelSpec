/-
  Witnesses for LVMC_11_60_030_A2.

  Geometry (the witness's own figures, none in the rule): a highway (region 1) spans x 0..100 m,
  y -6..10 m; an eastbound lane (region 2) spans x 0..60, y 0..4 and enters an intersection
  (region 9, x 60..80). The bus (track 1, half-extents 6 m × 1.25 m × 1.5 m) stands at (50, 2)
  heading east, so its body covers x 44..56, y 0.75..3.25. Where built: a curb zone (region 5) at
  x 40..60, y -1..1 under the bus; a stop line (region 6) at x 58..58.5 marking the lane's
  entrance, 2 m from the bus's front; a crosswalk (region 7) at x 57..60 marking it, 1 m away.
  Other road users are cars (half-extents 2.5 m × 1 m × 1 m). Three observations 1 s apart unless
  stated; every scene declares asm.within_city_limits, and the emergency and route-terminus facts
  false for the bus (and the lane) unless stated.
  Against the reading: at rest is 0 m/s (tolerance 0.1), moving 3 m/s; the queued car's gap is
  1.5 m (bound 4) and the far one's 11.5 m; the approaching car closes on the bus's centre within
  2.4 s (horizon 3) to 0 m (clearance 2.5); the stop line is 2 m away (tolerance 5), the far
  variant 22 m.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_60_030_A2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_60_030_A2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def busClasses : List RoadUserClass := [.bus]

/-- The bus at `x` (centre), heading east at `speed`, with these doors open. -/
def bus (cls : List RoadUserClass) (x : Q) (speed : Q) (doors : Option (List DoorSide)) : RoadUser :=
  Build.withSignals (Build.user 1 cls (x, m 2) Build.east speed (m 6, cm 125, cm 150))
    fun sg => { sg with doorsOpen := doors }

def car (track : TrackId) (x : Q) (speed : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, m 2) Build.east speed (cm 250, m 1, m 1)

def highway : Structure := Build.rect 1 .highway (m 0) (m (-6)) (m 100) (m 10)
def lane : Structure :=
  Build.lane 2 [(m 0, m 0), (m 60, m 0), (m 60, m 4), (m 0, m 4)] Build.east (enters := some 9)
def intersection : Structure := Build.rect 9 .intersection (m 60) (m (-6)) (m 80) (m 10)
def base : List Structure := [highway, lane, intersection]

def curb (k : CurbZoneKind) : Structure :=
  { Build.rect 5 .curbZone (m 40) (m (-1)) (m 60) (m 1) with curbKind := some k }
def stopLine : Structure :=
  { Build.rect 6 .stopLine (m 58) (m 0) (cm 5850) (m 4) with
      entranceOf := [2], entranceObserved := true, markedBy := some .pavement }
def crosswalk : Structure :=
  { Build.rect 7 .crosswalk (m 57) (m 0) (m 60) (m 4) with
      entranceOf := [2], entranceObserved := true, marked := some true }

def noEmergency : DeclaredFact := Build.fact "fact.emergency_at_hand" [1] false
def notTerminus : DeclaredFact := Build.fact "fact.route_terminus_at_region" [1] false [2]
def baseFacts : List DeclaredFact := [noEmergency, notTerminus]

def sceneOf (t : Timestamp) (users : List RoadUser) (extra : List Structure) (devices : List Device)
    (facts : List DeclaredFact := baseFacts) : Scene :=
  Build.scene t (some 1) users (base ++ extra) devices
    (assumptions := [("asm.within_city_limits", true)]) (facts := facts)

/-- The bus halted mid-block at x = 50 with its curb-side door open. -/
def halted : RoadUser := bus busClasses (m 50) (m 0) (some [.curb])

def simple (users : List RoadUser) (extra : List Structure := []) (devices : List Device := [])
    (facts : List DeclaredFact := baseFacts) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneOf t users extra devices facts

/-- `forbid` (violated): A bus (not a tour bus) halts mid-block on a lane, no curb zone, no other road user near and no device, and opens its curb-side door for 20 s. -/
def forbidTrace : Trace :=
  Build.trace 21 0 (Units.seconds 1) fun _k t => sceneOf t [halted] [] [] baseFacts

/-- `permit` (compliant): The bus halts with its footprint on a bus_stop curb zone and opens its door. -/
def permitTrace : Trace := simple [halted] [curb .busStop]

/-- `idle` (not_applicable): A tour bus (also a bus) halts mid-block and opens its door. -/
def idleTrace : Trace := simple [bus [.bus, .tourOrShuttleBus] (m 50) (m 0) (some [.curb])]

/-- `blind` (unknown): The bus halts mid-block, off every curb zone; its door state is not recorded. -/
def blindTrace : Trace := simple [halted]

/-- `branch_1` (compliant): The bus is at rest at a stop line under a circular_red head governing its lane, within the stop-point tolerance, with its door open. -/
def branch_1Trace : Trace := simple [halted] [stopLine] [Build.signal 11 [2] [.circularRed]]

/-- `branch_2` (not_applicable): The bus halts mid-block with its door open while the source declares fact.emergency_at_hand true for it. -/
def branch_2Trace : Trace :=
  simple [halted] (facts := [Build.fact "fact.emergency_at_hand" [1] true, notTerminus])

/-- `purpose_standing_or_parking_halt` (violated): The bus is at rest mid-block, off every curb zone, with its curb-side door open, no other road user or device near it. -/
def purpose_standing_or_parking_haltTrace : Trace := simple [halted]

/-- `purpose_standing_or_parking_move` (compliant): In the same place the bus moves at 3 m/s.
    Its curb-side door is left open as in the halt witness, so that the two traces share one
    external situation (the signals are part of it) and differ only in the bus's motion. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t [bus busClasses (m (30 + 3 * k)) (m 3) (some [.curb])] [] []

/-- `branch_3` (compliant): the bus halts with its door open on a lane the source declares the
    origin or destination point of its route. -/
def branch_3Trace : Trace :=
  simple [halted] (facts := [noEmergency, Build.fact "fact.route_terminus_at_region" [1] true [2]])

/-- `branch_4` (compliant): the bus halts with its door open on a no_parking curb zone the source
    declares the origin or destination point of its route. -/
def branch_4Trace : Trace :=
  simple [halted] [curb .noParking]
    (facts := [noEmergency, notTerminus, Build.fact "fact.route_terminus_at_region" [1] true [5]])

/-- `branch_5` (compliant): a stationary car stands in the bus's path 1.5 m ahead (queue). -/
def branch_5Trace : Trace := simple [halted, car 2 (m 60) (m 0)]

/-- `branch_6` (compliant): a car approaches from behind at 10 m/s, its centre reaching the bus's
    within the conflict horizon. Observations 0.5 s apart. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    sceneOf t [halted, car 2 (m (26 + 5 * k)) (m 10)] [] []

/-- `branch_7` (compliant): a police officer directs stop on the bus's lane. -/
def branch_7Trace : Trace :=
  simple [halted] []
    [{ Build.device 14 .humanDirection [2] with
        humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_8` (compliant): a stop sign governs the lane; the bus is 2 m from its stop line. -/
def branch_8Trace : Trace := simple [halted] [stopLine] [Build.sign 12 .stopSign [2]]

/-- `branch_9` (compliant): a railway signal with flashing lights (no gate) governs the lane; the
    bus is 1 m from the crosswalk marking the lane's entrance. -/
def branch_9Trace : Trace :=
  simple [halted] [crosswalk]
    [{ Build.device 13 .railwaySignalOrGate [2] with railLights := some .flashing, gate := some .none }]

/-- `branch_10` (compliant): a railway gate down (lights dark) governs the lane; the bus is 2 m
    from the stop line. -/
def branch_10Trace : Trace :=
  simple [halted] [stopLine]
    [{ Build.device 13 .railwaySignalOrGate [2] with railLights := some .dark, gate := some .down }]

/-- `branch_11` (compliant): the bus is at rest mid-block with every door closed. -/
def branch_11Trace : Trace := simple [bus busClasses (m 50) (m 0) (some [])]

/-- `branch_12` (violated): a circular_red head governs the lane, but the bus halts with its door
    open 22 m short of the stop line. -/
def branch_12Trace : Trace :=
  simple [bus busClasses (m 30) (m 0) (some [.curb])] [stopLine] [Build.signal 11 [2] [.circularRed]]

/-- `branch_13` (violated): a stationary car stands 11.5 m ahead of the bus, beyond the queue gap. -/
def branch_13Trace : Trace := simple [halted, car 2 (m 70) (m 0)]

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
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .violated ]

end TrafficSpecWitness.LVMC_11_60_030_A2
