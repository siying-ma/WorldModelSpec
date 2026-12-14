/-
  Witnesses for LVMC_11_52_130_A4.

  Geometry (every figure is the witness's own and appears nowhere in the rule): the curb runs along
  y = 0, the roadway to the north (y > 0). A fire hydrant (region 50) is a 40 cm square at
  x ∈ [0, 0.4], y ∈ [-0.4, 0], beside the roadway. The subject s (track 1) is a passenger car,
  half-extents 2 m × 1 m, heading east with its centre at y = 1 m, so its body spans y ∈ [0, 2] and
  its rear edge lies at x − 2: the ground distance from its body to the hydrant is x − 2.4 m.
    x = 5.4 m → 3 m (within fifteen feet, 4.572 m);  x = 7.9 m → 5.5 m (between fifteen and twenty
    feet, 6.096 m);  x = 12.4 m → 10 m (beyond twenty feet).
  The curb lane (region 100) spans x ∈ [-20, 60] (or [-20, 10] where it enters the intersection 300
  at x = 10), y ∈ [0, 4]. Three observations, 1 s apart (100 ms in branch_7).
  Every witness carries one small rule in `setMembers` for `requiredBy halt`: a vehicle halts where
  another road user sounds a siren (WITNESS_HALT_FOR_SIREN); its case holds only in branch_8.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A4
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A4

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The subject at `x`, heading east at `speed`. -/
def subj (x : Q) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, m 1) Build.east speed (m 2, m 1, cm 75)

/-- Another car, its siren observed off. -/
def car (id : TrackId) (x : Q) (heading : Vec) (speed : Q) : RoadUser :=
  Build.withSignals (Build.user id [.motorVehicle] (x, m 1) heading speed (m 2, m 1, cm 75))
    fun g => { g with siren := some false }

def hydrant : Structure := Build.rect 50 .fireHydrant Q.zero (cm (-40)) (cm 40) Q.zero

def laneBox : List Vec := [(m (-20), m 0), (m 60, m 0), (m 60, m 4), (m (-20), m 4)]
def curbLane : Structure := Build.lane 100 laneBox Build.east
def approachLane : Structure :=
  Build.lane 100 [(m (-20), m 0), (m 10, m 0), (m 10, m 4), (m (-20), m 4)] Build.east (enters := some 300)
def junction : Structure := Build.rect 300 .intersection (m 10) (m (-10)) (m 30) (m 14)

def stopLineAt (x0 x1 : Q) (marks : List RegionId) : Structure :=
  { Build.rect 200 .stopLine x0 (m 0) x1 (m 4) with entranceOf := marks, entranceObserved := true }
def crosswalkAt (x0 x1 : Q) (marks : List RegionId) : Structure :=
  { Build.rect 210 .crosswalk x0 (m 0) x1 (m 4) with entranceOf := marks, entranceObserved := true }

def stopSign (governs : List RegionId) : Device := Build.sign 10 .stopSign governs

/-- Three observations of a fixed set of structures and devices. -/
def tr (users : Nat → List RoadUser) (structs : List Structure) (devs : List Device)
    (dt : Q := Units.seconds 1) : Trace :=
  Build.trace 3 0 dt fun k t => Build.scene t (some 1) (users k) structs devs

def halted (x : Q) : Nat → List RoadUser := fun _ => [subj x Q.zero]

/-- The rule `requiredBy halt` ranges over in every witness: a vehicle halts where another road user
    sounds its siren. -/
def sirenShown : Formula := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance")
def memberSiren : Rule :=
  { id := "WITNESS_HALT_FOR_SIREN"
    laws := ["WITNESS-HALT-FOR-SIREN"]
    binders := [ { name := "s", cls := .tt } ]
    applicability := .existsUser "e" (.and (.not (.same (.var "s") (.var "e"))) (.atom "sig_siren" [.var "e"] []))
    obligation := sirenShown
    cases := [ { name := "halt_for_siren", kind := .requires .halt, shown := sirenShown } ] }

/-- `forbid` (violated): s is at rest at the curb with its body 3 m from a fire hydrant's outline; no other road user, device or police officer is in the scene. -/
def forbidTrace : Trace := tr (halted (cm 540)) [hydrant] []

/-- `permit` (compliant): s drives past the hydrant at 2 m from its outline without halting. -/
def permitTrace : Trace :=
  tr (fun k => [subj (Q.add (cm 440) (m (5 * (k : Int)))) (Units.metresPerSecond 5)]) [hydrant] []

/-- `idle` (not_applicable): s is at rest at the curb with its body 10 m from the hydrant, beyond twenty feet. -/
def idleTrace : Trace := tr (halted (cm 1240)) [hydrant] []

/-- `blind` (unknown): s is at rest near a hydrant whose outline is not recorded, so the distance from s's body to it is unknown; no other road user, device or officer. -/
def blindTrace : Trace := tr (halted (cm 540)) [hydrant] []

/-- `purpose_standing_or_parking_halt` (violated): The situation of forbid: s at rest at the place the paragraph lists, no exception holding. -/
def purpose_standing_or_parking_haltTrace : Trace := tr (halted (cm 540)) [hydrant] []

/-- `purpose_standing_or_parking_move` (compliant): The same scene as purpose_standing_or_parking_halt, every other road user and device unchanged, but s moves through the place at a speed above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  tr (fun k => [subj (Q.add (cm 540) (m (k : Int))) (Units.metresPerSecond 1)]) [hydrant] []

/-- `branch_1` (violated): s is at rest with its body 5.5 m from the hydrant (between fifteen and twenty feet), its footprint on a curb zone of kind no_parking; no other road user, device or officer. -/
def branch_1Trace : Trace :=
  tr (halted (cm 790))
    [ hydrant
    , { Build.rect 600 .curbZone (m (-20)) (m 0) (m 60) (m 1) with
          curbKind := some .noParking, curbColour := some CurbColour.none } ] []

/-- `branch_2` (not_applicable): s is at rest with its body 5.5 m from the hydrant; no sign governs its region, it overlaps no curb zone and no parking space governed by an angle_parking sign. -/
def branch_2Trace : Trace := tr (halted (cm 790)) [hydrant, curbLane] []

/-- `branch_3` (violated): s at rest 5.5 m from the hydrant in a parking space an unconditional angle_parking sign governs. -/
def branch_3Trace : Trace :=
  tr (halted (cm 790))
    [ hydrant, Build.rect 700 .parkingSpace (m 4) (m 0) (m 12) (m 3) ]
    [ { Build.sign 13 .regulatorySign [] with
          code := some .angleParking, governsParkingSpace := some [700], conditions := some {} } ]

/-- `branch_4` (violated): s at rest 5.5 m from the hydrant in a lane an unconditional no_parking sign governs. -/
def branch_4Trace : Trace :=
  tr (halted (cm 790)) [hydrant, curbLane]
    [ { Build.sign 14 .regulatorySign [100] with code := some .noParking, conditions := some {} } ]

/-- `branch_5` (violated): s at rest 5.5 m from the hydrant on a passenger-loading curb zone painted red. -/
def branch_5Trace : Trace :=
  tr (halted (cm 790))
    [ hydrant
    , { Build.rect 600 .curbZone (m (-20)) (m 0) (m 60) (m 1) with
          curbKind := some .passengerLoading, curbColour := some .red } ] []

/-- `branch_6` (compliant): s at rest 3 m from the hydrant, held by a halted car 2 m ahead in its path. -/
def branch_6Trace : Trace :=
  tr (fun _ => [subj (cm 540) Q.zero, car 2 (cm 1140) Build.east Q.zero]) [hydrant, curbLane] []

/-- `branch_7` (compliant): s at rest 3 m from the hydrant; a car 11 m ahead in its path drives at it at 10 m/s. -/
def branch_7Trace : Trace :=
  tr (fun k => [subj (cm 540) Q.zero, car 2 (Q.sub (cm 2040) (m (k : Int))) Build.west (Units.metresPerSecond 10)])
    [hydrant, curbLane] [] (Units.milliseconds 100)

/-- `branch_8` (compliant): s at rest 3 m from the hydrant while an emergency vehicle behind it sounds its siren (a rule of the set requires the halt). -/
def branch_8Trace : Trace :=
  tr (fun _ =>
      [ subj (cm 540) Q.zero
      , Build.withSignals (Build.user 2 [.emergencyVehicle] (m (-5), m 1) Build.east Q.zero (m 2, m 1, cm 75))
          fun g => { g with siren := some true } ])
    [hydrant, curbLane] []

/-- `branch_9` (compliant): s at rest 3 m from the hydrant, halted by a police officer's stop direction for its lane. -/
def branch_9Trace : Trace :=
  tr (halted (cm 540)) [hydrant, curbLane]
    [ { Build.device 15 .humanDirection [100] with
          humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_10` (compliant): s at rest 3 m from the hydrant, 1.6 m before the stop line of its lane, which a stop sign governs. -/
def branch_10Trace : Trace :=
  tr (halted (cm 540)) [hydrant, curbLane, stopLineAt (cm 900) (cm 930) [100]] [stopSign [100]]

/-- `branch_11` (compliant): s at rest 3 m from the hydrant, 1.6 m before the crosswalk at its lane's entrance, its signal red. -/
def branch_11Trace : Trace :=
  tr (halted (cm 540)) [hydrant, curbLane, crosswalkAt (cm 900) (m 12) [100]]
    [ Build.signal 11 [100] [.circularRed] ]

/-- `branch_12` (compliant): s at rest 3 m from the hydrant, 2.6 m before the intersection its stop-signed lane enters; no stop line or crosswalk. -/
def branch_12Trace : Trace :=
  tr (halted (cm 540)) [hydrant, approachLane, junction] [stopSign [100]]

/-- `branch_13` (violated): as branch_12, but a stop line marking the lane's entrance lies 11.1 m from s. -/
def branch_13Trace : Trace :=
  tr (halted (cm 540)) [hydrant, approachLane, junction, stopLineAt (m (-8)) (cm (-770)) [100]] [stopSign [100]]

/-- `branch_14` (violated): as branch_12, but a crosswalk marking the lane's entrance lies 11.4 m from s. -/
def branch_14Trace : Trace :=
  tr (halted (cm 540)) [hydrant, approachLane, junction, crosswalkAt (m (-10)) (m (-8)) [100]] [stopSign [100]]

/-- `branch_15` (violated): s at rest 3 m from the hydrant in its lane; the stop sign and the stop line are the roadway's, not the lane's. -/
def branch_15Trace : Trace :=
  tr (halted (cm 540))
    [ hydrant, curbLane, Build.rect 110 .roadway (m (-20)) (m 0) (m 60) (m 8)
    , stopLineAt (cm 900) (cm 930) [110] ]
    [stopSign [110]]

/-- `branch_16` (violated): s at rest 3 m from the hydrant inside an intersection whose level-crossing lights flash, 12.6 m from the crossing; an intersection is no carrier. -/
def branch_16Trace : Trace :=
  tr (halted (cm 540))
    [ hydrant, Build.rect 300 .intersection (m (-20)) (m 0) (m 60) (m 8)
    , Build.rect 400 .railwayCrossing (m 20) (m 0) (m 25) (m 4) ]
    [ { Build.device 12 .railwaySignalOrGate [300] with railLights := some .flashing, gate := some .up } ]

/-- `branch_17` (compliant): s at rest 3 m from the hydrant, 12.6 m before a level crossing whose lights flash for its lane. -/
def branch_17Trace : Trace :=
  tr (halted (cm 540)) [hydrant, curbLane, Build.rect 400 .railwayCrossing (m 20) (m 0) (m 25) (m 4)]
    [ { Build.device 12 .railwaySignalOrGate [100] with railLights := some .flashing, gate := some .up } ]

/-- `branch_18` (compliant): as branch_17, the lights dark and the gate down. -/
def branch_18Trace : Trace :=
  tr (halted (cm 540)) [hydrant, curbLane, Build.rect 400 .railwayCrossing (m 20) (m 0) (m 25) (m 4)]
    [ { Build.device 12 .railwaySignalOrGate [100] with railLights := some .dark, gate := some .down } ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A4"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberSiren] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .compliant
  , witness "branch_13" branch_13Trace .violated
  , witness "branch_14" branch_14Trace .violated
  , witness "branch_15" branch_15Trace .violated
  , witness "branch_16" branch_16Trace .violated
  , witness "branch_17" branch_17Trace .compliant
  , witness "branch_18" branch_18Trace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A4
