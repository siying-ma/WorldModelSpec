/-
  Witnesses for NRS_484B_477_1a.

  Geometry (world frame, +x east, +y north; every figure is the witness's own):
  - The alley (region 10) is the rectangle x ∈ [0, 50], y ∈ [0, 6].
  - s (track 1) is a motor vehicle heading east, half-extent 2.5 × 1 × 0.75 m, centred at
    (20, 3) in most scenes, (44, 3) in the device scenes (front at x = 46.5).
  - The idle scene puts s on a roadway (region 12) x ∈ [0, 50], y ∈ [20, 26], clear of the alley.
  - The police scene lays a roadway (region 13) over the alley, governed by a police officer
    (device 20) directing stop.
  - The device scenes lay an approach lane (region 11, eastbound) over the alley, entering an
    intersection (region 30) x ∈ [50, 70], y ∈ [-10, 16]; the stop line (40) is x ∈ [49, 50],
    the crosswalk (41) x ∈ [47, 50], each recorded as marking lane 11. Branch 8 records instead
    a stop line (42) and a crosswalk (43) for a westbound lane (14) on the far side, x ∈ [70, 120],
    23.5 m and more from s, and none for lane 11; s's front is 3.5 m from the intersection.
    Branch 9 adds a roadway segment (15) under lane 11, recorded as entering the intersection,
    with its own stop sign (23) and stop line (44); lane 11 is ungoverned there.
  - Declarations: asm.in_business_district true; asm.local_alley_ordinance false (true in
    branch_2).
  - Instants: three observations one second apart, except branch_1 (900 s apart, so the halt
    lasts 1800 s > p.commercial_loading_dwell_time) and branch_4 (0.5 s apart).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_477_1a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_477_1a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The declarations every scene carries. -/
def decl (ordinance : Bool) : List (AsmId × Bool) :=
  [("asm.in_business_district", true), ("asm.local_alley_ordinance", ordinance)]

/-- A car heading east at (x, y), with the given speed and open doors. -/
def car (track : TrackId) (x y : Q) (speed : Q) (doors : List DoorSide) : RoadUser :=
  Build.withSignals
    (Build.user track [.motorVehicle] (x, y) Build.east speed (cm 250, m 1, cm 75))
    (fun g => { g with doorsOpen := some doors })

def alley : Structure := Build.rect 10 .alley (m 0) (m 0) (m 50) (m 6)

/-- One scene in the alley with the given users, extra structures and devices. -/
def alleyScene (t : Timestamp) (users : List RoadUser) (extra : List Structure := [])
    (devices : List Device := []) (ordinance : Bool := false) : Scene :=
  Build.scene t (some 1) users (alley :: extra) devices (assumptions := decl ordinance)

/-- `forbid` (violated): The trace declares asm.in_business_district and declares asm.local_alley_ordinance false; s is at rest in an alley with every door closed, alone in the scene, no officer or device governing its region. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    alleyScene t [car 1 (m 20) (m 3) Q.zero []]

/-- `permit` (compliant): Same declarations; s is at rest in the alley with its rear door open, the time since it came to rest below p.commercial_loading_dwell_time. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    alleyScene t [car 1 (m 20) (m 3) Q.zero [.curb]]

/-- `idle` (not_applicable): Same declarations; s is at rest on a roadway, overlapping no alley. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    alleyScene t [car 1 (m 20) (m 23) Q.zero []]
      [Build.rect 12 .roadway (m 0) (m 20) (m 50) (m 26)]

/-- `blind` (unknown): Same declarations; s is in the alley, alone, and its speed is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    alleyScene t [car 1 (m 20) (m 3) Q.zero []]

/-- `branch_1` (violated): Same declarations; s is at rest in the alley with a door open, the time since it came to rest beyond p.commercial_loading_dwell_time, alone in the scene. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 900) fun _k t =>
    alleyScene t [car 1 (m 20) (m 3) Q.zero [.curb]]

/-- `branch_2` (not_applicable): The trace declares asm.local_alley_ordinance true; s is at rest in the alley with every door closed. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    alleyScene t [car 1 (m 20) (m 3) Q.zero []] (ordinance := true)

/-- `branch_3` (compliant): Same declarations as forbid; s is at rest in the alley directly behind a halted car in its path ahead, the surface gap within p.queue_standstill_gap. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    alleyScene t [car 1 (m 20) (m 3) Q.zero [], car 2 (m 27) (m 3) Q.zero []]

/-- `branch_4` (compliant): s at rest, doors closed; a car behind it (not in its path ahead)
    drives toward it at 6 m/s, its centre reaching s's within the conflict horizon. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    alleyScene t
      [ car 1 (m 20) (m 3) Q.zero []
      , car 2 (m (8 + 3 * (Int.ofNat k))) (m 3) (Units.metresPerSecond 6) [] ]

/-- `branch_5` (compliant): s at rest, doors closed, on a roadway over the alley that a police
    officer directing stop governs. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    alleyScene t [car 1 (m 20) (m 3) Q.zero []]
      [Build.rect 13 .roadway (m 0) (m 0) (m 50) (m 6)]
      [{ Build.device 20 .humanDirection [13] with
          humanRole := some .policeOfficer, humanIndication := some .stop }]

def approachLane : Structure :=
  Build.lane 11 [(m 0, m 0), (m 50, m 0), (m 50, m 6), (m 0, m 6)] Build.east (enters := some 30)

def junction : Structure := Build.rect 30 .intersection (m 50) (m (-10)) (m 70) (m 16)

/-- `branch_6` (compliant): s at rest 2.5 m behind the stop line of its approach lane, which a
    stop sign governs. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    alleyScene t [car 1 (m 44) (m 3) Q.zero []]
      [ approachLane, junction
      , { Build.rect 40 .stopLine (m 49) (m 0) (m 50) (m 6) with
            entranceOf := [11], entranceObserved := true, markedBy := some .pavement } ]
      [Build.sign 21 .stopSign [11]]

/-- `branch_7` (compliant): s at rest 0.5 m behind the crosswalk of its approach lane, whose
    signal head shows circular red. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    alleyScene t [car 1 (m 44) (m 3) Q.zero []]
      [ approachLane, junction
      , { Build.rect 41 .crosswalk (m 47) (m 0) (m 50) (m 6) with
            entranceOf := [11], entranceObserved := true, marked := some true } ]
      [Build.signal 22 [11] [.circularRed]]

/-- `branch_8` (compliant): s at rest 3.5 m before the intersection its stop-sign-governed lane
    enters; the only stop line and crosswalk recorded mark another lane, far away. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    alleyScene t [car 1 (m 44) (m 3) Q.zero []]
      [ approachLane, junction
      , Build.lane 14 [(m 70, m 0), (m 120, m 0), (m 120, m 6), (m 70, m 6)] Build.west
          (enters := some 30)
      , { Build.rect 42 .stopLine (m 70) (m 0) (m 71) (m 6) with
            entranceOf := [14], entranceObserved := true, markedBy := some .pavement }
      , { Build.rect 43 .crosswalk (m 70) (m 0) (m 73) (m 6) with
            entranceOf := [14], entranceObserved := true, marked := some true } ]
      [Build.sign 21 .stopSign [11]]

/-- `branch_9` (violated): s at rest on lane 11, which enters the intersection and no device
    governs; the roadway segment (15) beneath it, recorded as an approach to the same
    intersection, has a stop sign and a stop line 2.5 m ahead of s, but the lane decides (the
    lane-first guard of st.lane_enters), so no device exception holds. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    alleyScene t [car 1 (m 44) (m 3) Q.zero []]
      [ approachLane, junction
      , { Build.rect 15 .roadway (m 0) (m 0) (m 50) (m 6) with
            lane := some { direction := some Build.east, entersIntersection := some 30 } }
      , { Build.rect 44 .stopLine (m 49) (m 0) (m 50) (m 6) with
            entranceOf := [15], entranceObserved := true, markedBy := some .pavement } ]
      [Build.sign 23 .stopSign [15]]

/-- `purpose_standing_or_parking_halt` (violated): The external situation of the forbid scenario, alone in the scene: s is at rest at the place the rule governs. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    alleyScene t [car 1 (m 20) (m 3) Q.zero []]

/-- `purpose_standing_or_parking_move` (compliant): The same scene as purpose_standing_or_parking_halt, s moving through the place at a speed above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    alleyScene t [car 1 (m (10 + 5 * (Int.ofNat k))) (m 3) (Units.metresPerSecond 5) []]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_477_1a"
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
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_477_1a
