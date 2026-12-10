/-
  Witnesses for NRS_484B_300_1.

  Geometry (the witnesses' own figures; none appears in the rule): a four-leg intersection X
  (region 10, the square ±10 m). The north–south highway (30) carries the northbound approach
  lane 1 (x 0..4, y −80..−10, entering X), the southbound exit lane 2, the northbound exit lane 3
  and the southbound approach lane 4; the east–west highway (31) carries the eastbound approach
  lane 5, the westbound exit lane 6, the eastbound exit lane 7 and the westbound approach lane 8.
  A pavement stop line (20, y −12..−10) marks lane 1's entrance; a crosswalk (22, x −14..−10)
  marks lane 5's entrance. The subject (track 1) is a car (half extents 2.25 × 0.9 × 0.75 m)
  driving north in lane 1, or a pedestrian (track 1) in crosswalk 22.
  The device-instruction rules the operator `lawful` ranges over are the witness's own small
  rules (`setMembers`): a stop-sign rule (a vehicle within an intersection entered from a carrier a
  stop sign governs has been at rest within the last 10 s).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_300_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_300_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExt : Q × Q × Q := (cm 225, cm 90, cm 75)
def pedExt : Q × Q × Q := (cm 30, cm 30, cm 90)

def box (x0 y0 x1 y1 : Int) : List Vec := [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

def nsLane (id : RegionId) (x0 y0 x1 y1 : Int) (dir : Vec) (enters : Option RegionId) : Structure :=
  { Build.lane id (box x0 y0 x1 y1) dir (ordinal := some 1) (count := some 1) (enters := enters)
      (entersNone := enters.isNone) with ways := some [30] }

def ewLane (id : RegionId) (x0 y0 x1 y1 : Int) (dir : Vec) (enters : Option RegionId) : Structure :=
  { Build.lane id (box x0 y0 x1 y1) dir (ordinal := some 1) (count := some 1) (enters := enters)
      (entersNone := enters.isNone) with ways := some [31] }

def structures : List Structure :=
  [ { Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10) with ways := some [30, 31] }
  , nsLane 1 0 (-80) 4 (-10) Build.north (some 10)
  , nsLane 2 (-4) (-80) 0 (-10) Build.south none
  , nsLane 3 0 10 4 80 Build.north none
  , nsLane 4 (-4) 10 0 80 Build.south (some 10)
  , ewLane 5 (-80) (-4) (-10) 0 Build.east (some 10)
  , ewLane 6 (-80) 0 (-10) 4 Build.west none
  , ewLane 7 10 (-4) 80 0 Build.east none
  , ewLane 8 10 0 80 4 Build.west (some 10)
  , { Build.rect 20 .stopLine (m 0) (m (-12)) (m 4) (m (-10)) with
        entranceOf := [1], entranceObserved := true, markedBy := some .pavement }
  , { Build.rect 22 .crosswalk (m (-14)) (m (-4)) (m (-10)) (m 4) with
        entranceOf := [5], entranceObserved := true, marked := some true }
  , Build.rect 30 .highway (m (-4)) (m (-80)) (m 4) (m 80)
  , Build.rect 31 .highway (m (-80)) (m (-4)) (m 80) (m 4) ]

def stopSign : Device := Build.device 40 .stopSign [1] (some (m 5, m (-11)))

def officer : Device :=
  { Build.device 50 .humanDirection [1, 10] (some (m (-2), m 0)) with
      humanRole := some .policeOfficer, humanIndication := some .proceed }

/-- The subject, a car northbound in lane 1 at `y` with speed `v` (m/s). -/
def carAt (y : Q) (v : Q) : RoadUser := Build.user 1 [.motorVehicle] (m 2, y) Build.north v carExt

def sceneWith (t : Timestamp) (users : List RoadUser) (devices : List Device) : Scene :=
  Build.scene t (some 1) users structures devices

/-- A northbound drive through X without stopping: y = −40 + 10 k at 10 m/s, k < 6. -/
def throughTrace (devices : List Device) : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    sceneWith t [carAt (m (-40 + 10 * (k : Int))) (Units.metresPerSecond 10)] devices

/-- The same approach with a stop at the stop line (front at y −10.75, two seconds), then entry. -/
def stopThenGo : List (Q × Q) :=
  [ (m (-40), Units.metresPerSecond 10), (m (-25), Units.metresPerSecond 8)
  , (cm (-1300), Q.zero), (cm (-1300), Q.zero)
  , (m (-5), Units.metresPerSecond 6), (m 5, Units.metresPerSecond 8) ]

def stopTrace (devices : List Device) : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    let (y, v) := stopThenGo.getD k (m 5, Units.metresPerSecond 8)
    sceneWith t [carAt y v] devices

-- ---------------------------------------------------------------------------------------------
-- The device-instruction rules the witnesses' `lawful` ranges over (the witness's own).
-- ---------------------------------------------------------------------------------------------
def vehicleCls : Formula := .atom "ru_aggregate" [.var "s", .lit "DEF-NRS-484A-320::vehicle"] []
def atRest : Formula := .cmp (.measure "kin_speed" [.var "s"]) .le (.lit Q.zero .metrePerSecond)

/-- A stop sign's instruction: within an intersection entered from a carrier the sign governs, the
    vehicle has been at rest within the last 10 s. -/
def stopSignMember : Rule :=
  { id := "W_stop_sign_instruction"
    laws := []
    binders := [{ name := "s", cls := vehicleCls }]
    applicability :=
      .existsDevice (.lit "stop_sign") "g" (.existsRegion (.lit "intersection") "x"
        (.and (.atom "rel_occupies" [.var "s", .var "x"] [])
          (.existsRegion (.lit "lane") "c"
            (.and (.atom "dev_governs" [.var "g", .var "c"] [])
                  (.atom "st_lane_enters" [.var "c", .var "x"] [])))))
    obligation := .onceWithin .time (.lit (Units.seconds 10) .second) "s" atRest
    purposes := [.deviceInstruction] }

def members : List Rule := [stopSignMember]

-- ---------------------------------------------------------------------------------------------
-- Planned witnesses
-- ---------------------------------------------------------------------------------------------

/-- `forbid` (violated): s, a vehicle alone in the scene, approaches an intersection on a carrier governed by a stop sign and enters the intersection without coming to rest at the stop line marking its entrance; no police officer directs traffic there; the stop-sign rule stating that device's instruction is violated for s. -/
def forbidTrace : Trace := throughTrace [stopSign]

/-- `permit` (compliant): Same approach; s comes to rest at the stop line, then enters; every device-instruction rule engaged for s is complied with; no officer directs traffic. -/
def permitTrace : Trace := stopTrace [stopSign]

/-- `idle` (not_applicable): s is a pedestrian walking in a crosswalk; it carries no class of the vehicle aggregate, so the node does not apply. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t [Build.user 1 [.pedestrian] (m (-12), m (-2 + (k : Int))) Build.north (Units.metresPerSecond 1) pedExt]
      [stopSign]

/-- `blind` (unknown): s enters the intersection without stopping as in forbid, but the source does not observe whether a police officer's direction governs s's carrier, so whether the duty is lifted is unknown. -/
def blindTrace : Trace := throughTrace [stopSign, officer]

/-- `branch_1` (not_applicable): A police officer standing in the intersection directs s's carrier with indication proceed; s enters without stopping at the stop line: the officer's direction lifts the device duty. -/
def branch_1Trace : Trace := throughTrace [stopSign, officer]

-- no_effect witnesses: placeholders only (first gate run, to learn the gate's no_effect checks).
-- The session ended on a node defect (no_effect entry 19: a `_broken` witness of a permission);
-- see task_result.md. Each must be rebuilt as a scene on which the named rule applies and is
-- complied with / violated (cumulative) or applies (disjoint target).
def no_effect_1_compliedTrace : Trace := stopTrace [stopSign]
def no_effect_1_brokenTrace : Trace := throughTrace [stopSign]
def no_effect_2_targetTrace : Trace := idleTrace
def no_effect_2_nodeTrace : Trace := stopTrace [stopSign]
def no_effect_3_compliedTrace : Trace := stopTrace [stopSign]
def no_effect_3_brokenTrace : Trace := throughTrace [stopSign]
def no_effect_4_compliedTrace : Trace := stopTrace [stopSign]
def no_effect_4_brokenTrace : Trace := throughTrace [stopSign]
def no_effect_5_compliedTrace : Trace := stopTrace [stopSign]
def no_effect_5_brokenTrace : Trace := throughTrace [stopSign]
def no_effect_6_targetTrace : Trace := idleTrace
def no_effect_6_nodeTrace : Trace := stopTrace [stopSign]
def no_effect_7_compliedTrace : Trace := stopTrace [stopSign]
def no_effect_7_brokenTrace : Trace := throughTrace [stopSign]
def no_effect_8_compliedTrace : Trace := stopTrace [stopSign]
def no_effect_8_brokenTrace : Trace := throughTrace [stopSign]
def no_effect_9_compliedTrace : Trace := stopTrace [stopSign]
def no_effect_9_brokenTrace : Trace := throughTrace [stopSign]
def no_effect_10_compliedTrace : Trace := stopTrace [stopSign]
def no_effect_10_brokenTrace : Trace := throughTrace [stopSign]
def no_effect_11_compliedTrace : Trace := stopTrace [stopSign]
def no_effect_11_brokenTrace : Trace := throughTrace [stopSign]
def no_effect_12_compliedTrace : Trace := stopTrace [stopSign]
def no_effect_12_brokenTrace : Trace := throughTrace [stopSign]
def no_effect_13_compliedTrace : Trace := stopTrace [stopSign]
def no_effect_13_brokenTrace : Trace := throughTrace [stopSign]
def no_effect_14_targetTrace : Trace := idleTrace
def no_effect_14_nodeTrace : Trace := stopTrace [stopSign]
def no_effect_15_compliedTrace : Trace := stopTrace [stopSign]
def no_effect_15_brokenTrace : Trace := throughTrace [stopSign]
def no_effect_16_compliedTrace : Trace := stopTrace [stopSign]
def no_effect_16_brokenTrace : Trace := throughTrace [stopSign]
def no_effect_17_compliedTrace : Trace := stopTrace [stopSign]
def no_effect_17_brokenTrace : Trace := throughTrace [stopSign]
def no_effect_18_targetTrace : Trace := idleTrace
def no_effect_18_nodeTrace : Trace := stopTrace [stopSign]
def no_effect_19_compliedTrace : Trace := stopTrace [stopSign]
def no_effect_19_brokenTrace : Trace := throughTrace [stopSign]
def no_effect_20_compliedTrace : Trace := stopTrace [stopSign]
def no_effect_20_brokenTrace : Trace := throughTrace [stopSign]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") (ms : List Rule := members) : Scenario :=
  { name := name
    rule := "NRS_484B_300_1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := ms }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.human_direction"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "no_effect_1_complied" no_effect_1_compliedTrace .compliant
  , witness "no_effect_1_broken" no_effect_1_brokenTrace .violated
  , witness "no_effect_2_target" no_effect_2_targetTrace .notApplicable
  , witness "no_effect_2_node" no_effect_2_nodeTrace .compliant
  , witness "no_effect_3_complied" no_effect_3_compliedTrace .compliant
  , witness "no_effect_3_broken" no_effect_3_brokenTrace .violated
  , witness "no_effect_4_complied" no_effect_4_compliedTrace .compliant
  , witness "no_effect_4_broken" no_effect_4_brokenTrace .violated
  , witness "no_effect_5_complied" no_effect_5_compliedTrace .compliant
  , witness "no_effect_5_broken" no_effect_5_brokenTrace .violated
  , witness "no_effect_6_target" no_effect_6_targetTrace .notApplicable
  , witness "no_effect_6_node" no_effect_6_nodeTrace .compliant
  , witness "no_effect_7_complied" no_effect_7_compliedTrace .compliant
  , witness "no_effect_7_broken" no_effect_7_brokenTrace .violated
  , witness "no_effect_8_complied" no_effect_8_compliedTrace .compliant
  , witness "no_effect_8_broken" no_effect_8_brokenTrace .violated
  , witness "no_effect_9_complied" no_effect_9_compliedTrace .compliant
  , witness "no_effect_9_broken" no_effect_9_brokenTrace .violated
  , witness "no_effect_10_complied" no_effect_10_compliedTrace .compliant
  , witness "no_effect_10_broken" no_effect_10_brokenTrace .violated
  , witness "no_effect_11_complied" no_effect_11_compliedTrace .compliant
  , witness "no_effect_11_broken" no_effect_11_brokenTrace .violated
  , witness "no_effect_12_complied" no_effect_12_compliedTrace .compliant
  , witness "no_effect_12_broken" no_effect_12_brokenTrace .violated
  , witness "no_effect_13_complied" no_effect_13_compliedTrace .compliant
  , witness "no_effect_13_broken" no_effect_13_brokenTrace .violated
  , witness "no_effect_14_target" no_effect_14_targetTrace .notApplicable
  , witness "no_effect_14_node" no_effect_14_nodeTrace .compliant
  , witness "no_effect_15_complied" no_effect_15_compliedTrace .compliant
  , witness "no_effect_15_broken" no_effect_15_brokenTrace .violated
  , witness "no_effect_16_complied" no_effect_16_compliedTrace .compliant
  , witness "no_effect_16_broken" no_effect_16_brokenTrace .violated
  , witness "no_effect_17_complied" no_effect_17_compliedTrace .compliant
  , witness "no_effect_17_broken" no_effect_17_brokenTrace .violated
  , witness "no_effect_18_target" no_effect_18_targetTrace .notApplicable
  , witness "no_effect_18_node" no_effect_18_nodeTrace .compliant
  , witness "no_effect_19_complied" no_effect_19_compliedTrace .compliant
  , witness "no_effect_19_broken" no_effect_19_brokenTrace .violated
  , witness "no_effect_20_complied" no_effect_20_compliedTrace .compliant
  , witness "no_effect_20_broken" no_effect_20_brokenTrace .violated ]

end TrafficSpecWitness.NRS_484B_300_1
