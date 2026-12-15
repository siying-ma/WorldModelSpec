/-
  Witnesses for NRS_484B_270_2b_o1.

  Geometry (every figure the witness's own): a straight road along +x (east). On the two-lane road,
  lane 10 (y 0..4 m) carries eastbound traffic, the only lane in that direction (count 1); lane 11
  (y 4..8 m) carries westbound traffic (count 1). On the four-lane road of `branch_1`, lanes 10
  (y 0..4) and 12 (y 4..8) both carry eastbound traffic (count 2) and lane 11 (y 8..12) westbound.
  The car `s` (track 1, motor vehicle, half extents 2.3 × 0.9 × 0.8 m) drives east at 15 m/s; the
  cyclist (track 2, bicycle, half extents 1 × 0.3 × 0.9 m) rides east at 6 m/s centred at
  (50, 1), so its body spans y 0.7..1.3. The car is abreast of it (centre x = 50) at every one of
  the three observations (1 s apart):
    forbid   — car centre y 2.5 (gap 0.3 m), cyclist braking at 2.5 m/s²;
    permit   — car centre y 4.5 (gap 2.3 m, the car straddling the centre), cyclist accel 0;
    blind    — permit, with kin.accel_longitudinal masked;
    branch_1 — forbid on the road with two eastbound lanes;
    branch_2 — permit but car centre y 2.2: its body edge (y 1.3) touches the cyclist's (contact),
               cyclist accel 0;
    idle     — the car alone on the two-lane road.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_270_2b_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_270_2b_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- Two-lane road: one lane east (10), one lane west (11). -/
def twoLaneRoad : List Structure :=
  [ Build.lane 10 [(m 0, m 0), (m 200, m 0), (m 200, m 4), (m 0, m 4)] Build.east
      (ordinal := some 1) (count := some 1)
  , Build.lane 11 [(m 0, m 4), (m 200, m 4), (m 200, m 8), (m 0, m 8)] Build.west
      (ordinal := some 1) (count := some 1) ]

/-- Four-lane road: two lanes east (12 left, 10 right), one lane west (11). -/
def twoEastLanesRoad : List Structure :=
  [ Build.lane 10 [(m 0, m 0), (m 200, m 0), (m 200, m 4), (m 0, m 4)] Build.east
      (left := some 12) (ordinal := some 2) (count := some 2)
  , Build.lane 12 [(m 0, m 4), (m 200, m 4), (m 200, m 8), (m 0, m 8)] Build.east
      (right := some 10) (ordinal := some 1) (count := some 2)
  , Build.lane 11 [(m 0, m 8), (m 200, m 8), (m 200, m 12), (m 0, m 12)] Build.west
      (ordinal := some 1) (count := some 1) ]

/-- The car `s`, east at 15 m/s, centred at (50, y). -/
def car (y : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 50, y) Build.east (Units.metresPerSecond 15) (cm 230, cm 90, cm 80)

/-- The cyclist, east at 6 m/s, centred at (50, 1), with the given longitudinal acceleration. -/
def cyclist (accel : Q) : RoadUser :=
  Build.withKin
    (Build.user 2 [.bicycle] (m 50, m 1) Build.east (Units.metresPerSecond 6) (m 1, cm 30, cm 90))
    (fun k => { k with accelLongitudinal := some accel })

def braking : Q := Units.micrometresPerSecondSq (-2500000)
def steady : Q := Units.metresPerSecondSq 0

def passTrace (carY : Q) (accel : Q) (road : List Structure) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car carY, cyclist accel] road []

/-- `forbid` (violated): One lane in each direction; s, a car at 15 m/s, passes a cyclist riding at 6 m/s so closely that the cyclist brakes at 2.5 m/s^2 while abreast. -/
def forbidTrace : Trace := passTrace (cm 250) braking twoLaneRoad

/-- `permit` (compliant): Same road; s passes the cyclist with a wide gap; no contact and the cyclist keeps its speed. -/
def permitTrace : Trace := passTrace (cm 450) steady twoLaneRoad

/-- `idle` (not_applicable): s drives on the road with no bicycle, electric bicycle or electric scooter in the scene. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (cm 250)] twoLaneRoad []

/-- `blind` (unknown): As in permit, but the cyclist's longitudinal acceleration is not observed. -/
def blindTrace : Trace := passTrace (cm 450) steady twoLaneRoad

/-- `branch_1` (not_applicable): As in forbid, but the road has two lanes in the cyclist's direction: item (b)'s condition fails. -/
def branch_1Trace : Trace := passTrace (cm 250) braking twoEastLanesRoad

/-- `branch_2` (violated): As in permit, but s's mirror touches the cyclist's handlebar while abreast (contact), though the cyclist does not brake. -/
def branch_2Trace : Trace := passTrace (cm 220) steady twoLaneRoad

/-- `branch_3` (violated): the cyclist rides on the paved shoulder (region 13, y −2..0), in no lane,
    centred at (50, −1); the car, in the only eastbound lane, passes at centre y 1 (gap 0.8 m) and
    the cyclist brakes at 2.5 m/s²: the lane counted is the one `s` occupies. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car (m 1)
      , Build.withKin
          (Build.user 2 [.bicycle] (m 50, m (-1)) Build.east (Units.metresPerSecond 6) (m 1, cm 30, cm 90))
          (fun k => { k with accelLongitudinal := some braking }) ]
      (Build.rect 13 .shoulder (m 0) (m (-2)) (m 200) (m 0) :: twoLaneRoad) []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_270_2b_o1"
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
  , witness "blind" blindTrace (.unknown []) ["kin.accel_longitudinal"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated ]

end TrafficSpecWitness.NRS_484B_270_2b_o1
