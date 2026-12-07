/-
  Witnesses for NRS_484B_267_2f.

  Geometry: a straight carriageway along +x (east), y = 0 its lane centre. s (track 1) is a motor
  vehicle; e (track 2) an ambulance (ru.emergency_vehicle, kind ambulance). Three observations,
  1 s apart.
  - forbid / blind / idle: s at (10k, 0) driving east at 10 m/s; e at (-40 + 25k, 0) driving east
    at 25 m/s: centre gaps 40, 25, 10 m, closest approach on the same line (distance 0) within
    under 3 s. In forbid and blind e shows a lit flashing red front lamp (blind masks
    sig.warning_lamp); in idle e's lamp list is empty (no lamp lit).
  - permit: s at rest at (0, -3.5), right of e's line; e at (-60 + 25k, 0): it closes on s to a
    centre distance of 3.5 m, still behind s at every observation.
  - branch_1: e at rest at (40, 0), lamp lit; s driving east at 10 m/s from (0, 0): only e's
    halt fails the applicability.
  - branch_2: as forbid, with a lane rectangle under both bodies governed by a police officer
    directing (indication proceed): the t8 exception lifts the duty.
  e shows no hand signal and its turn indicator is off; e is visible from s in every scene.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_2f
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_2f

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

def carExtent : Q × Q × Q := (cm 230, cm 90, cm 75)
def ambExtent : Q × Q × Q := (m 3, cm 110, cm 140)

def redFront : WarningLamp := { colour := .red, mode := .flashing, facing := .front }

/-- s: a motor vehicle heading east. -/
def sUser (x y : Q) (v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, y) Build.east v carExtent

/-- e: an ambulance heading east with the given lamps. -/
def eUser (x : Q) (v : Q) (lamps : List WarningLamp) : RoadUser :=
  Build.withSignals
    ({ Build.user 2 [.emergencyVehicle, .motorVehicle] (x, Q.zero) Build.east v ambExtent with
        emergencyKind := some .ambulance })
    (fun g => { g with warningLamps := some lamps, handSignal := some .noSignal,
                       turnIndicator := some .off })

def visibleRel : List MeasuredRelation :=
  [Build.relation 1 2 (fun r => { r with visible := some true })]

/-- s driving, e closing from behind with the given lamps. -/
def closingTrace (lamps : List WarningLamp) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.withRelations
      (Build.scene t (some 1)
        [ sUser (m (10 * k)) Q.zero (Units.metresPerSecond 10)
        , eUser (m (-40 + 25 * k)) (Units.metresPerSecond 25) lamps ]
        [ ]
        [ ])
      visibleRel

/-- `forbid` (violated): An ambulance with a lit flashing red front lamp comes up behind s in s's lane, closing on it; s keeps driving in its lane, neither moving to the right-hand edge nor stopping, so NRS_484B_267_1b_o1 and NRS_484B_267_1c are violated. -/
def forbidTrace : Trace := closingTrace [redFront]

/-- `permit` (compliant): Same scene; s moves to the right-hand edge clear of any intersection, stops and remains at rest until the ambulance has passed, complying with each rule of subsection 1. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.withRelations
      (Build.scene t (some 1)
        [ sUser Q.zero (cm (-350)) Q.zero
        , eUser (m (-60 + 25 * k)) (Units.metresPerSecond 25) [redFront] ]
        [ ]
        [ ])
      visibleRel

/-- `idle` (not_applicable): The ambulance's warning lamps are all off while it comes up behind s. -/
def idleTrace : Trace := closingTrace []

/-- `blind` (unknown): As in forbid, but the ambulance's warning lamps are not observed by the source. -/
def blindTrace : Trace := closingTrace [redFront]

/-- `branch_1` (not_applicable): An ambulance with a lit flashing red front lamp has come to rest ahead of s and stays at rest while s approaches it; item (f)(2), not (f)(1), governs, so this node does not apply. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.withRelations
      (Build.scene t (some 1)
        [ sUser (m (10 * k)) Q.zero (Units.metresPerSecond 10)
        , eUser (m 40) Q.zero [redFront] ]
        [ ]
        [ ])
      visibleRel

/-- `branch_2` (not_applicable): as forbid, but a police officer directing traffic (indication
    proceed) governs the lane s occupies: t8 lifts the duty. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.withRelations
      (Build.scene t (some 1)
        [ sUser (m (10 * k)) Q.zero (Units.metresPerSecond 10)
        , eUser (m (-40 + 25 * k)) (Units.metresPerSecond 25) [redFront] ]
        [ Build.lane 10 [(m (-100), cm (-175)), (m 200, cm (-175)), (m 200, cm 175), (m (-100), cm 175)]
            Build.east ]
        [ { Build.device 20 .humanDirection [10] (some (m 60, cm 300)) with
              humanRole := some .policeOfficer, humanIndication := some .proceed } ])
      visibleRel

/-- `branch_3` (violated): as forbid, but e is an official vehicle of a regulatory agency (no
    emergency vehicle) with the lit flashing red front lamp; s keeps driving. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.withRelations
      (Build.scene t (some 1)
        [ sUser (m (10 * k)) Q.zero (Units.metresPerSecond 10)
        , Build.withSignals
            ({ Build.user 2 [.officialVehicle, .motorVehicle] (m (-40 + 25 * k), Q.zero) Build.east
                 (Units.metresPerSecond 25) ambExtent with
                officialKind := some .regulatoryAgency })
            (fun g => { g with warningLamps := some [redFront], handSignal := some .noSignal,
                               turnIndicator := some .off }) ]
        [ ]
        [ ])
      visibleRel

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_267_2f"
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
  , witness "blind" blindTrace (.unknown []) ["sig.warning_lamp"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated ]

end TrafficSpecWitness.NRS_484B_267_2f
