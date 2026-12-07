/-
  Witnesses for NRS_484B_267_1c.

  Geometry (the witness's own figures; none appears in the rule). A highway (region 1) runs east,
  x from -300 m to 100 m, y from -3.5 m to 7 m. Its roadway (2) is y 0 to 7 m, with a right lane
  (3, y 0 to 3.5 m) and a left lane (4, y 3.5 to 7 m), all directed east. A paved shoulder (5) is
  y -3.5 to 0 m, directed east. The right-hand road edge (6) is a 10 cm strip at y = 0, between the
  roadway and the shoulder. Every region but the highway is recorded on the highway.

  s (track 1) is a motor vehicle, 5 m by 2 m, heading east; at the right edge it stands on the
  shoulder at y = -1.5 m (the road edge 1.45 m to its left), in branch_2 in the left lane at
  y = 5.25 m. e (track 2) is an ambulance (authorized emergency vehicle), 6 m by 2 m, in the right
  lane at y = 1.75 m, heading east, its red flashing front lamp lit (dark in idle). It slows as it
  closes: at observation k (1 s apart, from 0) it is at x = -224 + 30k - k²/2 m with speed 30 - k
  m/s. s, at speed u, is at x = u(k - 8) m, so every s reaches x = 0 at k = 8.

  Immediate approach, against the run's reading (horizon 8 s, clearance 5 m, pull-over time 8 s):
  the gap from e's centre to s's is 224 - 8u - (30 - u)k + k²/2 m and the closing speed 30 - u - k
  m/s, so the time to closest approach is at most 8 s less 16 m of slack at every k in 0..8 and the
  gap is still 16 m at k = 8 (u = 0, 1, 5 or 8 alike); the distance at closest approach is the
  lateral offset, 3.25 m (3.5 m in branch_2) against 5 m. So the approach with the lamp lit has
  held for the whole 8 s at k = 8, e still behind s: the duty is due at k = 8. In permit and
  branch_1 e goes on: at k = 9 its centre is 5.5 m ahead of s's (bodies abreast, overlap 0), at
  k = 10 to 12 it is 26, 45.5 and 64 m ahead, s wholly behind it.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_1c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_1c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highwayId : RegionId := 1
def shoulderId : RegionId := 5

def structures : List Structure :=
  [ Build.rect 1 .highway (m (-300)) (cm (-350)) (m 100) (m 7)
  , { Build.rect 2 .roadway (m (-300)) (m 0) (m 100) (m 7) with
      ways := some [highwayId], lane := some { direction := some Build.east } }
  , { Build.rect 3 .lane (m (-300)) (m 0) (m 100) (cm 350) with
      ways := some [highwayId]
      lane := some { direction := some Build.east, leftNeighbour := some 4, ordinalFromLeft := some 2,
                     countInDirection := some 2, entersNoIntersection := true } }
  , { Build.rect 4 .lane (m (-300)) (cm 350) (m 100) (m 7) with
      ways := some [highwayId]
      lane := some { direction := some Build.east, rightNeighbour := some 3, ordinalFromLeft := some 1,
                     countInDirection := some 2, entersNoIntersection := true } }
  , { Build.rect 5 .shoulder (m (-300)) (cm (-350)) (m 100) (m 0) with
      ways := some [highwayId], paved := some true, lane := some { direction := some Build.east } }
  , { Build.rect 6 .roadEdge (m (-300)) (cm (-5)) (m 100) (cm 5) with
      ways := some [highwayId], paved := some true } ]

def redFront : List WarningLamp := [{ colour := .red, mode := .flashing, facing := .front }]

/-- e's position along the road at observation k: -224 + 30k - k²/2 m. -/
def eX (k : Nat) : Q := cm (-22400 + 3000 * (k : Int) - 50 * (k : Int) * (k : Int))
/-- e's speed at observation k: 30 - k m/s. -/
def eV (k : Nat) : Q := Units.metresPerSecond (30 - (k : Int))

/-- The ambulance, with the lamps given. -/
def ambulance (k : Nat) (lamps : List WarningLamp) : RoadUser :=
  { Build.withSignals
      (Build.user 2 [.emergencyVehicle, .motorVehicle] (eX k, cm 175) Build.east (eV k) (m 3, m 1, cm 150))
      (fun sg => { sg with warningLamps := some lamps }) with
    emergencyKind := some .ambulance }

/-- A regulatory-agency official vehicle on the ambulance's path (branch_4). -/
def regulatoryVehicle (k : Nat) : RoadUser :=
  { Build.withSignals
      (Build.user 2 [.officialVehicle, .motorVehicle] (eX k, cm 175) Build.east (eV k) (m 3, m 1, cm 150))
      (fun sg => { sg with warningLamps := some redFront }) with
    officialKind := some .regulatoryAgency }

/-- s at (x, y) moving east at speed v. -/
def subject (x y v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, y) Build.east v (cm 250, m 1, cm 75)

/-- s at speed u (m/s) along y, reaching x = 0 at k = 8. -/
def subjectAt (u : Int) (y : Q) (k : Nat) : RoadUser :=
  subject (m (u * ((k : Int) - 8))) y (Units.metresPerSecond u)

def shoulderY : Q := cm (-150)
def leftLaneY : Q := cm 525

/-- The approach scenes: s at speed u at lateral position y, e the given road user. -/
def approachTrace (n : Nat) (sAt : Nat → RoadUser) (eAt : Nat → RoadUser)
    (devices : List Device := []) : Trace :=
  Build.trace n 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sAt k, eAt k] structures devices

/-- `forbid` (violated): An ambulance of the authorized emergency vehicle class, red flashing front lamp lit, closes on s from behind; after the pull-over time s has moved to the right edge but keeps rolling at 5 m/s while the ambulance is still behind it. -/
def forbidTrace : Trace :=
  approachTrace 9 (subjectAt 5 shoulderY) (fun k => ambulance k redFront)

/-- `permit` (compliant): Same; s stands at rest at the right edge, parallel, outside any intersection, until the ambulance has drawn wholly ahead of it. -/
def permitTrace : Trace :=
  approachTrace 13 (subjectAt 0 shoulderY) (fun k => ambulance k redFront)

/-- `idle` (not_applicable): The ambulance's lamps are dark throughout. -/
def idleTrace : Trace :=
  approachTrace 9 (subjectAt 5 shoulderY) (fun k => ambulance k [])

/-- `blind` (unknown): As forbid, but s's speed is not observed after the pull-over time. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): The ambulance has drawn wholly ahead of s; s drives on.
    s stands until k = 9, then drives on at 5 m/s; judged at k = 10 to 12, s wholly behind e. -/
def branch_1Trace : Trace :=
  approachTrace 13
    (fun k => if k ≤ 9 then subjectAt 0 shoulderY k
              else subject (m (5 * ((k : Int) - 9))) shoulderY (Units.metresPerSecond 5))
    (fun k => ambulance k redFront)

/-- `branch_2` (violated): s stands at rest but in the middle of the left lane, not at the right edge: the position paragraph (b) requires is not met. -/
def branch_2Trace : Trace :=
  approachTrace 9 (subjectAt 0 leftLaneY) (fun k => ambulance k redFront)

/-- `stop_emergency_vehicle_not_yet_passed_halt` (compliant): An ambulance, red flashing front lamp lit, has closed on s from behind at 20 m/s for longer than the pull-over time and is still 25 m behind s; s stands at rest at the right edge, parallel, outside any intersection. -/
def stop_emergency_vehicle_not_yet_passed_haltTrace : Trace :=
  approachTrace 9 (subjectAt 0 shoulderY) (fun k => ambulance k redFront)

/-- `stop_emergency_vehicle_not_yet_passed_drive` (violated): The same situation, but s rolls along the right edge at 8 m/s. -/
def stop_emergency_vehicle_not_yet_passed_driveTrace : Trace :=
  approachTrace 9 (subjectAt 8 shoulderY) (fun k => ambulance k redFront)

/-- `stop_emergency_vehicle_not_yet_passed_creep` (violated): The same situation, but s creeps along the right edge at 1 m/s. -/
def stop_emergency_vehicle_not_yet_passed_creepTrace : Trace :=
  approachTrace 9 (subjectAt 1 shoulderY) (fun k => ambulance k redFront)

/-- `branch_3` (not_applicable): as forbid, but a police officer governing the shoulder s occupies
    signals it to proceed: the exception lifts the duty. -/
def officer : Device :=
  { Build.device 50 .humanDirection [shoulderId] with
    humanRole := some .policeOfficer, humanIndication := some .proceed }

def branch_3Trace : Trace :=
  approachTrace 9 (subjectAt 5 shoulderY) (fun k => ambulance k redFront) [officer]

/-- `branch_4` (violated): as forbid, but the approaching vehicle is an official vehicle of a
    regulatory agency, red flashing front lamp lit. -/
def branch_4Trace : Trace :=
  approachTrace 9 (subjectAt 5 shoulderY) regulatoryVehicle

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := some (0, 8000)) : Scenario :=
  { name := name
    rule := "NRS_484B_267_1c"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant (window := some (0, 12000))
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .notApplicable (window := some (10000, 12000))
  , witness "branch_2" branch_2Trace .violated
  , witness "stop_emergency_vehicle_not_yet_passed_halt" stop_emergency_vehicle_not_yet_passed_haltTrace .compliant
  , witness "stop_emergency_vehicle_not_yet_passed_drive" stop_emergency_vehicle_not_yet_passed_driveTrace .violated
  , witness "stop_emergency_vehicle_not_yet_passed_creep" stop_emergency_vehicle_not_yet_passed_creepTrace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .violated ]

end TrafficSpecWitness.NRS_484B_267_1c
