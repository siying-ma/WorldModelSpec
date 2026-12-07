/-
  Witnesses for NRS_484B_363_3.

  The map (static, every witness): an eastbound lane 10 (x -60..-5, y 0..4), an eastbound lane 12
  (x -5..80, y 0..4) continuing it, a westbound lane 11 (x -60..80, y 4..8), and a sidewalk 20
  (x -60..80, y -4..0). Zone sign 100 (school unless stated, not an end sign) governs lanes 10, 11
  and 12 unless stated; its legend is unconditional (`conditions := some {}`) unless a witness
  gives it a time window, then the scene states the civil time. A speed limit beacon 101, where a
  witness has one, governs the same three lanes and its flashing state is set per instant.

  Instants: 16 scenes, one second apart (t = 0 … 15 s). The subject 1 (a motor vehicle, 4 m × 2 m)
  drives east along y = 2 (x = -10, -5, 0 at t = 0, 1, 2), then turns left at 18 deg/s from t = 3
  to t = 12 s on a circle of radius 2 m centred at (0, 4) (heading 18° more each second), and
  drives west along y = 6 from t = 13 s. Its heading change over the 20 s window reaches
  144° ≥ 135° (p.u_turn_heading_min) first at t = 10 s: the turn is recognized there; it is under
  way (|yaw rate| = 18 > 1 deg/s, p.yaw_rate_resolution) from t = 3 to t = 12 s. A straight
  subject drives east along y = 2 at 5 m/s with zero yaw rate. A child 2 stands on the sidewalk at
  (0, -2) at the instants a witness puts it there.

  Witnesses that place a span only outside the turn speak about t = 3 … 15 s (`window`).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_363_3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_363_3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- Cosine and sine of 18·j degrees, in thousandths, j = 0 … 10. -/
def cosT : Nat → Int
  | 0 => 1000 | 1 => 951 | 2 => 809 | 3 => 588 | 4 => 309 | 5 => 0
  | 6 => -309 | 7 => -588 | 8 => -809 | 9 => -951 | _ => -1000
def sinT : Nat → Int
  | 0 => 0 | 1 => 309 | 2 => 588 | 3 => 809 | 4 => 951 | 5 => 1000
  | 6 => 951 | 7 => 809 | 8 => 588 | 9 => 309 | _ => 0

def body : Q × Q × Q := (m 2, m 1, cm 75)

/-- The subject at instant k: turning (a U-turn from t = 3 to t = 12 s) or straight. -/
def subjectAt (turning : Bool) (k : Nat) : RoadUser :=
  let mk := fun (pos : Vec) (h : Vec) (v : Q) (ω : Q) =>
    Build.withKin (Build.user 1 [.motorVehicle] pos h v body) (fun kn => { kn with yawRate := some ω })
  if !turning then
    mk (m (-10 + 5 * (k : Int)), m 2) Build.east (Units.metresPerSecond 5) Q.zero
  else if k ≤ 2 then
    mk (m (-10 + 5 * (k : Int)), m 2) Build.east (Units.metresPerSecond 5) Q.zero
  else if k ≤ 12 then
    let j := k - 2
    mk (Q.mk' (2 * sinT j) 1000, Q.sub (m 4) (Q.mk' (2 * cosT j) 1000))
       (Q.mk' (cosT j) 1000, Q.mk' (sinT j) 1000) (Units.metresPerSecond 1) (Units.degrees 18)
  else
    mk (m (-5 * ((k : Int) - 12)), m 6) Build.west (Units.metresPerSecond 5) Q.zero

def childUser : RoadUser :=
  Build.user 2 [.pedestrian, .child] (m 0, m (-2)) Build.north Q.zero (cm 25, cm 25, cm 60)

def structures : List Structure :=
  [ Build.lane 10 [(m (-60), m 0), (m (-5), m 0), (m (-5), m 4), (m (-60), m 4)] Build.east
  , Build.lane 12 [(m (-5), m 0), (m 80, m 0), (m 80, m 4), (m (-5), m 4)] Build.east
  , Build.lane 11 [(m (-60), m 4), (m 80, m 4), (m 80, m 8), (m (-60), m 8)] Build.west
  , Build.rect 20 .sidewalk (m (-60)) (m (-4)) (m 80) (m 0) ]

structure Cfg where
  turning : Bool := true
  zoneKind : ZoneKind := .school
  zoneEnd : Bool := false
  zoneGoverns : List RegionId := [10, 11, 12]
  conds : Conditions := {}
  minute : Option (Nat → Nat) := none
  beacon : Option (Nat → Bool) := none
  child : Nat → Bool := fun _ => true
  session : Bool := true
  operation : Bool := true
  pupils : Bool := true

def sceneAt (c : Cfg) (k : Nat) (t : Timestamp) : Scene :=
  let zone := Build.zoneSign 100 c.zoneGoverns c.zoneKind c.zoneEnd (some c.conds)
  let beacons : List Device := match c.beacon with
    | some f => [{ Build.device 101 .speedLimitBeacon [10, 11, 12] with flashing := some (f k) }]
    | none => []
  let env : Env := match c.minute with
    | some f => { civilTime := some { year := 2026, month := 3, day := 10, weekday := 1, minuteOfDay := f k } }
    | none => {}
  Build.scene t (some 1)
    ([subjectAt c.turning k] ++ (if c.child k then [childUser] else []))
    structures
    (zone :: beacons)
    (env := env)
    (assumptions := [("asm.school_session_day", c.session),
                     ("asm.school_operation_half_hour_period", c.operation),
                     ("asm.pupils_in_class_hours", c.pupils)])

def traceOf (c : Cfg) : Trace :=
  Build.trace 16 0 (Units.seconds 1) fun k t => sceneAt c k t

/-- The instants of the turn and after it (t = 3 … 15 s). -/
def turnWindow : Option (Timestamp × Timestamp) := some (3000, 15000)

/-- `forbid` (violated): Session day, operating period and pupils in class declared; a child stands on the sidewalk; s drives in a lane governed by a school zone sign whose conditions hold, no beacon governing it, and turns until heading the opposite way within the window while overlapping governed lanes. -/
def forbidTrace : Trace := traceOf {}

/-- `permit` (compliant): As forbid, but s drives straight through the zone and makes no turn. -/
def permitTrace : Trace := traceOf { turning := false }

/-- `idle` (not_applicable): As forbid, but no child is in the scene: exception (a); the duty is decided with no other road user present. -/
def idleTrace : Trace := traceOf { child := fun _ => false }

/-- `blind` (unknown): As forbid, but s's yaw rate is missing within the window, so neither the turn nor its being under way is known. -/
def blindTrace : Trace := traceOf {}

/-- `branch_1` (violated): As forbid, but the lane is governed by a school crossing zone sign. -/
def branch_1Trace : Trace := traceOf { zoneKind := .schoolCrossing }

/-- `branch_2` (not_applicable): s makes the same turn on a lane no school zone or school crossing zone sign governs. -/
def branch_2Trace : Trace := traceOf { zoneGoverns := [] }

/-- `branch_3` (not_applicable): A beacon governs the zone's lane, pupils in class declared, and the beacon does not flash during the turn: exception (d). -/
def branch_3Trace : Trace := traceOf { beacon := some (fun _ => false) }

/-- `branch_4` (not_applicable): The trace declares a day on which school is not in session: exception (b). -/
def branch_4Trace : Trace := traceOf { session := false }

/-- `branch_5` (not_applicable): As forbid, but the zone sign is an end sign: no zone is designated. -/
def branch_5Trace : Trace := traceOf { zoneEnd := true }

/-- `branch_6` (not_applicable): The trace declares the period outside school operation: exception (c). -/
def branch_6Trace : Trace := traceOf { operation := false }

/-- `branch_7` (violated): A dark beacon governs the zone's lanes, but pupils are not declared in class: (d) fails. -/
def branch_7Trace : Trace := traceOf { beacon := some (fun _ => false), pupils := false }

/-- `branch_8` (violated): No beacon; the sign's time window holds while the turn is under way and ends at its recognition: (e) fails. -/
def branch_8Trace : Trace :=
  traceOf { conds := { windows := [{ startMinute := 420, endMinute := 480 }] },
            minute := some (fun k => if k < 10 then 479 else 480) }

/-- `branch_9` (compliant): The beacon is dark during the turn and flashes after it, s still in the zone: the rule applies then and no turn is recognized. -/
def branch_9Trace : Trace := traceOf { beacon := some (fun k => k ≥ 13) }

/-- `branch_10` (compliant): No child during the turn; a child appears after it, s still in the zone. -/
def branch_10Trace : Trace := traceOf { child := fun k => k ≥ 13 }

/-- `branch_11` (compliant): No beacon; the sign's window does not hold during the turn and begins after it, s still in the zone. -/
def branch_11Trace : Trace :=
  traceOf { conds := { windows := [{ startMinute := 480, endMinute := 600 }] },
            minute := some (fun k => if k < 13 then 479 else 480) }

/-- `occasion_c1` (violated): s begins its turn on a zone lane and completes it on a lane outside the zone: it overlapped the zone for part of the turn. -/
def occasion_c1Trace : Trace := traceOf { zoneGoverns := [12] }

/-- `occasion_c1_outside` (not_applicable): s drives through the zone, leaves it, and only then, still within the window, makes its turn outside the zone: it overlapped the zone only before the turn began. -/
def occasion_c1_outsideTrace : Trace := traceOf { zoneGoverns := [10] }

/-- `occasion_xa` (violated): No child is in the scene when s begins its turn; a child steps onto the sidewalk while the turn is still under way: no children present for part of the turn only. -/
def occasion_xaTrace : Trace := traceOf { child := fun k => 6 ≤ k && k ≤ 8 }

/-- `occasion_xa_outside` (not_applicable): A child leaves the scene before s begins its turn, and none is present while the turn is under way. -/
def occasion_xa_outsideTrace : Trace := traceOf { child := fun k => k ≤ 1 }

/-- `occasion_xd3` (violated): A beacon governs the zone's lane, pupils in class declared; the beacon is dark when s begins its turn and starts flashing while the turn is under way. -/
def occasion_xd3Trace : Trace := traceOf { beacon := some (fun k => 6 ≤ k && k ≤ 8) }

/-- `occasion_xd3_outside` (not_applicable): The beacon flashes before s begins its turn and stops before the turn begins, staying dark throughout it. -/
def occasion_xd3_outsideTrace : Trace := traceOf { beacon := some (fun k => k ≤ 1) }

/-- `occasion_xe2` (violated): No beacon governs the zone's lane; the zone sign's time window begins while the turn is under way, so its conditions fail to hold for part of the turn only. -/
def occasion_xe2Trace : Trace :=
  traceOf { conds := { windows := [{ startMinute := 480, endMinute := 600 }] },
            minute := some (fun k => if k < 6 then 479 else 480) }

/-- `occasion_xe2_outside` (not_applicable): The zone sign's time window ends before s begins its turn, so its conditions do not hold throughout the turn though they held before it. -/
def occasion_xe2_outsideTrace : Trace :=
  traceOf { conds := { windows := [{ startMinute := 420, endMinute := 480 }] },
            minute := some (fun k => if k < 2 then 479 else 480) }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_363_3"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant
  , witness "occasion_c1" occasion_c1Trace .violated
  , witness "occasion_c1_outside" occasion_c1_outsideTrace .notApplicable (window := turnWindow)
  , witness "occasion_xa" occasion_xaTrace .violated
  , witness "occasion_xa_outside" occasion_xa_outsideTrace .notApplicable (window := turnWindow)
  , witness "occasion_xd3" occasion_xd3Trace .violated
  , witness "occasion_xd3_outside" occasion_xd3_outsideTrace .notApplicable (window := turnWindow)
  , witness "occasion_xe2" occasion_xe2Trace .violated
  , witness "occasion_xe2_outside" occasion_xe2_outsideTrace .notApplicable (window := turnWindow) ]

end TrafficSpecWitness.NRS_484B_363_3
