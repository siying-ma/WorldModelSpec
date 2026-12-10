/-
  Witnesses for NRS_484B_785_1a.

  Geometry (the witness's own figures, nowhere in the rule): a straight east-west way, a roadway
  (region 10) spanning y ∈ [2, 12] m and a bicycle lane (region 11) spanning y ∈ [0, 2] m, both
  x ∈ [0, 200] m. The electric scooter (track 1, half-extent 0.6 × 0.3 × 0.6 m) rides east,
  centred at y = 7 m on the roadway or y = 1 m in the bicycle lane, from x = 10 m, over three
  observations 1 s apart. Speeds: 4 m/s (below 15 mph ≈ 6.71 m/s, far above the 0.1 m/s halt
  tolerance) or 10 m/s (above 15 mph). Occupancy is derived from the polygons.
  The civil time is Monday 10:00. A regulatory sign (device 20), where present, is of code
  `bicycle_ebike_escooter_prohibited` with an unconditional legend, governing the bicycle lane.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_785_1a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_785_1a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def roadwayId : RegionId := 10
def bikeLaneId : RegionId := 11
def signId : DeviceId := 20

def roadway : Structure := Build.rect roadwayId .roadway (m 0) (m 2) (m 200) (m 12)
def bikeLane : Structure := Build.rect bikeLaneId .bicycleLaneOrPath (m 0) (m 0) (m 200) (m 2)

def mondayMorning : Env :=
  { civilTime := some { year := 2026, month := 12, day := 7, weekday := 0, minuteOfDay := 600 } }

/-- The scooter at observation `k`, centred at `y`, riding east at `speed`. -/
def scooter (k : Nat) (y : Q) (speed : Q) : RoadUser :=
  Build.user 1 [.electricScooter] (Q.add (m 10) (Q.mul speed (Q.ofInt k)), y) Build.east speed
    (cm 60, cm 30, cm 60)

/-- A sign of `code`, with `conditions`, governing `governs`. -/
def prohibitionSign (code : SignCode) (conditions : Conditions) (governs : List RegionId) : Device :=
  { Build.sign signId .regulatorySign governs with code := some code, conditions := some conditions }

def prohibitedSign : Device := prohibitionSign .bicycleEbikeEscooterProhibited {} [bikeLaneId]

/-- A three-observation ride. -/
def ride (y : Q) (speed : Q) (devices : List Device) (asmValue : Option Bool) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ scooter k y speed ]
      [ roadway, bikeLane ]
      devices
      (env := mondayMorning)
      (assumptions := match asmValue with
        | some b => [("asm.local_micromobility_ordinance", b)]
        | none => [])

/-- `permit` (compliant): An electric scooter rides along a roadway below the stated speed. -/
def permitTrace : Trace := ride (m 7) (Units.metresPerSecond 4) [] none

/-- `idle` (not_applicable): An electric scooter rides along a roadway above the stated speed. -/
def idleTrace : Trace := ride (m 7) (Units.metresPerSecond 10) [] none

/-- `blind` (unknown): An electric scooter rides along a roadway; its speed is not observed. -/
def blindTrace : Trace := ride (m 7) (Units.metresPerSecond 4) [] none

/-- `branch_1` (not_applicable): The trace declares the local ordinance assumption and a bicycle_ebike_escooter_prohibited sign whose conditions hold governs the lane the scooter rides in below the stated speed. -/
def branch_1Trace : Trace := ride (m 1) (Units.metresPerSecond 4) [prohibitedSign] (some true)

/-- `branch_2` (compliant): the scooter rides in a bicycle lane below the stated speed, no sign. -/
def branch_2Trace : Trace := ride (m 1) (Units.metresPerSecond 4) [] (some true)

/-- `branch_3` (compliant): the prohibition sign governs the lane, but the trace declares the
    ordinance assumption false. -/
def branch_3Trace : Trace := ride (m 1) (Units.metresPerSecond 4) [prohibitedSign] (some false)

/-- `branch_4` (compliant): the prohibition sign governs the lane, but its conditions (weekends
    only) do not hold on Monday. -/
def branch_4Trace : Trace :=
  ride (m 1) (Units.metresPerSecond 4)
    [prohibitionSign .bicycleEbikeEscooterProhibited
      { windows := [{ weekdays := [5, 6], startMinute := 0, endMinute := 1440 }] } [bikeLaneId]]
    (some true)

/-- `branch_5` (compliant): a sign of another code (bicycles_prohibited) governs the lane. -/
def branch_5Trace : Trace :=
  ride (m 1) (Units.metresPerSecond 4)
    [prohibitionSign .bicyclesProhibited {} [bikeLaneId]] (some true)

/-- `branch_6` (compliant): the prohibition sign governs the bicycle lane; the scooter rides on
    the roadway, which no sign governs. -/
def branch_6Trace : Trace := ride (m 7) (Units.metresPerSecond 4) [prohibitedSign] (some true)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_785_1a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant ]

end TrafficSpecWitness.NRS_484B_785_1a
