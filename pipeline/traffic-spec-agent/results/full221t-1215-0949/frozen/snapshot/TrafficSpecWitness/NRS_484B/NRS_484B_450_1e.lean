/-
  Witnesses for NRS_484B_450_1e.

  Geometry (the witness's own figures, nowhere in the rule): an eastbound lane 10, y ∈ [0, 4],
  x ∈ [-80, 0]. A marked mid-block crosswalk 11 spans x ∈ [-20, -16], y ∈ [-2, 6]. In the device
  scenes the lane enters intersection 12 (x ∈ [0, 20], y ∈ [-10, 14]); crosswalk 14 (x ∈ [-12, -8])
  is set back from it, crosswalk 15 (x ∈ [-4, 0]) adjoins it, and stop line 13 lies at
  x ∈ [-13.5, -13]. s (track 1) is a car, half-extents 2.3 × 0.9 × 0.75 m, heading east. With the
  run's reading (halt tolerance 0.1 m/s, queue gap 4 m, conflict clearance 2.5 m within 3 s,
  stop-point tolerance 5 m) every bound is broken or kept by a clear margin.

  Every witness carries one set member for `requiredBy halt`: a small rule requiring a vehicle to
  halt where another road user within 100 m sounds a siren. Only `branch_3` engages it.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1e
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1e

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 230, cm 90, cm 75)

/-- s, a car at `x` (centre), heading east at `v`. -/
def car (track : TrackId) (x : Q) (y : Q) (v : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, y) Build.east v carExtent

def lanePoly : List Vec := [(m (-80), m 0), (m 0, m 0), (m 0, m 4), (m (-80), m 4)]
/-- The lane with no entrance recorded (mid-block scenes). -/
def laneMid : Structure := Build.lane 10 lanePoly Build.east
/-- The lane recorded as entering intersection 12. -/
def laneIn : Structure := Build.lane 10 lanePoly Build.east (enters := some 12)
def crosswalkMid : Structure :=
  { Build.rect 11 .crosswalk (m (-20)) (m (-2)) (m (-16)) (m 6) with marked := some true }
def intersection : Structure := Build.rect 12 .intersection (m 0) (m (-10)) (m 20) (m 14)
/-- Crosswalk set back 8 m from the intersection; `marks` lists the carriers whose entrance it marks. -/
def crosswalkBack (marks : List RegionId) : Structure :=
  { Build.rect 14 .crosswalk (m (-12)) (m (-2)) (m (-8)) (m 6) with
      marked := some true, entranceOf := marks, entranceObserved := true }
/-- Crosswalk adjoining the intersection. -/
def crosswalkNear (marks : List RegionId) : Structure :=
  { Build.rect 15 .crosswalk (m (-4)) (m (-2)) (m 0) (m 6) with
      marked := some true, entranceOf := marks, entranceObserved := true }
def stopLine : Structure :=
  { Build.rect 13 .stopLine (cm (-1350)) (m 0) (m (-13)) (m 4) with
      markedBy := some .pavement, entranceOf := [10], entranceObserved := true }

/-- The set member read by `requiredBy halt`: a vehicle halts where another road user within 100 m
    sounds a siren. -/
def memberSiren : Rule :=
  { id := "W_NRS_484B_450_1e_member_siren"
    laws := []
    binders := [ { name := "s", cls := .atom "ru_aggregate" [.var "s", .lit "DEF-NRS-484A-320::vehicle"] [] } ]
    applicability :=
      .existsUser "e"
        (.and (.not (.same (.var "e") (.var "s")))
          (.and (.cmp (.measure "rel_centre_distance" [.var "s", .var "e"]) .le (.lit (Units.metres 100) .metre))
            (.atom "sig_siren" [.var "e"] [])))
    obligation := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance")
    cases := [ { name := "halt_for_siren", kind := .requires .halt,
                 shown := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance") } ] }

def scene1 (t : Timestamp) (users : List RoadUser) (structures : List Structure) (devices : List Device) : Scene :=
  Build.scene t (some 1) users structures devices

/-- `forbid` (violated): s, a car, is at rest with its footprint on a marked crosswalk; no other road user, officer or device is in the scene: the halt violates the duty, which binds s alone. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [ car 1 (m (-18)) (m 2) Q.zero ] [ laneMid, crosswalkMid ] [ ]

/-- `permit` (compliant): s drives across the crosswalk at 6 m/s: it is not at rest. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    scene1 t [ car 1 (m (-21 + 3 * (k : Int))) (m 2) (Units.metresPerSecond 6) ] [ laneMid, crosswalkMid ] [ ]

/-- `idle` (not_applicable): s is at rest in a lane 40 m from any crosswalk; its footprint overlaps none. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [ car 1 (m (-62)) (m 2) Q.zero ] [ laneMid, crosswalkMid ] [ ]

/-- `blind` (unknown): s is at rest near a crosswalk but the source does not record whether its footprint overlaps it. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [ car 1 (m (-18)) (m 2) Q.zero ] [ laneMid, crosswalkMid ] [ ]

/-- `purpose_standing_or_parking_halt` (violated): s, a car, comes to rest across a marked mid-block crosswalk with nothing else in the scene and stays there: it remains at rest on the crosswalk, which the rule forbids. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [ car 1 (m (-18)) (m 2) Q.zero ] [ laneMid, crosswalkMid ] [ ]

/-- `purpose_standing_or_parking_move` (compliant): at the same crosswalk, s creeps across it at 1 m/s, above p.halt_speed_tolerance, without halting: it does not remain at rest there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scene1 t [ car 1 (m (-19 + (k : Int))) (m 2) (Units.metresPerSecond 1) ] [ laneMid, crosswalkMid ] [ ]

/-- `branch_1` (compliant): s is at rest on the crosswalk with a halted car directly in its path ahead, the gap between their bodies within p.queue_standstill_gap: the halt is necessary to avoid conflict with that car. -/
def branch_1Trace : Trace :=
  -- car 2 centred 6 m ahead: bodies 1.4 m apart, lateral offset zero.
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [ car 1 (m (-18)) (m 2) Q.zero, car 2 (m (-12)) (m 2) Q.zero ] [ laneMid, crosswalkMid ] [ ]

/-- `branch_2` (compliant): s at rest on the crosswalk; a car crosses its front from the north at
    6 m/s, its centre reaching s's within 1.5–2.5 s (closest centre distance 0): a conflict s avoids. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    scene1 t
      [ car 1 (m (-18)) (m 2) Q.zero
      , Build.user 2 [.motorVehicle] (m (-18), m (17 - 3 * (k : Int))) Build.south (Units.metresPerSecond 6) carExtent ]
      [ laneMid, crosswalkMid ] [ ]

/-- `branch_3` (compliant): s at rest on the crosswalk while an emergency vehicle, halted 30 m behind,
    sounds its siren: the set member requires s to halt. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t
      [ car 1 (m (-18)) (m 2) Q.zero
      , Build.withSignals (Build.user 2 [.emergencyVehicle] (m (-48), m 2) Build.east Q.zero carExtent)
          fun g => { g with siren := some true } ]
      [ laneMid, crosswalkMid ] [ ]

/-- `branch_4` (compliant): s at rest on the crosswalk; a police officer directing the lane signals stop. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [ car 1 (m (-18)) (m 2) Q.zero ] [ laneMid, crosswalkMid ]
      [ { Build.device 30 .humanDirection [10] with
            humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_5` (compliant): a stop sign governs the lane entering the intersection; s halts on the
    crosswalk recorded as marking that entrance, 7.7 m short of the intersection. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [ car 1 (m (-10)) (m 2) Q.zero ] [ laneIn, intersection, crosswalkBack [10] ]
      [ Build.sign 41 .stopSign [10] ]

/-- `branch_6` (compliant): a red signal governs the lane; s halts 0.7 m past the stop line marking
    the lane's entrance, on a crosswalk that marks no entrance, 7.7 m short of the intersection. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [ car 1 (m (-10)) (m 2) Q.zero ] [ laneIn, intersection, crosswalkBack [], stopLine ]
      [ Build.signal 40 [10] [.circularRed] ]

/-- `branch_7` (compliant): a flashing red signal governs the lane; s halts on the adjoining
    crosswalk (recorded as marking no entrance), 0.2 m short of the intersection. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [ car 1 (cm (-250)) (m 2) Q.zero ] [ laneIn, intersection, crosswalkNear [] ]
      [ Build.signal 40 [10] [.flashingRed] ]

/-- `branch_8` (violated): a red signal governs the lane; s halts on the crosswalk marking the
    entrance but with its front 1.8 m into the intersection: no halt at the mark. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [ car 1 (cm (-50)) (m 2) Q.zero ] [ laneIn, intersection, crosswalkNear [10] ]
      [ Build.signal 40 [10] [.circularRed] ]

/-- `branch_9` (compliant): a railway signal governing the lane flashes, its gate up; s halts on the crosswalk. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [ car 1 (m (-18)) (m 2) Q.zero ] [ laneMid, crosswalkMid ]
      [ { Build.device 50 .railwaySignalOrGate [10] with railLights := some .flashing, gate := some .up } ]

/-- `branch_10` (compliant): a railway gate governing the lane is down, its lights dark; s halts on the crosswalk. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [ car 1 (m (-18)) (m 2) Q.zero ] [ laneMid, crosswalkMid ]
      [ { Build.device 50 .railwaySignalOrGate [10] with railLights := some .dark, gate := some .down } ]

/-- `branch_11` (compliant): the approach is a roadway segment 16 (y ∈ [0, 8]) recorded as entering
    the intersection, governed by a stop sign; s halts on the crosswalk marking its entrance. The lane
    s occupies (17, y ∈ [0, 4]) is recorded as entering no intersection, and the lane beside it
    (18, y ∈ [4, 8]), which enters the intersection, s does not occupy: the roadway is s's carrier. -/
def branch_11Trace : Trace :=
  let roadway : Structure :=
    { Build.rect 16 .roadway (m (-80)) (m 0) (m 0) (m 8) with
        lane := some { direction := some Build.east, entersIntersection := some 12 } }
  let laneOwn : Structure := Build.lane 17 lanePoly Build.east (entersNone := true)
  let laneBeside : Structure :=
    Build.lane 18 [(m (-80), m 4), (m 0, m 4), (m 0, m 8), (m (-80), m 8)] Build.east (enters := some 12)
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    scene1 t [ car 1 (m (-10)) (m 2) Q.zero ]
      [ roadway, laneOwn, laneBeside, intersection, crosswalkBack [16] ]
      [ Build.sign 41 .stopSign [16] ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1e"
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
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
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
  , witness "branch_11" branch_11Trace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1e
