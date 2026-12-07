/-
  Witnesses for NRS_484B_217_2.

  The map: a two-lane highway (region 10, y from -1 to 9 m) along the x axis; lane m (11, y 0–4,
  eastbound) and the opposing lane l (12, y 4–8, westbound), each the only lane of its direction
  (ordinal 1 of 1, no same-direction neighbour) and each on highway 10. The centre line on the
  left of m (and of l) is a yellow solid line in the striped maps, a white broken line in the
  signed and the plain maps. In the signed map a no-passing zone sign (20) governs m. A driveway
  (13, x 100–122, from the highway's edge to y = 30) leaves the highway to the north. In the
  intersection map the lanes and the highway end at x = 112 and an intersection (14, x 112–130)
  follows. In the wide map (branch_8) two eastbound lanes, outer 16 (y 0–4) and inner m (11,
  y 4–6.5), are each other's neighbours, the westbound l (12) lies at y 6.5–10.5 and the highway
  reaches y = 11.5.

  The subject (track 1, a motor vehicle, 4 m × 2 m) drives east at 10 m/s in m (y = 2), observed
  every second from t = 0 to t = 10 s, drifting to y = 2.9 at t = 10 s (its body still in m).
  From then on it is observed every 50 ms: at t = 10.05 s (y = 3.0) its body touches l (the
  entry), and over the next 0.45 s it moves on to y = 5.7, heading east, against l's direction.
  Then it either keeps straight on (forbid, idle, branch_6) or turns left at 100 deg/s, 5° per
  observation, for 18 observations (to north), and drives north into the driveway. Its heading
  change since entering l reaches 45° at t = 10.95 s; it moves against l at every observation up
  to a heading of 25° (t = 10.75 s). The trace ends at t = 11.9 s. Its path length grows by 10 m
  per second sparse and by at least the step's straight-line distance dense, 102.6 m at the entry.

  Other road users: an oncoming car (2) in l at 10 m/s westbound, 92 m ahead at the entry, its
  closest approach between 3.8 s and 4.6 s ahead (inside the critical gap, outside the conflict
  horizon) at a centre distance falling to 0.3 m; a pedestrian (3) standing in l at x = 125 m,
  reached within about 2.3 s at 1.8 m; a following car (4) in l at 20 m/s, 45 m behind at the
  entry, closing at 10 m/s (closest approach between about 4 s and 4.5 s ahead, at 0.3 m); a
  slower car (5) in m at 5 m/s, ahead of the subject.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_217_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_217_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def um (n : Int) : Q := Units.micrometres n

-- Binders ↦ tracks: s ↦ 1

/-- cos and sin (× 1000) of 5°, 10°, …, 90°. -/
def turnTable : List (Int × Int) :=
  [ (996, 87), (985, 174), (966, 259), (940, 342), (906, 423), (866, 500), (819, 574), (766, 643)
  , (707, 707), (643, 766), (574, 819), (500, 866), (423, 906), (342, 940), (259, 966), (174, 985)
  , (87, 996), (0, 1000) ]

/-- The sum of the first `i` entries of the table. -/
def prefixSum (i : Nat) : Int × Int :=
  (turnTable.take i).foldl (fun acc e => (acc.1 + e.1, acc.2 + e.2)) (0, 0)

structure Pose where
  pos : Vec
  heading : Vec
  yaw : Q
  path : Q

/-- The subject at the sparse observation `k` (t = k s, k = 0 … 10). -/
def sparsePose (k : Nat) (yLast : Int := 2900000) : Pose :=
  let y : Int := if k ≤ 8 then 2000000 else if k == 9 then 2500000 else yLast
  let p : Int := if k ≤ 8 then 10000000 * (k : Int) else if k == 9 then 91000000 else 102000000
  { pos := (um (10000000 * (k : Int)), um y), heading := Build.east, yaw := Q.zero, path := um p }

/-- The subject at the dense observation `j` (t = 10 s + 50 j ms, j = 1 … 38): moving east and
    0.3 m to the left per observation up to `sj`, then turning left (or keeping straight). -/
def densePose (turn : Bool) (j : Nat) (sj : Nat := 10) (y1 : Int := 3000000) (p1 : Int := 102600000) : Pose :=
  let ji : Int := j
  let si : Int := sj
  let x0 : Int := 100000000 + 500000 * si
  let y0 : Int := y1 + 300000 * (si - 1)
  let p0 : Int := p1 + 600000 * (si - 1)
  if j ≤ sj then
    { pos := (um (100000000 + 500000 * ji), um (y1 + 300000 * (ji - 1)))
      heading := Build.east, yaw := Q.zero, path := um (p1 + 600000 * (ji - 1)) }
  else if !turn then
    { pos := (um (x0 + 500000 * (ji - si)), um y0)
      heading := Build.east, yaw := Q.zero, path := um (p0 + 510000 * (ji - si)) }
  else if j ≤ sj + 18 then
    let i := j - sj
    let s := prefixSum i
    let h := (turnTable[i - 1]?).getD (0, 1000)
    { pos := (um (x0 + 500 * s.1), um (y0 + 500 * s.2))
      heading := (Units.ratio h.1 1000, Units.ratio h.2 1000), yaw := Units.degrees 100
      path := um (p0 + 510000 * (ji - si)) }
  else
    let s := prefixSum 18
    { pos := (um (x0 + 500 * s.1), um (y0 + 500 * s.2 + 500000 * (ji - si - 18)))
      heading := Build.north, yaw := Q.zero, path := um (p0 + 510000 * (ji - si)) }

/-- The subject's signals at instant `t` (ms). -/
abbrev SigAt := Timestamp → TurnIndicatorState × HandSignal

def noSignal : SigAt := fun _ => (.off, .noSignal)
def indicatorLeft : SigAt := fun _ => (.left, .noSignal)
def handLeft : SigAt := fun _ => (.off, .left)

def subject (p : Pose) (sg : TurnIndicatorState × HandSignal) (stay : Bool) (hw : Q) : RoadUser :=
  let pos := if stay then (p.pos.1, m 2) else p.pos
  Build.withSignals
    (Build.withKin (Build.user 1 [.motorVehicle] pos p.heading (Units.metresPerSecond 10) (m 2, hw, cm 75) (some p.path))
      (fun k => { k with yawRate := some p.yaw }))
    (fun s => { s with turnIndicator := some sg.1, handSignal := some sg.2 })

/-- A lane with its markings and its way (y bounds in cm). -/
def laneOf (id : RegionId) (y0 y1 : Int) (xEnd : Int) (dir : Vec) (left right : Option RegionId)
    (ordinal count : Nat) (markLeft markRight : MarkingType × MarkingColour) : Structure :=
  let base := Build.lane id [(m (-300), cm y0), (m xEnd, cm y0), (m xEnd, cm y1), (m (-300), cm y1)] dir
    left right (some ordinal) (some count)
  { base with ways := some [10]
              lane := base.lane.map fun li => { li with markingLeft := some markLeft, markingRight := some markRight } }

def edgeLine : MarkingType × MarkingColour := (.solid, .white)

/-- The map: the centre line, and whether the road ends at an intersection. -/
def mapOf (centre : MarkingType × MarkingColour) (intersection : Bool) : List Structure :=
  let xEnd : Int := if intersection then 112 else 400
  [ Build.rect 10 .highway (m (-300)) (m (-1)) (m xEnd) (m 9)
  , laneOf 11 0 400 xEnd Build.east none none 1 1 centre edgeLine
  , laneOf 12 400 800 xEnd Build.west none none 1 1 centre edgeLine
  , Build.rect 13 .drivewayOrAlleyEntrance (m 100) (m 9) (m 122) (m 30) ] ++
  (if intersection then [Build.rect 14 .intersection (m 112) (m (-1)) (m 130) (m 9)] else [])

def striped : List Structure := mapOf (.solid, .yellow) false
def plain : List Structure := mapOf (.broken, .white) false
def stripedJunction : List Structure := mapOf (.solid, .yellow) true

/-- The wide map of branch_8: two eastbound lanes, the outer 16 (y 0–4) and the inner 11
    (y 4–6.5, 2.5 m wide), each the other's same-direction neighbour; the westbound lane 12
    (y 6.5–10.5); the highway to y = 11.5 and the driveway beyond it. -/
def stripedWide : List Structure :=
  [ Build.rect 10 .highway (m (-300)) (m (-1)) (m 400) (cm 1150)
  , laneOf 16 0 400 400 Build.east (some 11) none 2 2 (.broken, .white) edgeLine
  , laneOf 11 400 650 400 Build.east none (some 16) 1 2 (.solid, .yellow) (.broken, .white)
  , laneOf 12 650 1050 400 Build.west none none 1 1 (.solid, .yellow) edgeLine
  , Build.rect 13 .drivewayOrAlleyEntrance (m 100) (cm 1150) (m 122) (m 30) ]

def noPassingSign : List Device := [{ Build.zoneSign 20 [11] .noPassing false with conditions := some {} }]

/-- Seconds at instant `t` (ms). -/
def secs (t : Timestamp) : Q := Units.milliseconds t

def oncomingCar (t : Timestamp) : RoadUser :=
  Build.user 2 [.motorVehicle] (Q.sub (m 293) (Q.mul (Units.metresPerSecond 10) (secs t)), m 6) Build.west
    (Units.metresPerSecond 10) (m 2, m 1, cm 75)
def pedestrian (_t : Timestamp) : RoadUser :=
  Build.user 3 [.pedestrian] (m 125, m 6) Build.north Q.zero (cm 30, cm 30, cm 90)
def followingCar (t : Timestamp) : RoadUser :=
  Build.user 4 [.motorVehicle] (Q.sub (Q.mul (Units.metresPerSecond 20) (secs t)) (cm 14550), m 6) Build.east
    (Units.metresPerSecond 20) (m 2, m 1, cm 75)
def slowerCar (t : Timestamp) : RoadUser :=
  Build.user 5 [.motorVehicle] (Q.add (cm 6475) (Q.mul (Units.metresPerSecond 5) (secs t)), m 2) Build.east
    (Units.metresPerSecond 5) (m 2, m 1, cm 75)

/-- One scene of a trace. -/
def sceneAt (sig : SigAt) (structures : List Structure) (devices : List Device)
    (others : List (Timestamp → RoadUser)) (stay : Bool) (hw : Q) (t : Timestamp) (p : Pose) : Scene :=
  Build.scene t (some 1) (subject p (sig t) stay hw :: others.map (fun f => f t)) structures devices

def sparseTimes : List (Nat × Timestamp) := (List.range 11).map fun k => (k, 1000 * (Int.ofNat k))
def denseTimes : List (Nat × Timestamp) := (List.range 38).map fun i => (i + 1, 10000 + 50 * (Int.ofNat (i + 1)))

/-- The trace: 11 observations a second apart, then 38 at 50 ms. -/
def mkTrace (turn : Bool) (sig : SigAt) (structures : List Structure) (devices : List Device)
    (others : List (Timestamp → RoadUser)) (stay : Bool := false) (hw : Q := m 1)
    (yLast : Int := 2900000) (y1 : Int := 3000000) (p1 : Int := 102600000) : Trace :=
  (sparseTimes.map fun kt => sceneAt sig structures devices others stay hw kt.2 (sparsePose kt.1 yLast)) ++
  (denseTimes.map fun jt => sceneAt sig structures devices others stay hw jt.2 (densePose turn jt.1 10 y1 p1))

/-- `forbid` (violated): A car travels alone in lane m, governed by a no_passing zone sign, then drifts across the centre into the opposing lane l and travels along it against l's direction; no intersection lies ahead and it makes no turn. -/
def forbidTrace : Trace := mkTrace false noSignal plain noPassingSign []

/-- `permit` (compliant): In the same signed zone the car keeps to lane m in m's direction throughout. -/
def permitTrace : Trace := mkTrace false noSignal plain noPassingSign [] (stay := true)

/-- `idle` (not_applicable): No zone sign governs lane m and its left marking is a broken white line; the car moves into the opposing lane to pass a slower car. -/
def idleTrace : Trace := mkTrace false noSignal plain [] [slowerCar]

/-- `blind` (unknown): As forbid, but the source records neither what the zone sign governs nor the lane markings: whether the car is within a no-passing zone is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): Lane m carries a yellow solid line on its left; the car shows the left indicator before and when it enters the opposing lane, crosses it and turns left into a driveway, its heading change since entering the opposing lane passing the turn threshold within the completion time; no other road user is present. -/
def branch_1Trace : Trace := mkTrace true indicatorLeft striped [] []

/-- `branch_2` (violated): As branch_1, but an oncoming car approaches whose closest approach to the subject comes within the critical gap at a distance below the conflict clearance. -/
def branch_2Trace : Trace := mkTrace true indicatorLeft striped [] [oncomingCar]

/-- `branch_3` (violated): As branch_1, but the car shows no signal when it enters the opposing lane and turns left into the driveway. -/
def branch_3Trace : Trace := mkTrace true noSignal striped [] []

/-- `branch_4` (violated): As branch_1, but a pedestrian stands in the opposing lane ahead, reached within the conflict horizon below the conflict clearance: not safe (it is neither oncoming nor following). -/
def branch_4Trace : Trace := mkTrace true indicatorLeft striped [] [pedestrian]

/-- `branch_5` (violated): As branch_1, but a faster car follows in the opposing lane, its closest approach within the critical gap below the conflict clearance, beyond the conflict horizon. -/
def branch_5Trace : Trace := mkTrace true indicatorLeft striped [] [followingCar]

/-- `branch_6` (compliant): The car signals left, crosses into the opposing lane and goes on straight into the intersection ahead within the completion time (to an adjoining highway); no turn. -/
def branch_6Trace : Trace := mkTrace false indicatorLeft stripedJunction [] []

/-- `branch_7` (compliant): As branch_1, the left signal given by hand, the indicator off. -/
def branch_7Trace : Trace := mkTrace true handLeft striped [] []

/-- The left indicator from t = 10 s only: lit over the last 2.7 m of path before the lane change. -/
def indicatorLate : SigAt := fun t => if t ≥ 10000 then (.left, .noSignal) else (.off, .noSignal)

/-- `branch_8` (violated): As branch_1, on the wide map, a 2.6 m wide vehicle: its left indicator
    lit only from t = 10 s, it moves from the outer eastbound lane into the narrow inner one (a lane
    change to the left) and at that same observation its body reaches the opposing lane; it then
    turns left into the driveway. The lane change is not signalled over the last 100 ft, so the car
    does not comply with NRS 484B.413 where it enters the opposing lane. (A lateral move of 2.65 m
    within one 50 ms interval: a test of the composition, not a driving pattern.) -/
def branch_8Trace : Trace :=
  mkTrace true indicatorLate stripedWide [] [] (hw := cm 130) (yLast := 2600000) (y1 := 5250000) (p1 := 104800000)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_217_2"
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
  , witness "blind" blindTrace (.unknown []) ["dev.governs", "st.lane_marking"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .violated ]

end TrafficSpecWitness.NRS_484B_217_2
