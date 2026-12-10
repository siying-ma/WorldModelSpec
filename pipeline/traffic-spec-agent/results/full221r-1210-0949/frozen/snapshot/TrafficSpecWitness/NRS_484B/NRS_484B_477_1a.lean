/-
  Witnesses for NRS_484B_477_1a.

  Geometry (the witness's own figures; none appears in the rule): `s` (track 1) is a motor vehicle,
  half-extent 2.5 m × 1 m × 0.75 m, heading east with its reference point at the origin, so its
  body spans x ∈ [-2.5, 2.5], y ∈ [-1, 1]. The alley (region 10) is a 6 m wide strip y ∈ [-3, 3].
  Long halts are sampled every 500 s from 0 s to 1500 s (spacing within half the dwell window), so
  the last observation lies 1500 s into the halt, beyond the 1200 s dwell; short ones at 0, 1, 2 s.
  The long alley (to x = 1600 m) carries the driving-through control at 1 m/s. Doors are observed closed unless the
  scene opens the curb door. Device branches add a lane (11, y ∈ [-3, 0]) that `s` occupies and
  that enters an intersection (12), with a stop line (13) or crosswalk (14) marking the lane's
  entrance 1.5 m / 2.5 m ahead of `s`'s front, or the intersection itself 2.5 m ahead; elsewhere
  the intersection lies 17.5 m ahead. The police branch adds a roadway (15) over the alley.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_477_1a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_477_1a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def half : Q × Q × Q := (cm 250, m 1, cm 75)

def decl : List (AsmId × Bool) :=
  [("asm.in_business_district", true), ("asm.local_alley_ordinance", false)]

def closed (u : RoadUser) : RoadUser := Build.withSignals u fun g => { g with doorsOpen := some [] }
def curbOpen (u : RoadUser) : RoadUser := Build.withSignals u fun g => { g with doorsOpen := some [.curb] }

/-- `s` at rest at the origin, heading east. -/
def sAtRest : RoadUser := Build.user 1 [.motorVehicle] (m 0, m 0) Build.east Q.zero half

def alleyShort : Structure := Build.rect 10 .alley (m (-30)) (m (-3)) (m 30) (m 3)
def alleyLong : Structure := Build.rect 10 .alley (m (-30)) (m (-3)) (m 1600) (m 3)

def long (f : Nat → Timestamp → Scene) : Trace := Build.trace 4 0 (Units.seconds 500) f
def short (f : Nat → Timestamp → Scene) : Trace := Build.trace 3 0 (Units.seconds 1) f

/-- `forbid` (violated): The trace declares asm.in_business_district and declares asm.local_alley_ordinance false; s at rest in an alley with every door closed throughout, the halt lasting longer than p.commercial_loading_dwell_time; no other road user, no device. -/
def forbidTrace : Trace :=
  long fun _k t =>
    Build.scene t (some 1) [closed sAtRest] [alleyShort] [] (assumptions := decl)

/-- `permit` (compliant): The same alley and declarations; s at rest with a curb-side door open, the halt begun a short while ago. -/
def permitTrace : Trace :=
  short fun _k t =>
    Build.scene t (some 1) [curbOpen sAtRest] [alleyShort] [] (assumptions := decl)

/-- `idle` (not_applicable): s at rest on a roadway, its footprint on no alley. -/
def idleTrace : Trace :=
  long fun _k t =>
    Build.scene t (some 1) [closed sAtRest]
      [ Build.rect 15 .roadway (m (-30)) (m (-3)) (m 30) (m 3)
      , Build.rect 10 .alley (m (-30)) (m 20) (m 30) (m 26) ] [] (assumptions := decl)

/-- `blind` (unknown): As forbid, but s's speed is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_halt` (violated): The trace declares asm.in_business_district and declares asm.local_alley_ordinance false; s at rest in an alley, every door closed throughout, the halt longer than p.commercial_loading_dwell_time; no other road user, no device. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  long fun _k t =>
    Build.scene t (some 1) [closed sAtRest] [alleyLong] [] (assumptions := decl)

/-- `purpose_standing_or_parking_move` (compliant): The same alley and declarations; s drives through above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  long fun k t =>
    Build.scene t (some 1)
      [closed (Build.user 1 [.motorVehicle] (m ((500 : Int) * k), m 0) Build.east (Units.metresPerSecond 1) half)]
      [alleyLong] [] (assumptions := decl)

/-- `branch_1` (violated): a curb door open throughout, but the halt runs past the loading dwell. -/
def branch1Trace : Trace :=
  long fun _k t =>
    Build.scene t (some 1) [curbOpen sAtRest] [alleyShort] [] (assumptions := decl)

/-- `branch_2` (compliant): doors closed, a halted car directly ahead with a 2 m gap holds `s` in place. -/
def branch2Trace : Trace :=
  short fun _k t =>
    Build.scene t (some 1)
      [ closed sAtRest
      , closed (Build.user 2 [.motorVehicle] (m 7, m 0) Build.east Q.zero half) ]
      [alleyShort] [] (assumptions := decl)

/-- `branch_3` (compliant): doors closed, a car coming up from behind at 5 m/s, its centre passing
    through `s`'s within 2.4 s. -/
def branch3Trace : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ closed sAtRest
      , closed (Build.user 2 [.motorVehicle] (m (-12), m 0) Build.east (Units.metresPerSecond 5) half) ]
      [alleyShort] [] (assumptions := decl)

/-- `branch_4` (compliant): doors closed, a police officer directs `s` to stop on the alley's roadway. -/
def branch4Trace : Trace :=
  short fun _k t =>
    Build.scene t (some 1) [closed sAtRest]
      [alleyShort, Build.rect 15 .roadway (m (-30)) (m (-3)) (m 30) (m 3)]
      [{ Build.device 20 .humanDirection [15] with
          humanRole := some .policeOfficer, humanIndication := some .stop }]
      (assumptions := decl)

/-- The lane `s` occupies, entering intersection 12 at its east end `xEnd`. -/
def laneTo (xEnd : Int) : Structure :=
  Build.lane 11 [(m (-30), m (-3)), (m xEnd, m (-3)), (m xEnd, m 0), (m (-30), m 0)] Build.east
    (enters := some 12)

def alleyTo (xEnd : Int) : Structure := Build.rect 10 .alley (m (-30)) (m (-3)) (m xEnd) (m 3)

/-- `branch_5` (compliant): doors closed, a stop sign governs the lane `s` occupies, `s` 1.5 m short
    of the stop line marking the lane's entrance, the intersection 17.5 m ahead. -/
def branch5Trace : Trace :=
  short fun _k t =>
    Build.scene t (some 1) [closed sAtRest]
      [ alleyTo 10, laneTo 20
      , Build.rect 12 .intersection (m 20) (m (-10)) (m 40) (m 10)
      , { Build.rect 13 .stopLine (cm 400) (m (-3)) (cm 450) (m 0) with
            entranceOf := [11], entranceObserved := true, markedBy := some .pavement } ]
      [Build.sign 20 .stopSign [11]]
      (assumptions := decl)

/-- `branch_6` (compliant): doors closed, a signal head showing circular red governs the lane `s`
    occupies, `s` 2.5 m short of the crosswalk marking the lane's entrance, the intersection 17.5 m ahead. -/
def branch6Trace : Trace :=
  short fun _k t =>
    Build.scene t (some 1) [closed sAtRest]
      [ alleyTo 10, laneTo 20
      , Build.rect 12 .intersection (m 20) (m (-10)) (m 40) (m 10)
      , { Build.rect 14 .crosswalk (m 5) (m (-3)) (m 8) (m 0) with
            entranceOf := [11], entranceObserved := true, marked := some true } ]
      [Build.signal 21 [11] [.circularRed]]
      (assumptions := decl)

/-- `branch_7` (compliant): doors closed, a stop sign governs the lane `s` occupies, no line or
    crosswalk, `s` 2.5 m short of the intersection the lane enters. -/
def branch7Trace : Trace :=
  short fun _k t =>
    Build.scene t (some 1) [closed sAtRest]
      [ alleyTo 4, laneTo 5
      , Build.rect 12 .intersection (m 5) (m (-10)) (m 25) (m 10) ]
      [Build.sign 20 .stopSign [11]]
      (assumptions := decl)

def longWindow : Option (Timestamp × Timestamp) := some (0, 1500000)
def shortWindow : Option (Timestamp × Timestamp) := some (0, 2000)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_477_1a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := longWindow)
  , witness "permit" permitTrace .compliant (window := shortWindow)
  , witness "idle" idleTrace .notApplicable (window := longWindow)
  , witness "blind" blindTrace (.unknown []) ["kin.speed"] (window := longWindow)
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated (window := longWindow)
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant (window := longWindow)
  , witness "branch_1" branch1Trace .violated (window := longWindow)
  , witness "branch_2" branch2Trace .compliant (window := shortWindow)
  , witness "branch_3" branch3Trace .compliant (window := some (0, 0))
  , witness "branch_4" branch4Trace .compliant (window := shortWindow)
  , witness "branch_5" branch5Trace .compliant (window := shortWindow)
  , witness "branch_6" branch6Trace .compliant (window := shortWindow)
  , witness "branch_7" branch7Trace .compliant (window := shortWindow) ]

end TrafficSpecWitness.NRS_484B_477_1a
