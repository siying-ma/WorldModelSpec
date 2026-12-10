/-
  Witnesses for NRS_484B_450_1d.

  Geometry (the witness's own figures; none appears in the rule). World frame +x east, +y north.
  The curb runs along y = 0, the sidewalk below it. Lane 10 is the curbside eastbound lane,
  y ∈ [0, 4]. The subject s (track 1, a motor vehicle) is 4.5 m × 1.8 m; parked parallel it stands
  at (0, 1) heading east, its body x ∈ [-2.25, 2.25], y ∈ [0.1, 1.9]. Hydrant 70 is a 0.4 m square
  on the sidewalk centred at y = -0.5: centred at x = 5.25 its outline is ≈ 2.83 m from the body
  (inside 15 ft = 4.572 m), at x = 12.25 ≈ 9.81 m (beyond 20 ft = 6.096 m). In the angle-parking
  scenes s stands head-in (heading south) at (0, 2.5) in parking space 20 (x ∈ [-1.3, 1.3],
  y ∈ [0, 5.5]); the hydrant centred at x = 6.35 is ≈ 5.28 m from the body (between 15 and 20 ft),
  at x = 3.80 ≈ 2.76 m.
  Each trace has three observations 1 s apart; a moving s drives east at 5 m/s through
  x = -5, 0, 5. Device scenes: lane 10 enters intersection 50; stop line 51 or crosswalk 52 mark its
  entrance; the body's front (x = 2.25) lies 1 m short of the mark (within p.stop_point_tolerance)
  or overlaps it. Every witness carries one small member rule for `requiredBy`: a flagger's stop
  direction governing a travel region a road user occupies requires its halt.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1d
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1d

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The set member `requiredBy .halt` ranges over: a flagger's stop direction requires a halt of the
    road user occupying a travel region it governs. -/
def flaggerHalt : Rule :=
  { id := "witness_flagger_stop"
    laws := []
    binders := [ { name := "x", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "f"
        (.and (.atom "dev_human_direction_role" [.var "f", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "f", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "rel_occupies" [.var "x", .var "r"] [])
                    (.atom "dev_governs" [.var "f", .var "r"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "x"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "flagger_stop", kind := .requires .halt,
          shown := .derived "drv_motion_at_rest" [.var "x"] [.param "p.halt_speed_tolerance"] } ] }

def half : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- s parked parallel at the curb, at rest. -/
def parked : RoadUser := Build.user 1 [.motorVehicle] (m 0, m 1) Build.east Q.zero half
/-- s head-in in the angle parking space, at rest. -/
def angleParked : RoadUser := Build.user 1 [.motorVehicle] (m 0, cm 250) Build.south Q.zero half

def rectPoly (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

/-- The curbside lane, from x = -60 to `x1`, entering `enters` where given. -/
def lane (x1 : Q) (enters : Option RegionId := none) : Structure :=
  Build.lane 10 (rectPoly (m (-60)) (m 0) x1 (m 4)) Build.east (enters := enters)

/-- A hydrant 0.4 m square on the sidewalk, centred at (x, -0.5). -/
def hydrantAt (x : Q) : Structure :=
  { Build.rect 70 .fireHydrant (Q.sub x (cm 20)) (cm (-70)) (Q.add x (cm 20)) (cm (-30)) with
    position := some (x, cm (-50)) }
def hydrant3 : Structure := hydrantAt (cm 525)
def hydrant10 : Structure := hydrantAt (cm 1225)

def space : Structure := Build.rect 20 .parkingSpace (cm (-130)) (m 0) (cm 130) (cm 550)
def angleSign : Device :=
  { Build.sign 30 .regulatorySign [] with
    code := some .angleParking, conditions := some {}, governsParkingSpace := some [20] }

def intersectionFrom (x0 : Q) : Structure := Build.rect 50 .intersection x0 (m 0) (Q.add x0 (m 20)) (m 12)
def stopLine : Structure :=
  { Build.rect 51 .stopLine (cm 325) (m 0) (cm 355) (m 4) with entranceOf := [10], entranceObserved := true }
def crosswalk (x0 : Q) : Structure :=
  { Build.rect 52 .crosswalk x0 (m 0) (Q.add x0 (m 3)) (m 4) with
    marked := some true, entranceOf := [10], entranceObserved := true }
def stopSign : Device := Build.sign 60 .stopSign [10]
def person (role : HumanRole) : Device :=
  { Build.device 40 .humanDirection [10] with humanRole := some role, humanIndication := some .stop }

/-- Three identical observations, 1 s apart. -/
def still (users : List RoadUser) (structs : List Structure) (devs : List Device)
    (asm : List (AsmId × Bool) := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) users structs devs (assumptions := asm)

/-- s drives east at 5 m/s past the hydrant: x = -5, 0, 5. -/
def driving : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (5 * (k : Int) - 5), m 1) Build.east (Units.metresPerSecond 5) half ]
      [ lane (m 60), hydrant3 ]
      [ ]

/-- `forbid` (violated): s is at rest along a curb that no sign or curb marking restricts, its body 3 m from a fire hydrant; no other road user, police officer or device is in the scene, so the duty binds s alone. -/
def forbidTrace : Trace := still [parked] [lane (m 60), hydrant3] []

/-- `permit` (compliant): s drives past the hydrant within 3 m of it without halting. -/
def permitTrace : Trace := driving

/-- `idle` (not_applicable): s is at rest along the unrestricted curb, its body 10 m from the nearest fire hydrant. -/
def idleTrace : Trace := still [parked] [lane (m 60), hydrant10] []

/-- `blind` (unknown): As forbid, but the hydrant's outline is unobserved, so the distance to it is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): s is at rest in a parking space governed by an angle_parking sign whose conditions hold, its body 5.5 m from a hydrant; the trace declares asm.local_ordinance_greater_hydrant_distance. -/
def branch_1Trace : Trace :=
  still [angleParked] [space, hydrantAt (cm 635)] [angleSign]
    [("asm.local_ordinance_greater_hydrant_distance", true)]

/-- `branch_2` (not_applicable): As branch_1, but the trace declares the ordinance assumption false. -/
def branch_2Trace : Trace :=
  still [angleParked] [space, hydrantAt (cm 635)] [angleSign]
    [("asm.local_ordinance_greater_hydrant_distance", false)]

/-- `purpose_standing_or_parking_halt` (violated): s comes to rest along an unrestricted curb, its body 3 m from a fire hydrant; no other road user, police officer or device is in the scene. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same situation, but s keeps moving past the hydrant without halting. -/
def purpose_standing_or_parking_moveTrace : Trace := driving

/-- `branch_3` (not_applicable): a no_parking sign, unconditional, governs the lane s is parked in, 3 m from the hydrant: no place where parallel parking is permitted. -/
def branch_3Trace : Trace :=
  still [parked] [lane (m 60), hydrant3]
    [ { Build.sign 31 .regulatorySign [10] with code := some .noParking, conditions := some {} } ]

/-- `branch_4` (not_applicable): s is parked 3 m from the hydrant overlapping a no_parking curb zone. -/
def branch_4Trace : Trace :=
  still [parked]
    [ lane (m 60), hydrant3
    , { Build.rect 21 .curbZone (m (-6)) (m 0) (m 6) (cm 250) with curbKind := some .noParking } ] []

/-- `branch_5` (not_applicable): s at rest in the angle parking space, 3 m from the hydrant; the ordinance assumption is false, so neither the 15 ft parallel limb nor the 20 ft angle limb applies. -/
def branch_5Trace : Trace :=
  still [angleParked] [space, hydrantAt (cm 380)] [angleSign]
    [("asm.local_ordinance_greater_hydrant_distance", false)]

/-- `branch_6` (compliant): s halts 3 m from the hydrant behind a halted car 3 m ahead in its path (queue): conflict with other traffic. -/
def branch_6Trace : Trace :=
  still [parked, Build.user 2 [.motorVehicle] (cm 750, m 1) Build.east Q.zero half]
    [lane (m 60), hydrant3] []

/-- `branch_7` (compliant): s halts 3 m from the hydrant while a car crossing from the north, beside and behind s's front, closes on s within the conflict horizon to a centre distance of 1 m. -/
def branch_7Trace : Trace :=
  still [parked, Build.user 2 [.motorVehicle] (m (-1), m 12) Build.south (Units.metresPerSecond 5) half]
    [lane (m 60), hydrant3] []

/-- `branch_8` (compliant): a flagger's stop direction governs s's lane; a rule of the set requires the halt (in compliance with law). -/
def branch_8Trace : Trace := still [parked] [lane (m 60), hydrant3] [person .flagger]

/-- `branch_9` (compliant): a police officer's stop direction governs s's lane. -/
def branch_9Trace : Trace := still [parked] [lane (m 60), hydrant3] [person .policeOfficer]

/-- `branch_10` (compliant): a stop sign governs s's lane; s halts 1 m short of the stop line marking its entrance. -/
def branch_10Trace : Trace :=
  still [parked] [lane (m 10) (some 50), stopLine, intersectionFrom (m 10), hydrant3] [stopSign]

/-- `branch_11` (compliant): a stop sign governs s's lane; s halts 1 m short of the crosswalk marking its entrance, no stop line. -/
def branch_11Trace : Trace :=
  still [parked] [lane (m 10) (some 50), crosswalk (cm 325), intersectionFrom (m 10), hydrant3] [stopSign]

/-- `branch_12` (compliant): a stop sign governs s's lane; s halts 1 m short of the intersection the lane enters, no line or crosswalk. -/
def branch_12Trace : Trace :=
  still [parked] [lane (cm 325) (some 50), intersectionFrom (cm 325), hydrant3] [stopSign]

/-- `branch_13` (compliant): a traffic signal showing circular red governs s's lane; s halts 1 m short of the stop line. -/
def branch_13Trace : Trace :=
  still [parked] [lane (m 10) (some 50), stopLine, intersectionFrom (m 10), hydrant3]
    [Build.signal 61 [10] [.circularRed]]

/-- `branch_14` (violated): a stop sign governs s's lane, but s halts with its front inside the intersection: not the place the device fixes. -/
def branch_14Trace : Trace :=
  still [parked] [lane (cm 125) (some 50), intersectionFrom (cm 125), hydrant3] [stopSign]

/-- `branch_15` (violated): a stop sign governs s's lane, but s halts on the crosswalk marking its entrance. -/
def branch_15Trace : Trace :=
  still [parked] [lane (m 8) (some 50), crosswalk (cm 125), intersectionFrom (m 8), hydrant3] [stopSign]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1d"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [flaggerHalt] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .compliant
  , witness "branch_13" branch_13Trace .compliant
  , witness "branch_14" branch_14Trace .violated
  , witness "branch_15" branch_15Trace .violated ]

end TrafficSpecWitness.NRS_484B_450_1d
