/-
  Witnesses for NRS_484B_450_1k.

  Geometry (x east, y north, metres). A street runs east–west inside a highway region (id 1,
  y from -3 up to beyond the far edge). Lanes: L1 (id 2) eastbound, y 0..3.2; L2 (id 3) westbound,
  y 3.2..6.4; on the wide street a third lane L3 (id 4) westbound, y 6.4..9.6. Road edges: the south
  edge (id 5) y -0.2..0, the north edge (id 6) a 0.2 m strip just beyond the last lane. The
  excavation (id 7) lies on the highway (`ways = [1]`). In the intersection layout the lanes start
  at x = -12, the intersection (id 8) covers x -20..-12, L2 enters it and a stop line (id 9),
  x -11..-10.7, marks L2's entrance.

  Bodies: passenger cars of half-length 2.25 m, half-width 0.9 m, doors closed. The subject (track 1)
  stands at x = 0 unless stated. Beside the excavation (x -4..4, y 0..3) in L2 at y = 4.4 heading
  west, its body spans y 3.5..5.3: 0.5 m from the excavation and 1.1 m from the north edge, both
  well under the 3 m free passage width; the excavation lies on its left, the north edge on its
  right. Speeds: 0 at rest, 2 m/s driving (tolerance 0.1 m/s).

  A small rule of the witness set (`flaggerRule`) gives `requiredBy halt` something to range over:
  a flagger's stop direction governing a region the road user occupies requires it to halt.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1k
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1k

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The witness set's rule for `requiredBy`: a flagger directing stop on a travel region the road
    user occupies requires it to halt. -/
def flaggerRule : Rule :=
  { id := "witness_flagger_stop"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_human_direction_role" [.var "d", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                    (.atom "rel_occupies" [.var "s", .var "r"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "flagger_stop"
          kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

def car : Q × Q × Q := (cm 225, cm 90, cm 75)

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def hwy (top : Q) : Structure := Build.rect 1 .highway (m (-60)) (m (-3)) (m 60) top
def laneE (x0 : Q) : Structure := Build.lane 2 (box x0 Q.zero (m 60) (cm 320)) Build.east
def laneW (x0 : Q) (enters : Option RegionId := none) : Structure :=
  Build.lane 3 (box x0 (cm 320) (m 60) (cm 640)) Build.west (enters := enters)
def laneW3 : Structure := Build.lane 4 (box (m (-60)) (cm 640) (m 60) (cm 960)) Build.west
def edgeS (x0 : Q) : Structure := Build.rect 5 .roadEdge x0 (cm (-20)) (m 60) Q.zero
def edgeN (x0 y : Q) : Structure := Build.rect 6 .roadEdge x0 y (m 60) (Q.add y (cm 20))
def excavation (x0 y0 x1 y1 : Q) : Structure :=
  { Build.rect 7 .obstruction x0 y0 x1 y1 with obstructionKind := some .excavation, ways := some [1] }

/-- The excavation filling most of L1, x -4..4. -/
def excBeside : Structure := excavation (m (-4)) Q.zero (m 4) (m 3)
/-- A narrow excavation at the south curb, x -4..4, y 0..1. -/
def excCurb : Structure := excavation (m (-4)) Q.zero (m 4) (m 1)

/-- Two-lane street. -/
def layoutA (exc : Structure) : List Structure :=
  [hwy (cm 940), laneE (m (-60)), laneW (m (-60)), edgeS (m (-60)), edgeN (m (-60)) (cm 640), exc]
/-- Wide (three-lane) street. -/
def layoutB (exc : Structure) : List Structure :=
  [hwy (cm 1260), laneE (m (-60)), laneW (m (-60)), laneW3, edgeS (m (-60)), edgeN (m (-60)) (cm 960), exc]
/-- Two-lane street ending in an intersection to the west, L2 entering it past a stop line. -/
def layoutC (exc : Structure) : List Structure :=
  [ hwy (cm 940)
  , Build.rect 8 .intersection (m (-20)) Q.zero (m (-12)) (cm 640)
  , laneE (m (-12)), laneW (m (-12)) (some 8)
  , edgeS (m (-12)), edgeN (m (-12)) (cm 640)
  , { Build.rect 9 .stopLine (m (-11)) (cm 320) (cm (-1070)) (cm 640) with
        entranceOf := [3], entranceObserved := true, markedBy := some .pavement }
  , exc ]

def doorsClosed (u : RoadUser) : RoadUser := Build.withSignals u fun g => { g with doorsOpen := some [] }

/-- The subject at rest. -/
def atRest (pos : Vec) (heading : Vec) : RoadUser :=
  doorsClosed (Build.user 1 [.motorVehicle] pos heading (Units.metresPerSecond 0) car)

/-- The subject at rest beside the excavation in L2. -/
def sBeside : RoadUser := atRest (Q.zero, cm 440) Build.west

def still (pos : List Structure) (users : List RoadUser) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) users pos devices

/-- `forbid` (violated): A vehicle s at rest in the lane beside an excavation on a two-lane street, abreast of it, its body nearer the excavation and nearer the far roadway edge than p.free_passage_width; no other road user, police direction or halting device is in the scene. -/
def forbidTrace : Trace := still (layoutA excBeside) [sBeside] []

/-- `permit` (compliant): The same place, s driving past the excavation faster than p.halt_speed_tolerance. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ doorsClosed (Build.user 1 [.motorVehicle] (m (-2 * (k : Int)), cm 440) Build.west
          (Units.metresPerSecond 2) car) ]
      (layoutA excBeside)
      [ ]

/-- `idle` (not_applicable): s at rest abreast of an excavation on a wide roadway, the clear ground on its far side wider than p.free_passage_width. -/
def idleTrace : Trace := still (layoutB excCurb) [atRest (Q.zero, cm 225) Build.east] []

/-- `blind` (unknown): s at rest beside an excavation whose boundary is not recorded, so its gap and distance from s are unknown. -/
def blindTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_halt` (violated): The forbid scene: s at rest beside the excavation, alone. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same scene with s moving faster than p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace := permitTrace

/-- `branch_1` (compliant): s at rest beside the excavation, held behind a vehicle halted in its path ahead with the gap between their bodies within p.queue_standstill_gap. -/
def branch_1Trace : Trace :=
  still (layoutA excBeside)
    [ sBeside, Build.user 2 [.motorVehicle] (cm (-650), cm 440) Build.west (Units.metresPerSecond 0) car ]
    []

/-- `branch_2` (compliant): s at rest beside the excavation, a police officer's direction with indication stop governing the lane s occupies. -/
def branch_2Trace : Trace :=
  still (layoutA excBeside) [sBeside]
    [ { Build.device 1 .humanDirection [3] with humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_3` (violated): s at rest at the curb opposite an excavation across a narrow street, abreast of it, the clear ground between s and the excavation less than p.free_passage_width; alone. -/
def branch_3Trace : Trace :=
  still (layoutA (excavation (m (-4)) (m 4) (m 4) (cm 640))) [atRest (Q.zero, m 1) Build.west] []

/-- `branch_4` (compliant): s at rest beside the excavation while a vehicle in its lane closes on it from behind, reaching it within p.conflict_horizon. -/
def branch_4Trace : Trace :=
  Build.trace 2 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ sBeside
      , Build.user 2 [.motorVehicle] (m (12 - 3 * (k : Int)), cm 440) Build.west (Units.metresPerSecond 6) car ]
      (layoutA excBeside)
      [ ]

/-- `branch_5` (compliant): s at rest beside the excavation, a flagger directing stop on its lane: a rule of the set requires the halt. -/
def branch_5Trace : Trace :=
  still (layoutA excBeside) [sBeside]
    [ { Build.device 1 .humanDirection [3] with humanRole := some .flagger, humanIndication := some .stop } ]

/-- The subject at rest beside an excavation just short of the stop line of the intersection ahead. -/
def sAtLine : RoadUser := atRest (m (-8), cm 440) Build.west
def excNearX : Structure := excavation (m (-10)) Q.zero (m (-4)) (m 3)

/-- `branch_6` (compliant): s at rest at the stop line of its lane, which a stop sign governs, beside an excavation. -/
def branch_6Trace : Trace :=
  still (layoutC excNearX) [sAtLine] [Build.sign 1 .stopSign [3]]

/-- `branch_7` (compliant): s at rest at the stop line of its lane, whose signal head shows circular red, beside an excavation. -/
def branch_7Trace : Trace :=
  still (layoutC excNearX) [sAtLine] [Build.signal 1 [3] [.circularRed]]

/-- `branch_8` (compliant): s at rest beside the excavation in a lane a railway signal with flashing lights governs (gate up). -/
def branch_8Trace : Trace :=
  still (layoutA excBeside) [sBeside]
    [ { Build.device 1 .railwaySignalOrGate [3] with railLights := some .flashing, gate := some .up } ]

/-- `branch_9` (compliant): s at rest beside the excavation in a lane a railway gate that is down governs (lights dark). -/
def branch_9Trace : Trace :=
  still (layoutA excBeside) [sBeside]
    [ { Build.device 1 .railwaySignalOrGate [3] with railLights := some .dark, gate := some .down } ]

/-- `branch_10` (violated): s at rest beside the excavation in a lane a stop sign governs, 8 m short of the stop line: no compliance with the sign there. -/
def branch_10Trace : Trace :=
  still (layoutC excBeside) [sBeside] [Build.sign 1 .stopSign [3]]

/-- `branch_11` (not_applicable): s at rest just past the excavation, not abreast of it, though near it. -/
def branch_11Trace : Trace :=
  still (layoutA excBeside) [atRest (m (-7), cm 440) Build.west] []

/-- `branch_12` (not_applicable): s at rest at the north curb opposite a narrow excavation, more than p.free_passage_width of clear ground between them. -/
def branch_12Trace : Trace :=
  still (layoutA excCurb) [atRest (Q.zero, cm 540) Build.west] []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1k"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [flaggerRule] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .notApplicable
  , witness "branch_12" branch_12Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_450_1k
