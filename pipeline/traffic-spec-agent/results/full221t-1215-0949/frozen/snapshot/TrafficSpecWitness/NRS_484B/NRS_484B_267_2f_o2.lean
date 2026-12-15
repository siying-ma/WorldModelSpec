/-
  Witnesses for NRS_484B_267_2f_o2.

  Geometry (the witness's own figures; none appears in the rule): a highway (region 10) along
  +x from x = 0 to 200 m, y from -3.6 to 3.6 m; an eastbound lane (11) y 0 … 3.6 and a paved
  shoulder (12) y -3.6 … 0, both lying on the highway. s (track 1, a motor vehicle, half-length
  2.5 m, half-width 1 m) drives east in the lane at y = 1.8 m from x = 0 at 8 m/s. e (track 2,
  an ambulance of the emergency vehicle class, or in branch_5 an official vehicle of a regulatory
  agency; half-length 3 m, half-width 1 m) is on the shoulder at y = -2.2 m (footprint y -3.2 …
  -1.2, wholly on the shoulder), facing west, its red flashing front warning lamp lit; s sees it.
  The centres are 4 m apart across the road, below the clearance, and s closes on e within the
  horizon throughout. Observations every 0.5 s.

  forbid: e drives west at 2 m/s at 0 s and 0.5 s (x = 50, 49) and is at rest at x = 48 from 1 s
  on; s keeps 8 m/s, not decelerating, to x = 40 at 5 s (centres 8 m apart along the road).
  permit: the same, but s brakes at 2 m/s² from 0 s and comes to rest at x = 16 at 4 s.
  idle: e keeps driving west at 2 m/s throughout (0 … 4 s): it never stops.
  blind: forbid with kin.speed unobserved.
  branch_1: forbid with a police officer directing traffic on the lane s occupies.
  branch_2: e at rest at x = 48 throughout, turn indicator off, no hand signal.
  branch_3: as branch_2, but e shows its left turn indicator (preparing to move).
  branch_4: as branch_2, but e's driver gives a hand signal (preparing to move).
  branch_5: forbid with e an official vehicle of a regulatory agency (also showing an amber
    flashing lamp) instead of an emergency vehicle.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_2f_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_2f_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highwayId : RegionId := 10
def laneId : RegionId := 11
def shoulderId : RegionId := 12

def structures : List Structure :=
  [ Build.rect highwayId .highway (m 0) (cm (-360)) (m 200) (cm 360)
  , let l := Build.lane laneId [(m 0, m 0), (m 200, m 0), (m 200, cm 360), (m 0, cm 360)] Build.east
    { l with ways := some [highwayId], sightDistance := some (m 300),
             lane := l.lane.map fun li => { li with width := some (cm 360) } }
  , { Build.rect shoulderId .shoulder (m 0) (cm (-360)) (m 200) (m 0)
        with ways := some [highwayId], paved := some true, sightDistance := some (m 300) } ]

def env0 : Env :=
  { darkness := some false, precipitation := some false, wetRoad := some false,
    iceOrSnow := some false, visibility := some (m 1000) }

def redFront : WarningLamp := { colour := .red, mode := .flashing, facing := .front }
def amberFront : WarningLamp := { colour := .amber, mode := .flashing, facing := .front }

/-- s at x (cm), speed v, longitudinal acceleration a. -/
def sUser (xcm : Int) (v a : Q) : RoadUser :=
  let u := Build.withKin (Build.user 1 [.motorVehicle] (cm xcm, cm 180) Build.east v (cm 250, m 1, cm 75))
    fun kn => { kn with accelLongitudinal := some a }
  { u with disabled := some false, roadCurvature := some Q.zero, roadGrade := some Q.zero }

/-- An emergency vehicle e at x (cm), speed v westward, with its signals. -/
def eAmbulance (xcm : Int) (v : Q) (ti : TurnIndicatorState) (hs : HandSignal) : RoadUser :=
  let u := Build.user 2 [.emergencyVehicle, .motorVehicle] (cm xcm, cm (-220)) Build.west v (m 3, m 1, m 1)
  Build.withSignals { u with emergencyKind := some .ambulance, disabled := some false,
                             roadCurvature := some Q.zero, roadGrade := some Q.zero }
    fun sg => { sg with turnIndicator := some ti, handSignal := some hs,
                        warningLamps := some [redFront], siren := some false }

/-- An official vehicle of a regulatory agency e at x (cm), speed v westward. -/
def eOfficial (xcm : Int) (v : Q) : RoadUser :=
  let u := Build.user 2 [.officialVehicle, .motorVehicle] (cm xcm, cm (-220)) Build.west v (m 3, m 1, m 1)
  Build.withSignals { u with officialKind := some .regulatoryAgency, disabled := some false,
                             roadCurvature := some Q.zero, roadGrade := some Q.zero }
    fun sg => { sg with turnIndicator := some .off, handSignal := some .noSignal,
                        warningLamps := some [redFront, amberFront], siren := some false }

def mkScene (t : Timestamp) (users : List RoadUser) (devices : List Device := []) : Scene :=
  Build.withRelations (Build.scene t (some 1) users structures devices (env := env0))
    [Build.relation 1 2 fun r => { r with visible := some true }]

/-- e's position (cm) and speed when it drives west at 2 m/s and stops at x = 48 m at 1 s. -/
def eStopX (k : Nat) : Int := if k = 0 then 5000 else if k = 1 then 4900 else 4800
def eStopV (k : Nat) : Q := if k < 2 then Units.metresPerSecond 2 else Q.zero

/-- s at constant 8 m/s: x = 4 m per observation. -/
def sCruise (k : Nat) : RoadUser := sUser (400 * (k : Int)) (Units.metresPerSecond 8) Q.zero

/-- s braking at 2 m/s² from 8 m/s, at rest from 4 s (k = 8). -/
def sBrake (k : Nat) : RoadUser :=
  if k < 8 then
    sUser (400 * (k : Int) - 25 * (k : Int) * (k : Int)) (Units.metresPerSecond (8 - (k : Int)))
      (Units.metresPerSecondSq (-2))
  else sUser 1600 Q.zero Q.zero

def officer : Device :=
  { Build.device 100 .humanDirection [laneId] (some (m 60, m 5)) with
      humanRole := some .policeOfficer, humanIndication := some .proceed }

def step : Q := Units.milliseconds 500

/-- `forbid` (violated): e, of the authorized emergency vehicle aggregate, was moving with a lit red flashing front warning lamp as s approached and is now at rest wholly on the shoulder ahead of s on the same highway, the lamp lit; s and e approach each other within p.siren_warning_horizon to below p.siren_warning_clearance; s has approached e, e being a traffic incident, longer than p.perception_reaction_time without decelerating, violating NRS_484B_607_1a; no police officer's direction governs. -/
def forbidTrace : Trace :=
  Build.trace 11 0 step fun k t =>
    mkScene t [sCruise k, eAmbulance (eStopX k) (eStopV k) .off .noSignal]

/-- `permit` (compliant): the forbid scene, but s decelerates from the start of the approach, its speed complying with NRS_484B_600_1a, no road user lying in its path within its stopping distance and none approached to below p.conflict_clearance without its slowing, so that NRS_484B_607_1a to NRS_484B_607_1d are complied with (e overlaps no lane). -/
def permitTrace : Trace :=
  Build.trace 11 0 step fun k t =>
    mkScene t [sBrake k, eAmbulance (eStopX k) (eStopV k) .off .noSignal]

/-- `idle` (not_applicable): e, with its lamp lit, is still moving toward s: it has not stopped, so clause (2) does not apply. -/
def idleTrace : Trace :=
  Build.trace 9 0 step fun k t =>
    mkScene t [sCruise k, eAmbulance (5000 - 100 * (k : Int)) (Units.metresPerSecond 2) .off .noSignal]

/-- `blind` (unknown): the forbid scene with e's kin.speed unobserved, so whether e has stopped is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): the forbid scene with a police officer's direction governing the lane s occupies. -/
def branch_1Trace : Trace :=
  Build.trace 11 0 step fun k t =>
    mkScene t [sCruise k, eAmbulance (eStopX k) (eStopV k) .off .noSignal] [officer]

/-- `branch_2` (not_applicable): e, with its lamp lit, has been at rest on the shoulder ahead of s at every observation since s's approach to it began, showing no turn indicator and no hand signal: it was neither moving nor preparing to move during the approach, so clause (2) does not apply. -/
def branch_2Trace : Trace :=
  Build.trace 11 0 step fun k t =>
    mkScene t [sCruise k, eAmbulance 4800 Q.zero .off .noSignal]

/-- `branch_3` (violated): branch_2, but e shows s its left turn indicator throughout: preparing to move. -/
def branch_3Trace : Trace :=
  Build.trace 11 0 step fun k t =>
    mkScene t [sCruise k, eAmbulance 4800 Q.zero .left .noSignal]

/-- `branch_4` (violated): branch_2, but e's driver gives a hand signal throughout: preparing to move. -/
def branch_4Trace : Trace :=
  Build.trace 11 0 step fun k t =>
    mkScene t [sCruise k, eAmbulance 4800 Q.zero .off .left]

/-- `branch_5` (violated): forbid with e an official vehicle of a regulatory agency. -/
def branch_5Trace : Trace :=
  Build.trace 11 0 step fun k t =>
    mkScene t [sCruise k, eOfficial (eStopX k) (eStopV k)]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := some (0, 5000)) : Scenario :=
  { name := name
    rule := "NRS_484B_267_2f_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable (window := some (0, 4000))
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated ]

end TrafficSpecWitness.NRS_484B_267_2f_o2
