/-
  Witnesses for NRS_484B_587_1.

  Geometry (metres, +x east, +y north), three observations 1 s apart:
  - h (10): controlled-access region, x ∈ [0, 20], y ∈ [0, 100].
  - rE (11): ramp lane lying on h (ways [10]), x ∈ [0, 4], y ∈ [0, 30] — the entrance lane.
  - rX (12): ramp lane lying on h (ways [10]), x ∈ [0, 4], y ∈ [70, 100] — the exit lane.
  - frontage road (13): roadway east of h, x ∈ [21, 40], y ∈ [0, 100].
  - h2 (20): an ordinary highway, x ∈ [100, 120]; rH2 (21): ramp lane lying on h2.
  - surface street (30): roadway x ∈ [190, 210].
  - signs: regulatory signs of code entrance (100) / exit (101), legend with no conditions.
  The car (track 1, motor vehicle) has half-extent 2 m × 1 m; its footprint overlaps h only once
  its reference point is within 2 m of h's edge along its heading. Every crossing lands at least
  2 m inside the region or 2 m clear of it.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_587_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_587_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The value of the k-th observation among three. -/
def at3 (a b c : Int) (k : Nat) : Q :=
  match k with
  | 0 => m a
  | 1 => m b
  | _ => m c

def hId : RegionId := 10
def rEId : RegionId := 11
def rXId : RegionId := 12

def hwy : Structure := Build.rect hId .controlledAccess (m 0) (m 0) (m 20) (m 100)
def rampE : Structure := { Build.rect rEId .rampLane (m 0) (m 0) (m 4) (m 30) with ways := some [hId] }
def rampX : Structure := { Build.rect rXId .rampLane (m 0) (m 70) (m 4) (m 100) with ways := some [hId] }
def frontage : Structure := Build.rect 13 .roadway (m 21) (m 0) (m 40) (m 100)
def hwy2 : Structure := Build.rect 20 .highway (m 100) (m 0) (m 120) (m 100)
def ramp2 : Structure := { Build.rect 21 .rampLane (m 100) (m 0) (m 104) (m 30) with ways := some [20] }
def street : Structure := Build.rect 30 .roadway (m 190) (m 0) (m 210) (m 100)

def structures : List Structure := [hwy, rampE, rampX, frontage, hwy2, ramp2, street]

def regSign (id : DeviceId) (governs : List RegionId) (code : SignCode) : Device :=
  { Build.sign id .regulatorySign governs with code := some code, conditions := some {} }

def car (x y : Q) (heading : Vec) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, y) heading (Units.metresPerSecond 8) (m 2, m 1, m 1)

/-- `forbid` (violated): A car on a frontage road crosses directly onto the controlled-access region h through a gap in the fence: at its entry it overlaps no ramp lane; an entrance sign governs a ramp lane lying on h elsewhere. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (at3 25 17 12 k) (m 50) Build.west ]
      structures
      [ regSign 100 [rEId] .entrance ]

/-- `permit` (compliant): A car enters h through a ramp lane lying on h governed by a regulatory sign of code entrance: at its entry observation it overlaps that ramp lane. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m 2) (at3 (-5) 3 11 k) Build.north ]
      structures
      [ regSign 100 [rEId] .entrance ]

/-- `idle` (not_applicable): A car travels on a surface street and never enters or leaves a controlled-access region. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m 200) (at3 40 48 56 k) Build.north ]
      structures
      [ regSign 100 [rEId] .entrance ]

/-- `blind` (unknown): Entrance signs govern a ramp lane lying on h; the car's occupancy of h is unobserved, so whether it enters h, and where, is unknown. -/
def blindTrace : Trace := permitTrace

/-- `branch_1` (compliant): A car leaves h by an exit ramp lane lying on h governed by a regulatory sign of code exit: at the last observation at which it was on h it overlapped that exit lane. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m 2) (at3 84 92 106 k) Build.north ]
      structures
      [ regSign 101 [rXId] .exit ]

/-- `branch_2` (violated): A car leaves h directly onto a frontage road: at the last observation at which it was on h it overlapped no ramp lane, though an exit sign governs a ramp lane lying on h elsewhere. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (at3 12 17 25 k) (m 50) Build.east ]
      structures
      [ regSign 101 [rXId] .exit ]

/-- `branch_3` (not_applicable): A car crosses onto h through a gap in the fence; the only entrance sign of the scene governs a ramp lane lying on another highway, not on h, and no ramp lane lying on h is governed by an entrance or exit sign: no device gives notice of h's access points. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (at3 25 17 12 k) (m 50) Build.west ]
      structures
      [ regSign 100 [21] .entrance ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_587_1"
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
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_587_1
