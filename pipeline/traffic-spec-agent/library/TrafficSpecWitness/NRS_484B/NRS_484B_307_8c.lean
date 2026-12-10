/-
  Witnesses for NRS_484B_307_8c.

  Geometry (metres, +x east, +y north; every figure is the witness's own):
  - Intersection X (10): square (-7,-7)–(7,7), on the north–south highway H0 (1) and the east–west
    highway H1 (2).
  - South leg (H0): northbound lanes L1 (11, x 1–4, ordinal 1 of 2) and L2 (12, x 4–7, ordinal 2 of
    2), both entering X; the northbound one-way roadway RN (31, x 1–7, the approach segment entering
    X); a median M (30, x -1–1); a stop line SL (13, y -8 – -7.5) marking L1, L2 and RN.
  - East leg (H1): crosswalk CE (23, x 7–11) marking the westbound approach lane W1 (22, x 11–40,
    y 0–7, entering X); the eastbound exit lane E1 (21, y -7–0, entering none).
  - West leg (H1): eastbound approach lane WE (24, x -40 – -7, y -7–0, entering X).
  - Devices: head N (50) governs L1, L2; head W (51) governs W1; pedestrian head P (52) directs CE;
    head WE (54) governs WE.
  - s (track 1): a car, half-extents 2.4 × 0.9 m. Halt: centre (5.5, -10.45), its front 5 cm short of
    SL. Entry: centre (5.5, -7.5), north, 3 m/s (over SL and X). Turn: centre (6.5, -3.5), east, 3 m/s
    (in X). Longitudinal acceleration 0 throughout.
  - A pedestrian (track 2), half-extents 0.3 m; another car (track 3).
  Instants: 0, 1000, 2000 ms (two-scene traces: 0, 1000 ms).
  Closest approaches (constant velocities): forbid at 2000 ms, pedestrian at (10, -0.5) south
  1.4 m/s: 1.24 m at 1.34 s (clearance 3 m, horizon 3 s); at 1000 ms 4.5 m (no conflict).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_8c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_8c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

-- Binders ↦ tracks: s ↦ 1

-- ---------------------------------------------------------------------------------------------
-- Structures
-- ---------------------------------------------------------------------------------------------
def hNS : RegionId := 1
def hEW : RegionId := 2
def xI : RegionId := 10
def lnL1 : RegionId := 11
def lnL2 : RegionId := 12
def stopL : RegionId := 13
def lnE1 : RegionId := 21
def lnW1 : RegionId := 22
def cwE : RegionId := 23
def lnWE : RegionId := 24
def rwRE : RegionId := 26
def rwRW : RegionId := 27
def medM : RegionId := 30
def rwRN : RegionId := 31

def highwayNS : Structure := Build.rect hNS .highway (m (-7)) (m (-40)) (m 7) (m 40)
def highwayEW : Structure := Build.rect hEW .highway (m (-40)) (m (-7)) (m 40) (m 7)
def inter : Structure :=
  { Build.rect xI .intersection (m (-7)) (m (-7)) (m 7) (m 7) with ways := some [hNS, hEW] }
def laneL1 : Structure :=
  { Build.lane lnL1 (box (m 1) (m (-40)) (m 4) (m (-7))) Build.north none (some lnL2) (some 1) (some 2) none (some xI)
    with ways := some [hNS] }
def laneL2 : Structure :=
  { Build.lane lnL2 (box (m 4) (m (-40)) (m 7) (m (-7))) Build.north (some lnL1) none (some 2) (some 2) none (some xI)
    with ways := some [hNS] }
def roadRN : Structure :=
  { Build.rect rwRN .oneWayRoadway (m 1) (m (-40)) (m 7) (m (-7)) with
    ways := some [hNS], lane := some { direction := some Build.north, entersIntersection := some xI } }
def median : Structure := { Build.rect medM .medianOrDivider (m (-1)) (m (-40)) (m 1) (m (-7)) with ways := some [hNS] }
def stopLine : Structure :=
  { Build.rect stopL .stopLine (m 1) (cm (-800)) (m 7) (cm (-750)) with
    entranceOf := [lnL1, lnL2, rwRN], entranceObserved := true, markedBy := some .pavement, ways := some [hNS] }
def laneE1 : Structure :=
  { Build.lane lnE1 (box (m 11) (m (-7)) (m 40) (m 0)) Build.east none none (some 1) (some 1) none none true
    with ways := some [hEW] }
def laneW1 : Structure :=
  { Build.lane lnW1 (box (m 11) (m 0) (m 40) (m 7)) Build.west none none (some 1) (some 1) none (some xI)
    with ways := some [hEW] }
def crossE : Structure :=
  { Build.rect cwE .crosswalk (m 7) (m (-7)) (m 11) (m 7) with
    entranceOf := [lnW1], entranceObserved := true, ways := some [hEW] }
def laneWE : Structure :=
  { Build.lane lnWE (box (m (-40)) (m (-7)) (m (-7)) (m 0)) Build.east none none (some 1) (some 1) none (some xI)
    with ways := some [hEW] }
/-- branch_6: H1 one-way eastbound (to the right of northbound). -/
def roadRE : Structure :=
  { Build.rect rwRE .oneWayRoadway (m 11) (m (-7)) (m 40) (m 7) with
    ways := some [hEW], lane := some { direction := some Build.east } }
/-- branch_7: H1 one-way westbound (to the left of northbound). -/
def roadRW : Structure :=
  { Build.rect rwRW .oneWayRoadway (m (-40)) (m (-7)) (m (-7)) (m 7) with
    ways := some [hEW], lane := some { direction := some Build.west } }

/-- The two-way cross street: H0 divided (median, northbound one-way roadway), H1 two-way. -/
def baseStructures : List Structure :=
  [highwayNS, highwayEW, inter, laneL1, laneL2, roadRN, median, stopLine, laneE1, laneW1, crossE, laneWE]

-- ---------------------------------------------------------------------------------------------
-- Devices
-- ---------------------------------------------------------------------------------------------
def sig (id : DeviceId) (gov : List RegionId) (shows : List SignalIndication) : Device :=
  { Build.signal id gov shows with governsCrossing := some [] }
def headN (shows : List SignalIndication) : Device := sig 50 [lnL1, lnL2] shows
def headW : Device := sig 51 [lnW1] [.circularGreen]
def headWdirectsCrossing : Device := { headW with governsCrossing := some [cwE] }
def pedHead : Device :=
  { Build.device 52 .pedestrianSignal [] with pedState := some .walk, governsCrossing := some [cwE] }
def headWE : Device := sig 54 [lnWE] [.circularGreen]

def redDevices : List Device := [headN [.circularRed], headW, pedHead]

-- ---------------------------------------------------------------------------------------------
-- Road users
-- ---------------------------------------------------------------------------------------------
def carExtent : Q × Q × Q := (cm 240, cm 90, cm 75)
def subj (pos : Vec) (h : Vec) (speed : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] pos h speed carExtent) fun k => { k with accelLongitudinal := some Q.zero }
def ped (pos : Vec) (h : Vec) (speed : Q) : RoadUser := Build.user 2 [.pedestrian] pos h speed (cm 30, cm 30, cm 90)
def car (pos : Vec) (h : Vec) (speed : Q) : RoadUser := Build.user 3 [.motorVehicle] pos h speed carExtent

def sHalt : RoadUser := subj (cm 550, cm (-1045)) Build.north Q.zero
def sEnter : RoadUser := subj (cm 550, cm (-750)) Build.north (m 3)
def sTurn : RoadUser := subj (cm 650, cm (-350)) Build.east (m 3)

def intentRight : List DeclaredIntent :=
  [{ vehicle := 1, target := xI, values := [("int.right_turn", true), ("int.left_turn", false)] }]
def intentLeft : List DeclaredIntent :=
  [{ vehicle := 1, target := xI, values := [("int.right_turn", false), ("int.left_turn", true)] }]

def mk (t : Timestamp) (us : List RoadUser) (sts : List Structure) (ds : List Device)
    (ints : List DeclaredIntent := intentRight) : Scene :=
  Build.scene t (some 1) us sts ds (intents := ints)

/-- The pedestrian on CE walking south under walk. -/
def pedForbid (k : Nat) : RoadUser :=
  match k with
  | 0 => ped (m 10, cm 230) Build.south (cm 140)
  | 1 => ped (m 10, cm 90) Build.south (cm 140)
  | _ => ped (m 10, cm (-50)) Build.south (cm 140)

def sPath (k : Nat) : RoadUser :=
  match k with
  | 0 => sHalt
  | 1 => sEnter
  | _ => sTurn

/-- forbid / purpose_device_instruction_on (and, without devices, _off). -/
def forbidScenes (devices : Bool) : Trace :=
  [0, 1, 2].map fun k =>
    mk (1000 * (Int.ofNat k)) [sPath k, pedForbid k] baseStructures (if devices then redDevices else [])

/-- `forbid` (violated): s halts at the stop line of the rightmost lane under circular_red only, declares a right turn, the cross street is two-way; it proceeds into the intersection while a pedestrian walks under a walk indication in the crosswalk of its exit leg, and its closest approach to the pedestrian, within the horizon, is below the clearance. -/
def forbidTrace : Trace := forbidScenes true

/-- `permit` (compliant): The same approach and declaration; no pedestrian or other road user is near; s turns right on red. -/
def permitTrace : Trace :=
  [0, 1, 2].map fun k => mk (1000 * (Int.ofNat k)) [sPath k] baseStructures redDevices

/-- `idle` (not_applicable): The head governing the lane displays circular_green; s turns right without halting. -/
def idleTrace : Trace :=
  [0, 1, 2].map fun k =>
    let s := if k == 0 then subj (cm 550, m (-13)) Build.north (m 3) else sPath k
    mk (1000 * (Int.ofNat k)) [s, pedForbid k] baseStructures [headN [.circularGreen], headW, pedHead]

/-- `blind` (unknown): As in forbid, but the state of the head governing the lane is not observed. -/
def blindTrace : Trace := forbidScenes true

/-- `purpose_device_instruction_on` (violated): A head displaying circular_red only governs s's rightmost lane; s halts, declares a right turn onto a two-way street and turns right close in front of a pedestrian walking under a walk indication, without slowing. -/
def purpose_device_instruction_onTrace : Trace := forbidScenes true

/-- `purpose_device_instruction_off` (not_applicable): The same conduct, but no signal head governs s's lane: there is no red to turn on and no device instruction to yield under. -/
def purpose_device_instruction_offTrace : Trace := forbidScenes false

/-- `branch_1` (violated): a pedestrian standing in the intersection itself (not on the crosswalk),
    the crosswalk at the intersection directed by a traffic head showing circular_green (no
    pedestrian head); s, entering, approaches it to below the clearance. -/
def branch1Trace : Trace :=
  [0, 1, 2].map fun k =>
    let p := match k with
      | 0 => ped (cm 450, m (-1)) Build.east (cm 50)
      | 1 => ped (m 5, m (-1)) Build.east (cm 50)
      | _ => ped (cm 550, m (-1)) Build.east (cm 50)
    mk (1000 * (Int.ofNat k)) [sPath k, p] baseStructures [headN [.circularRed], headWdirectsCrossing]

/-- `branch_2` (violated): a car from the west on its green approach enters the intersection and,
    wholly inside it, is approached by s, turning, to below the clearance. -/
def branch2Trace : Trace :=
  [0, 1, 2].map fun k =>
    let o := match k with
      | 0 => car (m (-14), cm (-350)) Build.east (m 5)
      | 1 => car (cm (-920), cm (-350)) Build.east (m 5)
      | _ => car (m (-1), cm (-350)) Build.east (m 6)
    mk (1000 * (Int.ofNat k)) [sPath k, o] baseStructures [headN [.circularRed], headW, headWE]

/-- The moving-on-the-approach scene of s (not yet in the intersection). -/
def sCreep : RoadUser := subj (cm 550, cm (-950)) Build.north (m 3)

/-- `branch_3` (violated): s, after its halt, moves on along its lane, not yet in the intersection,
    toward a car on its green approach from the west, to below the clearance. -/
def branch3Trace : Trace :=
  [ mk 0 [sHalt, car (cm (-1775), cm (-350)) Build.east (cm 775)] baseStructures [headN [.circularRed], headW, headWE]
  , mk 1000 [sCreep, car (m (-10), cm (-350)) Build.east (cm 775)] baseStructures [headN [.circularRed], headW, headWE] ]

/-- `branch_4` (violated): as forbid, but the head turns circular_green after s entered on red. -/
def branch4Trace : Trace :=
  [0, 1, 2].map fun k =>
    let n := if k == 2 then headN [.circularGreen] else headN [.circularRed]
    mk (1000 * (Int.ofNat k)) [sPath k, pedForbid k] baseStructures [n, headW, pedHead]

/-- `branch_5` (compliant): s halts, then stands at rest inside the intersection while a pedestrian
    under walk approaches it on the crosswalk: it is at rest, so it yields. -/
def branch5Trace : Trace :=
  [ mk 0 [sHalt, ped (cm 1040, m (-5)) Build.west (cm 140)] baseStructures redDevices
  , mk 1000 [subj (cm 550, cm (-650)) Build.north Q.zero, ped (m 9, m (-5)) Build.west (cm 140)] baseStructures redDevices ]

/-- branch_6: the cross highway is one-way eastbound (to the right). -/
def oneWayRightStructures : List Structure :=
  [highwayNS, highwayEW, inter, laneL1, laneL2, roadRN, median, stopLine, laneE1, laneWE, roadRE]

/-- `branch_6` (violated): as branch_3, the intersecting highway one-way to the right. -/
def branch6Trace : Trace :=
  [ mk 0 [sHalt, car (cm (-1775), cm (-350)) Build.east (cm 775)] oneWayRightStructures [headN [.circularRed], headWE]
  , mk 1000 [sCreep, car (m (-10), cm (-350)) Build.east (cm 775)] oneWayRightStructures [headN [.circularRed], headWE] ]

/-- branch_7: H0 one-way northbound (no median), H1 one-way westbound (to the left). -/
def oneWayLeftStructures : List Structure :=
  [highwayNS, highwayEW, inter, laneL1, laneL2, roadRN, stopLine, laneW1, roadRW]

/-- `branch_7` (violated): s halts in the leftmost lane of the one-way highway, declares a left turn
    onto the one-way-to-the-left street, and moves on toward a car on its green approach from the
    east, to below the clearance. -/
def branch7Trace : Trace :=
  [ mk 0 [subj (cm 250, cm (-1045)) Build.north Q.zero, car (cm 1769, m 1) Build.west (cm 419)]
      oneWayLeftStructures [headN [.circularRed], headW] intentLeft
  , mk 1000 [subj (cm 250, cm (-950)) Build.north (m 4), car (cm 1350, m 1) Build.west (cm 419)]
      oneWayLeftStructures [headN [.circularRed], headW] intentLeft ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_8c"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 1000 * (Int.ofNat τ.length - 1))
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"]
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .violated
  , witness "branch_3" branch3Trace .violated
  , witness "branch_4" branch4Trace .violated
  , witness "branch_5" branch5Trace .compliant
  , witness "branch_6" branch6Trace .violated
  , witness "branch_7" branch7Trace .violated ]

end TrafficSpecWitness.NRS_484B_307_8c
