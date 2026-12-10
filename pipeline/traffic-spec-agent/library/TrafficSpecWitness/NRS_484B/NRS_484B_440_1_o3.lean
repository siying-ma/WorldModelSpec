/-
  Witnesses for NRS_484B_440_1_o3.

  Geometry (the witness's own figures; none appears in the rule): a straight highway (region 10,
  x ∈ [-500, 500], y ∈ [-10, 10]) whose roadway (region 11, y ∈ [-4, 4]) lies on it. The subject s
  (track 1, a motor vehicle, half-extent 2.5 × 1 × 0.75 m, not disabled) heads east at
  (0, -2) on the roadway, so its body covers x ∈ [-2.5, 2.5], y ∈ [-3, -1]. The roadway's sight
  distance is 40 m (beyond a crest) or 400 m (straight and level), against 200 ft = 60.96 m. Every
  scene declares the district assumption false. Three observations, one second apart.

  Branches: a queued vehicle 2.5 m ahead (branch_1); a vehicle 30 m behind closing at 15 m/s
  (branch_2); a police officer directing stop (branch_3); a stop sign over a lane (region 12,
  y ∈ [-4, 0]) entering an intersection (region 13), s 1.5 m before the stop line (region 14)
  (branch_4); a red signal, s 3.5 m from the intersection (branch_5); a stop sign, s 1.5 m before
  a crosswalk (region 15) marking the lane's entrance (branch_6); s disabled (branch_7).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_440_1_o3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_440_1_o3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asmOutside : List (AsmId × Bool) := [("asm.in_business_or_residence_district", false)]

def car : Q × Q × Q := (cm 250, m 1, cm 75)

/-- The subject at (x, -2) heading east at a speed, recorded not disabled. -/
def subj (x : Int) (speed : Q) (disabled : Bool := false) : RoadUser :=
  { Build.user 1 [.motorVehicle] (m x, m (-2)) Build.east speed car with disabled := some disabled }

def highway : Structure := Build.rect 10 .highway (m (-500)) (m (-10)) (m 500) (m 10)

def roadway (sight : Q) : Structure :=
  { Build.rect 11 .roadway (m (-500)) (m (-4)) (m 500) (m 4) with
    ways := some [10], sightDistance := some sight }

def crestRoad : List Structure := [highway, roadway (m 40)]

/-- A lane on the roadway, ending at x = `xEnd`, entering intersection 13. -/
def laneTo (xEnd : Int) : Structure :=
  { Build.lane 12 [(m (-500), m (-4)), (m xEnd, m (-4)), (m xEnd, m 0), (m (-500), m 0)] Build.east
      (enters := some 13) with ways := some [10] }

def intersectionFrom (x0 : Int) : Structure :=
  { Build.rect 13 .intersection (m x0) (m (-10)) (m (x0 + 20)) (m 10) with ways := some [10] }

def simple (users : List RoadUser) (structures : List Structure) (devices : List Device := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) users structures devices (assumptions := asmOutside)

/-- `forbid` (violated): Outside the districts (declared), s is at rest on the roadway just beyond a crest, where the source gives a sight distance of 40 m, below the literal 200 feet; no other road user, police officer or device is in the scene, so the duty binds s alone. -/
def forbidTrace : Trace := simple [subj 0 Q.zero] crestRoad

/-- `permit` (compliant): s is at rest on the roadway of a straight, level highway where the sight distance is 400 m. -/
def permitTrace : Trace := simple [subj 0 Q.zero] [highway, roadway (m 400)]

/-- `idle` (not_applicable): s drives over the crest without halting. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subj (15 * (k : Int) - 15) (Units.metresPerSecond 15)] crestRoad []
      (assumptions := asmOutside)

/-- `blind` (unknown): As forbid, but the sight distance at s's place is unobserved. -/
def blindTrace : Trace := simple [subj 0 Q.zero] crestRoad

/-- `branch_1` (not_applicable): As forbid, but s is at rest behind a halted vehicle lying in its path ahead at a body gap below p.queue_standstill_gap: the halt is one the definition of stop excepts. -/
def branch_1Trace : Trace :=
  simple [subj 0 Q.zero, Build.user 2 [.motorVehicle] (cm 750, m (-2)) Build.east Q.zero car] crestRoad

/-- `branch_2` (not_applicable): As forbid, but a vehicle 30 m behind s closes on it at 15 m/s, its
    centre reaching s's within the conflict horizon: a halt to avoid conflict with traffic. -/
def branch_2Trace : Trace :=
  simple [subj 0 Q.zero,
    Build.user 2 [.motorVehicle] (m (-30), m (-2)) Build.east (Units.metresPerSecond 15) car] crestRoad

/-- `branch_3` (not_applicable): As forbid, but a police officer directing stop governs the roadway. -/
def branch_3Trace : Trace :=
  simple [subj 0 Q.zero] crestRoad
    [{ Build.device 20 .humanDirection [11] with
        humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_4` (not_applicable): As forbid, but s halts in a lane a stop sign governs, 1.5 m before
    the stop line marking the lane's entrance into an intersection. -/
def branch_4Trace : Trace :=
  simple [subj 0 Q.zero]
    (crestRoad ++ [laneTo 10, intersectionFrom 10,
      { Build.rect 14 .stopLine (m 4) (m (-4)) (m 5) (m 0) with
          ways := some [10], entranceOf := [12], entranceObserved := true }])
    [Build.sign 21 .stopSign [12]]

/-- `branch_5` (not_applicable): As forbid, but s halts in a lane a circular red signal governs,
    3.5 m before the intersection the lane enters (no stop line or crosswalk). -/
def branch_5Trace : Trace :=
  simple [subj 0 Q.zero]
    (crestRoad ++ [laneTo 6, intersectionFrom 6])
    [Build.signal 22 [12] [.circularRed]]

/-- `branch_6` (not_applicable): As forbid, but s halts in a lane a stop sign governs, 1.5 m before
    the crosswalk marking the lane's entrance (the intersection 7.5 m off). -/
def branch_6Trace : Trace :=
  simple [subj 0 Q.zero]
    (crestRoad ++ [laneTo 10, intersectionFrom 10,
      { Build.rect 15 .crosswalk (m 4) (m (-10)) (m 7) (m 10) with
          ways := some [10], entranceOf := [12], entranceObserved := true }])
    [Build.sign 21 .stopSign [12]]

/-- `branch_7` (not_applicable): As forbid, but s is recorded disabled on the roadway. -/
def branch_7Trace : Trace := simple [subj 0 Q.zero (disabled := true)] crestRoad

/-- `branch_8` (violated): As branch_4, but s's front overlaps the crosswalk (x ∈ [1, 4]) marking
    the lane's entrance: a halt on the crossing is not one made at the mark, so the duty binds. -/
def branch_8Trace : Trace :=
  simple [subj 0 Q.zero]
    (crestRoad ++ [laneTo 10, intersectionFrom 10,
      { Build.rect 15 .crosswalk (m 1) (m (-10)) (m 4) (m 10) with
          ways := some [10], entranceOf := [12], entranceObserved := true },
      { Build.rect 14 .stopLine (m 5) (m (-4)) (m 6) (m 0) with
          ways := some [10], entranceOf := [12], entranceObserved := true }])
    [Build.sign 21 .stopSign [12]]

/-- `purpose_standing_or_parking_halt` (violated): Outside the districts (declared), s comes to rest on the roadway just beyond a crest where the source gives a sight distance of 40 m; no other road user, police officer or device is in the scene. -/
def purpose_standing_or_parking_haltTrace : Trace := simple [subj 0 Q.zero] crestRoad

/-- `purpose_standing_or_parking_move` (not_applicable): The same situation, but s keeps moving over the crest without halting: no stopped vehicle is there to be seen. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  simple [subj 0 (Units.metresPerSecond 15)] crestRoad

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_440_1_o3"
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
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_440_1_o3
