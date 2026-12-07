/-
  Witnesses for NRS_484B_253_o1.

  Geometry (witness's own figures): intersection 10 is the square x, y ∈ [-10, 10]. Lane 11 is the
  northbound approach from the south (x ∈ [0, 4], y ∈ [-60, -10], direction north, entering 10);
  lane 12 the southbound approach from the north (x ∈ [-4, 0], y ∈ [10, 60], direction south,
  entering 10). Bodies are 4 m × 2 m (half-extents 2, 1, 1).

  The subject (track 1) comes north on lane 11 at 5 m/s: at k = 0 it is on lane 11 only
  (y = -16), at k = 1 it straddles lane 11 and the intersection (y = -10: its entry), at k = 2 it is
  inside the intersection (x = -1, y = -3). Its yaw rate is observed as zero. Instants are 10 ms
  apart (positions are set per instant, not integrated), so the composed signalling rule's
  heading-change sampling is met; each lane is the only one in its direction (ordinal 1 of 1), so
  that rule's lane-change limb is decided.

  The other vehicle (track 2) comes south on lane 12 at 15 m/s, x = -2: y = 48, 33, 18. At k = 2
  it is 6 m from the intersection (≤ 15 m/s × the critical gap), and the two centres, closing at
  20 m/s with a lateral offset of 1 m, meet in about 1 s at 1 m (inside the horizon and below the
  clearance). At k = 1 the lateral offset is 4 m: no conflict.

  permit: the subject alone, left indicator on throughout: the case `left_turn_after_yielding`
  holds where it is within the intersection, and it moves there.
  branch_1: the other vehicle has entered the intersection from lane 12 (y = 20, 12, 5), its speed
  unrecorded; being within the intersection alone makes it one to yield to.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_253_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_253_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def xId : RegionId := 10
def l1 : RegionId := 11
def l2 : RegionId := 12

def body : Q × Q × Q := (m 2, m 1, m 1)

/-- The intersection and its two opposed approaches; `dirs` false drops the designated directions. -/
def structures (dirs : Bool := true) : List Structure :=
  let lane1 := Build.lane l1 [(m 0, m (-60)), (m 4, m (-60)), (m 4, m (-10)), (m 0, m (-10))]
    Build.north (ordinal := some 1) (count := some 1) (enters := some xId)
  let lane2 := Build.lane l2 [(m (-4), m 10), (m 0, m 10), (m 0, m 60), (m (-4), m 60)]
    Build.south (ordinal := some 1) (count := some 1) (enters := some xId)
  let strip (s : Structure) : Structure :=
    if dirs then s else { s with lane := s.lane.map fun li => { li with direction := none } }
  [ Build.rect xId .intersection (m (-10)) (m (-10)) (m 10) (m 10), strip lane1, strip lane2 ]

/-- The subject's position at instant k. -/
def sPos : Nat → Vec
  | 0 => (m 2, m (-16))
  | 1 => (m 2, m (-10))
  | _ => (m (-1), m (-3))

/-- The subject, moving north at 5 m/s, its yaw rate observed, its left indicator as given. -/
def subj (k : Nat) (ind : TurnIndicatorState) : RoadUser :=
  Build.withSignals
    (Build.withKin (Build.user 1 [.motorVehicle] (sPos k) Build.north (Units.metresPerSecond 5) body)
      fun kn => { kn with yawRate := some Q.zero })
    fun g => { g with turnIndicator := some ind, handSignal := some .noSignal }

/-- The opposing vehicle on lane 12, southbound at 15 m/s. -/
def other (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (m (-2), m (48 - 15 * (Int.ofNat k))) Build.south
    (Units.metresPerSecond 15) body

def leftTurn (v : Bool) : List DeclaredIntent :=
  [ { vehicle := 1, target := xId, values := [("int.left_turn", v)] } ]

/-- `forbid` (violated): s is within intersection x, the source declares int.left_turn for s at x, and s moves into its turn while v approaches x from the opposite direction about twenty metres away at fifteen metres per second; their centres approach within the conflict horizon below the conflict clearance. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 10) fun k t =>
    Build.scene t (some 1)
      [ subj k .off, other k ]
      (structures)
      [ ]
      (intents := leftTurn true)

/-- `permit` (compliant): s is within x with int.left_turn declared true and makes its left turn; no other road user is in the scene. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 10) fun k t =>
    Build.scene t (some 1)
      [ subj k .left ]
      (structures)
      [ ]
      (intents := leftTurn true)

/-- `idle` (not_applicable): s is within x and the source declares int.left_turn false for s at x (it goes straight). -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 10) fun k t =>
    Build.scene t (some 1)
      [ subj k .off ]
      (structures)
      [ ]
      (intents := leftTurn false)

/-- `blind` (unknown): As in forbid, but the designated directions of the approach carriers are not recorded, so whether v approaches from the opposite direction is unknown. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 10) fun k t =>
    Build.scene t (some 1)
      [ subj k .off, other k ]
      (structures)
      [ ]
      (intents := leftTurn true)

/-- The opposing vehicle that has entered the intersection from lane 12 (k = 1 its entry, k = 2
    inside, heading at the subject), its speed not recorded (its velocity is). -/
def entering (k : Nat) : RoadUser :=
  let p : Vec := match k with
    | 0 => (m (-2), m 20)
    | 1 => (m (-2), m 12)
    | _ => (m (-1), m 5)
  Build.withKin (Build.user 2 [.motorVehicle] p Build.south (Units.metresPerSecond 15) body)
    fun kn => { kn with speed := none }

/-- `branch_1` (violated): the opposing vehicle is already within the intersection, having come in
    from the opposite approach; its speed is unrecorded, so only its being within the intersection
    makes it one the subject must yield to. -/
def branch1Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 10) fun k t =>
    Build.scene t (some 1)
      [ subj k .off, entering k ]
      (structures)
      [ ]
      (intents := leftTurn true)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_253_o1"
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
  , witness "blind" blindTrace (.unknown []) ["st.lane_direction"]
  , witness "branch_1" branch1Trace .violated ]

end TrafficSpecWitness.NRS_484B_253_o1
