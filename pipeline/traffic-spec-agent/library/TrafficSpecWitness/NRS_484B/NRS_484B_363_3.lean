/-
  Witnesses for NRS_484B_363_3.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - the zone's street: highway region 100, x ∈ [-200, 200] m, y ∈ [-9, 9]; a parallel street,
    highway region 200, y ∈ [30, 50] (no lanes);
  - sidewalks 101 (y ∈ [-9, -5]) and 102 (y ∈ [5, 9]), both on way 100;
  - lanes on way 100, split at x = zx (100 m unless stated): 1 eastbound y ∈ [-5, 0] and
    2 westbound y ∈ [0, 5] west of zx; 3 eastbound and 4 westbound east of zx;
  - zone sign 50 (school, not an end sign, legend unconditional unless stated) governing lanes
    1 and 2 unless stated; beacon 60, where present, governing the same lanes;
  - s (track 1), half extents 2 × 1 × 0.75 m, drives east at y = -3 from x = -36 (4 m/s), and
    from t = 9 s to t = 15 s turns left on a circle of radius 3 m centred at the origin, yaw
    rate 30 deg/s at t = 10 … 15 s, ending westbound at y = 3. The heading change over the
    20 s window reaches 150 deg at t = 14 s (120 at 13 s): the turn is recognized at 14 s,
    the instant every witness judges (`window`). Under way: t = 10 … 14 s.
  - the child (track 9), half extents 0.3 × 0.3 × 0.6 m, stands on sidewalk 101 at (-10, -7)
    unless stated: abreast of lane 1 (gap along zero), on way 100.
  25 observations at 1 s.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_363_3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_363_3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mm (n : Int) : Q := Units.millimetres n
def u (n : Int) : Q := Units.ratio n 1000

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

/-- Positions on the turning circle, every 30 deg from heading east to heading west. -/
def arcPos : Nat → Vec
  | 0 => (mm 0, mm (-3000))
  | 1 => (mm 1500, mm (-2598))
  | 2 => (mm 2598, mm (-1500))
  | 3 => (mm 3000, mm 0)
  | 4 => (mm 2598, mm 1500)
  | 5 => (mm 1500, mm 2598)
  | _ => (mm 0, mm 3000)

def arcHeading : Nat → Vec
  | 0 => (u 1000, u 0)
  | 1 => (u 866, u 500)
  | 2 => (u 500, u 866)
  | 3 => (u 0, u 1000)
  | 4 => (u (-500), u 866)
  | 5 => (u (-866), u 500)
  | _ => (u (-1000), u 0)

/-- s at observation k: turning (`turn`) or driving straight; yaw rate absent during the turn
    where `yawKnown` is false. -/
def subject (turn yawKnown : Bool) (k : Nat) : RoadUser :=
  let straight : RoadUser :=
    Build.user 1 [.motorVehicle] (m (-36 + 4 * (k : Int)), m (-3)) Build.east (m 4) (m 2, m 1, cm 75)
  let base : RoadUser :=
    if !turn || k < 9 then straight
    else if k ≤ 15 then
      Build.user 1 [.motorVehicle] (arcPos (k - 9)) (arcHeading (k - 9)) (m 2) (m 2, m 1, cm 75)
    else
      Build.user 1 [.motorVehicle] (m (-4 * ((k : Int) - 15)), m 3) Build.west (m 4) (m 2, m 1, cm 75)
  let yaw : Option Q :=
    if turn && 10 ≤ k && k ≤ 15 then (if yawKnown then some (Units.degrees 30) else none)
    else some Q.zero
  Build.withKin base fun kn => { kn with yawRate := yaw }

def child (p : Vec) : RoadUser :=
  Build.user 9 [.pedestrian, .child] p Build.north Q.zero (cm 30, cm 30, cm 60)

def structures (zx : Q) : List Structure :=
  [ Build.rect 100 .highway (m (-200)) (m (-9)) (m 200) (m 9)
  , Build.rect 200 .highway (m (-200)) (m 30) (m 200) (m 50)
  , { Build.rect 101 .sidewalk (m (-200)) (m (-9)) (m 200) (m (-5)) with ways := some [100] }
  , { Build.rect 102 .sidewalk (m (-200)) (m 5) (m 200) (m 9) with ways := some [100] }
  , { Build.lane 1 (box (m (-200)) (m (-5)) zx (m 0)) Build.east with ways := some [100] }
  , { Build.lane 2 (box (m (-200)) (m 0) zx (m 5)) Build.west with ways := some [100] }
  , { Build.lane 3 (box zx (m (-5)) (m 200) (m 0)) Build.east with ways := some [100] }
  , { Build.lane 4 (box zx (m 0) (m 200) (m 5)) Build.west with ways := some [100] } ]

def civil (secondOfDay : Nat) : CivilTime :=
  { year := 2026, month := 3, day := 10, weekday := 1, minuteOfDay := secondOfDay / 60 }

/-- The scenario family: every witness below is this trace with some of its options changed. -/
def mkTrace (turn : Bool := true) (yawKnown : Bool := true)
    (kind : ZoneKind := .school) (isEnd : Bool := false) (governed : List RegionId := [1, 2])
    (zx : Q := m 100) (conds : Conditions := {}) (clock : Option Nat := none)
    (beacon : Option (Nat → Bool) := none)
    (childAt : Nat → Option Vec := fun _ => some (m (-10), m (-7)))
    (session : Bool := true) (operation : Bool := true) (pupils : Bool := true) : Trace :=
  Build.trace 25 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      (subject turn yawKnown k :: (match childAt k with | some p => [child p] | none => []))
      (structures zx)
      (Build.zoneSign 50 governed kind isEnd (some conds) ::
        (match beacon with
         | some f => [{ Build.device 60 .speedLimitBeacon governed with flashing := some (f k) }]
         | none => []))
      (env := { civilTime := clock.map fun s0 => civil (s0 + k) })
      (assumptions := [("asm.school_session_day", session),
                       ("asm.school_operation_half_hour_period", operation),
                       ("asm.pupils_in_class_hours", pupils)])

/-- `forbid` (violated): Session day, operating period and pupils in class declared; a child stands on the sidewalk of the zone's street (the sidewalk lies on the highway region the zone's lanes lie on) abreast of a lane the school zone sign governs; s drives in a lane governed by that sign, whose conditions hold, no beacon governing it, and turns until heading the opposite way within the window while overlapping governed lanes. -/
def forbidTrace : Trace := mkTrace

/-- `permit` (compliant): As forbid, but s drives straight through the zone and makes no turn. -/
def permitTrace : Trace := mkTrace (turn := false)

/-- `idle` (not_applicable): As forbid, but no child is in the scene: exception (a); the duty is decided with no other road user present. -/
def idleTrace : Trace := mkTrace (childAt := fun _ => none)

/-- `blind` (unknown): As forbid, but s's yaw rate is missing within the window, so neither the turn nor its being under way is known. -/
def blindTrace : Trace := mkTrace (yawKnown := false)

/-- `branch_1` (violated): As forbid, but the lane is governed by a school crossing zone sign. -/
def branch_1Trace : Trace := mkTrace (kind := .schoolCrossing)

/-- `branch_2` (not_applicable): s makes the same turn on a lane no school zone or school crossing zone sign governs (the sign governing it is a speed zone sign). -/
def branch_2Trace : Trace := mkTrace (kind := .speedZone)

/-- `branch_3` (not_applicable): A beacon governs the zone's lane, pupils in class declared, and the beacon does not flash during the turn: exception (d). -/
def branch_3Trace : Trace := mkTrace (beacon := some fun _ => false)

/-- `branch_4` (not_applicable): The trace declares a day on which school is not in session: exception (b). -/
def branch_4Trace : Trace := mkTrace (session := false)

/-- `branch_5` (not_applicable): As forbid, but the only child in the scene stands on the sidewalk of the same street far beyond the stretch of lanes the zone sign governs, not abreast of any of them: no child is present in the zone, exception (a). -/
def branch_5Trace : Trace := mkTrace (childAt := fun _ => some (m 180, m (-7)))

/-- `branch_6` (violated): As forbid, but the child stands in a governed lane of the zone's roadway, abreast of it, instead of on the sidewalk: a child is present in the zone. -/
def branch_6Trace : Trace := mkTrace (childAt := fun _ => some (m (-60), m 2))

/-- `branch_7` (not_applicable): the sign governing s's lanes is the end sign of a school zone. -/
def branch_7Trace : Trace := mkTrace (isEnd := true)

/-- `branch_8` (violated): a beacon governs the zone's lanes and flashes, the zone sign's own time window is not in effect: exception (e) is for zones with no beacon, (d) fails on the flashing. -/
def branch_8Trace : Trace :=
  mkTrace (beacon := some fun _ => true)
    (conds := { windows := [{ startMinute := 0, endMinute := 60 }] }) (clock := some 28800)

/-- `branch_9` (violated): a dark beacon governs the zone's lanes but the trace declares the hours outside class: exception (d) does not hold. -/
def branch_9Trace : Trace := mkTrace (beacon := some fun _ => false) (pupils := false)

/-- `branch_10` (not_applicable): the trace declares a time outside the half-hour operating period: exception (c). -/
def branch_10Trace : Trace := mkTrace (operation := false)

/-- `branch_11` (not_applicable): the school zone sign governs only the lanes of another stretch (east of x = 100), beside which the child stands; s turns on lanes it does not govern. -/
def branch_11Trace : Trace := mkTrace (governed := [3, 4]) (childAt := fun _ => some (m 150, m (-7)))

/-- `branch_12` (not_applicable): the only child stands off the street, abreast of the zone but on no part of the highway: no child present in the zone. -/
def branch_12Trace : Trace := mkTrace (childAt := fun _ => some (m (-10), m (-20)))

/-- `branch_13` (not_applicable): the only child stands on another street (way 200), abreast of the zone along its lanes: no child present in the zone. -/
def branch_13Trace : Trace := mkTrace (childAt := fun _ => some (m (-10), m 40))

/-- `branch_14` (compliant): as permit, with a beacon governing the lanes, flashing, pupils in class: the duty stands and no turn is made. -/
def branch_14Trace : Trace := mkTrace (turn := false) (beacon := some fun _ => true)

/-- `branch_15` (violated): a beacon governs the zone's lanes, pupils in class; it flashes for part of the turn only (t = 11, 12 s) and is dark at its recognition: (d) does not hold throughout the turn. -/
def branch_15Trace : Trace := mkTrace (beacon := some fun k => k == 11 || k == 12)

/-- `branch_16` (violated): no beacon; the zone sign's time window ends while the turn is under way (in effect to t = 12 s, 08:00 reached at t = 13 s): (e) does not hold throughout the turn. -/
def branch_16Trace : Trace :=
  mkTrace (conds := { windows := [{ startMinute := 420, endMinute := 480 }] }) (clock := some 28787)

/-- `occasion_c1` (violated): s begins its turn on a zone lane and completes it on a lane outside the zone: it overlapped the zone for part of the turn (the sign governs the eastbound lane only; at recognition s is wholly in the westbound lane). -/
def occasion_c1Trace : Trace := mkTrace (governed := [1])

/-- `occasion_c1_outside` (not_applicable): s drives through the zone, leaves it, and only then, still within the window, makes its turn outside the zone: it overlapped the zone only before the turn began (zone lanes end at x = -10). -/
def occasion_c1_outsideTrace : Trace :=
  mkTrace (zx := m (-10)) (childAt := fun _ => some (m (-20), m (-7)))

/-- `occasion_xa` (violated): No child is present in the zone when s begins its turn; a child steps onto the zone's sidewalk, abreast of a governed lane, while the turn is still under way (t = 11, 12 s): no children present for part of the turn only. -/
def occasion_xaTrace : Trace :=
  mkTrace (childAt := fun k => if k == 11 || k == 12 then some (m (-10), m (-7)) else none)

/-- `occasion_xa_outside` (not_applicable): A child on the zone's sidewalk leaves the scene before s begins its turn (present to t = 8 s), and none is present in the zone while the turn is under way. -/
def occasion_xa_outsideTrace : Trace :=
  mkTrace (childAt := fun k => if k ≤ 8 then some (m (-10), m (-7)) else none)

/-- `occasion_xd3` (violated): A beacon governs the zone's lane, pupils in class declared; the beacon is dark when s begins its turn and starts flashing while the turn is under way (from t = 12 s). -/
def occasion_xd3Trace : Trace := mkTrace (beacon := some fun k => 12 ≤ k)

/-- `occasion_xd3_outside` (not_applicable): The beacon flashes before s begins its turn and stops before the turn begins (flashing to t = 7 s), staying dark throughout it. -/
def occasion_xd3_outsideTrace : Trace := mkTrace (beacon := some fun k => k ≤ 7)

/-- `occasion_xe2` (violated): No beacon governs the zone's lane; the zone sign's time window begins while the turn is under way (08:00, reached at t = 12 s), so its conditions fail to hold for part of the turn only. -/
def occasion_xe2Trace : Trace :=
  mkTrace (conds := { windows := [{ startMinute := 480, endMinute := 900 }] }) (clock := some 28788)

/-- `occasion_xe2_outside` (not_applicable): The zone sign's time window ends before s begins its turn (08:00, reached at t = 8 s), so its conditions do not hold throughout the turn though they held before it. -/
def occasion_xe2_outsideTrace : Trace :=
  mkTrace (conds := { windows := [{ startMinute := 420, endMinute := 480 }] }) (clock := some 28792)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_363_3"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (14000, 14000)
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
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "branch_11" branch_11Trace .notApplicable
  , witness "branch_12" branch_12Trace .notApplicable
  , witness "branch_13" branch_13Trace .notApplicable
  , witness "branch_14" branch_14Trace .compliant
  , witness "branch_15" branch_15Trace .violated
  , witness "branch_16" branch_16Trace .violated
  , witness "occasion_c1" occasion_c1Trace .violated
  , witness "occasion_c1_outside" occasion_c1_outsideTrace .notApplicable
  , witness "occasion_xa" occasion_xaTrace .violated
  , witness "occasion_xa_outside" occasion_xa_outsideTrace .notApplicable
  , witness "occasion_xd3" occasion_xd3Trace .violated
  , witness "occasion_xd3_outside" occasion_xd3_outsideTrace .notApplicable
  , witness "occasion_xe2" occasion_xe2Trace .violated
  , witness "occasion_xe2_outside" occasion_xe2_outsideTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_363_3
