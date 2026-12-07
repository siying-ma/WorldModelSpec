/-
  Witnesses for NRS_484B_440_1_o2.

  Geometry (the witnesses' own figures; none appears in the rule). World frame +x east, +y north;
  every vehicle heads east, so its left is +y. A straight highway h (id 10) spans x ∈ [-60, 60],
  y ∈ [-3, 15]; on it a roadway r (11) spans y ∈ [0, w] (w = 7 m, or 10 m for branch_4/5), with a
  right road edge (12) the strip y ∈ [-0.2, 0] and a left road edge (13) the strip y ∈ [w, w + 0.2],
  both lying on h. Vehicles are 4.5 m × 2 m (half-extents 2.25, 1, 0.75), not disabled, doors
  closed, unless stated. The district assumption is false (rural) in every scene.

  forbid / purpose halt: s (1) at (0, 1.3): its right side 0.3 m from the right edge; u (2) at rest
  at (0, 4.3), abreast on its left with a 1 m lateral gap; the left edge 4.7 m from s. Both sides
  under 3 m → violated.
  permit: s at (0, 1.5), 4.5 m clear to the left edge, nobody abreast → compliant.
  idle: s drives east at 10 m/s → not applicable.
  blind: s at rest mid-roadway (0, 3.5), 2.5 m to each edge, road-edge kind masked → unknown.
  Junction (branch_1, 15, 16): the roadway ends at x = 0, an intersection (16) spans x ∈ [0, 14];
  lanes 14 (y ∈ [0, 3.5]) and 15 (y ∈ [3.5, 7]) head east and enter 16; a stop line (17) at
  x ∈ [-1.2, -0.9] marks both entrances; s at (-4, 1.3) and u at (-4, 4.3), fronts 0.55 m short of
  the line.
  Traces: three scenes 1 s apart unless stated; the long disabled witness six scenes 900 s apart.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_440_1_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_440_1_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asmRural : List (AsmId × Bool) := [("asm.in_business_or_residence_district", false)]

/-- A vehicle heading east, not disabled, doors closed. -/
def veh (track : TrackId) (x y : Q) (speed : Q) : RoadUser :=
  let u := Build.user track [.motorVehicle] (x, y) Build.east speed (cm 225, m 1, cm 75)
  { u with disabled := some false, sig := { u.sig with doorsOpen := some [] } }

def highway : Structure := Build.rect 10 .highway (m (-60)) (m (-3)) (m 60) (m 15)
def roadwayW (x1 w : Q) : Structure := { Build.rect 11 .roadway (m (-60)) (m 0) x1 w with ways := some [10] }
def rightEdge (x1 : Q) : Structure := { Build.rect 12 .roadEdge (m (-60)) (cm (-20)) x1 (m 0) with ways := some [10] }
def leftEdge (x1 w : Q) : Structure := { Build.rect 13 .roadEdge (m (-60)) w x1 (Q.add w (cm 20)) with ways := some [10] }

/-- The straight road of width `w`. -/
def road (w : Q) : List Structure := [highway, roadwayW (m 60) w, rightEdge (m 60), leftEdge (m 60) w]

/-- The junction: the roadway ending at an intersection, two lanes entering it, a stop line. -/
def junction : List Structure :=
  [ highway, roadwayW (m 0) (m 7), rightEdge (m 0), leftEdge (m 0) (m 7)
  , { Build.rect 16 .intersection (m 0) (m 0) (m 14) (m 7) with ways := some [10] }
  , Build.lane 14 [(m (-60), m 0), (m 0, m 0), (m 0, cm 350), (m (-60), cm 350)] Build.east (enters := some 16)
  , Build.lane 15 [(m (-60), cm 350), (m 0, cm 350), (m 0, m 7), (m (-60), m 7)] Build.east (enters := some 16)
  , { Build.rect 17 .stopLine (cm (-120)) (m 0) (cm (-90)) (m 7) with entranceOf := [14, 15], entranceObserved := true } ]

def sceneOf (structures : List Structure) (users : List RoadUser) (devices : List Device := []) (t : Timestamp) : Scene :=
  Build.scene t (some 1) users structures devices (assumptions := asmRural)

/-- A static trace: three scenes 1 s apart. -/
def static3 (structures : List Structure) (users : List RoadUser) (devices : List Device := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneOf structures users devices t

-- The base pair of forbid: s right side 0.3 m from the right edge, u at rest abreast on the left 1 m away.
def sBase : RoadUser := veh 1 (m 0) (cm 130) (m 0)
def uBase : RoadUser := veh 2 (m 0) (cm 430) (m 0)

/-- `forbid` (violated): Rural highway (asm false); s, not disabled, standing on a 7 m roadway with its right side 0.3 m from the right edge; vehicle u at rest abreast of s on its left with a 1 m lateral gap; no device, no officer, nothing in s's path. -/
def forbidTrace : Trace := static3 (road (m 7)) [sBase, uBase]

/-- `permit` (compliant): Rural highway; s standing at the right edge of a 7 m roadway, 4.5 m clear to the left edge, no road user abreast. -/
def permitTrace : Trace := static3 (road (m 7)) [veh 1 (m 0) (cm 150) (m 0)]

/-- `idle` (not_applicable): Rural highway; s drives along the roadway and never halts. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf (road (m 7)) [veh 1 (m (10 * (k : Int))) (cm 150) (Units.metresPerSecond 10)] [] t

/-- `blind` (unknown): Rural highway; s standing mid-roadway, no road user abreast, the roadway edges not observed. -/
def blindTrace : Trace := static3 (road (m 7)) [veh 1 (m 0) (cm 350) (m 0)]

/-- `branch_1` (not_applicable): s and u halted abreast on the roadway, each at the stopping place of an approach carrier governed by a signal head displaying circular_red. -/
def branch_1Trace : Trace :=
  static3 junction [veh 1 (m (-4)) (cm 130) (m 0), veh 2 (m (-4)) (cm 430) (m 0)]
    [Build.signal 30 [14, 15] [.circularRed]]

/-- `purpose_standing_or_parking_halt` (violated): Rural highway (asm false); s, not disabled, with its right side 0.3 m from the right roadway edge and vehicle u at rest abreast on its left 1 m away, no device, nothing in s's path: s at rest with its doors closed. -/
def purpose_standing_or_parking_haltTrace : Trace := static3 (road (m 7)) [sBase, uBase]

/-- `purpose_standing_or_parking_move` (not_applicable): The same scene; s moves along the roadway at 2 m/s beside u. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf (road (m 7)) [veh 1 (m (2 * (k : Int))) (cm 130) (Units.metresPerSecond 2), uBase] [] t

-- branch_2 (violated): mirror of forbid — s 0.3 m from the left edge, u at rest abreast on its right 1 m away.
def branch_2Trace : Trace := static3 (road (m 7)) [veh 1 (m 0) (cm 570) (m 0), veh 2 (m 0) (cm 270) (m 0)]

-- branch_3 (compliant): mirror of permit — s at the left edge, 4.5 m clear to the right edge.
def branch_3Trace : Trace := static3 (road (m 7)) [veh 1 (m 0) (cm 550) (m 0)]

-- branch_4 (compliant): 10 m roadway; u at rest abreast on s's left 1 m away, 3.5 m clear to the right edge.
def branch_4Trace : Trace := static3 (road (m 10)) [veh 1 (m 0) (cm 450) (m 0), veh 2 (m 0) (cm 750) (m 0)]

-- branch_5 (compliant): 10 m roadway; u at rest abreast on s's right 1 m away, 3.5 m clear to the left edge.
def branch_5Trace : Trace := static3 (road (m 10)) [veh 1 (m 0) (cm 550) (m 0), veh 2 (m 0) (cm 250) (m 0)]

-- branch_6 (compliant): forbid's geometry, but u is moving (5 m/s, pulling away) and so does not narrow the left side.
def branch_6Trace : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    sceneOf (road (m 7)) [sBase, veh 2 (m 1) (cm 430) (Units.metresPerSecond 5)] [] t

-- branch_7 (compliant): u at rest on the left 1 m across but 10 m behind s, not abreast.
def branch_7Trace : Trace := static3 (road (m 7)) [sBase, veh 2 (m (-10)) (cm 430) (m 0)]

-- branch_8 (not_applicable): forbid plus vehicle v at rest in s's path ahead, 2 m between the bodies (queued).
def branch_8Trace : Trace := static3 (road (m 7)) [sBase, uBase, veh 3 (cm 650) (cm 130) (m 0)]

-- branch_9 (violated): forbid plus vehicle v at rest in s's path ahead, 10 m between the bodies (not queued).
def branch_9Trace : Trace := static3 (road (m 7)) [sBase, uBase, veh 3 (cm 1450) (cm 130) (m 0)]

-- branch_10 (not_applicable): forbid plus vehicle v closing on s from behind in its line at 10 m/s (conflict).
def branch_10Trace : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    sceneOf (road (m 7)) [sBase, uBase, veh 3 (m (-12)) (cm 130) (Units.metresPerSecond 10)] [] t

-- branch_11 (violated): forbid plus vehicle v passing s 3.7 m to its right at 10 m/s (approach, no conflict).
def branch_11Trace : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    sceneOf (road (m 7)) [sBase, uBase, veh 3 (m (-12)) (cm (-240)) (Units.metresPerSecond 10)] [] t

def humanDir (role : HumanRole) (ind : HumanIndication) : Device :=
  { Build.device 30 .humanDirection [11] with humanRole := some role, humanIndication := some ind }

-- branch_12 (not_applicable): forbid plus a police officer directing stop over the roadway.
def branch_12Trace : Trace := static3 (road (m 7)) [sBase, uBase] [humanDir .policeOfficer .stop]

-- branch_13 (violated): forbid plus a flagger (no police officer) directing stop over the roadway.
def branch_13Trace : Trace := static3 (road (m 7)) [sBase, uBase] [humanDir .flagger .stop]

-- branch_14 (violated): forbid plus a police officer directing proceed over the roadway.
def branch_14Trace : Trace := static3 (road (m 7)) [sBase, uBase] [humanDir .policeOfficer .proceed]

-- branch_15 (not_applicable): the junction of branch_1, the lanes governed by a stop sign.
def branch_15Trace : Trace :=
  static3 junction [veh 1 (m (-4)) (cm 130) (m 0), veh 2 (m (-4)) (cm 430) (m 0)]
    [Build.sign 30 .stopSign [14, 15]]

-- branch_16 (violated): the junction of branch_1, the signal head showing circular_green.
def branch_16Trace : Trace :=
  static3 junction [veh 1 (m (-4)) (cm 130) (m 0), veh 2 (m (-4)) (cm 430) (m 0)]
    [Build.signal 30 [14, 15] [.circularGreen]]

def railway (lights : RailLights) (gate : GateState) : Device :=
  { Build.device 30 .railwaySignalOrGate [11] with railLights := some lights, gate := some gate }

-- branch_17 (not_applicable): forbid plus a railway signal over the roadway, lights flashing, gate up.
def branch_17Trace : Trace := static3 (road (m 7)) [sBase, uBase] [railway .flashing .up]

-- branch_18 (not_applicable): forbid plus a railway gate over the roadway down, lights dark.
def branch_18Trace : Trace := static3 (road (m 7)) [sBase, uBase] [railway .dark .down]

-- branch_19 (violated): forbid plus an inactive railway signal and gate over the roadway (lights dark, gate up).
def branch_19Trace : Trace := static3 (road (m 7)) [sBase, uBase] [railway .dark .up]

def sDisabled : RoadUser := { sBase with disabled := some true }

-- branch_20 (not_applicable): forbid with s disabled, at rest for 2 s only (temporarily left).
def branch_20Trace : Trace := static3 (road (m 7)) [sDisabled, uBase]

-- branch_21 (violated): forbid with s disabled and at rest for 4500 s, beyond the removal time.
def branch_21Trace : Trace :=
  Build.trace 6 0 (Units.seconds 900) fun _k t => sceneOf (road (m 7)) [sDisabled, uBase] [] t

/-- The instants a trace speaks about: all of them. -/
def fullWindow (τ : Trace) : Option (Timestamp × Timestamp) :=
  match τ.head?, τ.getLast? with
  | some a, some b => some (a.t, b.t)
  | _, _ => none

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_440_1_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := fullWindow τ
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.road_edge"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .notApplicable
  , witness "branch_13" branch_13Trace .violated
  , witness "branch_14" branch_14Trace .violated
  , witness "branch_15" branch_15Trace .notApplicable
  , witness "branch_16" branch_16Trace .violated
  , witness "branch_17" branch_17Trace .notApplicable
  , witness "branch_18" branch_18Trace .notApplicable
  , witness "branch_19" branch_19Trace .violated
  , witness "branch_20" branch_20Trace .notApplicable
  , witness "branch_21" branch_21Trace .violated ]

end TrafficSpecWitness.NRS_484B_440_1_o2
