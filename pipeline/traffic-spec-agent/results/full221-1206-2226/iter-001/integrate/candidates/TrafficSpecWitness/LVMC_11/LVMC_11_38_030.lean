/-
  Witnesses for LVMC_11_38_030.

  Geometry (the witness's own figures, nowhere in the rule): a roadway `rect 10` spanning
  x ∈ [-50, 50], y ∈ [0, 7] m, and a sidewalk `rect 20` beside it, x ∈ [-50, 50], y ∈ [7, 10] m.
  The subject (track 1) heads east; its half-extent is 1.1 × 0.4 × 0.7 m. On the sidewalk its
  centre line is y = 8.5 (footprint y ∈ [8.1, 8.9], sidewalk only); on the roadway y = 3.5
  (footprint y ∈ [3.1, 3.9], roadway only). Three observations 1 s apart, t = 0, 1000, 2000 ms.
  Speeds: riding 5 m/s, creeping 0.5 m/s, standing 0 m/s — against a standstill tolerance of
  0.1 m/s in the run's reading. Every scene declares `asm.within_city_limits` true, except
  `branch_1`, which declares it false.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_38_030
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_38_030

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def roadway : Structure := Build.rect 10 .roadway (m (-50)) (m 0) (m 50) (m 7)
def sidewalk : Structure := Build.rect 20 .sidewalk (m (-50)) (m 7) (m 50) (m 10)
def structures : List Structure := [roadway, sidewalk]

def ext : Q × Q × Q := (cm 110, cm 40, cm 70)

def inCity : List (AsmId × Bool) := [("asm.within_city_limits", true)]

/-- A scene with the subject `u` in it. -/
def sceneWith (t : Timestamp) (u : RoadUser) (asms : List (AsmId × Bool) := inCity) : Scene :=
  Build.scene t (some 1) [u] structures [] (assumptions := asms)

/-- The subject at `x` (cm) on the line `y` (cm), heading east at `v`. -/
def subj (cls : List RoadUserClass) (xcm ycm : Int) (v : Q) : RoadUser :=
  Build.user 1 cls (cm xcm, cm ycm) Build.east v ext

/-- `forbid` (violated): Motorcycle s, within city limits, moves along a sidewalk (rel.occupies s sidewalk, speed above the tolerance). -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t (subj [.motorcycle] (-1000 + 500 * (k : Int)) 850 (Units.metresPerSecond 5))

/-- `permit` (compliant): Motorcycle s, within city limits, rides on the roadway and never overlaps a sidewalk. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t (subj [.motorcycle] (-1000 + 500 * (k : Int)) 350 (Units.metresPerSecond 5))

/-- `idle` (not_applicable): The subject is no motorcycle and no moped crossing a sidewalk. A
    stand-up electric scooter is used: a road user carrying only `motor_vehicle` is unresolved
    under the aggregate `DEF-NRS-484A-135::motorcycle` in the run's reading, so a car's class is
    unknown, not false; the electric scooter is decidedly neither a motorcycle nor a moped. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t (subj [.electricScooter] (-1000 + 500 * (k : Int)) 850 (Units.metresPerSecond 5))

/-- `blind` (unknown): Motorcycle s moves near the sidewalk edge; whether its footprint overlaps the sidewalk is unobserved. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t (subj [.motorcycle] (-1000 + 500 * (k : Int)) 680 (Units.metresPerSecond 5))

/-- `stop_ridden_on_sidewalk_halt` (compliant): Moped s stands at rest on a sidewalk within city limits. -/
def stop_ridden_on_sidewalk_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t (subj [.moped] (-1000) 850 Q.zero)

/-- `stop_ridden_on_sidewalk_drive` (violated): The same moped on the same sidewalk moves at riding speed. -/
def stop_ridden_on_sidewalk_driveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t (subj [.moped] (-1000 + 500 * (k : Int)) 850 (Units.metresPerSecond 5))

/-- `stop_ridden_on_sidewalk_creep` (violated): The same moped on the same sidewalk rolls slowly, its speed above the standstill tolerance. -/
def stop_ridden_on_sidewalk_creepTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t (subj [.moped] (-1000 + 50 * (k : Int)) 850 (Units.micrometresPerSecond 500000))

/-- `branch_1` (not_applicable): the motorcycle rides along a sidewalk outside city limits
    (`asm.within_city_limits` declared false). -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t (subj [.motorcycle] (-1000 + 500 * (k : Int)) 850 (Units.metresPerSecond 5))
      [("asm.within_city_limits", false)]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_38_030"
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
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "stop_ridden_on_sidewalk_halt" stop_ridden_on_sidewalk_haltTrace .compliant
  , witness "stop_ridden_on_sidewalk_drive" stop_ridden_on_sidewalk_driveTrace .violated
  , witness "stop_ridden_on_sidewalk_creep" stop_ridden_on_sidewalk_creepTrace .violated
  , witness "branch_1" branch_1Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_38_030
