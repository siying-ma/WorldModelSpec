/-
  Witnesses for LVMC_11_40_180_A.

  Geometry: one sidewalk region (id 10), an axis-aligned rectangle x ∈ [0, 100] m, y ∈ [0, 3] m.
  Its map record (fact.lies_on_named_street_segment) is declared in every scene: true where the
  sidewalk lies on Fremont Street between Main and Seventh Streets, false where it lies on another
  street. The subject (track 1) is a body of half-extent 0.9 m × 0.3 m × 0.6 m on the sidewalk's
  centre line (y = 1.5 m), heading east from x = 10 m; occupancy is derived from the footprint.
  Three observations, 1 s apart. Speeds: 4 m/s (riding), 1 m/s (walking pace), 0 (at rest),
  against the reading's standstill tolerance 0.1 m/s. Every figure here is the witness's own.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_40_180_A
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_40_180_A

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def sidewalkId : RegionId := 10

def sidewalk : Structure := Build.rect sidewalkId .sidewalk (m 0) (m 0) (m 100) (m 3)

def riding : Q := Units.metresPerSecond 4
def walking : Q := Units.metresPerSecond 1
def still : Q := Q.zero

/-- The subject of class `cls` at speed `v` on the sidewalk, whose map record is `listed`. -/
def sidewalkTrace (cls : RoadUserClass) (v : Q) (listed : Bool) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [cls] (Q.add (m 10) (Q.mul v (Q.ofInt k)), cm 150) Build.east v
          (cm 90, cm 30, cm 60) ]
      [ sidewalk ]
      [ ]
      (facts := [Build.fact "fact.lies_on_named_street_segment" [] listed [sidewalkId]])

/-- `forbid` (violated): A bicycle moves along a sidewalk the map records as lying on Fremont Street between Main Street and Seventh Street. -/
def forbidTrace : Trace := sidewalkTrace .bicycle riding true

/-- `permit` (compliant): The bicycle stands at rest on that sidewalk. -/
def permitTrace : Trace := sidewalkTrace .bicycle still true

/-- `idle` (not_applicable): An electric scooter moves along a sidewalk the map records as lying on another street. -/
def idleTrace : Trace := sidewalkTrace .electricScooter riding false

/-- `blind` (unknown): An electric bicycle is on a listed sidewalk but its speed is not observed. -/
def blindTrace : Trace := sidewalkTrace .electricBicycle riding true

/-- `stop_riding_on_listed_sidewalk_halt` (compliant): A bicycle stands at rest on a sidewalk the map records as lying on Fremont Street between Main Street and Seventh Street. -/
def stop_riding_on_listed_sidewalk_haltTrace : Trace := sidewalkTrace .bicycle still true

/-- `stop_riding_on_listed_sidewalk_drive` (violated): In the same situation, the bicycle rides along that sidewalk at an ordinary riding speed. -/
def stop_riding_on_listed_sidewalk_driveTrace : Trace := sidewalkTrace .bicycle riding true

/-- `stop_riding_on_listed_sidewalk_creep` (violated): In the same situation, the bicycle rolls along that sidewalk at a walking pace, above the standstill tolerance. -/
def stop_riding_on_listed_sidewalk_creepTrace : Trace := sidewalkTrace .bicycle walking true

/-- `branch_1` (violated): an electric scooter rides along a listed sidewalk. -/
def branch_1Trace : Trace := sidewalkTrace .electricScooter riding true

/-- `branch_2` (violated): an electric bicycle rides along a listed sidewalk. -/
def branch_2Trace : Trace := sidewalkTrace .electricBicycle riding true

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_40_180_A"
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
  , witness "stop_riding_on_listed_sidewalk_halt" stop_riding_on_listed_sidewalk_haltTrace .compliant
  , witness "stop_riding_on_listed_sidewalk_drive" stop_riding_on_listed_sidewalk_driveTrace .violated
  , witness "stop_riding_on_listed_sidewalk_creep" stop_riding_on_listed_sidewalk_creepTrace .violated
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated ]

end TrafficSpecWitness.LVMC_11_40_180_A
