/-
  Witnesses for NRS_484B_603_1.

  Two layouts, one observation each (the rule reads no history):
  - Straight road: highway 1 (x −200…400 m, y −10…10 m), roadway 2 (y −6…6 m) whose sight distance
    the scene sets; the car (track 1, half-extent 2.25 × 0.90 m) at the origin heading east.
    Optional crest 7 (x 98…102 m, reference point at x = 100 m) and lane 5 (y −2.5…0 m, width 2.5 m).
  - Intersection: highway 1 (east–west), highway 3 (x 40…60 m, north–south), parallel highway 6
    (y 100…120 m, not meeting), intersection 4 (x 40…60, y −10…10) lying on 1 and 3, lane 5
    (x −200…40, y −4…0, width 4 m) entering 4; the car at (0, −2) in lane 5, or at (50, −2) inside 4.
  Weather is clear (dry, no precipitation, daylight, visibility 1000 m) unless the scene says otherwise.

  Stopping distance with the run's reading (T = 1.5 s; dry 4.5, wet 3.4, ice 1.5 m/s²):
  dry 10 m/s → 26.1 m, 15 → 47.5 m, 20 → 74.4 m, 25 → 106.9 m; wet 20 → 88.8 m; ice 15 → 97.5 m.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_603_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_603_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n
/-- Walking pace, 1.5 m/s. -/
def walk : Q := Units.micrometresPerSecond 1500000

-- Binders ↦ tracks: s ↦ 1

def carExt : Q × Q × Q := (cm 225, cm 90, cm 75)
def pedExt : Q × Q × Q := (cm 30, cm 30, cm 85)

/-- The judged car, heading east, on straight road (curvature zero). -/
def car (x y : Q) (v : Q) : RoadUser :=
  { Build.user 1 [.motorVehicle] (x, y) Build.east v carExt with roadCurvature := some Q.zero }

/-- A car on a curve of the given radius. -/
def carOnCurve (v : Q) (radius : Int) : RoadUser :=
  { car (m 0) (m 0) v with roadCurvature := some (Q.div (Units.perMetre 1) (m radius)) }

def ped (track : TrackId) (x y : Q) (heading : Vec) (v : Q) : RoadUser :=
  Build.user track [.pedestrian] (x, y) heading v pedExt

def clearEnv : Env :=
  { darkness := some false, precipitation := some false, wetRoad := some false
    iceOrSnow := some false, visibility := some (m 1000) }

-- Straight-road layout ------------------------------------------------------------------------

def highwayA (x1 : Int := 400) : Structure := Build.rect 1 .highway (m (-200)) (m (-10)) (m x1) (m 10)
def roadwayR (sight : Int) (x1 : Int := 400) : Structure :=
  { Build.rect 2 .roadway (m (-200)) (m (-6)) (m x1) (m 6) with sightDistance := some (m sight) }
def crest : Structure := { Build.rect 7 .crest (m 98) (m (-6)) (m 102) (m 6) with position := some (m 100, m 0) }
def narrowLane : Structure :=
  let l := Build.lane 5 [(m (-200), cm (-250)), (m 400, cm (-250)), (m 400, m 0), (m (-200), m 0)] Build.east
  { l with sightDistance := some (m 300), ways := some [1]
           lane := l.lane.map fun li => { li with width := some (cm 250) } }

def straight (users : List RoadUser) (sight : Int := 300) (env : Env := clearEnv)
    (extra : List Structure := []) : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) users ([highwayA, roadwayR sight] ++ extra) [] (env := env)

-- Intersection layout ---------------------------------------------------------------------------

def highwayB : Structure := Build.rect 3 .highway (m 40) (m (-200)) (m 60) (m 200)
def highwayC : Structure := Build.rect 6 .highway (m (-200)) (m 100) (m 400) (m 120)
def junction (sight : Int) : Structure :=
  { Build.rect 4 .intersection (m 40) (m (-10)) (m 60) (m 10) with
      ways := some [1, 3], sightDistance := some (m sight) }
def approachLane (sight : Int) : Structure :=
  let l := Build.lane 5 [(m (-200), m (-4)), (m 40, m (-4)), (m 40, m 0), (m (-200), m 0)] Build.east
    (enters := some 4)
  { l with sightDistance := some (m sight), ways := some [1]
           lane := l.lane.map fun li => { li with width := some (m 4) } }

/-- The car with its sight along highways 1, 3 and 6. -/
def withSight (u : RoadUser) (a b c : Int) : RoadUser :=
  { u with sightAlongWay := some [(1, m a), (3, m b), (6, m c)] }

def crossing (users : List RoadUser) (laneSight junctionSight : Int := 300) : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) users
      [highwayA, highwayB, highwayC, junction junctionSight, approachLane laneSight] [] (env := clearEnv)

/-- A T junction: highway 3 is only the north arm (y 10…200 m), the junction square mapped to
    highway 1, the junction still lying on both. -/
def stemB : Structure := Build.rect 3 .highway (m 40) (m 10) (m 60) (m 200)
def teeJunction (users : List RoadUser) : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) users
      [highwayA, stemB, highwayC, junction 300, approachLane 300] [] (env := clearEnv)

-- Planned witnesses ------------------------------------------------------------------------------

/-- `forbid` (violated): A car travels at 20 m/s on a dry curve of curvature 0.02 1/m (v squared times curvature 8 m/s², above the curve bound); no other road users. -/
def forbidTrace : Trace := straight [carOnCurve (mps 20) 50]

/-- `permit` (compliant): A car travels at 10 m/s on a straight dry road in daylight, sight distance 200 m, visibility 1000 m, no road user ahead or approaching. -/
def permitTrace : Trace := straight [car (m 0) (m 0) (mps 10)] (sight := 200)

/-- `idle` (not_applicable): The judged road user is a pedestrian walking on a sidewalk: no vehicle is judged. -/
def idleTrace : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ped 1 (m 0) (m 8) Build.east walk]
      [highwayA, roadwayR 300, Build.rect 8 .sidewalk (m (-200)) (m 6) (m 400) (m 10)] [] (env := clearEnv)

/-- `blind` (unknown): A car approaches an intersection behind a pedestrian crossing 10 m ahead; its speed is unobserved. -/
def blindTrace : Trace :=
  crossing [withSight (car (m 0) (m (-2)) (mps 15)) 500 500 500, ped 2 (cm 1255) (m (-2)) Build.north walk]

/-- `branch_1` (violated): A car travels at 15 m/s on a straight dry road with a pedestrian in its path 10 m ahead on the roadway: its stopping distance exceeds the gap. -/
def branch_1Trace : Trace :=
  straight [car (m 0) (m 0) (mps 15), ped 2 (cm 1255) (m 0) Build.north (mps 0)]

-- Further branches -------------------------------------------------------------------------------

/-- `branch_2` (violated): a car follows another at its own 15 m/s, 10 m gap: in its path ahead, not closing. -/
def branch_2Trace : Trace :=
  straight [car (m 0) (m 0) (mps 15), Build.user 2 [.motorVehicle] (cm 1450, m 0) Build.east (mps 15) carExt]

/-- `branch_3` (compliant): the public way ends at x = 10 m; the vehicle ahead at the car's own speed is past it, off any highway. -/
def branch_3Trace : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [car (m 0) (m 0) (mps 15), Build.user 2 [.motorVehicle] (m 20, m 0) Build.east (mps 15) carExt]
      [highwayA 10, roadwayR 300 10] [] (env := clearEnv)

/-- `branch_4` (violated): at 10 m/s a pedestrian crossing from the right, 12 m ahead and 3 m aside, will pass within 1.2 m of the car's centre; the gap (≈ 9.6 m) is below the stopping distance. -/
def branch_4Trace : Trace :=
  straight [car (m 0) (m 0) (mps 10), ped 2 (m 12) (m (-3)) Build.north walk]

/-- `branch_5` (compliant): the same crossing 8 m aside: closest approach ≈ 6.1 m, no conflict. -/
def branch_5Trace : Trace :=
  straight [car (m 0) (m 0) (mps 10), ped 2 (m 12) (m (-8)) Build.north walk]

/-- `branch_6` (violated): fog, visibility 20 m, at 15 m/s. -/
def branch_6Trace : Trace :=
  straight [car (m 0) (m 0) (mps 15)] (env := { clearEnv with visibility := some (m 20) })

/-- `branch_7` (violated): darkness, at 25 m/s: stopping distance beyond the headlamp reach. -/
def branch_7Trace : Trace :=
  straight [car (m 0) (m 0) (mps 25)] (env := { clearEnv with darkness := some true })

/-- `branch_8` (violated): icy road, visibility 80 m, at 15 m/s (dry it would stop in 47.5 m). -/
def branch_8Trace : Trace :=
  straight [car (m 0) (m 0) (mps 15)]
    (env := { clearEnv with iceOrSnow := some true, visibility := some (m 80) })

/-- `branch_9` (violated): wet road, visibility 80 m, at 20 m/s (dry it would stop in 74.4 m). -/
def branch_9Trace : Trace :=
  straight [car (m 0) (m 0) (mps 20)]
    (env := { clearEnv with wetRoad := some true, visibility := some (m 80) })

/-- `branch_10` (violated): rain on a road not recorded wet, visibility 80 m, at 20 m/s. -/
def branch_10Trace : Trace :=
  straight [car (m 0) (m 0) (mps 20)]
    (env := { clearEnv with precipitation := some true, visibility := some (m 80) })

/-- `branch_11` (violated): approaching the intersection in its approach lane at 15 m/s, the lane's sight distance 30 m. -/
def branch_11Trace : Trace :=
  crossing [withSight (car (m 0) (m (-2)) (mps 15)) 500 500 500] (laneSight := 30)

/-- `branch_12` (violated): crossing inside the intersection at 15 m/s, its sight distance 30 m. -/
def branch_12Trace : Trace :=
  crossing [withSight (car (m 50) (m (-2)) (mps 15)) 500 500 500] (junctionSight := 30)

/-- `branch_13` (violated): approaching the intersection at 15 m/s, sight along the crossing highway 20 m. -/
def branch_13Trace : Trace :=
  crossing [withSight (car (m 0) (m (-2)) (mps 15)) 500 20 500]

/-- `branch_14` (compliant): approaching the intersection at 15 m/s, sight along the crossing highway 500 m; short sight only along its own highway and a highway not meeting there. -/
def branch_14Trace : Trace :=
  crossing [withSight (car (m 0) (m (-2)) (mps 15)) 20 500 20]

/-- `branch_15` (violated): 98 m before a hill crest at 15 m/s, sight distance 30 m. -/
def branch_15Trace : Trace :=
  straight [car (m 0) (m 0) (mps 15)] (sight := 30) (extra := [crest])

/-- `branch_16` (violated): on a gentle curve (radius 200 m) at 15 m/s, sight distance 30 m. -/
def branch_16Trace : Trace :=
  straight [carOnCurve (mps 15) 200] (sight := 30)

/-- `branch_17` (violated): in a 2.5 m lane at 25 m/s: 0.7 m of margin, 1.0 m needed. -/
def branch_17Trace : Trace :=
  straight [car (m 0) (cm (-125)) (mps 25)] (extra := [narrowLane])

/-- `branch_18` (violated): crossing a T junction at 15 m/s, inside the junction square (mapped to its
    own highway), sight along the stem highway 20 m. -/
def branch_18Trace : Trace :=
  teeJunction [withSight (car (m 50) (m (-2)) (mps 15)) 500 20 500]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_603_1"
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
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .violated
  , witness "branch_14" branch_14Trace .compliant
  , witness "branch_15" branch_15Trace .violated
  , witness "branch_16" branch_16Trace .violated
  , witness "branch_17" branch_17Trace .violated
  , witness "branch_18" branch_18Trace .violated ]

end TrafficSpecWitness.NRS_484B_603_1
