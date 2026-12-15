/-
  Witnesses for LVMC_11_40_140_o1.

  Geometry (+x east, +y north, metres): a sidewalk (region 10) is the strip y ∈ [0, 3] for
  x ∈ [-30, 30]; the roadway lies south of it (y < 0), the property line north (y > 3). An
  entrance (region 20, kind driveway / alley) is x ∈ [-2, 2], y ∈ [3, 8], abutting the sidewalk;
  in `branch_2` it is set back to y ∈ [4, 8], a 1 m gap short of the sidewalk.
  The rider (track 1) is 2 m long, 0.6 m wide (half-extents 1, 0.3, 0.5); it rides south along
  x = 0 out of the entrance at 2 m/s, one observation a second, so its centre goes
  12.5 → 10.5 → 8.5 → 6.5 → 4.5 → 2.5 → 0.5. Its footprint first reaches the sidewalk at
  centre 2.5 (footprint y ∈ [1.5, 3.5]): that observation is the entry. Path length is the
  cumulative distance ridden. With the reading's 5 m stop-point window, a halt at centre 4.5
  (2 m of path before the entry) counts; one at centre 12.5 (10 m before) does not.
  `idle` rides north at x = 20, from the roadway onto the sidewalk, far from the entrance.
  Every scene declares asm.in_business_or_residence_district true.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_40_140_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_40_140_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

def sidewalk : Structure := Build.rect 10 .sidewalk (m (-30)) (m 0) (m 30) (m 3)

def entrance (kind : EntranceKind) (y0 : Q) : Structure :=
  { Build.rect 20 .drivewayOrAlleyEntrance (m (-2)) y0 (m 2) (m 8) with entranceKind := some kind }

def asms : List (AsmId × Bool) := [("asm.in_business_or_residence_district", true)]

/-- One step of the rider: centre y (cm), speed (m/s), cumulative path length (m). -/
def step (ycm : Int) (v : Int) (path : Int) : Q × Q × Q := (cm ycm, mps v, m path)

def rider (cls : RoadUserClass) (x : Q) (heading : Vec) (st : Q × Q × Q) : RoadUser :=
  Build.user 1 [cls] (x, st.1) heading st.2.1 (m 1, cm 30, cm 50) (pathLength := some st.2.2)

def run (cls : RoadUserClass) (x : Q) (heading : Vec) (entr : Structure)
    (steps : List (Q × Q × Q)) : Trace :=
  Build.trace steps.length 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ rider cls x heading (steps.getD k (step 0 0 0)) ]
      [ sidewalk, entr ]
      [ ]
      (assumptions := asms)

/-- Rolling out at 2 m/s throughout, entry at the sixth observation. -/
def rollingSteps : List (Q × Q × Q) :=
  [ step 1250 2 0, step 1050 2 2, step 850 2 4, step 650 2 6, step 450 2 8, step 250 2 10
  , step 50 2 12 ]

/-- `forbid` (violated): An electric scooter emerges from a driveway entrance and rolls onto the sidewalk area across it without coming to rest. -/
def forbidTrace : Trace :=
  run .electricScooter (m 0) Build.south (entrance .driveway (m 3)) rollingSteps

/-- `permit` (compliant): The scooter comes to rest just short of the sidewalk, then rides onto it across the driveway. -/
def permitTrace : Trace :=
  run .electricScooter (m 0) Build.south (entrance .driveway (m 3))
    [ step 1050 2 0, step 850 2 2, step 650 2 4, step 450 0 6, step 450 0 6, step 250 2 8
    , step 50 2 10 ]

/-- `idle` (not_applicable): A bicycle rides from the roadway onto a sidewalk away from any driveway or alley entrance. -/
def idleTrace : Trace :=
  run .bicycle (m 20) Build.north (entrance .driveway (m 3))
    [ step (-650) 2 0, step (-450) 2 2, step (-250) 2 4, step (-50) 2 6, step 150 2 8 ]

/-- `blind` (unknown): A bicycle emerges from an alley onto the sidewalk, but its speed is not observed in the stretch before the sidewalk, so a halt cannot be found or excluded. -/
def blindTrace : Trace :=
  run .bicycle (m 0) Build.south (entrance .alley (m 3)) rollingSteps

/-- `branch_1` (violated): The bicycle halts well back in the alley, farther than the stop-point tolerance from the sidewalk, then rides onto the sidewalk without halting again. -/
def branch_1Trace : Trace :=
  run .bicycle (m 0) Build.south (entrance .alley (m 3))
    [ step 1250 0 0, step 1250 0 0, step 1050 2 2, step 850 2 4, step 650 2 6, step 450 2 8
    , step 250 2 10, step 50 2 12 ]

/-- `branch_2` (violated): An electric bicycle leaves a driveway entrance set back slightly from the sidewalk and, at the next observation, is on the sidewalk without having halted: the entrance is overlapped only at the observation before the entry, so the duty is engaged through the just-left entrance. -/
def branch_2Trace : Trace :=
  run .electricBicycle (m 0) Build.south (entrance .driveway (m 4)) rollingSteps

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_40_140_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 7000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated ]

end TrafficSpecWitness.LVMC_11_40_140_o1
