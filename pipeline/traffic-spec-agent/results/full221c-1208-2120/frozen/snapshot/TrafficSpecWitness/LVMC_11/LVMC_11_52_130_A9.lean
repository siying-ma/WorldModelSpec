/-
  Witnesses for LVMC_11_52_130_A9.

  Geometry (world frame, +x east, +y north; every figure here is the witness's own):
  - a highway (100) x ∈ [-100, 100], y ∈ [-15, 15]; the roadway runs between two road edges, the
    south edge (101) a strip y ∈ [-6.2, -6] and the north edge (102) y ∈ [6, 6.2], both lying on
    the highway;
  - a fire station driveway entrance (103) on the south side, x ∈ [-3, 3], y ∈ [-12, -6.2], lying
    on the highway;
  - the subject (track 1), a motor vehicle 5 m long and 2 m wide (half-extents 2.5, 1), doors
    closed. At the south curb it stands at y = -5 heading east (body y ∈ [-6, -4]).
  - for the device branches, a south lane (104) y ∈ [-6, 0] running east to an intersection (105),
    with a stop line (106) or a crosswalk (107) recorded as marking the lane's entrance, a railway
    crossing (108), and the devices: a police officer (200), a traffic signal (201), a stop sign
    (202), a railway signal and gate (203).
  Instants: three scenes 0.1 s apart. A moving subject travels 1 m per scene (10 m/s).
  Reading values: twenty feet = 6.096 m, seventy-five feet = 22.86 m, p.stop_point_tolerance 5 m,
  p.queue_standstill_gap 4 m, p.halt_speed_tolerance 0.1 m/s.

  The rule's a5 (`requiredBy .halt`) ranges over one small member rule written here: a road user
  must halt while another road user sounds a siren. Every road user built has its siren recorded.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A9
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A9

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The set member a5 reads: halt while another road user sounds a siren. -/
def memberHaltForSiren : Rule :=
  { id := "member_halt_for_siren"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsUser "e" (.and (.not (.same (.var "e") (.var "s"))) (.atom "sig_siren" [.var "e"] []))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "halt_for_siren"
          kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

/-- A road user with doors closed and no siren. -/
def car (track : TrackId) (classes : List RoadUserClass) (x y : Q) (h : Vec) (v : Q) : RoadUser :=
  Build.withSignals (Build.user track classes (x, y) h v (cm 250, m 1, cm 75))
    fun g => { g with doorsOpen := some [], siren := some false }

def subj (x y : Q) (h : Vec) (v : Q) : RoadUser := car 1 [.motorVehicle] x y h v

def hwy : Structure := Build.rect 100 .highway (m (-100)) (m (-15)) (m 100) (m 15)
def edgeS : Structure := { Build.rect 101 .roadEdge (m (-100)) (cm (-620)) (m 100) (m (-6)) with ways := some [100] }
def edgeN : Structure := { Build.rect 102 .roadEdge (m (-100)) (m 6) (m 100) (cm 620) with ways := some [100] }
def fse : Structure := { Build.rect 103 .fireStationEntrance (m (-3)) (m (-12)) (m 3) (cm (-620)) with ways := some [100] }

def street : List Structure := [hwy, edgeS, edgeN]
def base : List Structure := street ++ [fse]

/-- The south lane, ending at `xEnd`, entering intersection 105 (or none). -/
def laneS (xEnd : Q) (enters : Bool) : Structure :=
  if enters then
    Build.lane 104 [(m (-100), m (-6)), (xEnd, m (-6)), (xEnd, m 0), (m (-100), m 0)] Build.east
      (enters := some 105)
  else
    Build.lane 104 [(m (-100), m (-6)), (xEnd, m (-6)), (xEnd, m 0), (m (-100), m 0)] Build.east
      (entersNone := true)

def junction (x0 : Q) : Structure := Build.rect 105 .intersection x0 (m (-15)) (Q.add x0 (m 15)) (m 15)

def stopLine (x0 : Q) : Structure :=
  { Build.rect 106 .stopLine x0 (m (-6)) (Q.add x0 (cm 20)) (m 0) with
      entranceOf := [104], entranceObserved := true, markedBy := some .pavement }

def crosswalk (x0 : Q) : Structure :=
  { Build.rect 107 .crosswalk x0 (m (-15)) (Q.add x0 (m 3)) (m 15) with
      entranceOf := [104], entranceObserved := true, marked := some true }

def railX : Structure := Build.rect 108 .railwayCrossing (m 12) (m (-6)) (m 14) (m 6)

def officer : Device :=
  { Build.device 200 .humanDirection [104] with
      humanRole := some .policeOfficer, humanIndication := some .stop }
def redSignal : Device := Build.signal 201 [104] [.circularRed]
def stopSign : Device := Build.sign 202 .stopSign [104]
def railGate (lights : RailLights) (gate : GateState) : Device :=
  { Build.device 203 .railwaySignalOrGate [104] with railLights := some lights, gate := some gate }

def dt : Q := Units.milliseconds 100

/-- The subject at rest at (x, y), heading h, with the other road users, structures and devices. -/
def haltTrace (x y : Q) (h : Vec) (others : List RoadUser) (ss : List Structure) (ds : List Device) : Trace :=
  Build.trace 3 0 dt fun _k t =>
    Build.scene t (some 1) (subj x y h Q.zero :: others) ss ds

/-- The subject eastbound at 10 m/s from x0, 1 m per scene. -/
def moveTrace (x0 y : Q) (ss : List Structure) : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1) [subj (Q.add x0 (m (Int.ofNat k))) y Build.east (Units.metresPerSecond 10)] ss []

/-- `forbid` (violated): The subject, a vehicle, is at rest at the curb within twenty feet of a fire station entrance on the same side; no other road user, device or officer is in the scene: violated on the subject alone. -/
def forbidTrace : Trace := haltTrace (m (-8)) (m (-5)) Build.east [] base []

/-- `permit` (compliant): The subject drives past the fire station entrance at a speed well above the halt tolerance, within twenty feet of it. -/
def permitTrace : Trace := moveTrace (m (-8)) (m (-5)) base

/-- `idle` (not_applicable): The subject is at rest with no fire station entrance in the scene. -/
def idleTrace : Trace := haltTrace (m (-8)) (m (-5)) Build.east [] street []

/-- `blind` (unknown): The subject is at rest near a fire station entrance, but the source records no body outline for it, so its distances to the entrance and the road edges are unknown. -/
def blindTrace : Trace := haltTrace (m (-8)) (m (-5)) Build.east [] base []

/-- `branch_1` (violated): The subject is at rest at the far curb across the street from a fire station entrance, farther than twenty but within seventy-five feet of it; the road edge nearest it lies on its right and the entrance on its left.
    Westbound at the north curb, y = 5 (body y ∈ [4, 6]), x = 0: 10.2 m from the entrance. -/
def branch_1Trace : Trace := haltTrace (m 0) (m 5) Build.west [] base []

/-- `branch_2` (not_applicable): The subject is at rest at the curb on the entrance's own side, farther than twenty but within seventy-five feet of the entrance; the nearest road edge and the entrance lie on the same side of it.
    Eastbound at the south curb, x = -15 (body x ∈ [-17.5, -12.5]): about 9.5 m from the entrance. -/
def branch_2Trace : Trace := haltTrace (m (-15)) (m (-5)) Build.east [] base []

/-- `branch_3` (not_applicable): The subject is at rest within twenty feet of a fire station entrance; another vehicle on the highway is at rest directly in its path ahead within the standstill gap.
    The other vehicle (2) at x = -1: 2 m between the bodies. -/
def branch_3Trace : Trace :=
  haltTrace (m (-8)) (m (-5)) Build.east [car 2 [.motorVehicle] (m (-1)) (m (-5)) Build.east Q.zero] base []

/-- `purpose_standing_or_parking_halt` (violated): The situation of the forbid scenario: the subject is at rest with its doors closed at the place the rule names, no other road user, device or officer in the scene and no exception holding. -/
def purpose_standing_or_parking_haltTrace : Trace := haltTrace (m (-8)) (m (-5)) Build.east [] base []

/-- `purpose_standing_or_parking_move` (compliant): The same scene and place as purpose_standing_or_parking_halt, but the subject moves through the place at a speed well above the halt tolerance: it neither stands nor parks there. -/
def purpose_standing_or_parking_moveTrace : Trace := moveTrace (m (-8)) (m (-5)) base

-- Device branches: the subject at rest in the south lane at x = 0.5 (body x ∈ [-2, 3]), 0.2 m
-- from the entrance.

/-- `branch_4` (not_applicable): a police officer directs the subject's lane to stop. -/
def branch_4Trace : Trace :=
  haltTrace (cm 50) (m (-5)) Build.east [] (base ++ [laneS (m 10) false]) [officer]

/-- `branch_5` (not_applicable): a stop sign governs the lane; the subject is 2 m behind the stop
    line marking the lane's entrance, short of the intersection. -/
def branch_5Trace : Trace :=
  haltTrace (cm 50) (m (-5)) Build.east []
    (base ++ [laneS (m 10) true, junction (m 10), stopLine (m 5)]) [stopSign]

/-- `branch_6` (not_applicable): a signal shows circular red over the lane; the subject is 3 m
    behind the crosswalk marking the lane's entrance. -/
def branch_6Trace : Trace :=
  haltTrace (cm 50) (m (-5)) Build.east []
    (base ++ [laneS (m 10) true, junction (m 10), crosswalk (m 6)]) [redSignal]

/-- `branch_7` (not_applicable): a stop sign governs the lane; no mark records its entrance; the
    subject is 3 m short of the intersection. -/
def branch_7Trace : Trace :=
  haltTrace (cm 50) (m (-5)) Build.east []
    (base ++ [laneS (m 6) true, junction (m 6)]) [stopSign]

/-- `branch_8` (violated): a stop sign governs the lane; the stop line marking it lies 7.8 m behind
    the subject, which halts past it, 3 m short of the intersection: not at the stopping point. -/
def branch_8Trace : Trace :=
  haltTrace (cm 50) (m (-5)) Build.east []
    (base ++ [laneS (m 6) true, junction (m 6), stopLine (m (-10))]) [stopSign]

/-- `branch_9` (violated): a red signal governs the lane; the crosswalk marking it lies 6 m behind
    the subject, which halts past it, 3 m short of the intersection. -/
def branch_9Trace : Trace :=
  haltTrace (cm 50) (m (-5)) Build.east []
    (base ++ [laneS (m 6) true, junction (m 6), crosswalk (m (-11))]) [redSignal]

/-- `branch_10` (not_applicable): a railway signal with flashing lights (gate up) governs the lane;
    the subject halts short of the crossing. -/
def branch_10Trace : Trace :=
  haltTrace (cm 50) (m (-5)) Build.east []
    (base ++ [laneS (m 10) false, railX]) [railGate .flashing .up]

/-- `branch_11` (not_applicable): an emergency vehicle behind the subject sounds its siren; the
    library's member rule requires the subject to halt. -/
def branch_11Trace : Trace :=
  haltTrace (m (-8)) (m (-5)) Build.east
    [Build.withSignals (car 3 [.emergencyVehicle, .motorVehicle] (m (-20)) (m (-5)) Build.east Q.zero)
      fun g => { g with siren := some true }]
    base []

/-- `branch_12` (not_applicable): a railway gate is down (lights dark) over the lane; the subject
    halts short of the crossing. -/
def branch_12Trace : Trace :=
  haltTrace (cm 50) (m (-5)) Build.east []
    (base ++ [laneS (m 10) false, railX]) [railGate .dark .down]

/-- `branch_13` (violated): a railway signal is dark with its gate up over the lane: no direction
    to halt. -/
def branch_13Trace : Trace :=
  haltTrace (cm 50) (m (-5)) Build.east []
    (base ++ [laneS (m 10) false, railX]) [railGate .dark .up]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A9"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberHaltForSiren] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "branch_11" branch_11Trace .notApplicable
  , witness "branch_12" branch_12Trace .notApplicable
  , witness "branch_13" branch_13Trace .violated ]

end TrafficSpecWitness.LVMC_11_52_130_A9
