/-
  Witnesses for NRS_484B_260.

  Geometry (metres, +x east, +y north), every figure the witness's own:
  - highway h (10): x ∈ [-200, 200], y ∈ [-6, 16];
  - roadway r (11): x ∈ [-50, 200], y ∈ [0, 10], on h; roadway r0 (15): x ∈ [-200, -50], y ∈ [0, 10],
    on h (the roadway r continues);
  - lane 1 (12): y ∈ [0, 5] (eastbound), lane 2 (13): y ∈ [5, 10] (westbound), x ∈ [-50, 200], on h;
  - driveway entrance e (14): x ∈ [-3, 3], y ∈ [-4, 0], on h, south of r, kind driveway, private true
    (not recorded in `blind`).
  Cars: half-length 2.3 m, half-width 0.9 m. Instants 0, 1, 2 s. s (track 1) heads north out of e;
  its footprint first overlaps r at t = 1 s. v (track 2) is another car on a lane of h.
  Reading: halt tolerance 0.1 m/s, critical gap 5 s, conflict clearance 2.5 m.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_260
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_260

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- One of three values by instant index. -/
def at3 {α : Type} (a b c : α) (k : Nat) : α :=
  match k with
  | 0 => a
  | 1 => b
  | _ => c

def carExtent : Q × Q × Q := (cm 230, cm 90, cm 75)

def car (track : TrackId) (x y : Q) (heading : Vec) (speed : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, y) heading speed carExtent

/-- The highway itself lies on no other way (recorded, so that a region of unknown kind is decided). -/
def highwayH : Structure := { Build.rect 10 .highway (m (-200)) (m (-6)) (m 200) (m 16) with ways := some [] }
def roadwayR : Structure := { Build.rect 11 .roadway (m (-50)) (m 0) (m 200) (m 10) with ways := some [10] }
def roadwayR0 : Structure := { Build.rect 15 .roadway (m (-200)) (m 0) (m (-50)) (m 10) with ways := some [10] }
def lane1 : Structure := { Build.rect 12 .lane (m (-50)) (m 0) (m 200) (m 5) with ways := some [10] }
def lane2 : Structure := { Build.rect 13 .lane (m (-50)) (m 5) (m 200) (m 10) with ways := some [10] }
def entrance (priv : Option Bool) : Structure :=
  { Build.rect 14 .drivewayOrAlleyEntrance (m (-3)) (m (-4)) (m 3) (m 0) with
      ways := some [10], entranceKind := some .driveway, privateWay := priv }

def structures (priv : Option Bool) : List Structure :=
  [highwayH, roadwayR, roadwayR0, lane1, lane2, entrance priv]

/-- s pulling out of e northward at 3 m/s: centre y = -3, 0, 3 (footprint in e only, then in e and r,
    then in r only). -/
def sOut (k : Nat) : RoadUser :=
  car 1 (m 0) (at3 (cm (-300)) (m 0) (cm 300) k) Build.north (Units.metresPerSecond 3)

/-- v westbound in lane 2 at y = 6.5, 12 m/s, x = 36, 24, 12: at t = 1 s it is 25 m from s and
    closes on it to about 0.5 m in about 2 s. -/
def vNear (k : Nat) : RoadUser :=
  car 2 (at3 (m 36) (m 24) (m 12) k) (cm 650) Build.west (Units.metresPerSecond 12)

/-- v westbound in lane 2 about 150 m away: closest approach more than 10 s ahead. -/
def vFar (k : Nat) : RoadUser :=
  car 2 (at3 (m 162) (m 150) (m 138) k) (cm 650) Build.west (Units.metresPerSecond 12)

/-- `forbid` (violated): s leaves a private driveway entrance (private true) and its footprint enters the roadway of h at 3 m/s while a vehicle on a lane of h, 25 m away at 12 m/s, closes on s with closest approach 1 m in 2 s. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sOut k, vNear k] (structures (some true)) []

/-- `permit` (compliant): Same, but the only vehicle on h is 150 m away: no approach within the critical gap; s enters and turns onto h. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sOut k, vFar k] (structures (some true)) []

/-- `idle` (not_applicable): s travels along the roadway of h, having entered it from another roadway, not from a private entrance.
    s eastbound in lane 1 at 10 m/s, x = -60, -50, -40: on r0, then across r0 and r, then on r. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [car 1 (at3 (m (-60)) (m (-50)) (m (-40)) k) (cm 250) Build.east (Units.metresPerSecond 10)]
      (structures (some true)) []

/-- `blind` (unknown): As forbid, but the private attribute of the entrance s leaves is not recorded, so whether s comes from a private way is unknown. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sOut k, vNear k] (structures none) []

/-- `branch_1` (compliant): No other road user is present; s enters h from the private entrance: the duty binds the subject alone and is met. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sOut k] (structures (some true)) []

/-- `branch_2` (compliant): s has entered r with its front and halts there at rest while an approaching vehicle passes: a subject at rest grants precedence.
    s centre y = -4, -1, -1 (at rest from t = 1 s, front 1.3 m into r); v eastbound in lane 1 at
    y = 1, 12 m/s, x = -36, -24, -12: closest centre distance 2 m within 2 s. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m 0) (at3 (m (-4)) (m (-1)) (m (-1)) k) Build.north
          (at3 (Units.metresPerSecond 3) (m 0) (m 0) k)
      , car 2 (at3 (m (-36)) (m (-24)) (m (-12)) k) (m 1) Build.east (Units.metresPerSecond 12) ]
      (structures (some true)) []

/-- `branch_3` (violated): s pulls out of e briskly (6 m/s) and is clear of e at the observation it
    first overlaps r (centre y = -2.4, 3.6, 9.6), while v westbound in lane 2 (y = 8.4, x = 21.6,
    9.6, -2.4, 12 m/s) is on a collision course with it at t = 1 s. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m 0) (at3 (cm (-240)) (cm 360) (cm 960) k) Build.north (Units.metresPerSecond 6)
      , car 2 (at3 (cm 2160) (cm 960) (cm (-240)) k) (cm 840) Build.west (Units.metresPerSecond 12) ]
      (structures (some true)) []

/-- `branch_4` (not_applicable): s was not on the entrance at the observation before its entry: it
    reaches e and r at the same observation (centre y = -7, -1, 5, 6 m/s), with v approaching
    (westbound in lane 2, y = 7.5, x = 29, 17, 5): the record's reading of "from a private way"
    (the entrance overlapped at the observation before the entry) does not hold. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m 0) (at3 (m (-7)) (m (-1)) (m 5) k) Build.north (Units.metresPerSecond 6)
      , car 2 (at3 (m 29) (m 17) (m 5) k) (cm 750) Build.west (Units.metresPerSecond 12) ]
      (structures (some true)) []

/-- `branch_5` (violated): s enters r and pauses at rest at its edge (centre y = -4, -1, 0; speeds 3,
    0, 2 m/s), then pulls further onto r while still on it at t = 2 s as v (eastbound in lane 1,
    y = 2.5, x = -48, -36, -24, 12 m/s) closes on it to about 1.5 m: the duty runs at every
    observation s stays on r after its entry, not at the entry alone. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m 0) (at3 (m (-4)) (m (-1)) (m 0) k) Build.north
          (at3 (Units.metresPerSecond 3) (m 0) (Units.metresPerSecond 2) k)
      , car 2 (at3 (m (-48)) (m (-36)) (m (-24)) k) (cm 250) Build.east (Units.metresPerSecond 12) ]
      (structures (some true)) []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_260"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 2000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.driveway_or_alley_entrance"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .violated ]

end TrafficSpecWitness.NRS_484B_260
