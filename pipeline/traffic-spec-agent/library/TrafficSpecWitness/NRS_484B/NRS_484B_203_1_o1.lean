/-
  Witnesses for NRS_484B_203_1_o1.

  Geometry: a two-way roadway, the rectangle x ∈ [-50, 50] m, y ∈ [-6, 6] m. The subject (track 1),
  a car of half-extent 2 m × 1 m × 1 m, drives east along y = 0 at 10 m/s, sampled every 0.1 s over
  three instants (x = -1, 0, 1 m). The other car (track 2) has the same extent; driving west at
  10 m/s from x = 1 m it is abreast of the subject at every instant (the projections on the
  subject's heading share 2 m to 6 m). Its lateral place is y = -3 m (the subject's right) or
  y = +3 m (its left). The relations (bearing, overlap, oncoming) are computed by Core from the
  kinematics; none is supplied. Every figure here is the witness's own and appears nowhere in the
  rule: against the reading (halt tolerance 0.1 m/s, oncoming cosine tolerance 0.9) the moving
  bodies are at 10 m/s, the halted ones at 0, opposed headings at cosine -1, same-way at +1.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_203_1_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_203_1_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (m 2, m 1, m 1)
def walkerExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

/-- The two-way roadway both bodies travel on. -/
def road : Structure := Build.rect 10 .roadway (m (-50)) (m (-6)) (m 50) (m 6)

/-- x position in centimetres: start plus a per-step displacement. -/
def xAt (x0cm stepCm : Int) (k : Nat) : Q := cm (x0cm + stepCm * (Int.ofNat k))

/-- The subject car driving east along y = 0 at 10 m/s. -/
def subjectCar (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (xAt (-100) 100 k, m 0) Build.east (Units.metresPerSecond 10) carExtent

/-- A car driving west at 10 m/s, abreast of the subject, at lateral place `y`. -/
def oncomingCar (y : Int) (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (xAt 100 (-100) k, m y) Build.west (Units.metresPerSecond 10) carExtent

def sceneOf (users : List RoadUser) (t : Timestamp) : Scene :=
  Build.scene t (some 1) users [road] []

def dt : Q := Units.milliseconds 100

/-- `forbid` (violated): Two cars meet on a two-way road and pass each other abreast with the oncoming car on the subject's right. -/
def forbidTrace : Trace :=
  Build.trace 3 0 dt fun k t => sceneOf [subjectCar k, oncomingCar (-3) k] t

/-- `permit` (compliant): Two cars meet and pass each other abreast with the oncoming car on the subject's left. -/
def permitTrace : Trace :=
  Build.trace 3 0 dt fun k t => sceneOf [subjectCar k, oncomingCar 3 k] t

/-- `idle` (not_applicable): A car passes another car travelling the same way; no vehicle travels the opposite way abreast of it. -/
def idleTrace : Trace :=
  Build.trace 3 0 dt fun k t =>
    sceneOf [ subjectCar k
            , Build.user 2 [.motorVehicle] (xAt (-200) 150 k, m 3) Build.east (Units.metresPerSecond 15) carExtent ] t

/-- `blind` (unknown): Two cars pass each other abreast travelling opposite ways, but the bearing between them, the subject's heading, their longitudinal overlap and the relation of their headings are not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 dt fun k t => sceneOf [subjectCar k, oncomingCar 3 k] t

/-- `branch_1` (not_applicable): A car travels alone on a two-way road; no other road user is present. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 dt fun k t => sceneOf [subjectCar k] t

/-- `branch_2` (not_applicable): the subject car stands still while a car passes it the opposite way
    on its right; the subject is not proceeding. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    sceneOf [ Build.user 1 [.motorVehicle] (m 0, m 0) Build.east Q.zero carExtent
            , oncomingCar (-3) k ] t

/-- `branch_3` (not_applicable): the subject car drives past a car standing on its right facing the
    opposite way; the other vehicle is not proceeding. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    sceneOf [ subjectCar k
            , Build.user 2 [.motorVehicle] (m 0, m (-3)) Build.west Q.zero carExtent ] t

/-- `branch_4` (not_applicable): a pedestrian walks the opposite way abreast of the subject car on its
    right; no vehicle passes it. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    sceneOf [ subjectCar k
            , Build.user 2 [.pedestrian] (xAt 50 (-15) k, m (-3)) Build.west (Units.ratio 3 2) walkerExtent ] t

/-- `branch_5` (not_applicable): the subject is a pedestrian walking east, a car passes it the opposite
    way on its right; the subject is no vehicle. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    sceneOf [ Build.user 1 [.pedestrian] (xAt 0 15 k, m 0) Build.east (Units.ratio 3 2) walkerExtent
            , oncomingCar (-3) k ] t

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_203_1_o1"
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
  , witness "blind" blindTrace (.unknown []) ["rel.bearing", "kin.heading", "rel.longitudinal_overlap", "rel.oncoming"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_203_1_o1
