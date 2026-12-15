/-
  Witnesses for LVMC_11_52_130_A15.

  The carriageway: lane 100, eastbound, y ∈ [0, 3.5] m, x ∈ [-100, 100] m (to x = 5 where it enters
  intersection 300 in branch_9). The curb strip north of it (y ∈ [3.5, 6]) is no structure; a
  sidewalk (120) is laid there in branch_5, a shoulder (110) south of the lane (y ∈ [-3, 0]) in
  branch_12. Cars are 5 m × 2 m (half-extents 2.5, 1, 0.75), pedestrians 0.6 m × 0.6 m.
  s (track 1) is a car at (0, 1.75) in lane 100, or at the curb at (0, 4.75), always at rest except
  in purpose_standing_or_parking_move. t (track 2) is a car at rest at (-7, 1.75): a body gap of 2 m
  behind s, s in its path ahead. Static scenes are three instants one second apart; scenes with a
  moving road user are two instants half a second apart.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A15
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A15

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 250, m 1, cm 75)
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

def car (id : TrackId) (x y : Q) (h : Vec) (v : Q) : RoadUser :=
  Build.user id [.motorVehicle] (x, y) h v carExtent
def ped (id : TrackId) (x y : Q) : RoadUser :=
  Build.user id [.pedestrian] (x, y) Build.east Q.zero pedExtent

/-- s at rest in lane 100. -/
def sInLane : RoadUser := car 1 (m 0) (cm 175) Build.east Q.zero
/-- s at rest at the curb, north of lane 100. -/
def sAtCurb : RoadUser := car 1 (m 0) (cm 475) Build.east Q.zero
/-- t at rest 2 m behind s in lane 100. -/
def tBehind : RoadUser := car 2 (m (-7)) (cm 175) Build.east Q.zero

def laneBox (x1 : Q) : List Vec := [(m (-100), m 0), (x1, m 0), (x1, cm 350), (m (-100), cm 350)]
def lane100 : Structure := Build.lane 100 (laneBox (m 100)) Build.east

def static (users : List RoadUser) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) users structures devices

/-- The queue scene of forbid. -/
def queueScene (structures : List Structure) (devices : List Device) : Trace :=
  static [sInLane, tBehind] (lane100 :: structures) devices

/-- `forbid` (violated): s is at rest in a travel lane with no stop sign, signal, railway device or police officer governing it and no road user in its path ahead; a car t is at rest directly behind s, s in t's path ahead with a body gap below p.queue_standstill_gap. -/
def forbidTrace : Trace := queueScene [] []

/-- `permit` (compliant): As forbid, but a car u is at rest in s's path ahead with a body gap below p.queue_standstill_gap: s is held in a queue, its halt is necessary to avoid conflict, and t behind it is held too. -/
def permitTrace : Trace :=
  static [sInLane, tBehind, car 3 (m 7) (cm 175) Build.east Q.zero] [lane100] []

/-- `idle` (not_applicable): s is at rest at the curb out of every lane, no pedestrian near it, no road user has it in its path ahead, and no road user is hidden near it; no place condition holds.
    A car passes in lane 100 at 10 m/s, 3 m to the side of s's centre line. -/
def idleTrace : Trace :=
  Build.trace 2 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ sAtCurb, car 3 (m (-20 + 5 * (k : Int))) (cm 175) Build.east (m 10) ]
      [ lane100 ]
      [ ]

/-- The hidden-pedestrian scene: s at the curb, pedestrian 2 at (3.5, 3.0) (0.7 m ahead of and 0.45 m
    beside s's front corner), car 3 in lane 100 at 10 m/s closing on it (closest centre distance
    1.25 m in under 2 s; s itself stays 3 m to the side of car 3's path). -/
def hiddenScene (visible : Option Bool) : Trace :=
  Build.trace 2 0 (Units.milliseconds 500) fun k t =>
    let sc := Build.scene t (some 1)
      [ sAtCurb, ped 2 (cm 350) (m 3), car 3 (m (-15 + 5 * (k : Int))) (cm 175) Build.east (m 10) ]
      [ lane100 ]
      [ ]
    match visible with
    | none => sc
    | some v => Build.withRelations sc [Build.relation 3 2 (fun r => { r with visible := some v })]

/-- `blind` (unknown): s is at rest at the curb; a pedestrian x stands 1 m beside s's front corner while a moving car m closes on x within p.conflict_horizon to below p.conflict_clearance; whether x is visible from m is not observed; no queue, device, officer or crosswalk. -/
def blindTrace : Trace := hiddenScene none

/-- `purpose_standing_or_parking_halt` (violated): The situation of forbid: s at rest at the place the paragraph lists, no exception holding. -/
def purpose_standing_or_parking_haltTrace : Trace := queueScene [] []

/-- `purpose_standing_or_parking_move` (compliant): The same scene as purpose_standing_or_parking_halt, every other road user and device unchanged, but s moves through the place at a speed above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (5 * (k : Int))) (cm 175) Build.east (m 5), tBehind ]
      [ lane100 ]
      [ ]

/-- `branch_1` (violated): s is at rest with its footprint on a marked crosswalk, a pedestrian's body within p.pedestrian_vicinity_reach of s; no road user is in s's path ahead and no device or officer governs s's lane. -/
def branch_1Trace : Trace :=
  static [sInLane, ped 2 (m 2) (cm 450)]
    [ lane100, { Build.rect 210 .crosswalk (m (-1)) (m 0) (m 3) (cm 350) with marked := some true } ]
    []

def police (ind : HumanIndication) : Device :=
  { Build.device 40 .humanDirection [100] with humanRole := some .policeOfficer, humanIndication := some ind }

/-- `branch_2` (compliant): As forbid, but a police officer whose direction governs s's lane shows the indication stop. -/
def branch_2Trace : Trace := queueScene [] [police .stop]

/-- `branch_3` (violated): s at rest in lane 100; car t approaches from 15 m behind at 10 m/s, s in its path ahead (a serious conflict); no exception. -/
def branch_3Trace : Trace :=
  Build.trace 2 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ sInLane, car 2 (m (-20 + 5 * (k : Int))) (cm 175) Build.east (m 10) ]
      [ lane100 ]
      [ ]

/-- `branch_4` (compliant): as forbid, and a car u in s's path ahead, 7 m away, drives towards s at
    5 m/s (closest approach within the horizon): s halts to avoid the conflict. -/
def branch_4Trace : Trace :=
  Build.trace 2 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ sInLane, tBehind, car 3 (cm (1200 - 250 * (k : Int))) (cm 175) Build.west (m 5) ]
      [ lane100 ]
      [ ]

/-- `branch_5` (violated): s at rest on a sidewalk, a pedestrian 0.45 m beside it; no other exception. -/
def branch_5Trace : Trace :=
  static [car 1 (m 0) (cm 525) Build.east Q.zero, ped 2 (m (-1)) (m 7)]
    [ lane100, Build.rect 120 .sidewalk (m (-50)) (cm 350) (m 50) (cm 750) ]
    []

/-- `branch_6` (violated): the blind scene with the pedestrian observed not visible from the car. -/
def branch_6Trace : Trace := hiddenScene (some false)

def stopLineFor (id : RegionId) (x0 x1 y0 y1 : Q) (carriers : List RegionId) : Structure :=
  { Build.rect id .stopLine x0 y0 x1 y1 with entranceOf := carriers, entranceObserved := true, markedBy := some .pavement }
def crosswalkFor (id : RegionId) (x0 x1 : Q) (carriers : List RegionId) : Structure :=
  { Build.rect id .crosswalk x0 (m 0) x1 (cm 350) with entranceOf := carriers, entranceObserved := true, marked := some true }

/-- `branch_7` (compliant): as forbid, with a stop sign governing lane 100 and s 1.5 m before the
    stop line marking lane 100's entrance. -/
def branch_7Trace : Trace :=
  queueScene [stopLineFor 200 (m 4) (cm 430) (m 0) (cm 350) [100]] [Build.sign 30 .stopSign [100]]

/-- `branch_8` (compliant): as forbid, with a signal head showing circular red over lane 100 and s
    1.5 m before the crosswalk marking lane 100's entrance. -/
def branch_8Trace : Trace :=
  queueScene [crosswalkFor 210 (m 4) (m 7) [100]] [Build.signal 31 [100] [.circularRed]]

/-- `branch_9` (compliant): as forbid, but lane 100 ends at x = 5 entering intersection 300; a signal
    shows flashing red over lane 100; the only stop line marks the opposite lane 101; s is 2.5 m
    from the intersection. -/
def branch_9Trace : Trace :=
  static [sInLane, tBehind]
    [ Build.lane 100 (laneBox (m 5)) Build.east (enters := some 300)
    , Build.lane 101 [(m 25, cm 350), (m 100, cm 350), (m 100, m 7), (m 25, m 7)] Build.west (enters := some 300)
    , Build.rect 300 .intersection (m 5) (m (-10)) (m 25) (m 15)
    , stopLineFor 201 (cm 2550) (cm 2580) (cm 350) (m 7) [101]
    , { Build.rect 211 .crosswalk (m 26) (cm 350) (m 29) (m 7) with
          entranceOf := [101], entranceObserved := true, marked := some true } ]
    [ Build.signal 31 [100] [.flashingRed] ]

/-- `branch_10` (compliant): as forbid, with a railway gate down and lights flashing governing lane
    100, s 12.5 m before the level crossing. -/
def branch_10Trace : Trace :=
  queueScene [Build.rect 400 .railwayCrossing (m 15) (m (-2)) (m 20) (m 6)]
    [{ Build.device 32 .railwaySignalOrGate [100] with railLights := some .flashing, gate := some .up }]

/-- A rule of the set `requiredBy` ranges over: a vehicle occupying a transit stop must halt there. -/
def haltMember : Rule :=
  { id := "WITNESS_HALT_AT_TRANSIT_STOP"
    laws := []
    binders := [{ name := "v", cls := .atom "ru_aggregate" [.var "v", .lit "DEF-NRS-484A-320::vehicle"] [] }]
    applicability := .existsRegion (.lit "transit_stop") "z" (.atom "rel_occupies" [.var "v", .var "z"] [])
    obligation := .cmp (.measure "kin_speed" [.var "v"]) .le (.param "p.halt_speed_tolerance")
    cases := [{ name := "halt_at_stop", kind := .requires .halt
                shown := .cmp (.measure "kin_speed" [.var "v"]) .le (.param "p.halt_speed_tolerance") }] }

/-- `branch_11` (compliant): as forbid, but s stands on a transit stop where a rule of the set
    requires it to halt (in compliance with law). -/
def branch_11Trace : Trace :=
  queueScene [Build.rect 500 .transitStop (m (-3)) (m 0) (m 3) (cm 350)] []

/-- `branch_12` (compliant): s and t queued on shoulder 110 (no lane occupied by s); a railway gate
    lowering governs the shoulder, lights dark; s 12.5 m before the level crossing. -/
def branch_12Trace : Trace :=
  static [car 1 (m 0) (cm (-150)) Build.east Q.zero, car 2 (m (-7)) (cm (-150)) Build.east Q.zero]
    [ lane100, Build.rect 110 .shoulder (m (-100)) (m (-3)) (m 100) (m 0)
    , Build.rect 400 .railwayCrossing (m 15) (m (-3)) (m 20) (m 6) ]
    [{ Build.device 32 .railwaySignalOrGate [110] with railLights := some .dark, gate := some .lowering }]

/-- `branch_13` (violated): as branch_8, but the signal shows circular green. -/
def branch_13Trace : Trace :=
  queueScene [crosswalkFor 210 (m 4) (m 7) [100]] [Build.signal 31 [100] [.circularGreen]]

/-- `branch_14` (violated): as branch_2, but the officer's indication is proceed. -/
def branch_14Trace : Trace := queueScene [] [police .proceed]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A15"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [haltMember] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.visible"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .compliant
  , witness "branch_13" branch_13Trace .violated
  , witness "branch_14" branch_14Trace .violated ]

end TrafficSpecWitness.LVMC_11_52_130_A15
