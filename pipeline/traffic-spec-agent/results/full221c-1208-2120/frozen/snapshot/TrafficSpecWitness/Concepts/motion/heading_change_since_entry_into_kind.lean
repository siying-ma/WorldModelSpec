/-
  Witnesses for drv.motion.heading_change_since_entry_into_kind.

  Geometry (the witness's own figures, +x east, +y north):
  - lane 10 (kind lane), the rectangle x 0…120 m, y 0…3.5 m, the car's own lane;
  - centre-turn-lane segments 20 (x 0…60 m) and 21 (x 60…120 m), both y 3.5…7 m, sharing the
    edge x = 60 m;
  - opposing lane 11 (kind lane), x 0…120 m, y 7…10.5 m.
  A car, track 1 (half-extent 2.25 × 0.9 × 0.75 m), observed at t = 0 … 8 s, 1 s apart. Occupancy
  is derived from the footprints. Yaw rates are set at every observation (deg/s).
  - holds: in its lane at (20, 1.75) and (30, 2.5) heading east; at t = 2 s at (40, 4) its
    footprint (y 3.1…4.9) first overlaps segment 20 (the entry); (50, 5.25) on 20; at t = 4 s at
    (60, 5.25) it overlaps 20 and 21 (the segment change, no new entry); (70, 5.25) on 21; then a
    left quarter turn: yaw rate 45 deg/s at t = 6 s ((75, 6.5), heading north-east) and t = 7 s
    ((77, 9), heading north), 0 elsewhere; (77, 14) heading north at t = 8 s. Value at t = 7, 8 s:
    45 + 45 = 90°, in [45°, 180°].
  - fails: the same entry at t = 2 s, along segments 20 and 21, then back into its lane at
    (80, 4), (90, 2.5), (100, 1.75), heading east, yaw rate 0 throughout: value 0°, below 45°.
  - blind: the holds trace with the yaw rate absent from t = 3 s on (after the entry) and
    `kin.yaw_rate` masked by the manifest: the value is unknown.
  Window of every scenario: t = 7 … 8 s (the end of the turn; before the entry the value is
  undefined).
  Instance: kind centre_turn_lane, step 1000 ms (the observations' spacing), bounds [45°, 180°]
  (a turn threshold to a half turn).
-/
import TrafficSpec.Concepts.motion.heading_change_since_entry_into_kind
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.heading_change_since_entry_into_kind

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: u ↦ 1
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about. -/
def inst : Concept.Instance :=
  { name := "drv.motion.heading_change_since_entry_into_kind@w"
    concept := "drv.motion.heading_change_since_entry_into_kind"
    literals := [("kind", "centre_turn_lane")]
    nats := []
    params := [("step", .lit (Units.milliseconds 1000) .second)]
    bounds := some (.lit (Units.degrees 45) .degree, .lit (Units.degrees 180) .degree)
  }

def instances : List Concept.Instance := [inst]

def ownLane : Structure := Build.rect 10 .lane (m 0) (m 0) (m 120) (cm 350)
def ctlA : Structure := Build.rect 20 .centreTurnLane (m 0) (cm 350) (m 60) (m 7)
def ctlB : Structure := Build.rect 21 .centreTurnLane (m 60) (cm 350) (m 120) (m 7)
def oppLane : Structure := Build.rect 11 .lane (m 0) (m 7) (m 120) (cm 1050)

def structures : List Structure := [ownLane, ctlA, ctlB, oppLane]

def ext : Q × Q × Q := (cm 225, cm 90, cm 75)
def northEast : Vec := (m 1, m 1)

/-- The car at (x, y) cm with heading `h`, speed 10 m/s, yaw rate `ω` deg/s (none: unobserved). -/
def car (xcm ycm : Int) (h : Vec) (ω : Option Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (cm xcm, cm ycm) h (Units.metresPerSecond 10) ext)
    fun k => { k with yawRate := ω }

def z : Option Q := some (Units.degrees 0)
def left45 : Option Q := some (Units.degrees 45)

/-- Holds: entry at k = 2, segment change at k = 4, left quarter turn at k = 6, 7. -/
def holdsCar (k : Nat) : RoadUser :=
  match k with
  | 0 => car 2000 175 Build.east z
  | 1 => car 3000 250 Build.east z
  | 2 => car 4000 400 Build.east z
  | 3 => car 5000 525 Build.east z
  | 4 => car 6000 525 Build.east z
  | 5 => car 7000 525 Build.east z
  | 6 => car 7500 650 northEast left45
  | 7 => car 7700 900 Build.north left45
  | _ => car 7700 1400 Build.north z

/-- Fails: entry at k = 2, segment change at k = 4, back into its lane from k = 6, no turn. -/
def failsCar (k : Nat) : RoadUser :=
  match k with
  | 0 => car 2000 175 Build.east z
  | 1 => car 3000 250 Build.east z
  | 2 => car 4000 400 Build.east z
  | 3 => car 5000 525 Build.east z
  | 4 => car 6000 525 Build.east z
  | 5 => car 7000 525 Build.east z
  | 6 => car 8000 400 Build.east z
  | 7 => car 9000 250 Build.east z
  | _ => car 10000 175 Build.east z

/-- Blind: the holds motion, the yaw rate unobserved after the entry (k ≥ 3). -/
def blindCar (k : Nat) : RoadUser :=
  if k ≥ 3 then Build.withKin (holdsCar k) fun kn => { kn with yawRate := none } else holdsCar k

/-- `holds` (compliant): Instance with kind centre_turn_lane and bounds from the turn threshold to a half turn: a car drifts from its lane into a centre turn lane, passes from one centre-turn-lane segment into the next while overlapping both, then turns left a quarter turn out of it; the value at the end of the turn lies within the bounds, counted from the first entry, not from the segment change. -/
def holdsTrace : Trace :=
  Build.trace 9 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ holdsCar k ] structures [ ]

/-- `fails` (violated): Same instance: the car drifts into the centre turn lane, travels along it and drifts back into its lane without turning; the value stays near zero, outside the bounds. -/
def failsTrace : Trace :=
  Build.trace 9 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ failsCar k ] structures [ ]

/-- `blind` (unknown): Same as holds, but the yaw rate is missing at observations after the entry onto the centre turn lane: the value is unknown. -/
def blindTrace : Trace :=
  Build.trace 9 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ blindCar k ] structures [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("u", 1)]
    expected := expected
    window := some (7000, 8000) }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"] ]

end TrafficSpecWitness.Concepts.motion.heading_change_since_entry_into_kind
