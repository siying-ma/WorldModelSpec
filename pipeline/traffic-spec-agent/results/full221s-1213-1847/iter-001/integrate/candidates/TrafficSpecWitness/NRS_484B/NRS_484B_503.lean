/-
  Witnesses for NRS_484B_503.

  Geometry (the witness's own figures, none in the rule): an eastbound lane `10` (x −100…100,
  y −4…0, the curb at y = −4); a curb zone `20` along the curb (x 0…30, y −4…−2) of kind
  passenger_loading (absent in `idle`). Car s (track 1, a motor vehicle, half-extents
  2.25 × 0.9 × 0.75 m) stands at (10, −3) heading east: its footprint (y −3.9…−2.1) overlaps both
  the zone and the lane. Doors are observed closed unless a scene opens the curb-side one. The
  hours assumption is declared true in every scene. Other road users are track 2; devices id 1.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_503
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_503

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asmHours : AsmId := "asm.passenger_loading_zone_hours_in_effect"

def laneL : Structure := Build.rect 10 .lane (m (-100)) (m (-4)) (m 100) (m 0)
def zoneZ : Structure :=
  { Build.rect 20 .curbZone (m 0) (m (-4)) (m 30) (m (-2)) with curbKind := some .passengerLoading }

def still : Q := Q.zero

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- A car on the curb lane at abscissa `x`, heading east at `v`, with the doors `doors` open. -/
def car (track : TrackId) (x : Q) (v : Q) (doors : List DoorSide := []) : RoadUser :=
  Build.withSignals (Build.user track [.motorVehicle] (x, cm (-300)) Build.east v carExtent)
    (fun g => { g with doorsOpen := some doors })

def sceneWith (t : Timestamp) (users : List RoadUser) (structures : List Structure)
    (devices : List Device := []) : Scene :=
  Build.scene t (some 1) users structures devices (assumptions := [(asmHours, true)])

/-- `forbid` (violated): Car s halts for three minutes with its footprint on a passenger_loading curb zone, all doors closed, no other road user near it and no device governing its lane; the trace declares the hours assumption. -/
def forbidTrace : Trace :=
  Build.trace 4 0 (Units.seconds 60) fun _k t =>
    sceneWith t [car 1 (m 10) still] [laneL, zoneZ]

/-- `permit` (compliant): Car s halts on the passenger_loading curb zone for thirty seconds with its curb-side door open while a passenger alights, then drives on; the hours assumption is declared. -/
def permitTrace : Trace :=
  Build.trace 5 0 (Units.seconds 10) fun k t =>
    if k < 4 then sceneWith t [car 1 (m 10) still [.curb]] [laneL, zoneZ]
    else sceneWith t [car 1 (m 16) (Units.metresPerSecond 6)] [laneL, zoneZ]

/-- `idle` (not_applicable): Car s halts at a curb that carries no curb zone, doors closed, for three minutes. -/
def idleTrace : Trace :=
  Build.trace 4 0 (Units.seconds 60) fun _k t =>
    sceneWith t [car 1 (m 10) still] [laneL]

/-- `blind` (unknown): Car s halts for three minutes, doors closed, on a length of curb whose curb zone kind the source does not record. -/
def blindTrace : Trace :=
  Build.trace 4 0 (Units.seconds 60) fun _k t =>
    sceneWith t [car 1 (m 10) still] [laneL, zoneZ]

/-- `branch_1` (compliant): Car s halts on the passenger_loading curb zone, doors closed, directly behind a car at rest ahead in its path at a gap of one metre (a queue). -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [car 1 (m 10) still, car 2 (cm 1550) still] [laneL, zoneZ]

/-- `branch_2` (compliant): s halts on the zone, doors closed, while a car closes on it from behind
    at 5 m/s (10 m, then 5 m between centres): the centres would meet within the horizon. -/
def branch_2Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    sceneWith t [car 1 (m 10) still, car 2 (m (5 * k)) (Units.metresPerSecond 5)] [laneL, zoneZ]

/-- `branch_3` (compliant): s halts on the zone, doors closed, as a police officer governing its
    lane directs it to stop. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [car 1 (m 10) still] [laneL, zoneZ]
      [{ Build.device 1 .humanDirection [10] (some (m 20, m 1)) with
          humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_4` (compliant): s halts on the zone, doors closed, in a lane a stop sign governs. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [car 1 (m 10) still] [laneL, zoneZ] [Build.sign 1 .stopSign [10]]

/-- `branch_5` (compliant): s halts on the zone, doors closed, in a lane whose signal head shows
    circular red. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [car 1 (m 10) still] [laneL, zoneZ] [Build.signal 1 [10] [.circularRed]]

/-- `branch_6` (violated): s halts on the zone with its curb-side door open for ninety seconds,
    longer than a passenger needs: not expeditious. -/
def branch_6Trace : Trace :=
  Build.trace 10 0 (Units.seconds 10) fun _k t =>
    sceneWith t [car 1 (m 10) still [.curb]] [laneL, zoneZ]

/-- `branch_7` (violated): s halts on the zone, doors closed, while a car passes it at 5 m/s in a
    line 4 m to its left: the centres approach within the horizon, but not to the clearance. -/
def branch_7Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    sceneWith t
      [ car 1 (m 10) still
      , Build.withSignals (Build.user 2 [.motorVehicle] (m (5 * k), m 1) Build.east
          (Units.metresPerSecond 5) carExtent) (fun g => { g with doorsOpen := some [] }) ]
      [laneL, zoneZ]

/-- `purpose_standing_or_parking_halt` (violated): Car s comes to rest with its footprint on the passenger_loading curb zone and stays there two minutes with its doors closed, no other road user near it and no device governing its lane; the hours assumption is declared. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t [car 1 (m 10) still] [laneL, zoneZ]

/-- `purpose_standing_or_parking_move` (compliant): In the same scene car s drives along the passenger_loading curb zone at 6 m/s without coming to rest; the hours assumption is declared. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t [car 1 (m (4 + 6 * k)) (Units.metresPerSecond 6)] [laneL, zoneZ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_503"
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
  , witness "blind" blindTrace (.unknown []) ["st.curb_zone"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_503
