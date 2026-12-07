/-
  Witnesses for NRS_484B_210_3.

  Geometry (the witness's own figures; none appears in the rule). +x east, +y north; every body
  heads east. A highway (10) runs x 0..300 m, y -10..10 m. Its roadway (11) is y -7..7 m: two
  eastbound lanes (12: y -7..-3.5, the right lane; 13: y -3.5..0) and two westbound lanes
  (14: y 0..3.5; 15: y 3.5..7). A shoulder (16) lies south of the eastbound lanes, y -10..-7, its
  paved attribute set per witness; a shoulder (17), y 7..10, lies north and is recorded unpaved.
  Bodies are 4.8 m by 1.8 m (half-extents 2.4, 0.9). Three instants, one second apart. The subject
  (track 1) runs at 8 m/s from x = 50 m, the other vehicle (track 2) at 5 m/s from x = 52 m, so the
  bodies are abreast at every instant (overlap 2.8 m, 4.8 m, 0.8 m along the subject's heading) and
  the subject is 3 m/s faster, far above the 0.1 m/s speed tolerance; the headings are identical
  (cosine 1 against the 0.9 tolerance).
  On the shoulder the subject's centre is at y = -8.5 (footprint y -9.4..-7.6, clear of the
  roadway's edge at -7); in the right lane at y = -5.25 (footprint -6.15..-4.35, clear of the
  shoulder). The other vehicle drives in the right lane (y = -5.25) when the subject is on the
  shoulder, and in the left lane (y = -1.75) when the subject is in the right lane.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_210_3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_210_3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The subject's and the other vehicle's longitudinal positions at instant `k`. -/
def sx (k : Nat) : Q := m (50 + 8 * (k : Int))
def vx (k : Nat) : Q := m (52 + 5 * (k : Int))

def halfBody : Q × Q × Q := (cm 240, cm 90, cm 75)

/-- A body heading east. -/
def body (track : TrackId) (classes : List RoadUserClass) (x y speed : Q) : RoadUser :=
  Build.user track classes (x, y) Build.east speed halfBody

def subjectAt (k : Nat) (y : Q) : RoadUser := body 1 [.motorVehicle] (sx k) y (Units.metresPerSecond 8)
def otherAt (k : Nat) (y : Q) : RoadUser := body 2 [.motorVehicle] (vx k) y (Units.metresPerSecond 5)

def yShoulder : Q := cm (-850)
def yRightLane : Q := cm (-525)
def yLeftLane : Q := cm (-175)

def strip (y0 y1 : Q) : List Vec := [(m 0, y0), (m 300, y0), (m 300, y1), (m 0, y1)]

/-- The highway, its roadway and its four lanes. -/
def carriageway : List Structure :=
  [ Build.rect 10 .highway (m 0) (m (-10)) (m 300) (m 10)
  , Build.rect 11 .roadway (m 0) (m (-7)) (m 300) (m 7)
  , Build.lane 12 (strip (m (-7)) (cm (-350))) Build.east (left := some 13) (ordinal := some 2) (count := some 2)
  , Build.lane 13 (strip (cm (-350)) (m 0)) Build.east (right := some 12) (ordinal := some 1) (count := some 2)
  , Build.lane 14 (strip (m 0) (cm 350)) Build.west (left := some 15) (ordinal := some 2) (count := some 2)
  , Build.lane 15 (strip (cm 350) (m 7)) Build.west (right := some 14) (ordinal := some 1) (count := some 2)
  , { Build.rect 17 .shoulder (m 0) (m 7) (m 300) (m 10) with paved := some false } ]

/-- The south shoulder, with the paved attribute given. -/
def southShoulder (paved : Option Bool) : Structure :=
  { Build.rect 16 .shoulder (m 0) (m (-10)) (m 300) (m (-7)) with paved := paved }

def run3 (f : Nat → Timestamp → Scene) : Trace := Build.trace 3 0 (Units.seconds 1) f

/-- `forbid` (violated): The subject passes a slower travelling vehicle on its right by driving along a shoulder recorded unpaved. -/
def forbidTrace : Trace :=
  run3 fun k t =>
    Build.scene t (some 1)
      [ subjectAt k yShoulder, otherAt k yRightLane ]
      (carriageway ++ [southShoulder (some false)])
      [ ]

/-- `permit` (compliant): On a highway with two marked lanes in each direction, the subject in the right lane passes a slower vehicle in the left lane without leaving the roadway. -/
def permitTrace : Trace :=
  run3 fun k t =>
    Build.scene t (some 1)
      [ subjectAt k yRightLane, otherAt k yLeftLane ]
      (carriageway ++ [southShoulder (some false)])
      [ ]

/-- `idle` (not_applicable): The subject travels alone on the roadway; no other road user is in the scene, so it passes no vehicle. -/
def idleTrace : Trace :=
  run3 fun k t =>
    Build.scene t (some 1)
      [ subjectAt k yRightLane ]
      (carriageway ++ [southShoulder (some false)])
      [ ]

/-- `blind` (unknown): The subject passes a slower vehicle on its right with its footprint on a shoulder whose paved attribute is not recorded. -/
def blindTrace : Trace :=
  run3 fun k t =>
    Build.scene t (some 1)
      [ subjectAt k yShoulder, otherAt k yRightLane ]
      (carriageway ++ [southShoulder none])
      [ ]

/-- `branch_1` (violated): no shoulder is recorded south of the roadway; the subject passes the
    vehicle on its right with its footprint on the highway only, off the roadway. -/
def branch1Trace : Trace :=
  run3 fun k t =>
    Build.scene t (some 1)
      [ subjectAt k yShoulder, otherAt k yRightLane ]
      carriageway
      [ ]

/-- `branch_2` (compliant): the subject passes the vehicle on its right along a shoulder recorded paved. -/
def branch2Trace : Trace :=
  run3 fun k t =>
    Build.scene t (some 1)
      [ subjectAt k yShoulder, otherAt k yRightLane ]
      (carriageway ++ [southShoulder (some true)])
      [ ]

/-- `branch_3` (not_applicable): the vehicle in the right lane stands still; the subject drives by
    it on the unpaved shoulder, passing no travelling vehicle. -/
def branch3Trace : Trace :=
  run3 fun k t =>
    Build.scene t (some 1)
      [ subjectAt k yShoulder, body 2 [.motorVehicle] (m 58) yRightLane (Units.metresPerSecond 0) ]
      (carriageway ++ [southShoulder (some false)])
      [ ]

/-- `branch_4` (not_applicable): on a one-way roadway with an unpaved left shoulder, the subject
    passes the vehicle on its left, driving on that shoulder: the vehicle lies to its right. -/
def branch4Trace : Trace :=
  run3 fun k t =>
    Build.scene t (some 1)
      [ subjectAt k (cm 150), otherAt k yLeftLane ]
      [ Build.rect 10 .highway (m 0) (m (-10)) (m 300) (m 3)
      , Build.rect 11 .roadway (m 0) (m (-7)) (m 300) (m 0)
      , Build.lane 12 (strip (m (-7)) (cm (-350))) Build.east (left := some 13) (ordinal := some 2) (count := some 2)
      , Build.lane 13 (strip (cm (-350)) (m 0)) Build.east (right := some 12) (ordinal := some 1) (count := some 2)
      , southShoulder (some false)
      , { Build.rect 18 .shoulder (m 0) (m 0) (m 300) (m 3) with paved := some false } ]
      [ ]

/-- `branch_5` (not_applicable): the subject passes a bicycle riding in the right lane, by driving
    along the unpaved shoulder: a bicycle is no member of the vehicle aggregate. -/
def branch5Trace : Trace :=
  run3 fun k t =>
    Build.scene t (some 1)
      [ subjectAt k yShoulder, body 2 [.bicycle] (vx k) yRightLane (Units.metresPerSecond 5) ]
      (carriageway ++ [southShoulder (some false)])
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_210_3"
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
  , witness "blind" blindTrace (.unknown []) ["st.shoulder"]
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .compliant
  , witness "branch_3" branch3Trace .notApplicable
  , witness "branch_4" branch4Trace .notApplicable
  , witness "branch_5" branch5Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_210_3
