/-
  Witnesses for LVMC_11_40_110.

  Geometry (the witness's own figures, none of them in the rule): a roadway `10`, x 0..100 m,
  y 0..10 m (y 0..8 m where a sidewalk `20` lies beside it at y 9..14 m); a bicycle path `30`
  inside the roadway at y 6..10 m in `branch_1`. Every rider is 1.8 m long and 0.6 m wide
  (half-extents 0.9, 0.3, 0.6 m), heads east at 5 m/s (well above the halt tolerance), and riders
  side by side stand 1 m apart centre to centre, a lateral body gap of 0.4 m, well inside the
  1.0 m abreast gap; their bodies share their whole length along the heading. Three instants,
  one second apart; the scene is the same at each. Occupancy is derived from the polygons except
  in `blind`, where extents are masked and the occupancy record is stated.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_40_110
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_40_110

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def body : Q × Q × Q := (cm 90, cm 30, cm 60)
def v : Q := Units.metresPerSecond 5

def rider (track : TrackId) (cls : RoadUserClass) (y : Q) : RoadUser :=
  Build.user track [cls] (m 50, y) Build.east v body

def roadway : Structure := Build.rect 10 .roadway (m 0) (m 0) (m 100) (m 10)
def narrowRoadway : Structure := Build.rect 10 .roadway (m 0) (m 0) (m 100) (m 8)
def sidewalk : Structure := Build.rect 20 .sidewalk (m 0) (m 9) (m 100) (m 14)
def bikePath : Structure := Build.rect 30 .bicycleLaneOrPath (m 0) (m 6) (m 100) (m 10)

/-- `forbid` (violated): Three bicycles ride side by side across a lane of the roadway, the subject in the middle, all moving the same way. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ rider 1 .bicycle (m 5), rider 2 .bicycle (m 6), rider 3 .bicycle (m 4) ]
      [ roadway ]
      [ ]

/-- `permit` (compliant): Two bicycles ride side by side in a lane of the roadway. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ rider 1 .bicycle (m 5), rider 2 .bicycle (m 6) ]
      [ roadway ]
      [ ]

/-- `idle` (not_applicable): Three electric scooters ride side by side along a sidewalk, off the roadway. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ rider 1 .electricScooter (cm 1150), rider 2 .electricScooter (cm 1250),
        rider 3 .electricScooter (cm 1050) ]
      [ narrowRoadway, sidewalk ]
      [ ]

/-- `blind` (unknown): Three bicycles ride close together on the roadway but neither the longitudinal overlap of their bodies, nor their extents, nor the surface gaps between them are observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ rider 1 .bicycle (m 5), rider 2 .bicycle (m 6), rider 3 .bicycle (m 4) ]
      [ roadway ]
      [ ]
      (occupies := some [(1, 10), (2, 10), (3, 10)])

/-- `branch_1` (not_applicable): Three bicycles ride side by side within a bicycle path laid along the roadway. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ rider 1 .bicycle (m 8), rider 2 .bicycle (m 9), rider 3 .bicycle (m 7) ]
      [ roadway, bikePath ]
      [ ]

/-- `branch_2` (compliant): A single bicycle rides on the roadway with no other rider in the scene. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ rider 1 .bicycle (m 5) ]
      [ roadway ]
      [ ]

/-- `branch_3` (violated): an electric bicycle rides on the roadway between an electric bicycle
    and an electric scooter, all three abreast. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ rider 1 .electricBicycle (m 5), rider 2 .electricBicycle (m 6),
        rider 3 .electricScooter (m 4) ]
      [ roadway ]
      [ ]

/-- `branch_4` (violated): an electric scooter rides on the roadway between two electric
    scooters, all three abreast. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ rider 1 .electricScooter (m 5), rider 2 .electricScooter (m 6),
        rider 3 .electricScooter (m 4) ]
      [ roadway ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_40_110"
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
  , witness "blind" blindTrace (.unknown []) ["rel.longitudinal_overlap", "kin.extent", "rel.surface_gap"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated ]

end TrafficSpecWitness.LVMC_11_40_110
