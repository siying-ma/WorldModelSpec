/-
  Witnesses for NRS_484B_223_3a.

  Geometry (the witness's own figures, none in the rule): a highway along x from -100 m to 200 m.
  Eastbound lane 10 at y ∈ [-6, -2], centre turn lane 11 at y ∈ [-2, 2] (no direction), westbound
  lane 12 at y ∈ [2, 6]; a driveway 13 north of the road (x ∈ [34, 46], y ∈ [6, 22]) and a
  driveway 14 south of it (x ∈ [34, 46], y ∈ [-22, -6]). The subject, track 1, is a motor vehicle
  of half-length 2 m and half-width 1 m. Scenes every 50 ms (the step the heading change
  integrates across), with the yaw rate observed at every scene; the heading vector changes at
  every scene where the yaw rate is not zero.

  Against the reading (turn threshold 45°, completion time 6 s):
  - forbid: the car leaves the centre lane at t = 2.05 s with no yaw at all; the trace runs to
    8.5 s, past the 6 s window, and the heading change stays 0°.
  - permit: in the centre lane from 0.55 s, halted 2.05–3 s, then a left turn at 30°/s for 3 s
    (90° in all) into driveway 13; it leaves the lane at about 22° and reaches 45° at 4.5 s,
    within 1 s of leaving.
  - branch_1: out of driveway 14 heading north, onto the centre lane at 0.75 s, a left turn of
    90° (30°/s for 3 s) made in the lane, then a merge into the westbound lane; it leaves the lane
    with 90° of heading change.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_223_3a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_223_3a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def r (n : Int) (d : Nat) : Q := Units.ratio n d

-- Binders ↦ tracks: s ↦ 1

def dt : Q := Units.milliseconds 50
def ext : Q × Q × Q := (m 2, m 1, m 1)
def noYaw : Option Q := some Q.zero
def turnYaw : Option Q := some (Units.degrees 30)

/-- The subject at a position, heading and speed, with its yaw rate. -/
def car (pos : Vec) (h : Vec) (v : Q) (yaw : Option Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] pos h v ext) fun k => { k with yawRate := yaw }

def roads : List Structure :=
  [ Build.lane 10 [(m (-100), m (-6)), (m 200, m (-6)), (m 200, m (-2)), (m (-100), m (-2))] Build.east
  , Build.rect 11 .centreTurnLane (m (-100)) (m (-2)) (m 200) (m 2)
  , Build.lane 12 [(m (-100), m 2), (m 200, m 2), (m 200, m 6), (m (-100), m 6)] Build.west
  , Build.rect 13 .drivewayOrAlleyEntrance (m 34) (m 6) (m 46) (m 22)
  , Build.rect 14 .drivewayOrAlleyEntrance (m 34) (m (-22)) (m 46) (m (-6)) ]

/-- forbid/blind: eastbound lane to k = 10, centre lane k = 11 … 40, eastbound again from k = 41;
    x = 10 + k/2 m (10 m/s). -/
def passPos (k : Nat) : Vec :=
  let x := r (20 + (k : Int)) 2
  if 11 ≤ k ∧ k ≤ 40 then (x, Q.zero) else (x, m (-4))

/-- The slower car, track 2, in the eastbound lane at 2 m/s, passed while the subject is in the
    centre lane. -/
def slowCar (k : Nat) : RoadUser :=
  Build.withKin (Build.user 2 [.motorVehicle] (r (200 + (k : Int)) 10, m (-4)) Build.east (m 2) ext)
    fun kk => { kk with yawRate := noYaw }

/-- `forbid` (violated): A car in its through lane moves into the centre turn lane, travels along it past a slower car and moves back into its through lane; its heading change since coming onto the centre turn lane stays near zero for the whole completion time after it leaves. -/
def forbidTrace : Trace :=
  Build.trace 171 0 dt fun k t =>
    Build.scene t (some 1)
      [ car (passPos k) Build.east (m 10) noYaw, slowCar k ]
      roads
      [ ]

/-- `permit` (compliant): The car moves into the centre turn lane, halts there, then turns left across the opposing lanes into a driveway; its heading change since coming onto the lane passes the turn threshold within the completion time after it leaves the lane. -/
def permitCar (k : Nat) : RoadUser :=
  if k ≤ 10 then car (r (40 + (k : Int)) 2, m (-4)) Build.east (m 10) noYaw
  else if k ≤ 40 then car (r (40 + (k : Int)) 2, Q.zero) Build.east (m 10) noYaw
  else if k ≤ 60 then car (m 40, Q.zero) Build.east Q.zero noYaw
  else if k ≤ 120 then
    let j : Int := (k : Int) - 60
    car (m 40, r j 4) (Q.ofInt (60 - j), Q.ofInt j) (m 5) turnYaw
  else car (m 40, m 15) Build.north Q.zero noYaw

def permitTrace : Trace :=
  Build.trace 201 0 dt fun k t =>
    Build.scene t (some 1)
      [ permitCar k ]
      roads
      [ ]

/-- `idle` (not_applicable): The car keeps to its through lane and never overlaps the centre turn lane. -/
def idleTrace : Trace :=
  Build.trace 41 0 dt fun k t =>
    Build.scene t (some 1)
      [ car (r (20 + (k : Int)) 2, m (-4)) Build.east (m 10) noYaw ]
      roads
      [ ]

/-- `blind` (unknown): As forbid, but the yaw rate is missing at observations after the car came onto the centre turn lane. -/
def blindTrace : Trace :=
  Build.trace 171 0 dt fun k t =>
    Build.scene t (some 1)
      [ car (passPos k) Build.east (m 10) (if k ≤ 10 then noYaw else none), slowCar k ]
      roads
      [ ]

/-- `branch_1` (compliant): The car comes out of a side driveway, turns left into the centre turn lane, completing more than the turn threshold of heading change there, and then merges into the through lane of its new direction. -/
def branch1Car (k : Nat) : RoadUser :=
  if k ≤ 20 then car (m 40, r (-50 + 2 * (k : Int)) 5) Build.north (m 8) noYaw
  else if k ≤ 80 then
    let j : Int := (k : Int) - 20
    let y : Q := if j ≤ 20 then r (-20 + j) 10 else Q.zero
    car (r (160 - j) 4, y) (Q.ofInt (-j), Q.ofInt (60 - j)) (m 5) turnYaw
  else
    let i : Int := (k : Int) - 80
    let y : Q := if i ≤ 40 then r i 10 else m 4
    car (r (50 - i) 2, y) Build.west (m 10) noYaw

def branch_1Trace : Trace :=
  Build.trace 251 0 dt fun k t =>
    Build.scene t (some 1)
      [ branch1Car k ]
      roads
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_223_3a"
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
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"]
  , witness "branch_1" branch_1Trace .compliant ]

end TrafficSpecWitness.NRS_484B_223_3a
