/-
  Witnesses for NRS_484B_307_7a_o1.

  Geometry (every figure the witness's own; none appears in the rule):
  - Intersection 10: the square (0,0)–(20,20) m.
  - Approach carrier 11: a northbound lane 4 m wide, centred at x = xc (14 m for the straight and
    left-turn scenes, 6 m for the right turn), from y = −40 to y = 0, recording that it enters 10.
    Where a roadway is wanted (branch_7, branch_8, branch_9), structure 12 is a northbound roadway
    approach segment (8..20 × −40..0) recording that it enters 10.
  - Signal heads 20 (and 21): traffic signals governing the carrier, with the indications named.
  - s (track 1): a motor vehicle, half-length 2 m, half-width 1 m, at 20 m/s; one scene every 50 ms.
    Straight (30 scenes): (xc, −5.5 + k) heading north, yaw 0; its front reaches the intersection at
    k = 4 (entry) and its rear clears y = 20 at k = 28 (leave); heading change 0°.
    Turn (34 scenes): north to k = 5 at (xc, −0.5); from k = 6 to 25 it moves 0.5 m across and 0.5 m
    up per scene, heading rotating, yaw ±90°/s (a 90° change over 20 samples of 50 ms); then west
    (left) or east (right) at 1 m per scene until its body clears the intersection at k = 32.
    The heading change before leaving is about ±90°: beyond 45° and short of 135°.
  - o (track 2, branch_2 only): a motor vehicle southbound at 10 m/s along x = 12.5, at y = 21.5 at
    the entry; with s at (14, −1.5) northbound at 20 m/s, the centres close at 30 m/s and pass 1.5 m
    apart after about 0.77 s: within 3 s, below 2.5 m.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_7a_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_7a_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The subject at a position and heading, with its yaw rate (deg/s). -/
def sUser (pos : Vec) (h : Vec) (yaw : Int) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] pos h (Units.metresPerSecond 20) (m 2, m 1, m 1))
    fun kn => { kn with yawRate := some (Units.degrees yaw) }

/-- Straight through, northbound along x = xc. -/
def straightUser (xc : Int) (k : Nat) : RoadUser :=
  sUser (m xc, cm (100 * (k : Int) - 550)) Build.north 0

/-- A turn: `sgn` = 1 left, −1 right. -/
def turnUser (xc : Int) (sgn : Int) (k : Nat) : RoadUser :=
  if k ≤ 5 then sUser (m xc, cm (100 * (k : Int) - 550)) Build.north 0
  else if k ≤ 25 then
    let j : Int := (k : Int) - 5
    sUser (cm (100 * xc - sgn * 50 * j), cm (-50 + 50 * j)) (m (-sgn * j), m (20 - j)) (sgn * 90)
  else
    let i : Int := (k : Int) - 25
    sUser (cm (100 * xc - sgn * 1000 - sgn * 100 * i), cm 950) (m (-sgn), m 0) 0

/-- The oncoming car of branch_2. -/
def oncoming (k : Nat) : RoadUser :=
  Build.withKin
    (Build.user 2 [.motorVehicle] (cm 1250, cm (2350 - 50 * (k : Int))) Build.south
      (Units.metresPerSecond 10) (m 2, m 1, m 1))
    fun kn => { kn with yawRate := some (Units.degrees 0) }

def X : Structure := Build.rect 10 .intersection (m 0) (m 0) (m 20) (m 20)

def laneAt (xc : Int) : Structure :=
  Build.lane 11 [(m (xc - 2), m (-40)), (m (xc + 2), m (-40)), (m (xc + 2), m 0), (m (xc - 2), m 0)]
    Build.north (enters := some 10)

def roadway : Structure :=
  { Build.lane 12 [(m 8, m (-40)), (m 20, m (-40)), (m 20, m 0), (m 8, m 0)] Build.north
      (enters := some 10) with kind := .roadway }

def fyaLeft : SignalIndication := .flashingYellowArrow .left
def fyaRight : SignalIndication := .flashingYellowArrow .right

def mk (n : Nat) (users : Nat → List RoadUser) (structs : List Structure) (devs : List Device) : Trace :=
  Build.trace n 0 (Units.milliseconds 50) fun k t => Build.scene t (some 1) (users k) structs devs

def straightTrace (devs : List Device) : Trace :=
  mk 30 (fun k => [straightUser 14 k]) [X, laneAt 14] devs

def leftTrace (devs : List Device) : Trace :=
  mk 34 (fun k => [turnUser 14 1 k]) [X, laneAt 14] devs

/-- `forbid` (violated): s, a car in a left-turn lane whose head displays flashing_yellow_arrow(left) only, enters the intersection with no other road user near and drives straight through, its heading change below the turn threshold, and leaves it. -/
def forbidTrace : Trace := straightTrace [Build.signal 20 [11] [fyaLeft]]

/-- `permit` (compliant): The same approach and head; s enters with no road user near and turns left by a right angle, leaving the intersection with a heading change above the turn threshold and below the U-turn threshold. -/
def permitTrace : Trace := leftTrace [Build.signal 20 [11] [fyaLeft]]

/-- `idle` (not_applicable): The head governing the approach displays circular_green only; s drives straight through the intersection. -/
def idleTrace : Trace := straightTrace [Build.signal 20 [11] [.circularGreen]]

/-- `blind` (unknown): As in forbid, but the state of the head governing the approach is not observed at the entry. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): The head governing the approach displays flashing_yellow_arrow(left) and circular_green together; s enters with no road user near and drives straight through, a movement the circular green permits. -/
def branch_1Trace : Trace := straightTrace [Build.signal 20 [11] [fyaLeft, .circularGreen]]

/-- `branch_2` (violated): Flashing_yellow_arrow(left) only; s turns left as indicated, but at its entry an oncoming car approaches it within the conflict horizon to below the conflict clearance. -/
def branch_2Trace : Trace :=
  mk 34 (fun k => [turnUser 14 1 k, oncoming k]) [X, laneAt 14] [Build.signal 20 [11] [fyaLeft]]

/-- `branch_3` (violated): the head displays flashing_yellow_arrow(right) only; s turns left. -/
def branch_3Trace : Trace := leftTrace [Build.signal 20 [11] [fyaRight]]

/-- `branch_4` (violated): the head displays flashing_yellow_arrow(left) only; s turns right. -/
def branch_4Trace : Trace :=
  mk 34 (fun k => [turnUser 6 (-1) k]) [X, laneAt 6] [Build.signal 20 [11] [fyaLeft]]

/-- `branch_5` (compliant): the head displays flashing_yellow_arrow(left) and green_arrow(straight); s drives straight through. -/
def branch_5Trace : Trace :=
  straightTrace [Build.signal 20 [11] [fyaLeft, .greenArrow .straight]]

/-- `branch_6` (violated): s approaches on a roadway approach segment (no lane) governed by a head displaying flashing_yellow_arrow(left); s drives straight through. -/
def branch_6Trace : Trace :=
  mk 30 (fun k => [straightUser 14 k]) [X, roadway] [Build.signal 20 [12] [fyaLeft]]

/-- `branch_7` (not_applicable): s is in a lane that enters the intersection, governed by no head; the roadway beneath it, governed by a head displaying flashing_yellow_arrow(left), is no approach carrier; s drives straight through. -/
def branch_7Trace : Trace :=
  mk 30 (fun k => [straightUser 14 k]) [X, laneAt 14, roadway] [Build.signal 20 [12] [fyaLeft]]

/-- `branch_8` (compliant): s's lane is governed by a head displaying flashing_yellow_arrow(left) and s turns left; the roadway beneath, governed by a head displaying flashing_yellow_arrow(right), is no approach carrier. -/
def branch_8Trace : Trace :=
  mk 34 (fun k => [turnUser 14 1 k]) [X, laneAt 14, roadway]
    [Build.signal 20 [11] [fyaLeft], Build.signal 21 [12] [fyaRight]]

/-- `purpose_device_instruction_on` (violated): A head displaying flashing_yellow_arrow(left) only governs s's left-turn lane; s enters with no one near and drives straight through, against the arrow's instruction. -/
def purpose_device_instruction_onTrace : Trace := forbidTrace

/-- `purpose_device_instruction_off` (not_applicable): The same conduct, but no signal head governs s's lane: there is no device instruction, and s drives straight through the intersection. -/
def purpose_device_instruction_offTrace : Trace := straightTrace []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_7a_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 50 * ((τ.length : Int) - 1))
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .compliant
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_7a_o1
