/-
  Witnesses for NRS_484B_410_o2.

  Geometry (+x east, +y north; metres; four observations at 0, 1, 2, 3 s):
  - the highway (region 10): x ∈ [-100, 100], y ∈ [0, 10], a way running east–west;
  - a private driveway (region 11): x ∈ [-3, 3], y ∈ [-20, -1], south of the highway;
  - in the branch witnesses, a side street (highway region 20, x ∈ [-5, 5], y ∈ [-40, 0]) meeting
    the highway from the south, with a no-parking curb zone (21, x ∈ [-2, 2], y ∈ [-8, -1]) in
    `branch_1`, or a roadway (22, the side street's carriageway) governed by an unconditional
    no-parking regulatory sign (30) in `branch_2`.
  - s (track 1): a motor vehicle, half-length 2.5 m, half-width 1 m, heading north. In forbid,
    permit and blind it drives at 4 m/s from y = -12 to y = 0: its footprint first overlaps the
    highway at 3 s (y ∈ [-2.5, 2.5]) and did not at 2 s (y ∈ [-6.5, -1.5]).
  - the other vehicle (track 2): a motor vehicle heading west at 15 m/s on the highway, at
    (22.5, 7) at 3 s. Relative to s at (0, 0) moving north at 4 m/s, the centres come closest at
    about 1.52 s, about 0.97 m apart: within p.conflict_horizon (3 s) and below
    p.conflict_clearance (2.5 m) by clear margins.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_410_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_410_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

def body : Q × Q × Q := (cm 250, m 1, m 1)

-- Binders ↦ tracks: s ↦ 1

/-- The highway, the way s enters. -/
def highway : Structure := Build.rect 10 .highway (m (-100)) (m 0) (m 100) (m 10)
/-- The private driveway s leaves. -/
def driveway : Structure :=
  { Build.rect 11 .drivewayOrAlleyEntrance (m (-3)) (m (-20)) (m 3) (m (-1)) with
    entranceKind := some .driveway, privateWay := some true }

/-- s driving north out of the driveway at 4 m/s, entering the highway at observation 3. -/
def sDriving (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 0, m (-12 + 4 * (Int.ofNat k))) Build.north (Units.metresPerSecond 4) body

/-- The other vehicle, westbound at 15 m/s on the highway at y = 7, at x = 22.5 at observation 3. -/
def other (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (cm (2250 + 1500 * (3 - Int.ofNat k)), m 7) Build.west
    (Units.metresPerSecond 15) body

/-- `forbid` (violated): s, a vehicle, moves from a private driveway off the highway onto the highway region while a vehicle on the highway approaches it at 15 m/s, closest approach within 1.5 s at 1 m centre distance. -/
def forbidTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sDriving k, other k ]
      [ highway, driveway ]
      [ ]

/-- `permit` (compliant): s enters the highway from the driveway with no other road user in the scene. -/
def permitTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sDriving k ]
      [ highway, driveway ]
      [ ]

/-- `idle` (not_applicable): s travels along the highway throughout and never enters a highway region. -/
def idleTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (-20 + 4 * (Int.ofNat k)), m 3) Build.east
          (Units.metresPerSecond 4) body
      , other k ]
      [ highway, driveway ]
      [ ]

/-- `blind` (unknown): s moves from the driveway toward the highway; its occupancy of the highway region is not observed, so whether it enters is unknown, while a vehicle approaches closely. -/
def blindTrace : Trace := forbidTrace

/-- The side street, itself a highway region, meeting the highway from the south. -/
def sideStreet : Structure := Build.rect 20 .highway (m (-5)) (m (-40)) (m 5) (m 0)
/-- A no-parking curb zone on the side street, just short of the highway. -/
def noParkingCurb : Structure :=
  { Build.rect 21 .curbZone (m (-2)) (m (-8)) (m 2) (m (-1)) with curbKind := some .noParking }
/-- The side street's roadway. -/
def sideRoadway : Structure := Build.rect 22 .roadway (m (-5)) (m (-40)) (m 5) (m 0)
/-- An unconditional no-parking sign governing the side street's roadway. -/
def noParkingSign : Device :=
  { Build.sign 30 .regulatorySign [22] with code := some .noParking, conditions := some {} }

/-- s at rest on the side street at y = -3 (footprint y ∈ [-5.5, -0.5], off the highway) for
    observations 0–2, then moving off at 3 m/s, at y = -1.5 at observation 3 (footprint
    y ∈ [-4, 1], on the highway). -/
def sFromRest (k : Nat) : RoadUser :=
  if k < 3 then Build.user 1 [.motorVehicle] (m 0, m (-3)) Build.north Q.zero body
  else Build.user 1 [.motorVehicle] (m 0, cm (-150)) Build.north (Units.metresPerSecond 3) body

/-- The other vehicle for the branches: westbound at 15 m/s at y = 3.5, at x = 22.5 at
    observation 3; relative to s it comes within about 0.5 m at about 1.5 s. -/
def otherNear (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (cm (2250 + 1500 * (3 - Int.ofNat k)), cm 350) Build.west
    (Units.metresPerSecond 15) body

def civil : Env :=
  { civilTime := some { year := 2026, month := 12, day := 7, weekday := 0, minuteOfDay := 600 } }

/-- `branch_1` (not_applicable): s was standing in a no-parking curb zone on the side street at the
    observation before it enters the highway; the exception lifts the duty though a vehicle
    approaches closely. -/
def branch1Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sFromRest k, otherNear k ]
      [ highway, sideStreet, noParkingCurb ]
      [ ]
      (env := civil)

/-- `branch_2` (not_applicable): s was standing on the side street's roadway, governed by an
    unconditional no-parking sign, at the observation before it enters the highway; the
    exception lifts the duty though a vehicle approaches closely. -/
def branch2Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sFromRest k, otherNear k ]
      [ highway, sideStreet, sideRoadway ]
      [ noParkingSign ]
      (env := civil)

/-- `branch_3` (violated): as `branch_2`, but the side street carries no sign: s halted where
    parking is not prohibited, so entering with a vehicle approaching closely breaks the duty. -/
def branch3Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sFromRest k, otherNear k ]
      [ highway, sideStreet, sideRoadway ]
      [ ]
      (env := civil)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_410_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 3000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch1Trace .notApplicable
  , witness "branch_2" branch2Trace .notApplicable
  , witness "branch_3" branch3Trace .violated ]

end TrafficSpecWitness.NRS_484B_410_o2
