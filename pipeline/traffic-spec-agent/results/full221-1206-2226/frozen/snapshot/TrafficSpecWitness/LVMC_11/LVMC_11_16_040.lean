/-
  Witnesses for LVMC_11_16_040.

  Geometry (metres, +x east, +y north): highway 1 runs north–south (x ∈ [-10, 10]), highway 2
  east–west (y ∈ [-10, 10]); they meet in intersection 10 (the square [-10, 10]²), which lies on
  both. Approach lanes, each recording the intersection it enters: 11 northbound on highway 1
  (x ∈ [0, 5], y ∈ [-100, -10]), 12 southbound on highway 1 (x ∈ [-5, 0], y ∈ [10, 100]),
  13 eastbound on highway 2 (x ∈ [-100, -10], y ∈ [-5, 0]), 14 westbound on highway 2
  (x ∈ [10, 100], y ∈ [0, 5]).
  The subject, track 1, a motor vehicle (half-extent 2.5 × 1 × 1 m), drives north along x = 2.5
  on lane 11 into and through the intersection, one observation a second. At its first
  observation its body is within 100 ft (30.48 m) of the intersection (27.5 m in the scenes at
  30 mph, 17.5 m at 10 mph).
  Sight: lane 11's sight distance is 200 m (clear) except in branch_3 (5 m); the sight along
  highway 2 is 10 m (obstructed by a building) except in idle and branch_3 (200 m); the sight
  along highway 1 is 200 m.
  Speeds: 30 mph (well above 15 mph) everywhere but permit (10 mph).
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_16_040
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_16_040

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Int) : List Vec := [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

def hwyNS : Structure := Build.rect 1 .highway (m (-10)) (m (-200)) (m 10) (m 200)
def hwyEW : Structure := Build.rect 2 .highway (m (-200)) (m (-10)) (m 200) (m 10)
def junction : Structure :=
  { Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10) with ways := some [1, 2] }

def structures (sd : Q) : List Structure :=
  [ hwyNS, hwyEW, junction
  , { Build.lane 11 (box 0 (-100) 5 (-10)) Build.north (enters := some 10) with
        ways := some [1], sightDistance := some sd }
  , { Build.lane 12 (box (-5) 10 0 100) Build.south (enters := some 10) with
        ways := some [1], sightDistance := some (m 200) }
  , { Build.lane 13 (box (-100) (-5) (-10) 0) Build.east (enters := some 10) with
        ways := some [2], sightDistance := some (m 200) }
  , { Build.lane 14 (box 10 0 100 5) Build.west (enters := some 10) with
        ways := some [2], sightDistance := some (m 200) } ]

def fast : Q := Units.mph 30
def slow : Q := Units.mph 10

/-- The subject's northward position at observation k (one second apart). -/
def yAt (y0 : Int) (v : Q) (k : Nat) : Q := Q.add (m y0) (Q.mul v (Q.ofInt k))

def subject (y0 : Int) (v : Q) (along : Option (List (RegionId × Q))) (k : Nat) : RoadUser :=
  { Build.user 1 [.motorVehicle] (cm 250, yAt y0 v k) Build.north v (cm 250, m 1, m 1) with
      sightAlongWay := along }

def approach (n : Nat) (y0 : Int) (v : Q) (sd : Q) (along : Option (List (RegionId × Q)))
    (devs : List Device) : Trace :=
  Build.trace n 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subject y0 v along k] (structures sd) devs

def blocked : Option (List (RegionId × Q)) := some [(1, m 200), (2, m 10)]
def clear : Option (List (RegionId × Q)) := some [(1, m 200), (2, m 200)]

/-- `forbid` (violated): At an intersection with no signal and no stop or yield sign on any approach, a building limits the sight along the cross street well below one hundred feet during s's last hundred feet of approach; s traverses well above the literal limit. -/
def forbidTrace : Trace := approach 6 (-40) fast (m 200) blocked []

/-- `permit` (compliant): The same approach, s traversing below the limit. -/
def permitTrace : Trace := approach 9 (-30) slow (m 200) blocked []

/-- `idle` (not_applicable): An uncontrolled intersection with clear sight to it and along the cross street throughout the approach. -/
def idleTrace : Trace := approach 6 (-40) fast (m 200) clear []

/-- `blind` (unknown): The forbid scene, the sight along the cross street not reported, the sight to the intersection clear, s above the limit. -/
def blindTrace : Trace := approach 6 (-40) fast (m 200) none []

/-- `branch_1` (not_applicable): The obstructed approach, but the cross street's lanes into the intersection carry stop signs and s's do not: s is on the through street. -/
def branch_1Trace : Trace :=
  approach 6 (-40) fast (m 200) blocked
    [Build.sign 21 .stopSign [13], Build.sign 22 .stopSign [14]]

/-- `branch_2` (not_applicable): The obstructed approach at an intersection governed by traffic signals. -/
def branch_2Trace : Trace :=
  approach 6 (-40) fast (m 200) blocked
    [Build.signal 31 [11, 12] [.circularGreen], Build.signal 32 [13, 14] [.circularRed]]

/-- `branch_3` (violated): the view of the intersection itself obstructed (lane 11's sight distance
    5 m, shorter than s's distance to it), the sight along the cross street clear; s above the limit. -/
def branch_3Trace : Trace := approach 6 (-40) fast (m 5) clear []

/-- `branch_4` (not_applicable): the obstructed approach, a signal head recorded as governing the
    intersection itself (no approach lane listed). -/
def branch_4Trace : Trace :=
  approach 6 (-40) fast (m 200) blocked [Build.signal 41 [10] [.circularGreen]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_16_040"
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
  , witness "blind" blindTrace (.unknown []) ["st.sight_along_way"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_16_040
