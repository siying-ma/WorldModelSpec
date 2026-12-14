/-
  Witnesses for NRS_484B_450_1f.

  Geometry (world frame, +x east, +y north), every figure the witness's own:
  - s (track 1) is a car, half-extents 2.25 m × 0.90 m × 0.75 m, heading east on y = −1.75 m.
  - Mid-block scenes: a marked crosswalk (region 20) spans x ∈ [20, 23] m, y ∈ [−7, 7] m; no other
    structure, no device. s's front at x = 17 is 3 m from it, at x = 16 4 m.
  - Intersection scenes: an eastbound lane (region 10), x ∈ [−60, 0], y ∈ [−3.5, 0], recorded as
    entering the intersection (region 30), x ∈ [0, 20], y ∈ [−10, 10]. A stop line (region 40),
    x ∈ [−6, −5.5], is recorded as marking lane 10's entrance; a crosswalk (region 41),
    x ∈ [−4, −1], is recorded as marking no carrier (only the stop line is recorded). With s's
    front at x = −7 it is 1 m short of the stop line, 3 m from the crosswalk, 7 m from the
    intersection.
  - The reading: 20 ft = 6.096 m, p.stop_point_tolerance 5 m, p.queue_standstill_gap 4 m,
    p.conflict_horizon 3 s, p.conflict_clearance 2.5 m, p.halt_speed_tolerance 0.1 m/s.
  - Every witness carries one set member for `requiredBy halt`: a small rule whose case requires a
    vehicle to halt where a temporary traffic-control device governs a travel region it occupies.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1f
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1f

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)
def laneY : Q := cm (-175)

/-- s, a car heading east with its centre at `x` (cm) and speed `v`. -/
def carS (x : Int) (v : Q) : RoadUser := Build.user 1 [.motorVehicle] (cm x, laneY) Build.east v carExtent

/-- The mid-block marked crosswalk. -/
def midCrosswalk : Structure :=
  { Build.rect 20 .crosswalk (m 20) (m (-7)) (m 23) (m 7) with marked := some true }

-- Intersection approach geometry.
def lane10 : Structure :=
  Build.lane 10 [(m (-60), cm (-350)), (m 0, cm (-350)), (m 0, m 0), (m (-60), m 0)] Build.east
    (enters := some 30)
def inter30 : Structure := Build.rect 30 .intersection (m 0) (m (-10)) (m 20) (m 10)
def stopLine40 : Structure :=
  { Build.rect 40 .stopLine (m (-6)) (cm (-350)) (cm (-550)) (m 0) with
      entranceOf := [10], entranceObserved := true, markedBy := some .pavement }
/-- The crosswalk next to the intersection, recorded as marking no carrier's entrance. -/
def crosswalk41 : Structure :=
  { Build.rect 41 .crosswalk (m (-4)) (m (-7)) (m (-1)) (m 7) with
      marked := some true, entranceOf := [], entranceObserved := true }
def approach : List Structure := [lane10, inter30, stopLine40, crosswalk41]

/-- The set member read by `requiredBy halt`. -/
def memberRule : Rule :=
  { id := "member_halt_at_temporary_control"
    laws := []
    binders := [ { name := "x", cls := .atom "ru_aggregate" [.var "x", .lit "DEF-NRS-484A-320::vehicle"] [] } ]
    applicability :=
      .existsDevice (.lit "temporary_traffic_control") "g"
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "rel_occupies" [.var "x", .var "r"] [])
            (.atom "dev_governs" [.var "g", .var "r"] [])))
    obligation := .cmp (.measure "kin_speed" [.var "x"]) .le (.param "p.halt_speed_tolerance")
    cases :=
      [ { name := "halt_for_temporary_control"
          kind := .requires .halt
          shown := .cmp (.measure "kin_speed" [.var "x"]) .le (.param "p.halt_speed_tolerance") } ] }

/-- `forbid` (violated): s, a car, is at rest at the curb with its body 3 m from a marked crosswalk; no other road user, officer or device: the halt violates the duty. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carS 1475 Q.zero] [midCrosswalk] []

/-- `permit` (compliant): s drives toward and across the crosswalk at 7 m/s: it is not at rest. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [carS (800 + 700 * (k : Int)) (Units.metresPerSecond 7)] [midCrosswalk] []

/-- `idle` (not_applicable): s is at rest at the curb 50 m from the nearest crosswalk. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carS (-3225) Q.zero] [midCrosswalk] []

/-- `blind` (unknown): s is at rest near a crosswalk whose outline the source does not record: the distance is unknown. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carS 1475 Q.zero] [midCrosswalk] []

/-- `purpose_standing_or_parking_halt` (violated): s, a car, pulls to the curb and comes to rest with its body 4 m short of a marked mid-block crosswalk, nothing else in the scene: it remains at rest near the crosswalk, which the rule forbids. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carS 1375 Q.zero] [midCrosswalk] []

/-- `purpose_standing_or_parking_move` (compliant): at the same curb 4 m short of the same crosswalk, s creeps along at 1 m/s, above p.halt_speed_tolerance: it does not remain at rest there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [carS (1275 + 100 * (k : Int)) (Units.metresPerSecond 1)] [midCrosswalk] []

/-- `branch_1` (compliant): s is at rest on a lane entering an intersection, its body 1 m short of the stop line recorded as marking that lane and 3 m from the crosswalk beyond it, while a traffic signal head governing the lane displays circular_red: the halt complies with the device. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carS (-925) Q.zero] approach [Build.signal 50 [10] [.circularRed]]

/-- `branch_2` (compliant): s is at rest 4 m short of the mid-block crosswalk, queued 2 m behind
    another car standing across the crosswalk in its path ahead. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [carS 1375 Q.zero, Build.user 2 [.motorVehicle] (cm 2025, laneY) Build.east Q.zero carExtent]
      [midCrosswalk] []

/-- `branch_3` (compliant): s is at rest 3 m short of the crosswalk while another car closes on it
    from behind at 6 m/s, 2 m to its left, so that their centres pass within 2 m in under 3 s. -/
def branch_3Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [carS 1475 Q.zero,
       Build.user 2 [.motorVehicle] (cm (600 * (k : Int)), cm 25) Build.east (Units.metresPerSecond 6) carExtent]
      [midCrosswalk] []

/-- `branch_4` (compliant): s is at rest 3 m from the crosswalk on a lane a temporary
    traffic-control device governs; the set member requires it to halt there. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carS (-925) Q.zero] approach
      [Build.device 70 .temporaryTrafficControl [10]]

/-- `branch_5` (compliant): s is at rest 3 m from the crosswalk while a police officer directing
    traffic on its lane gives the indication stop. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carS (-925) Q.zero] approach
      [{ Build.device 60 .humanDirection [10] with
          humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_6` (compliant): a stop sign governs the lane; no stop line; s is at rest 2 m short of
    the crosswalk recorded as marking the lane's entrance, 6 m from the intersection. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carS (-825) Q.zero]
      [lane10, inter30,
       { Build.rect 41 .crosswalk (m (-4)) (m (-7)) (m 0) (m 7) with
           marked := some true, entranceOf := [10], entranceObserved := true }]
      [Build.sign 51 .stopSign [10]]

/-- `branch_7` (compliant): a signal head showing flashing_red governs the lane; s is at rest 1 m
    short of the intersection, with an upstream crosswalk marking no entrance 5.5 m behind it. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carS (-325) Q.zero]
      [lane10, inter30,
       { Build.rect 41 .crosswalk (m (-14)) (m (-7)) (m (-11)) (m 7) with
           marked := some true, entranceOf := [], entranceObserved := true }]
      [Build.signal 50 [10] [.flashingRed]]

/-- `branch_8` (violated): the signal governing the lane shows circular_red, but s is at rest past
    the line with its front inside the intersection and its rear over the crosswalk. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carS 100 Q.zero] approach [Build.signal 50 [10] [.circularRed]]

/-- `branch_9` (compliant): s is at rest 3 m from the crosswalk on a lane a railway signal governs,
    its lights flashing and its gate still up. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carS (-925) Q.zero] approach
      [{ Build.device 80 .railwaySignalOrGate [10] with railLights := some .flashing, gate := some .up }]

/-- `branch_10` (compliant): as branch_9, the lights dark but the gate down. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carS (-925) Q.zero] approach
      [{ Build.device 80 .railwaySignalOrGate [10] with railLights := some .dark, gate := some .down }]

/-- `branch_11` (violated): s is at rest 1 m short of the intersection on lane 10, which enters it
    and which no device governs; a stop sign is recorded as governing only the roadway beneath the
    lane (region 11, x ∈ [−60, 0], y ∈ [−7, 0], recorded as an approach to the same intersection).
    The lane decides the approach: the roadway is no approach carrier, and no device excuses the halt. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [carS (-325) Q.zero]
      [lane10, inter30,
       { Build.rect 11 .roadway (m (-60)) (m (-7)) (m 0) (m 0) with
           lane := some { direction := some Build.east, entersIntersection := some 30 } },
       { Build.rect 41 .crosswalk (m (-14)) (m (-7)) (m (-11)) (m 7) with
           marked := some true, entranceOf := [], entranceObserved := true }]
      [Build.sign 51 .stopSign [11]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1f"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberRule] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .violated ]

end TrafficSpecWitness.NRS_484B_450_1f
