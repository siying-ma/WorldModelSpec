/-
  Witnesses for NRS_484B_477_2.

  Geometry (metres, +x east, +y north). The alley (region 1) is the strip x 0..100, y 0..6. A
  driveway entrance (region 2, kind driveway) meets it on its north side: x 40..46, y 5.5..9, so a
  body hugging the north edge of the alley lies across it. The subject s (track 1, a motor vehicle,
  half-extent 2.4 × 1.0 × 0.8) heads east with its centre at y 5, its footprint y 4..6; at x 43 its
  footprint (x 40.6..45.4) overlaps the entrance, at x 20 (x 17.6..22.4) it does not.
  Three observations, one second apart. At rest is speed zero (well under p.halt_speed_tolerance,
  0.1 m/s); moving is 2 m/s.

  The branch witnesses add, one at a time, what each halt exception of DEF-NRS-484A-260 reads:
  - another road user o (track 2, same body) ahead or behind s on the same line (y 5), or 3 m to the
    side (y 8): at rest 2 m ahead (gap at most p.queue_standstill_gap, 4 m), at rest 10 m ahead, at
    rest 2 m behind, or 5.2 m behind (centres 10 m apart) closing at 5 m/s (centres meet in 2 s,
    inside p.conflict_horizon 3 s, closest distance 0 < p.conflict_clearance 2.5 m), passing 3 m to
    the side (closest distance 3 m), or driving away;
  - a lane (region 10, x 0..48, y 0..6) under s, entering an intersection (region 20) either close
    (x 48..60: 2.6 m from s's body, within p.stop_point_tolerance 5 m) or far (x 60..72: 14.6 m),
    with a stop line (region 30) or a crosswalk (region 31) marking the lane's entrance close
    (x 48..48.5 / 48..51: 2.6 m) or far (x 58..58.5: 12.6 m), and a stop sign, traffic signal or
    police officer governing it.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_477_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_477_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def body : Q × Q × Q := (cm 240, m 1, cm 80)

/-- The subject at `(x, 5)`, heading east at `speed`. -/
def car (x : Q) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, m 5) Build.east speed body

/-- Another vehicle, track 2. -/
def other (x y : Q) (heading : Vec) (speed : Q) : RoadUser :=
  Build.user 2 [.motorVehicle] (x, y) heading speed body

def alley : Structure := Build.rect 1 .alley (m 0) (m 0) (m 100) (m 6)

def entrance : Structure :=
  { Build.rect 2 .drivewayOrAlleyEntrance (m 40) (cm 550) (m 46) (m 9) with
    entranceKind := some .driveway }

/-- A lane under s entering intersection 20. -/
def laneIn : Structure :=
  Build.lane 10 [(m 0, m 0), (m 48, m 0), (m 48, m 6), (m 0, m 6)] Build.east (enters := some 20)

/-- The same lane recorded as entering no intersection. -/
def laneNone : Structure :=
  Build.lane 10 [(m 0, m 0), (m 48, m 0), (m 48, m 6), (m 0, m 6)] Build.east (entersNone := true)

/-- A lane s is not on. -/
def laneAway : Structure :=
  Build.lane 11 [(m 0, m 20), (m 48, m 20), (m 48, m 26), (m 0, m 26)] Build.east

def xNear : Structure := Build.rect 20 .intersection (m 48) (m 0) (m 60) (m 6)
def xFar : Structure := Build.rect 20 .intersection (m 60) (m 0) (m 72) (m 6)
def xUnder : Structure := Build.rect 20 .intersection (m 44) (m 0) (m 60) (m 6)

def stopLine (x0 : Q) (marks : List RegionId) : Structure :=
  { Build.rect 30 .stopLine x0 (m 0) (Q.add x0 (cm 50)) (m 6) with
    entranceOf := marks, entranceObserved := true, markedBy := some .pavement }

def crosswalk (x0 : Q) (marks : List RegionId) : Structure :=
  { Build.rect 31 .crosswalk x0 (m 0) (Q.add x0 (m 3)) (m 6) with
    entranceOf := marks, entranceObserved := true, marked := some true }

def officer (role : HumanRole) (ind : HumanIndication) (governs : List RegionId) : Device :=
  { Build.device 102 .humanDirection governs with humanRole := some role, humanIndication := some ind }

def stopSign (governs : List RegionId) : Device := Build.sign 100 .stopSign governs

def signal (shows : List SignalIndication) : Device := Build.signal 101 [10] shows

/-- Three observations of the same scene. -/
def steady (users : List RoadUser) (extra : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) users ([alley, entrance] ++ extra) devices

/-- s at rest across the entrance. -/
def parked : RoadUser := car (m 43) Q.zero

/-- s driving across the entrance at 2 m/s: x 41, 43, 45, its footprint on the entrance at each. -/
def drivingTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (Q.add (m 41) (m (2 * (k : Int)))) (m 2)] [alley, entrance] []

/-- `forbid` (violated): s at rest in an alley, its footprint overlapping a driveway entrance of kind driveway; no other road user, no device. -/
def forbidTrace : Trace := steady [parked] [] []

/-- `permit` (compliant): The same place; s moving above p.halt_speed_tolerance. -/
def permitTrace : Trace := drivingTrace

/-- `idle` (not_applicable): s at rest in an alley, its footprint on no driveway or property entrance. -/
def idleTrace : Trace := steady [car (m 20) Q.zero] [] []

/-- `blind` (unknown): As forbid, but s's speed is not observed. -/
def blindTrace : Trace := steady [parked] [] []

/-- `purpose_standing_or_parking_halt` (violated): s at rest in an alley, its footprint overlapping a driveway entrance of kind driveway; no other road user, no device. -/
def purpose_standing_or_parking_haltTrace : Trace := steady [parked] [] []

/-- `purpose_standing_or_parking_move` (compliant): The same place; s drives across the entrance above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace := drivingTrace

-- Branches: the halt exceptions, one limb at a time.
/-- branch_1 (compliant): a vehicle at rest 2 m ahead of s holds it in place. -/
def branch1 : Trace := steady [parked, other (cm 4980) (m 5) Build.east Q.zero] [] []
/-- branch_2 (violated): the vehicle ahead is 10 m away. -/
def branch2 : Trace := steady [parked, other (cm 5780) (m 5) Build.east Q.zero] [] []
/-- branch_3 (violated): the vehicle is 2 m behind s, not in its path. -/
def branch3 : Trace := steady [parked, other (cm 3620) (m 5) Build.east Q.zero] [] []
/-- branch_4 (compliant): a vehicle behind closes on s at 5 m/s; centres meet within the horizon. -/
def branch4 : Trace := steady [parked, other (m 33) (m 5) Build.east (m 5)] [] []
/-- branch_5 (violated): it closes but passes 3 m to the side, beyond the conflict clearance. -/
def branch5 : Trace := steady [parked, other (m 33) (m 8) Build.east (m 5)] [] []
/-- branch_6 (violated): the vehicle behind drives away. -/
def branch6 : Trace := steady [parked, other (m 33) (m 5) Build.west (m 5)] [] []
/-- branch_7 (compliant): a police officer directs stop on the lane s occupies. -/
def branch7 : Trace := steady [parked] [laneIn, xFar] [officer .policeOfficer .stop [10]]
/-- branch_8 (violated): the officer directs proceed. -/
def branch8 : Trace := steady [parked] [laneIn, xFar] [officer .policeOfficer .proceed [10]]
/-- branch_9 (violated): a flagger, not a police officer, directs stop. -/
def branch9 : Trace := steady [parked] [laneIn, xFar] [officer .flagger .stop [10]]
/-- branch_10 (violated): the officer's stop governs a lane s is not on. -/
def branch10 : Trace := steady [parked] [laneIn, xFar, laneAway] [officer .policeOfficer .stop [11]]
/-- branch_11 (compliant): a stop sign governs s's lane, s within the tolerance of the intersection. -/
def branch11 : Trace := steady [parked] [laneIn, xNear] [stopSign [10]]
/-- branch_12 (violated): the intersection is far. -/
def branch12 : Trace := steady [parked] [laneIn, xFar] [stopSign [10]]
/-- branch_13 (compliant): intersection far, a stop line marking s's lane close. -/
def branch13 : Trace := steady [parked] [laneIn, xFar, stopLine (m 48) [10]] [stopSign [10]]
/-- branch_14 (violated): the close stop line marks no carrier. -/
def branch14 : Trace := steady [parked] [laneIn, xFar, stopLine (m 48) []] [stopSign [10]]
/-- branch_15 (violated): the stop line marking s's lane is far. -/
def branch15 : Trace := steady [parked] [laneIn, xFar, stopLine (m 58) [10]] [stopSign [10]]
/-- branch_16 (compliant): intersection far, a crosswalk marking s's lane close. -/
def branch16 : Trace := steady [parked] [laneIn, xFar, crosswalk (m 48) [10]] [stopSign [10]]
/-- branch_17 (violated): the close crosswalk marks no carrier. -/
def branch17 : Trace := steady [parked] [laneIn, xFar, crosswalk (m 48) []] [stopSign [10]]
/-- branch_18 (violated): the crosswalk marking s's lane is far. -/
def branch18 : Trace := steady [parked] [laneIn, xFar, crosswalk (m 56) [10]] [stopSign [10]]
/-- branch_19 (violated): the lane enters no intersection. -/
def branch19 : Trace := steady [parked] [laneNone, xNear] [stopSign [10]]
/-- branch_20 (violated): s already stands in the intersection. -/
def branch20 : Trace := steady [parked] [laneIn, xUnder] [stopSign [10]]
/-- branch_21 (violated): the stop sign governs nothing s occupies. -/
def branch21 : Trace := steady [parked] [laneIn, xNear] [stopSign []]
/-- branch_22 (compliant): a traffic signal showing circular red governs s's lane, intersection close. -/
def branch22 : Trace := steady [parked] [laneIn, xNear] [signal [.circularRed]]
/-- branch_23 (violated): the signal shows circular green. -/
def branch23 : Trace := steady [parked] [laneIn, xNear] [signal [.circularGreen]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_477_2"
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
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch1 .compliant
  , witness "branch_2" branch2 .violated
  , witness "branch_3" branch3 .violated
  , witness "branch_4" branch4 .compliant
  , witness "branch_5" branch5 .violated
  , witness "branch_6" branch6 .violated
  , witness "branch_7" branch7 .compliant
  , witness "branch_8" branch8 .violated
  , witness "branch_9" branch9 .violated
  , witness "branch_10" branch10 .violated
  , witness "branch_11" branch11 .compliant
  , witness "branch_12" branch12 .violated
  , witness "branch_13" branch13 .compliant
  , witness "branch_14" branch14 .violated
  , witness "branch_15" branch15 .violated
  , witness "branch_16" branch16 .compliant
  , witness "branch_17" branch17 .violated
  , witness "branch_18" branch18 .violated
  , witness "branch_19" branch19 .violated
  , witness "branch_20" branch20 .violated
  , witness "branch_21" branch21 .violated
  , witness "branch_22" branch22 .compliant
  , witness "branch_23" branch23 .violated ]

end TrafficSpecWitness.NRS_484B_477_2
