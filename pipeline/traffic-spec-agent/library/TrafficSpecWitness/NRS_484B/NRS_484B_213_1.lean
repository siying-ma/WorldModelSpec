/-
  Witnesses for NRS_484B_213_1.

  Geometry (the witness's own figures, none of them in the rule): a straight highway (region 10)
  along x, y ∈ [-6, 6] m, with an eastbound lane 11 (y ∈ [-3.5, 0]) and a westbound lane 12
  (y ∈ [0, 3.5]), one lane in each direction, both on highway 10. Bodies are 4.8 m × 1.8 m.
  The subject (track 1) passes at (0, 1.75) in lane 12, heading east at 25 m/s; the overtaken
  vehicle (track 2) is at (-1, -1.75) in lane 11, heading east at 15 m/s (abreast, slower; its
  centre recedes from the subject's, so the two never close). With the reading's passing sight
  time the subject needs 25 × 11 = 275 m: clear scenes record 400 m of sight distance and 500 m
  of visibility. Each trace is one observation (the rule reads no history).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_213_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_213_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

def body : Q × Q × Q := (cm 240, cm 90, cm 75)

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def highway (id : Nat) (y0 y1 : Q) : Structure := Build.rect id .highway (m (-1000)) y0 (m 1000) y1

def laneOn (id : Nat) (y0 y1 : Q) (dir : Vec) (ordinal count : Nat) (way : Nat) (sight : Option Q) : Structure :=
  { Build.lane id (box (m (-1000)) y0 (m 1000) y1) dir (ordinal := some ordinal) (count := some count) with
      ways := some [way], sightDistance := sight }

/-- The two-lane two-way highway, with the sight distances of the eastbound (own) and westbound
    (opposing) lane. -/
def twoLane (sightOwn sightOpp : Option Q) : List Structure :=
  [ highway 10 (m (-6)) (m 6)
  , laneOn 11 (cm (-350)) (m 0) Build.east 1 1 10 sightOwn
  , laneOn 12 (m 0) (cm 350) Build.west 1 1 10 sightOpp ]

def clear : Env := { visibility := some (m 500) }

/-- The subject in the opposing lane, heading east. -/
def subjOpp : RoadUser := Build.user 1 [.motorVehicle] (m 0, cm 175) Build.east (mps 25) body
/-- The subject in its own lane, heading east. -/
def subjOwn : RoadUser := Build.user 1 [.motorVehicle] (m 0, cm (-175)) Build.east (mps 25) body
/-- The overtaken vehicle in the eastbound lane, abreast and slower. -/
def overtaken : RoadUser := Build.user 2 [.motorVehicle] (m (-1), cm (-175)) Build.east (mps 15) body
/-- An oncoming vehicle in the westbound lane 150 m ahead: centres meet after 150/45 s. -/
def oncomingCar : RoadUser := Build.user 3 [.motorVehicle] (m 150, cm 175) Build.west (mps 20) body

def one (users : List RoadUser) (structures : List Structure) (env : Env := clear) : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) users structures [] (env := env)

/-- `forbid` (violated): On a two-lane two-way highway the subject, in the opposing lane and moving against its direction, is abreast of a slower vehicle it is passing, while an oncoming vehicle in that lane is close enough that their centres would meet well within the passing completion time. -/
def forbidTrace : Trace :=
  one [subjOpp, overtaken, oncomingCar] (twoLane (some (m 400)) (some (m 400)))

/-- `permit` (compliant): As forbid, but no oncoming road user is in the scene, and the sight distance and the visibility both exceed the subject's speed times the passing sight time. -/
def permitTrace : Trace :=
  one [subjOpp, overtaken] (twoLane (some (m 400)) (some (m 400)))

/-- `idle` (not_applicable): On the two-lane two-way highway the subject travels in its own lane behind a slower vehicle and does not pull out. -/
def idleTrace : Trace :=
  one [ Build.user 1 [.motorVehicle] (m (-20), cm (-175)) Build.east (mps 20) body
      , Build.user 2 [.motorVehicle] (m 0, cm (-175)) Build.east (mps 15) body ]
    (twoLane (some (m 400)) (some (m 400)))

/-- `blind` (unknown): As permit, but the sight distance at the subject's place is not recorded. -/
def blindTrace : Trace :=
  one [subjOpp, overtaken] (twoLane none none)

/-- `branch_1` (not_applicable): On an undivided highway with two lanes in each direction, the subject passes a slower vehicle using a lane of its own direction. -/
def branch_1Trace : Trace :=
  one [ subjOwn
      , Build.user 2 [.motorVehicle] (m (-1), cm (-525)) Build.east (mps 15) body ]
    [ highway 10 (m (-9)) (m 9)
    , laneOn 13 (m (-7)) (cm (-350)) Build.east 2 2 10 (some (m 400))
    , laneOn 11 (cm (-350)) (m 0) Build.east 1 2 10 (some (m 400))
    , laneOn 12 (m 0) (cm 350) Build.west 1 2 10 (some (m 400))
    , laneOn 14 (cm 350) (m 7) Build.west 2 2 10 (some (m 400)) ]

/-- `branch_2` (violated): As permit, but fog limits the visibility distance below the subject's speed times the passing sight time. -/
def branch_2Trace : Trace :=
  one [subjOpp, overtaken] (twoLane (some (m 400)) (some (m 400))) (env := { visibility := some (m 150) })

/-- `branch_3` (violated): As permit, but the sight distance of the opposing lane the subject is in is 150 m, short of its speed times the passing sight time. -/
def branch_3Trace : Trace :=
  one [subjOpp, overtaken] (twoLane (some (m 400)) (some (m 150)))

/-- `branch_4` (violated): As permit, but an oncoming bicycle (no member of the vehicle aggregate) in the opposing lane would meet the subject's centre within the passing completion time. -/
def branch_4Trace : Trace :=
  one [subjOpp, overtaken, Build.user 4 [.bicycle] (m 100, cm 175) Build.west (mps 5) (cm 90, cm 30, cm 75)]
    (twoLane (some (m 400)) (some (m 400)))

/-- `branch_5` (violated): As permit, but a vehicle crossing northward (not oncoming) would reach the subject's centre after two seconds. -/
def branch_5Trace : Trace :=
  one [subjOpp, overtaken, Build.user 5 [.motorVehicle] (m 50, cm (-1825)) Build.north (mps 10) body]
    (twoLane (some (m 400)) (some (m 400)))

/-- `branch_6` (not_applicable): As permit, but the subject is a bicycle passing a slow vehicle in the opposing lane: no vehicle. -/
def branch_6Trace : Trace :=
  one [ Build.user 1 [.bicycle] (m 0, cm 175) Build.east (mps 8) (cm 90, cm 30, cm 75)
      , Build.user 2 [.motorVehicle] (m 0, cm (-175)) Build.east (mps 3) body ]
    (twoLane (some (m 400)) (some (m 400)))

/-- `branch_7` (not_applicable): The subject stays in its own lane while passing a slower vehicle that drives on the shoulder beside it. -/
def branch_7Trace : Trace :=
  one [subjOwn, Build.user 2 [.motorVehicle] (m (-1), cm (-525)) Build.east (mps 15) body]
    (twoLane (some (m 400)) (some (m 400)))

/-- `branch_8` (not_applicable): As permit, but the lanes lie on a roadway recorded as one-way. -/
def branch_8Trace : Trace :=
  one [subjOpp, overtaken]
    (twoLane (some (m 400)) (some (m 400)) ++
      [Build.rect 20 .oneWayRoadway (m (-1000)) (cm (-350)) (m 1000) (cm 350)])

/-- `branch_9` (not_applicable): The subject drives against the direction of the single lane of one highway, passing a slower vehicle beside that lane; a separate two-lane two-way highway lies 100 m away. -/
def branch_9Trace : Trace :=
  one [subjOpp, overtaken]
    [ highway 10 (m (-6)) (m 6)
    , laneOn 12 (m 0) (cm 350) Build.west 1 1 10 (some (m 400))
    , highway 30 (m 100) (m 112)
    , laneOn 31 (m 100) (cm 10350) Build.east 1 1 30 (some (m 400))
    , laneOn 32 (cm 10350) (m 107) Build.west 1 1 30 (some (m 400)) ]

/-- `branch_10` (compliant): As permit, but the subject's own lane, which it has left, records a short sight distance; the opposing lane it is in records a long one. -/
def branch_10Trace : Trace :=
  one [subjOpp, overtaken] (twoLane (some (m 150)) (some (m 400)))

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_213_1"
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
  , witness "blind" blindTrace (.unknown []) ["st.sight_distance"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .compliant ]

end TrafficSpecWitness.NRS_484B_213_1
