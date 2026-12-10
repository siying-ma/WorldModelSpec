/-
  Witnesses for NRS_484B_450_1b.

  Geometry (the witness's own figures, none of them in the rule). A street runs east along +x.
  The curb lane (region 1) covers y 0 … 3.5 m, x −50 … 50 m (or up to an intersection), direction
  east. The driveway entrance (region 2) is the rectangle x −3 … 3 m, y −6 … 0 m south of the
  curb, of kind driveway, private. The subject (track 1) is a car, half-extents 2.3 × 0.9 × 0.75 m,
  heading east with its centre at y = 1.9 m, so its body spans y 1.0 … 2.8 m: 1 m from the
  entrance; at x = 0 it is abreast of the entrance (x −2.3 … 2.3 m).
  Reading values: halt tolerance 0.1 m/s, queue gap 4 m, conflict horizon 3 s, conflict clearance
  2.5 m, stop-point tolerance 5 m, curbside reach 4 m.
  Device scenes add an intersection (region 9) east of the driveway that the curb lane enters, with
  a stop line (region 5) or a crosswalk (region 6) marking the lane's entrance.
  Every rule-set operator ranges over one small member rule: a vehicle must halt where a flagger's
  stop direction governs a travel region it occupies.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

/-- The member rule the `requiredBy` of s6 ranges over in every witness. -/
def memberRule : Rule :=
  let vX : Arg := .var "x"
  let vD : Arg := .var "d"
  let atRest : Formula := .derived "drv_motion_at_rest" [vX] [.param "p.halt_speed_tolerance"]
  { id := "W_flagger_stop_halt"
    laws := []
    binders := [{ name := "x", cls := .atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] [] }]
    applicability :=
      .existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_human_direction_role" [vD, .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [vD, .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "rel_occupies" [vX, .var "r"] []) (.atom "dev_governs" [vD, .var "r"] [])))))
    obligation := atRest
    cases := [{ name := "flagger_stop", kind := .requires .halt, shown := atRest }] }

/-- A lane heading east between y0 and y1, from x = −50 m to x1. -/
def laneAt (id : RegionId) (y0 y1 x1 : Q) (enters : Option RegionId) : Structure :=
  Build.lane id [(m (-50), y0), (x1, y0), (x1, y1), (m (-50), y1)] Build.east
    (enters := enters) (entersNone := enters.isNone)

def curbLane : Structure := laneAt 1 (m 0) (cm 350) (m 50) none

def entrance (k : EntranceKind) : Structure :=
  { Build.rect 2 .drivewayOrAlleyEntrance (m (-3)) (m (-6)) (m 3) (m 0) with
    entranceKind := some k, privateWay := some true }

def base : List Structure := [curbLane, entrance .driveway]

/-- The curb lane ending at x1 into intersection 9 (x1 … 40 m), the driveway, and the marks. -/
def devBase (x1 : Q) (extra : List Structure) : List Structure :=
  [laneAt 1 (m 0) (cm 350) x1 (some 9), entrance .driveway,
   Build.rect 9 .intersection x1 (m (-10)) (m 40) (m 20)] ++ extra

def stopLine (x0 x1 : Q) : Structure :=
  { Build.rect 5 .stopLine x0 (m 0) x1 (cm 350) with
    entranceOf := [1], entranceObserved := true, markedBy := some .pavement }

def crosswalk (x0 x1 : Q) : Structure :=
  { Build.rect 6 .crosswalk x0 (m 0) x1 (cm 350) with
    entranceOf := [1], entranceObserved := true, marked := some true }

def carExt : Q × Q × Q := (cm 230, cm 90, cm 75)

/-- The subject on the curb lane, centre at (x, 1.9 m), heading east at speed v. -/
def sUser (x : Q) (v : Q) : RoadUser := Build.user 1 [.motorVehicle] (x, cm 190) Build.east v carExt

def other (id : TrackId) (x y : Q) (v : Q) : RoadUser := Build.user id [.motorVehicle] (x, y) Build.east v carExt

def human (r : HumanRole) (i : HumanIndication) : Device :=
  { Build.device 20 .humanDirection [1] with humanRole := some r, humanIndication := some i }

/-- Three identical scenes, one second apart. -/
def still (users : List RoadUser) (structs : List Structure) (devs : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) users structs devs

/-- `forbid` (violated): s is at rest along the curb lane, abreast of a private driveway entrance with its body 1 m from it; no other road user, police officer or device is in the scene, so the duty binds s alone. -/
def forbidTrace : Trace := still [sUser (m 0) Q.zero] base []

/-- `permit` (compliant): s drives past the driveway entrance without halting. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sUser (m (10 * (k : Int) - 10)) (mps 10)] base []

/-- `idle` (not_applicable): s is at rest along the curb 15 m down the street from the driveway entrance, not abreast of it. -/
def idleTrace : Trace := still [sUser (m 20) Q.zero] base []

/-- `blind` (unknown): As forbid, but the boundary of the driveway entrance is unobserved, so whether s is in front of it is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): As forbid, but s is queued behind a vehicle halted in its path ahead at a body gap below p.queue_standstill_gap (2 m). -/
def branch_1Trace : Trace := still [sUser (m 0) Q.zero, other 2 (cm 660) (cm 190) Q.zero] base []

/-- `branch_2` (compliant): s at rest; a vehicle closes on it from behind in the same lane at 5 m/s, its centre reaching s's within the conflict horizon. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1) [sUser (m 0) Q.zero, other 2 (cm (250 * (k : Int) - 1200)) (cm 190) (mps 5)] base []

/-- `branch_3` (compliant): a police officer directs s's lane to stop. -/
def branch_3Trace : Trace := still [sUser (m 0) Q.zero] base [human .policeOfficer .stop]

/-- `branch_4` (violated): a police officer directs s's lane to proceed. -/
def branch_4Trace : Trace := still [sUser (m 0) Q.zero] base [human .policeOfficer .proceed]

/-- `branch_5` (violated): a school crossing guard, no police officer, directs s's lane to stop. -/
def branch_5Trace : Trace := still [sUser (m 0) Q.zero] base [human .schoolCrossingGuard .stop]

/-- `branch_6` (compliant): a flagger directs s's lane to stop, and the member rule requires the halt. -/
def branch_6Trace : Trace := still [sUser (m 0) Q.zero] base [human .flagger .stop]

/-- `branch_7` (compliant): a stop sign governs the curb lane; s halts 1.2 m short of the stop line marking the lane's entrance. -/
def branch_7Trace : Trace :=
  still [sUser (m 0) Q.zero] (devBase (m 8) [stopLine (cm 350) (cm 400)]) [Build.sign 12 .stopSign [1]]

/-- `branch_8` (compliant): a red signal governs the curb lane; s halts 1.2 m short of the crosswalk marking the lane's entrance. -/
def branch_8Trace : Trace :=
  still [sUser (m 0) Q.zero] (devBase (m 9) [crosswalk (cm 350) (cm 650)]) [Build.signal 11 [1] [.circularRed]]

/-- `branch_9` (violated): as branch_7, but the device is a signal showing circular green. -/
def branch_9Trace : Trace :=
  still [sUser (m 0) Q.zero] (devBase (m 8) [stopLine (cm 350) (cm 400)]) [Build.signal 11 [1] [.circularGreen]]

/-- `branch_10` (compliant): a stop sign governs the curb lane, no line marked; s halts 2.7 m short of the intersection the lane enters. -/
def branch_10Trace : Trace :=
  still [sUser (m 0) Q.zero] (devBase (m 5) []) [Build.sign 12 .stopSign [1]]

/-- `branch_11` (violated): as branch_8 with a stop sign, but s stands on the crosswalk. -/
def branch_11Trace : Trace :=
  still [sUser (m 2) Q.zero] (devBase (m 9) [crosswalk (cm 350) (cm 650)]) [Build.sign 12 .stopSign [1]]

/-- `branch_12` (violated): a stop sign governs the curb lane, and s stands partly inside the intersection the lane enters. -/
def branch_12Trace : Trace :=
  still [sUser (m 2) Q.zero] (devBase (cm 350) []) [Build.sign 12 .stopSign [1]]

/-- `branch_13` (violated): a stop sign governs the curb lane, but its stop line is 9.7 m ahead of s. -/
def branch_13Trace : Trace :=
  still [sUser (m 0) Q.zero] (devBase (m 13) [stopLine (m 12) (cm 1250)]) [Build.sign 12 .stopSign [1]]

/-- `branch_14` (violated): s stands in the mouth of the driveway, off the lane, across the entrance. -/
def branch_14Trace : Trace :=
  still [Build.user 1 [.motorVehicle] (m 0, m (-3)) Build.south Q.zero carExt] base []

/-- `branch_15` (violated): the street is a roadway written without lanes, carrying the east direction; s halts on it abreast of the driveway. -/
def branch_15Trace : Trace :=
  still [sUser (m 0) Q.zero]
    [{ Build.rect 1 .roadway (m (-50)) (m 0) (m 50) (m 7) with lane := some { direction := some Build.east } },
     entrance .driveway] []

/-- `branch_16` (not_applicable): as forbid, but the entrance is an alley's. -/
def branch_16Trace : Trace := still [sUser (m 0) Q.zero] [curbLane, entrance .alley] []

/-- `branch_17` (not_applicable): s halts abreast of the driveway but in a lane 11 m from it. -/
def branch_17Trace : Trace :=
  still [Build.user 1 [.motorVehicle] (m 0, cm 1190) Build.east Q.zero carExt]
    [curbLane, laneAt 3 (m 10) (cm 1350) (m 50) none, entrance .driveway] []

/-- `branch_18` (not_applicable): the road user at rest in front of the driveway is a bicycle. -/
def branch_18Trace : Trace :=
  still [Build.user 1 [.bicycle] (m 0, cm 190) Build.east Q.zero (cm 90, cm 30, cm 80)] base []

/-- `branch_19` (violated): a halted vehicle in s's path ahead, but 5.4 m away. -/
def branch_19Trace : Trace := still [sUser (m 0) Q.zero, other 2 (m 10) (cm 190) Q.zero] base []

/-- `branch_20` (violated): a halted vehicle beside s in the next lane, 1.55 m from its body, not in its path. -/
def branch_20Trace : Trace := still [sUser (m 0) Q.zero, other 2 (m 1) (cm 525) Q.zero] base []

/-- `branch_21` (violated): a vehicle passes s in the next lane; its centre comes no nearer than 3.35 m. -/
def branch_21Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1) [sUser (m 0) Q.zero, other 2 (cm (250 * (k : Int) - 1200)) (cm 525) (mps 5)] base []

/-- `branch_22` (violated): the road user standing 2 m ahead of s is of no class of the traffic aggregate. -/
def branch_22Trace : Trace :=
  still [sUser (m 0) Q.zero, Build.user 2 [.child] (cm 450, cm 190) Build.east Q.zero (cm 20, cm 25, cm 60)] base []

/-- `branch_23` (not_applicable): s halts on the curb lane just past the driveway (its body 0.3 m
    beyond the entrance's edge along the lane, 1.04 m from its corner); a roadway (region 7) written
    without a direction lies beneath the lane: the lane decides, the roadway is never read. -/
def branch_23Trace : Trace :=
  still [sUser (cm 560) Q.zero]
    [curbLane, Build.rect 7 .roadway (m (-50)) (m 0) (m 50) (m 7), entrance .driveway] []

/-- `purpose_standing_or_parking_halt` (violated): s comes to rest along the curb lane abreast of a private driveway entrance, its body 1 m from it; no other road user, police officer or device is in the scene. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same situation, but s keeps moving past the driveway entrance without halting. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sUser (m ((k : Int) - 1)) (mps 1)] base []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1b"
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
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .violated
  , witness "branch_14" branch_14Trace .violated
  , witness "branch_15" branch_15Trace .violated
  , witness "branch_16" branch_16Trace .notApplicable
  , witness "branch_17" branch_17Trace .notApplicable
  , witness "branch_18" branch_18Trace .notApplicable
  , witness "branch_19" branch_19Trace .violated
  , witness "branch_20" branch_20Trace .violated
  , witness "branch_21" branch_21Trace .violated
  , witness "branch_22" branch_22Trace .violated
  , witness "branch_23" branch_23Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1b
