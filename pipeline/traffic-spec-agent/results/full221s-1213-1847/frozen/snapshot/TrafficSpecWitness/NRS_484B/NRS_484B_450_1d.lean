/-
  Witnesses for NRS_484B_450_1d.

  Geometry (the witness's own figures, nowhere in the rule): s (track 1) is a car, half-extents
  2.25 m × 1 m × 0.75 m, at (0, 0) heading east unless it moves; its body covers x ∈ [-2.25, 2.25],
  y ∈ [-1, 1]. Lane 20 is a 3.5 m strip along y ∈ [-1.75, 1.75], recorded as entering no
  intersection unless a scene has it enter intersection 30. Fire hydrant 10 is a 30 cm square south
  of the curb, centred on x = 0, its north edge at y = -1 - d, d the ground distance to s's body: 2 m, 3 m, 5.5 m or 30 m (15 ft is
  4.572 m, 20 ft is 6.096 m). Parking space 50 is the rectangle x ∈ [-3, 3], y ∈ [-1.5, 1.5]
  around s; angle_parking sign 103 governs it, with no restriction in its legend. Where the lane
  enters intersection 30 the intersection begins at x = 10 (7.75 m beyond s's front) or x = 5
  (2.75 m); stop line 40 lies at x ∈ [4, 4.3], crosswalk 41 at x ∈ [4, 7], each 1.75 m beyond s's
  front and recorded as marking lane 20's entrance. Another car u (track 2) waits 2.5 m ahead of s
  (branch_9) or drives south at 5 m/s along x = -1 toward s from 14 m (branch_10: closest centre
  distance 1 m, reached 2.8 s, 1.8 s, 0.8 s ahead). Three observations, 1 s apart.

  The rule's s5 (`requiredBy halt`) ranges here over one small member rule of this file: a halt is
  required of a road user occupying a travel region that a flagger's stop direction governs.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1d
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1d

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asmId : AsmId := "asm.local_ordinance_hydrant_greater_distance"

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def car (track : TrackId) (pos : Vec) (h : Vec) (v : Q) : RoadUser :=
  Build.user track [.motorVehicle] pos h v (cm 225, m 1, cm 75)

/-- s at rest at the origin. -/
def sRest : RoadUser := car 1 (m 0, m 0) Build.east (m 0)

/-- A hydrant, a 30 cm square whose north edge lies `d` centimetres south of s's body. -/
def hydrant (d : Int) : Structure :=
  { Build.rect 10 .fireHydrant (cm (-15)) (cm (-130 - d)) (cm 15) (cm (-100 - d)) with
    position := some (m 0, cm (-115 - d)) }

/-- Lane 20 recorded as entering no intersection. -/
def plainLane : Structure :=
  Build.lane 20 (box (m (-60)) (cm (-175)) (m 60) (cm 175)) Build.east (entersNone := true)

/-- Lane 20 ending at x = `xEnd`, entering intersection 30, which spans x ∈ [xEnd, xEnd + 20]. -/
def approachLane (xEnd : Int) : Structure :=
  Build.lane 20 (box (m (-60)) (cm (-175)) (m xEnd) (cm 175)) Build.east (enters := some 30)
def intersection (xEnd : Int) : Structure :=
  Build.rect 30 .intersection (m xEnd) (m (-10)) (m (xEnd + 20)) (m 10)

def stopLine : Structure :=
  { Build.rect 40 .stopLine (m 4) (cm (-175)) (cm 430) (cm 175) with
    entranceOf := [20], entranceObserved := true, markedBy := some .pavement }
def crosswalk : Structure :=
  { Build.rect 41 .crosswalk (m 4) (cm (-175)) (m 7) (cm 175) with
    entranceOf := [20], entranceObserved := true, marked := some true }

def parkingSpace (angleMarked : Bool) : Structure :=
  { Build.rect 50 .parkingSpace (m (-3)) (cm (-150)) (m 3) (cm 150) with
    angleMarking := some angleMarked, designation := some .general }
def angleSign : Device :=
  { Build.sign 103 .regulatorySign [] with
    code := some .angleParking, governsParkingSpace := some [50], conditions := some {} }

def redSignal (shows : List SignalIndication) : Device := Build.signal 100 [20] shows
def stopSign : Device := Build.sign 100 .stopSign [20]
def railDevice (lights : RailLights) (gate : GateState) : Device :=
  { Build.device 101 .railwaySignalOrGate [20] with railLights := some lights, gate := some gate }
def director (role : HumanRole) : Device :=
  { Build.device 102 .humanDirection [20] with humanRole := some role, humanIndication := some .stop }

/-- A three-observation trace of s at rest with these structures, devices and assumptions. -/
def restTrace (sts : List Structure) (devs : List Device) (asms : List (AsmId × Bool) := [])
    (others : List RoadUser := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) (sRest :: others) sts devs (assumptions := asms)

/-- `forbid` (violated): s, a car, is at rest beside the curb of a street with no parking spaces marked, its body 2 m from a fire hydrant; no other road user, officer or device: the halt violates the duty. -/
def forbidTrace : Trace := restTrace [plainLane, hydrant 200] []

/-- `permit` (compliant): s drives past the hydrant at 7 m/s, 2 m from it: it is not at rest. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (7 * (k : Int) - 7), m 0) Build.east (Units.metresPerSecond 7) ]
      [ plainLane, hydrant 200 ]
      [ ]

/-- `idle` (not_applicable): s is at rest at the curb 30 m from the nearest fire hydrant and occupies no angle parking space. -/
def idleTrace : Trace := restTrace [plainLane, hydrant 3000] []

/-- `blind` (unknown): s is at rest beside the curb near a hydrant whose outline the source does not record: the distance is unknown, so whether the duty applies is unknown. -/
def blindTrace : Trace := restTrace [plainLane, hydrant 200] []

/-- `purpose_standing_or_parking_halt` (violated): s comes to rest with its body 3 m from a fire hydrant, nothing else in the scene. -/
def purpose_standing_or_parking_haltTrace : Trace := restTrace [plainLane, hydrant 300] []

/-- `purpose_standing_or_parking_move` (compliant): on the same street beside the same hydrant, s creeps past at 1 m/s, its body 3 m from the hydrant. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m ((k : Int) - 1), m 0) Build.east (Units.metresPerSecond 1) ]
      [ plainLane, hydrant 300 ]
      [ ]

/-- `branch_1` (violated): at rest in an angle-marked space governed by an angle_parking sign, 5.5 m from a hydrant, the ordinance declared: the 20 ft branch applies. -/
def branch_1Trace : Trace :=
  restTrace [parkingSpace true, hydrant 550] [angleSign] [(asmId, true)]

/-- `branch_2` (not_applicable): at rest at a plain curb with no angle parking, 5.5 m from a hydrant: beyond 15 ft. -/
def branch_2Trace : Trace := restTrace [plainLane, hydrant 550] []

/-- `branch_3` (compliant): at rest 2 m from a hydrant on a lane entering an intersection under a circular_red signal, 1.75 m short of the stop line marking that lane. -/
def branch_3Trace : Trace :=
  restTrace [approachLane 10, intersection 10, stopLine, hydrant 200] [redSignal [.circularRed]]

/-- `branch_4` (compliant): s7 — a stop sign governs the lane; s is 1.75 m short of the crosswalk marking its entrance, 7.75 m from the intersection. -/
def branch_4Trace : Trace :=
  restTrace [approachLane 10, intersection 10, crosswalk, hydrant 200] [stopSign]

/-- `branch_5` (compliant): s7 — a flashing_red signal governs the lane; no line or crosswalk is recorded, and s's body is 2.75 m short of the intersection it does not occupy. -/
def branch_5Trace : Trace :=
  restTrace [approachLane 5, intersection 5, hydrant 200] [redSignal [.flashingRed]]

/-- `branch_6` (compliant): s7 — a railway signal with flashing lights, gate up, governs the lane s is held on. -/
def branch_6Trace : Trace := restTrace [plainLane, hydrant 200] [railDevice .flashing .up]

/-- `branch_7` (compliant): s7 — a railway gate that is down, lights dark, governs the lane s is held on. -/
def branch_7Trace : Trace := restTrace [plainLane, hydrant 200] [railDevice .dark .down]

/-- `branch_8` (compliant): s6 — a police officer directs the traffic of s's lane to stop. -/
def branch_8Trace : Trace := restTrace [plainLane, hydrant 200] [director .policeOfficer]

/-- `branch_9` (compliant): s4 — another car waits in s's path, 2.5 m ahead of its front. -/
def branch_9Trace : Trace :=
  restTrace [plainLane, hydrant 200] [] [] [car 2 (m 7, m 0) Build.east (m 0)]

/-- `branch_10` (compliant): s4 — another car drives toward s at 5 m/s, its centre passing 1 m from s's within the conflict horizon, never in s's path ahead. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sRest, car 2 (m (-1), m (14 - 5 * (k : Int))) Build.south (Units.metresPerSecond 5) ]
      [ plainLane, hydrant 200 ]
      [ ]

/-- `branch_11` (compliant): s5 — a flagger (no police officer) directs s's lane to stop: the member rule requires the halt. -/
def branch_11Trace : Trace := restTrace [plainLane, hydrant 200] [director .flagger]

/-- `branch_12` (violated): an angle_parking sign alone (markings confirmed not angle) governs s's space, 5.5 m from a hydrant, ordinance declared. -/
def branch_12Trace : Trace :=
  restTrace [parkingSpace false, hydrant 550] [angleSign] [(asmId, true)]

/-- `branch_13` (violated): an angle-marked space with no sign, 5.5 m from a hydrant, ordinance declared. -/
def branch_13Trace : Trace :=
  restTrace [parkingSpace true, hydrant 550] [] [(asmId, true)]

/-- `branch_14` (not_applicable): an angle-marked space 3 m from a hydrant, the ordinance declared absent: angle parking is permitted, so the 15 ft branch does not apply, and the 20 ft branch needs the ordinance. -/
def branch_14Trace : Trace :=
  restTrace [parkingSpace true, hydrant 300] [] [(asmId, false)]

/-- `branch_15` (not_applicable): a space governed by an angle_parking sign alone, 3 m from a hydrant, the ordinance declared absent. -/
def branch_15Trace : Trace :=
  restTrace [parkingSpace false, hydrant 300] [angleSign] [(asmId, false)]

/-- `branch_16` (compliant): s7 through a roadway carrier — s is at rest 2 m from a hydrant on
    roadway 21, recorded as the directed approach segment entering intersection 30 (x ≥ 10), under a
    circular_red signal governing 21, 1.75 m short of stop line 42 marking 21's entrance. The lane s
    occupies (22) enters no intersection; the lane beside it (23, y ∈ [1.75, 5.25]), which enters 30,
    s does not occupy: no lane s occupies enters 30, so the roadway is s's approach carrier. -/
def roadwayApproach : Structure :=
  { Build.rect 21 .roadway (m (-60)) (cm (-175)) (m 10) (cm 525) with
    lane := some { direction := some Build.east, entersIntersection := some 30 } }
def ownLane : Structure :=
  Build.lane 22 (box (m (-60)) (cm (-175)) (m 10) (cm 175)) Build.east (entersNone := true)
def besideLane : Structure :=
  Build.lane 23 (box (m (-60)) (cm 175) (m 10) (cm 525)) Build.east (enters := some 30)
def roadwayStopLine : Structure :=
  { Build.rect 42 .stopLine (m 4) (cm (-175)) (cm 430) (cm 525) with
    entranceOf := [21], entranceObserved := true, markedBy := some .pavement }
def branch_16Trace : Trace :=
  restTrace [roadwayApproach, ownLane, besideLane, intersection 10, roadwayStopLine, hydrant 200]
    [Build.signal 100 [21] [.circularRed]]

/-- The member rule `requiredBy halt` ranges over here: a halt is required of a road user
    occupying a travel region a flagger's stop direction governs. -/
def memberFlaggerHalt : Rule :=
  { id := "witness_member_flagger_halt"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "o"
        (.and (.atom "dev_human_direction_role" [.var "o", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "o", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "rel_occupies" [.var "s", .var "r"] [])
                    (.atom "dev_governs" [.var "o", .var "r"] [])))))
    obligation := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance")
    cases :=
      [ { name := "flagger_stop"
          kind := .requires .halt
          shown := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance") } ] }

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
    setMembers := [memberFlaggerHalt] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .violated
  , witness "branch_14" branch_14Trace .notApplicable
  , witness "branch_15" branch_15Trace .notApplicable
  , witness "branch_16" branch_16Trace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1d
