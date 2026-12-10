/-
  Witnesses for NRS_484B_450_1e.

  Geometry (the witness's own figures, none in the rule): an eastbound lane (region 1) from x = 0
  to x = 100 m (y 0..4 m); a marked crosswalk (region 2) across it at x 48..52 m (y -2..6 m). The
  subject s (track 1) is a motor vehicle 5 m long and 2 m wide (half-extents 2.5, 1, 0.75 m), at
  y = 2 m heading east; at x = 50 m its footprint (x 47.5..52.5) overlaps the crosswalk, at
  x = 20 m it overlaps none. Three instants one second apart unless stated.

  Approach layout (branch_5, branch_6): the lane (region 1) ends at x = 60 m and enters the
  intersection (region 3, x 60..80 m); a stop line (region 4, x 56..56.5 m) records the lane's
  entrance; the crosswalk (region 2, x 48..52 m) marks no entrance. s halts at x = 53 m: its
  footprint (x 50.5..55.5) overlaps the crosswalk, its front 0.5 m short of the stop line.

  The rule's `requiredBy` ranges over one small member rule (`flaggerHalt`): a flagger's stop
  direction governing a travel region s overlaps requires s to halt.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1e
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1e

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The library the rule-set operator reads in these witnesses: a flagger's stop direction
    governing a travel region the vehicle overlaps requires it to halt. -/
def flaggerHalt : Rule :=
  { id := "WITNESS_flagger_halt"
    laws := []
    binders := [ { name := "s", cls := .atom "ru_aggregate" [.var "s", .lit "DEF-NRS-484A-320::vehicle"] [] } ]
    applicability :=
      .existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_human_direction_role" [.var "h", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "dev_governs" [.var "h", .var "r"] [])
                    (.atom "rel_occupies" [.var "s", .var "r"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "flagger_stop", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

def halfExt : Q × Q × Q := (cm 250, m 1, cm 75)

/-- The subject at `x` (m, centimetres) on the lane's centre, heading east at `v`. -/
def subj (xcm : Int) (v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm xcm, m 2) Build.east v halfExt

def lane1 : Structure :=
  Build.lane 1 [(m 0, m 0), (m 100, m 0), (m 100, m 4), (m 0, m 4)] Build.east

def crosswalk : Structure :=
  { Build.rect 2 .crosswalk (m 48) (m (-2)) (m 52) (m 6) with marked := some true }

def street : List Structure := [lane1, crosswalk]

/-- The approach: lane 1 enters intersection 3, its entrance marked by stop line 4. -/
def approachLane : Structure :=
  Build.lane 1 [(m 0, m 0), (m 60, m 0), (m 60, m 4), (m 0, m 4)] Build.east (enters := some 3)

def approach : List Structure :=
  [ approachLane
  , { Build.rect 2 .crosswalk (m 48) (m (-2)) (m 52) (m 6) with
      marked := some true, entranceOf := [], entranceObserved := true }
  , Build.rect 3 .intersection (m 60) (m (-10)) (m 80) (m 14)
  , { Build.rect 4 .stopLine (m 56) (m 0) (cm 5650) (m 4) with
      markedBy := some .pavement, entranceOf := [1], entranceObserved := true } ]

def atRestOnCrosswalk (devices : List Device) (others : List RoadUser := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) (subj 5000 Q.zero :: others) street devices

/-- `forbid` (violated): A vehicle s at rest with its footprint on a marked crosswalk mid-block; no other road user, police direction or halting device is in the scene. -/
def forbidTrace : Trace := atRestOnCrosswalk []

/-- `permit` (compliant): s driving across the same crosswalk faster than p.halt_speed_tolerance. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ subj (4900 + 100 * (k : Int)) (Units.metresPerSecond 2) ]
      street
      [ ]

/-- `idle` (not_applicable): s at rest in a lane, its footprint overlapping no crosswalk. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ subj 2000 Q.zero ] street [ ]

/-- `blind` (unknown): s at rest at a crosswalk, its occupancy of the crosswalk not observed. -/
def blindTrace : Trace := atRestOnCrosswalk []

/-- `purpose_standing_or_parking_halt` (violated): The forbid scene: s at rest on a marked crosswalk, alone. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun _k t =>
    Build.scene t (some 1) [ subj 5000 Q.zero ] street [ ]

/-- `purpose_standing_or_parking_move` (compliant): The same scene with s moving across the crosswalk faster than p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace := permitTrace

/-- `branch_1` (compliant): s at rest on a crosswalk, held behind a vehicle halted in its path ahead with the gap between their bodies within p.queue_standstill_gap. -/
def branch_1Trace : Trace :=
  atRestOnCrosswalk []
    [ Build.user 2 [.motorVehicle] (m 57, m 2) Build.east Q.zero halfExt ]

/-- `branch_2` (compliant): s at rest on a crosswalk, a police officer's direction with indication stop governing the lane s occupies. -/
def branch_2Trace : Trace :=
  atRestOnCrosswalk
    [ { Build.device 1 .humanDirection [1] with
        humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_3` (compliant): s at rest on a crosswalk while a vehicle behind it in the lane closes
    on it at 5 m/s: its centre reaches s's within p.conflict_horizon. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 200) fun k t =>
    Build.scene t (some 1)
      [ subj 5000 Q.zero
      , Build.user 2 [.motorVehicle] (cm (4000 + 100 * (k : Int)), m 2) Build.east (Units.metresPerSecond 5) halfExt ]
      street [ ]

/-- `branch_4` (compliant): s at rest on a crosswalk, a flagger's stop direction governing the
    lane s occupies: a rule of the library requires the halt (requiredBy). -/
def branch_4Trace : Trace :=
  atRestOnCrosswalk
    [ { Build.device 1 .humanDirection [1] with
        humanRole := some .flagger, humanIndication := some .stop } ]

def haltedAtStopLine (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ subj 5300 Q.zero ] approach devices

/-- `branch_5` (compliant): s halted at the stop line of its approach, a stop sign governing the
    lane; its body reaches back onto a crosswalk. -/
def branch_5Trace : Trace :=
  haltedAtStopLine [ Build.sign 1 .stopSign [1] ]

/-- `branch_6` (compliant): the same halt, a signal head showing circular red governing the lane. -/
def branch_6Trace : Trace :=
  haltedAtStopLine [ Build.signal 1 [1] [.circularRed] ]

/-- `branch_7` (compliant): s at rest on a crosswalk, a railway signal with flashing lights (gate
    up) governing the lane. -/
def branch_7Trace : Trace :=
  atRestOnCrosswalk
    [ { Build.device 1 .railwaySignalOrGate [1] with
        railLights := some .flashing, gate := some .up } ]

/-- `branch_8` (compliant): s at rest on a crosswalk, a railway gate down (lights dark) governing
    the lane. -/
def branch_8Trace : Trace :=
  atRestOnCrosswalk
    [ { Build.device 1 .railwaySignalOrGate [1] with
        railLights := some .dark, gate := some .down } ]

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
    setMembers := [flaggerHalt] }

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
  , witness "branch_8" branch_8Trace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1e
