/-
  Witnesses for NRS_484B_460.

  Geometry (metres, +x east, +y north). A highway (region 1) spans x 0–100, y −10–15. An
  eastbound lane (region 2) runs along y 0–3.5. North of it lies a parking space (region 3),
  x 40–46, y 3.5–9.5, lying on the highway, its stall axis north (across the lane). The subject
  (track 1, a motor vehicle, half-extents 2.4 × 0.9 × 0.75) stands at (42.5, 6.5) wholly inside
  the space: heading east its heading is at right angles to the axis (|dot| = 0, well under
  0.966); heading north it lies along it (|dot| = 1). Three observations one second apart.

  The device branches (5–7) put the subject at (43.5, 4.0) heading east, its body across the lane
  and the space (front at x 45.9). The lane enters an intersection (region 5); a stop line
  (region 6, x 48–48.3) or a crosswalk (region 7, x 48–51) marks the lane's entrance, 2.1 m ahead
  of the body (under 5 m); in branches 5 and 6 the intersection begins at x 60 (14.1 m, over
  5 m); in branch 7 at x 50 (4.1 m). Every figure here is the witness's own.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_460
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_460

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def ext : Q × Q × Q := (cm 240, cm 90, cm 75)

def highway : Structure := Build.rect 1 .highway (m 0) (m (-10)) (m 100) (m 15)

def laneTo (xe : Int) (enters : Option RegionId) : Structure :=
  { Build.lane 2 [(m 0, m 0), (m xe, m 0), (m xe, cm 350), (m 0, cm 350)] Build.east
      (enters := enters) with ways := some [1] }

def space (marking : Bool) : Structure :=
  { Build.rect 3 .parkingSpace (m 40) (cm 350) (m 46) (cm 950) with
      ways := some [1], angleMarking := some marking, parkingAxis := some Build.north }

def baseStructures (marking : Bool) : List Structure :=
  [highway, laneTo 100 none, space marking]

def subjectAt (pos : Vec) (heading : Vec) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] pos heading speed ext

def parked (heading : Vec) (speed : Q) : RoadUser := subjectAt (cm 4250, cm 650) heading speed

def simple (users : List RoadUser) (structures : List Structure) (devices : List Device := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) users structures devices

/-- `forbid` (violated): s at rest with its footprint on a highway and a parking space lying on it whose angle_marking is true and whose axis lies across the adjacent lane; s's heading lies along the lane, at right angles to the axis; no other road user, no device directing a halt. -/
def forbidTrace : Trace := simple [parked Build.east Q.zero] (baseStructures true)

/-- `permit` (compliant): The same space; s at rest with its heading along the space's axis. -/
def permitTrace : Trace := simple [parked Build.north Q.zero] (baseStructures true)

/-- `idle` (not_applicable): s at rest in a parking space whose angle_marking is false and which no angle_parking sign governs. -/
def idleTrace : Trace := simple [parked Build.east Q.zero] (baseStructures false)

/-- `blind` (unknown): As forbid, but s's heading is not observed. -/
def blindTrace : Trace := simple [parked Build.east Q.zero] (baseStructures true)

/-- `purpose_standing_or_parking_halt` (violated): s at rest in a parking space whose angle_marking is true, its heading at right angles to the space's axis; no other road user, no device directing a halt. -/
def purpose_standing_or_parking_haltTrace : Trace := simple [parked Build.east Q.zero] (baseStructures true)

/-- `purpose_standing_or_parking_move` (compliant): The same space and heading; s moving above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  simple [parked Build.east (Units.metresPerSecond 1)] (baseStructures true)

/-- `branch_1` (compliant): the space's angle_marking is false, but an unconditional angle_parking
    sign governs it; s moves through it (above the halt tolerance). Without the sign: not applicable. -/
def angleSign : Device :=
  { Build.sign 9 .regulatorySign [] with
      code := some .angleParking, governsParkingSpace := some [3], conditions := some {} }
def branch1Trace : Trace :=
  simple [parked Build.east (Units.metresPerSecond 1)] (baseStructures false) [angleSign]

/-- `branch_2` (compliant): as forbid, with another vehicle at rest directly ahead of s, 1.2 m
    from its front. -/
def branch2Trace : Trace :=
  simple [parked Build.east Q.zero, Build.user 2 [.motorVehicle] (cm 4850, cm 650) Build.east Q.zero ext]
    (baseStructures true)

/-- `branch_3` (compliant): as forbid, with another vehicle 10 m due south of s's centre driving
    north at 5 m/s straight at it (closest approach 0 m in 2 s); it is not ahead of s. -/
def branch3Trace : Trace :=
  simple [parked Build.east Q.zero, Build.user 2 [.motorVehicle] (cm 4250, cm (-350)) Build.north (Units.metresPerSecond 5) ext]
    (baseStructures true)

/-- `branch_4` (compliant): s at rest at the wrong angle, its body across the lane and the space;
    a police officer directing stop governs the lane. -/
def officer : Device :=
  { Build.device 9 .humanDirection [2] with
      humanRole := some .policeOfficer, humanIndication := some .stop }
def branch4Trace : Trace :=
  simple [subjectAt (cm 4350, m 4) Build.east Q.zero] (baseStructures true) [officer]

def stopLine : Structure :=
  { Build.rect 6 .stopLine (m 48) (m 0) (cm 4830) (cm 350) with
      ways := some [1], entranceOf := [2], entranceObserved := true }
def crosswalk : Structure :=
  { Build.rect 7 .crosswalk (m 48) (m 0) (m 51) (cm 350) with
      ways := some [1], entranceOf := [2], entranceObserved := true, marked := some true }
def intersectionAt (x0 : Int) : Structure :=
  { Build.rect 5 .intersection (m x0) (m (-10)) (m (x0 + 20)) (m 15) with ways := some [1] }

/-- `branch_5` (compliant): s at rest at the wrong angle across the lane and the space, 2.1 m short
    of the stop line marking the lane's entrance; a stop sign governs the lane. -/
def branch5Trace : Trace :=
  simple [subjectAt (cm 4350, m 4) Build.east Q.zero]
    [highway, laneTo 60 (some 5), space true, intersectionAt 60, stopLine]
    [Build.sign 9 .stopSign [2]]

/-- `branch_6` (compliant): as branch 5 with a crosswalk in place of the stop line and a signal
    showing circular red in place of the stop sign. -/
def branch6Trace : Trace :=
  simple [subjectAt (cm 4350, m 4) Build.east Q.zero]
    [highway, laneTo 60 (some 5), space true, intersectionAt 60, crosswalk]
    [Build.signal 9 [2] [.circularRed]]

/-- `branch_7` (compliant): a stop sign governs the lane, no line or crosswalk marks it, and the
    intersection begins 4.1 m ahead of s's body. -/
def branch7Trace : Trace :=
  simple [subjectAt (cm 4350, m 4) Build.east Q.zero]
    [highway, laneTo 50 (some 5), space true, intersectionAt 50]
    [Build.sign 9 .stopSign [2]]

/-- A second parking space (region 4), x 46–52, y 3.5–9.5, beside space 3 on the highway, axis
    north, whose markings are confirmed not to be an angle marking. -/
def space2 : Structure :=
  { Build.rect 4 .parkingSpace (m 46) (cm 350) (m 52) (cm 950) with
      ways := some [1], angleMarking := some false, parkingAxis := some Build.north }

/-- s at rest heading north astride spaces 3 and 4 (x 45.1–46.9): along space 3's marked axis. -/
def astride : RoadUser := subjectAt (m 46, cm 650) Build.north Q.zero

/-- `branch_8` (compliant): s at rest astride the marked space 3, along its axis, and space 4; the
    angle_parking sign governs space 3 only, so space 4 is not selected. -/
def branch8Trace : Trace :=
  simple [astride] (baseStructures true ++ [space2])
    [{ angleSign with governsParkingSpace := some [3] }]

/-- `branch_9` (compliant): as branch 8, the only regulatory sign a no_parking sign (no parking
    spaces recorded for it, as for every sign but an angle_parking one). -/
def branch9Trace : Trace :=
  simple [astride] (baseStructures true ++ [space2])
    [{ angleSign with code := some .noParking, governsParkingSpace := none }]

/-- `branch_10` (compliant): as branch 8, the angle_parking sign governing space 4 under a legend
    restricted to buses, which s is not. -/
def branch10Trace : Trace :=
  simple [astride] (baseStructures true ++ [space2])
    [{ angleSign with governsParkingSpace := some [4], conditions := some { vehicleClass := some .bus } }]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_460"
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
  , witness "blind" blindTrace (.unknown []) ["kin.heading", "rel.bearing", "rel.surface_gap"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch1Trace .compliant
  , witness "branch_2" branch2Trace .compliant
  , witness "branch_3" branch3Trace .compliant
  , witness "branch_4" branch4Trace .compliant
  , witness "branch_5" branch5Trace .compliant
  , witness "branch_6" branch6Trace .compliant
  , witness "branch_7" branch7Trace .compliant
  , witness "branch_8" branch8Trace .compliant
  , witness "branch_9" branch9Trace .compliant
  , witness "branch_10" branch10Trace .compliant ]

end TrafficSpecWitness.NRS_484B_460
