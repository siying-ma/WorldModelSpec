/-
  Witnesses for NRS_484B_223_3b.

  The highway runs east–west (x east, y north): an eastbound through lane (region 10, a lane with
  direction east) at y ∈ [−6, −2], the centre turn lane (region 11) at y ∈ [−2, 2], a westbound lane
  (region 12, direction west) at y ∈ [2, 6], all for x ∈ [−50, 300], and a driveway entrance
  (region 13) north of the highway, y ∈ [6, 30], where the forbid/permit car turns in.

  The car (track 1, a motor vehicle, half-extents 2 m × 1 m × 0.75 m) is sampled every 50 ms at
  20 m/s; each sample moves it by a step: straight (1 m), a lateral shift of 1 m while advancing 1 m
  (heading kept east, no yaw), or one of 18 left-turn steps (yaw rate 100 °/s, 5° per sample, 90° in
  all) whose headings point ever further left. Its path length grows by |dx| + |dy| per sample,
  never less than the straight-line distance.

  It starts in the through lane at (0, −4); the first lateral shift (centre y = −3, its footprint
  touching y = −2) is the observation at which it comes onto the centre turn lane, still on the
  through lane and moving east along it. The continuous stay in the centre turn lane is about
  6 m (lateral shifts) + the straight run + about 9 m of the turn until the heading change since
  entry reaches 45°: forbid ≈ 115 m (well over 200 ft = 60.96 m), permit ≈ 25 m (well under).
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_223_3b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_223_3b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- One sample's motion: displacement, heading at the sample, yaw rate at the sample. -/
structure Step where
  dx : Q
  dy : Q
  h : Vec
  yaw : Q

/-- The car's state at a sample. -/
structure St where
  pos : Vec
  h : Vec
  yaw : Q
  path : Q

def start : St := { pos := (m 0, m (-4)), h := Build.east, yaw := Q.zero, path := Q.zero }

def advance (s : St) (st : Step) : St :=
  { pos := (Q.add s.pos.1 st.dx, Q.add s.pos.2 st.dy)
    h := st.h
    yaw := st.yaw
    path := Q.add s.path (Q.add (Q.abs st.dx) (Q.abs st.dy)) }

def states (s : St) : List Step → List St
  | [] => [s]
  | x :: xs => s :: states (advance s x) xs

/-- `n` samples of 1 m straight along the unit heading `d`. -/
def straight (n : Nat) (d : Vec) : List Step :=
  List.replicate n { dx := d.1, dy := d.2, h := d, yaw := Q.zero }

/-- `n` samples advancing 1 m east and shifting `dy` sideways, heading kept east. -/
def shift (n : Nat) (dy : Q) : List Step :=
  List.replicate n { dx := m 1, dy := dy, h := Build.east, yaw := Q.zero }

/-- A left turn from east to north in 18 samples at 100 °/s. -/
def turnLeft : List Step :=
  (List.range 18).map fun i =>
    let j : Int := Int.ofNat (i + 1)
    { dx := Units.ratio (18 - j) 18, dy := Units.ratio j 18
      h := (Units.ratio (18 - j) 18, Units.ratio j 18)
      yaw := Units.degrees 100 }

def throughLane : Structure :=
  Build.lane 10 [(m (-50), m (-6)), (m 300, m (-6)), (m 300, m (-2)), (m (-50), m (-2))] Build.east
def centreTurnLane : Structure := Build.rect 11 .centreTurnLane (m (-50)) (m (-2)) (m 300) (m 2)
def opposingLane : Structure :=
  Build.lane 12 [(m (-50), m 2), (m 300, m 2), (m 300, m 6), (m (-50), m 6)] Build.west
def driveway (x : Int) : Structure := Build.rect 13 .drivewayOrAlleyEntrance (m (x - 8)) (m 6) (m (x + 8)) (m 30)

def mapAt (x : Int) : List Structure := [throughLane, centreTurnLane, opposingLane, driveway x]

def sceneOf (t : Timestamp) (s : St) (structs : List Structure) : Scene :=
  Build.scene t (some 1)
    [ Build.withKin
        (Build.user 1 [.motorVehicle] s.pos s.h (Units.metresPerSecond 20) (m 2, m 1, cm 75) (some s.path))
        (fun k => { k with yawRate := some s.yaw }) ]
    structs
    []

def mkTrace (steps : List Step) (drivewayX : Int) : Trace :=
  let sts := states start steps
  Build.trace sts.length 0 (Units.milliseconds 50) fun k t =>
    sceneOf t (sts.getD k start) (mapAt drivewayX)

/-- The last instant of a trace of `steps` samples' motion (ms). -/
def lastT (steps : List Step) : Timestamp := Int.ofNat (steps.length * 50)

/-- forbid/blind: through lane, into the centre turn lane, 100 m along it, left turn, north. -/
def forbidSteps : List Step :=
  straight 10 Build.east ++ shift 4 (m 1) ++ straight 100 Build.east ++ turnLeft ++ straight 15 Build.north

/-- permit: as forbid with 10 m along the centre turn lane. -/
def permitSteps : List Step :=
  straight 10 Build.east ++ shift 4 (m 1) ++ straight 10 Build.east ++ turnLeft ++ straight 15 Build.north

/-- idle: the through lane throughout. -/
def idleSteps : List Step := straight 60 Build.east

/-- branch_1: into the centre turn lane, 100 m along it, back into the through lane, no turn. -/
def branch1Steps : List Step :=
  straight 10 Build.east ++ shift 4 (m 1) ++ straight 100 Build.east ++ shift 4 (m (-1)) ++ straight 20 Build.east

/-- `forbid` (violated): A car moves from its through lane into the centre turn lane, travels along it for about twice 200 feet and turns left across the opposing lanes into a driveway. -/
def forbidTrace : Trace := mkTrace forbidSteps 123

/-- `permit` (compliant): The same manoeuvre with well under 200 feet travelled in the centre turn lane before the turn. -/
def permitTrace : Trace := mkTrace permitSteps 33

/-- `idle` (not_applicable): The car keeps to its through lane and never enters the centre turn lane. -/
def idleTrace : Trace := mkTrace idleSteps 123

/-- `blind` (unknown): As forbid, but the path length is not observed while the car is in the centre turn lane. -/
def blindTrace : Trace := mkTrace forbidSteps 123

/-- `branch_1` (not_applicable): The car travels about twice 200 feet in the centre turn lane and moves back into its through lane without turning: no left turn is made (the case of NRS_484B_223_3a). -/
def branch_1Trace : Trace := mkTrace branch1Steps 123

def witness (name : String) (τ : Trace) (expected : Verdict) (last : Timestamp)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_223_3b"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (lastT forbidSteps)
  , witness "permit" permitTrace .compliant (lastT permitSteps)
  , witness "idle" idleTrace .notApplicable (lastT idleSteps)
  , witness "blind" blindTrace (.unknown []) (lastT forbidSteps) ["kin.path_length"]
  , witness "branch_1" branch_1Trace .notApplicable (lastT branch1Steps) ]

end TrafficSpecWitness.NRS_484B_223_3b
