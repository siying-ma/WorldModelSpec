/-
  Witnesses for NRS_484B_450_1k.

  The carriageway: highway 10, x from -300 m to 300 m, y from 0 to 14 m. On it, from south to north:
  shoulder 11 (y 0–4, designated east), lane 12 (y 4–7.5, eastbound), lane 13 (y 7.5–11, westbound),
  shoulder 14 (y 11–14, designated west); every one lies on highway 10. Obstruction 20 (an excavation
  or a barrier) lies on the south shoulder, x −10…10, y 0.5…1.0, on highway 10. In the intersection
  witnesses the shoulders and lanes end at x = 12 m and intersection 30 (x 12…40) follows; lane 12
  enters it; stop line 31 (x 3…3.5) or crosswalk 32 (x 6…9) marks lane 12's entrance.

  The subject s (track 1) is a car, half-extent 2.25 × 0.95 × 0.75 m; at rest in lane 12 it stands at
  (0, 5.75): its body covers y 4.8…6.7, 3.8 m from the excavation (more than the free passage width,
  so in the lane witnesses only the lane leaf of s10 decides), and x −2.25…2.25 (abreast of it).
  On the south shoulder it stands at (0, 2.5), 0.55 m from the excavation; on the north shoulder at
  (0, 12.5), more than 10 m from it.

  Every witness names the one rule its `requiredBy` ranges over (`ttcHaltMember`): a small rule
  requiring a halt of a road user in a lane a temporary traffic control device governs.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1k
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1k

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The rule-set member of every witness: a halt is required of a road user in a lane that a
    temporary traffic control device governs. -/
def ttcHaltMember : Rule :=
  { id := "witness_ttc_halt"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "temporary_traffic_control") "d"
        (.existsRegion (.lit "lane") "l"
          (.and (.atom "rel_occupies" [.var "s", .var "l"] []) (.atom "dev_governs" [.var "d", .var "l"] [])))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "halt", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

/-! ## Geometry -/

def hwy : Structure := Build.rect 10 .highway (m (-300)) (m 0) (m 300) (m 14)

def shoulderS (x1 : Q) : Structure :=
  { Build.rect 11 .shoulder (m (-300)) (m 0) x1 (m 4) with
      lane := some { direction := some Build.east }, ways := some [10] }

def laneE (x1 : Q) (enters : Option RegionId) : Structure :=
  { Build.lane 12 [(m (-300), m 4), (x1, m 4), (x1, cm 750), (m (-300), cm 750)] Build.east
      (enters := enters) with ways := some [10] }

def laneW (x1 : Q) : Structure :=
  { Build.lane 13 [(m (-300), cm 750), (x1, cm 750), (x1, m 11), (m (-300), m 11)] Build.west with
      ways := some [10] }

def shoulderN (x1 : Q) : Structure :=
  { Build.rect 14 .shoulder (m (-300)) (m 11) x1 (m 14) with
      lane := some { direction := some Build.west }, ways := some [10] }

def obstruction (k : ObstructionKind) : Structure :=
  { Build.rect 20 .obstruction (m (-10)) (cm 50) (m 10) (m 1) with
      obstructionKind := some k, ways := some [10] }

/-- The open road with an obstruction of kind `k` on the south shoulder. -/
def road (k : ObstructionKind) : List Structure :=
  [hwy, shoulderS (m 300), laneE (m 300) none, laneW (m 300), shoulderN (m 300), obstruction k]

def intersection : Structure :=
  { Build.rect 30 .intersection (m 12) (m 0) (m 40) (m 14) with ways := some [10] }

def stopLine : Structure :=
  { Build.rect 31 .stopLine (cm 300) (m 4) (cm 350) (cm 750) with
      entranceOf := [12], entranceObserved := true, ways := some [10], markedBy := some .pavement }

def crosswalk : Structure :=
  { Build.rect 32 .crosswalk (m 6) (m 0) (m 9) (m 14) with
      entranceOf := [12], entranceObserved := true, ways := some [10], marked := some true }

/-- The road ending at an intersection at x = 12 m that lane 12 enters, with extra marks. -/
def junctionRoad (marks : List Structure) : List Structure :=
  [hwy, shoulderS (m 12), laneE (m 12) (some 30), laneW (m 12), shoulderN (m 12),
   obstruction .excavation, intersection] ++ marks

/-- The subject car at `(x, y)`. -/
def car (track : TrackId) (x y : Q) (h : Vec) (v : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, y) h v (cm 225, cm 95, cm 75)

/-- s at rest in lane 12 at x. -/
def sAt (x : Q) : RoadUser := car 1 x (cm 575) Build.east (m 0)

/-- A scene at time t with s and the given others, structures and devices. -/
def sc (t : Timestamp) (us : List RoadUser) (ss : List Structure) (ds : List Device) : Scene :=
  Build.scene t (some 1) us ss ds

/-- A three-instant trace (1 s apart) of one unchanging scene. -/
def still (us : List RoadUser) (ss : List Structure) (ds : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sc t us ss ds

/-! ## Planned witnesses -/

/-- `forbid` (violated): s, a car, is at rest in a lane of a highway abreast of an excavation on that highway's shoulder; no other road user, officer or device: the halt in the lane beside the excavation violates the duty, which binds s alone. -/
def forbidTrace : Trace := still [sAt (m 0)] (road .excavation) []

/-- `permit` (compliant): s drives past the excavation in the lane at 6 m/s: it is not at rest. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [car 1 (m (-6 + 6 * (k : Int))) (cm 575) Build.east (Units.metresPerSecond 6)] (road .excavation) []

/-- `idle` (not_applicable): s is at rest in a lane 150 m short of the excavation: the gap along the lane between s's body and the excavation is not zero. -/
def idleTrace : Trace := still [sAt (m (-150))] (road .excavation) []

/-- `blind` (unknown): s is at rest in a lane near an obstruction whose outline the source does not record: whether s is abreast of it is unknown. -/
def blindTrace : Trace := still [sAt (m 0)] (road .excavation) []

/-- `purpose_standing_or_parking_halt` (violated): s, a car, comes to rest in the lane abreast of a barrier lying on the highway's shoulder, nothing else in the scene: it remains at rest in the lane beside the obstruction, which the rule forbids. -/
def purpose_standing_or_parking_haltTrace : Trace := still [sAt (m 0)] (road .barrier) []

/-- `purpose_standing_or_parking_move` (compliant): in the same lane abreast of the same barrier, s creeps past at 1 m/s, above p.halt_speed_tolerance: it does not remain at rest there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [car 1 (m (-1 + (k : Int))) (cm 575) Build.east (Units.metresPerSecond 1)] (road .barrier) []

/-- `branch_1` (not_applicable): s is at rest on the far shoulder opposite an excavation, occupying no lane, the ground distance between its body and the excavation larger than p.free_passage_width: the halt leaves the passage free and would not obstruct traffic. -/
def branch_1Trace : Trace :=
  still [car 1 (m 0) (cm 1250) Build.west (m 0)] (road .excavation) []

/-- `branch_2` (compliant): s is at rest in the lane beside the excavation with a halted truck directly in its path ahead within p.queue_standstill_gap: the halt is necessary to avoid conflict. -/
def branch_2Trace : Trace :=
  still [sAt (m 0), Build.user 2 [.truck] (cm 1125, cm 575) Build.east (m 0) (m 6, cm 125, m 2)]
    (road .excavation) []

/-! ## Further branches (the rule's tests) -/

/-- `branch_3` (violated): s halts on the near shoulder, occupying no lane, 0.55 m from the excavation: less than the free passage width is left. -/
def branch_3Trace : Trace :=
  still [car 1 (m 0) (cm 250) Build.east (m 0)] (road .excavation) []

/-- `branch_4` (compliant): s at rest in the lane beside the excavation while a car closes on it from behind at 5 m/s, its centre reaching s's within the conflict horizon: the halt avoids conflict. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    sc t [sAt (m 0), car 2 (cm (-1400 + 250 * (k : Int))) (cm 575) Build.east (Units.metresPerSecond 5)]
      (road .excavation) []

/-- `branch_5` (compliant): a temporary traffic control device governing s's lane requires it to halt there (the witness's rule-set member): the halt complies with law. -/
def branch_5Trace : Trace :=
  still [sAt (m 0)] (road .excavation) [Build.device 41 .temporaryTrafficControl [12]]

/-- `branch_6` (compliant): a police officer directing stop governs s's lane. -/
def branch_6Trace : Trace :=
  still [sAt (m 0)] (road .excavation)
    [{ Build.device 42 .humanDirection [12] with humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_7` (compliant): a stop sign governs s's lane, which enters an intersection; s halts 0.75 m before the stop line marking that lane's entrance. -/
def branch_7Trace : Trace :=
  still [sAt (m 0)] (junctionRoad [stopLine]) [Build.sign 43 .stopSign [12]]

/-- `branch_8` (compliant): a signal head showing circular red governs s's lane; s halts 3.75 m before the crosswalk marking that lane's entrance. -/
def branch_8Trace : Trace :=
  still [sAt (m 0)] (junctionRoad [crosswalk]) [Build.signal 44 [12] [.circularRed]]

/-- `branch_9` (compliant): a signal head flashing red governs s's lane; with no line or crosswalk, s halts 0.75 m before the intersection. -/
def branch_9Trace : Trace :=
  still [sAt (m 9)] (junctionRoad []) [Build.signal 44 [12] [.flashingRed]]

/-- `branch_10` (compliant): a railway signal with lights flashing governs s's lane. -/
def branch_10Trace : Trace :=
  still [sAt (m 0)] (road .excavation)
    [{ Build.device 45 .railwaySignalOrGate [12] with railLights := some .flashing, gate := some .up }]

/-- `branch_11` (compliant): a railway gate down (lights dark) governs s's lane. -/
def branch_11Trace : Trace :=
  still [sAt (m 0)] (road .excavation)
    [{ Build.device 45 .railwaySignalOrGate [12] with railLights := some .dark, gate := some .down }]

/-- `branch_12` (violated): a stop sign governs s's lane, but s halts with its front inside the intersection: it is not at the device's marked place. -/
def branch_12Trace : Trace :=
  still [sAt (m 11)] (junctionRoad []) [Build.sign 43 .stopSign [12]]

/-- `branch_13` (not_applicable): the same halt as `forbid`, but the scene judges another road user (track 2, a car far behind): s is not the subject. -/
def branch_13Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 2) [sAt (m 0), car 2 (m (-200)) (cm 575) Build.east (m 0)] (road .excavation) []

/-- The south shoulder recorded as a directed approach segment entering intersection 30, with its
    own stop line 33 (x 3…3.5) marking its entrance. -/
def shoulderApproach : List Structure :=
  [hwy, { shoulderS (m 12) with lane := some { direction := some Build.east, entersIntersection := some 30 } },
   laneE (m 12) (some 30), laneW (m 12), shoulderN (m 12), obstruction .excavation, intersection,
   { Build.rect 33 .stopLine (cm 300) (m 0) (cm 350) (m 4) with
       entranceOf := [11], entranceObserved := true, ways := some [10], markedBy := some .pavement }]

/-- `branch_14` (compliant): s, occupying no lane, halts on the shoulder (an approach segment into the intersection) 0.75 m before the stop line marking the shoulder's entrance, under a stop sign governing the shoulder. -/
def branch_14Trace : Trace :=
  still [car 1 (m 0) (cm 250) Build.east (m 0)] shoulderApproach [Build.sign 46 .stopSign [11]]

/-- Highway 10 with an excavation 21 on its north shoulder (x −10…10, y 11.2…11.5), and beside it,
    north of y = 14, a frontage road: highway 15 (y 14…28) with its eastbound lane 16 (y 14…17.5). -/
def frontage : List Structure :=
  [hwy, shoulderS (m 300), laneE (m 300) none, laneW (m 300), shoulderN (m 300),
   { Build.rect 21 .obstruction (m (-10)) (cm 1120) (m 10) (cm 1150) with
       obstructionKind := some .excavation, ways := some [10] },
   Build.rect 15 .highway (m (-300)) (m 14) (m 300) (m 28),
   { Build.lane 16 [(m (-300), m 14), (m 300, m 14), (m 300, cm 1750), (m (-300), cm 1750)] Build.east with
       ways := some [15] }]

/-- `branch_15` (violated): s halts on highway 10's north shoulder, its left side over the edge of
    the frontage road's lane (a lane lying on another highway), 1.05 m from an excavation on that
    shoulder: it occupies no lane of highway 10, is abreast of the excavation along the shoulder and
    leaves less than the free passage width. -/
def branch_15Trace : Trace :=
  still [car 1 (m 0) (cm 1350) Build.east (m 0)] frontage []

/-- The junction road with lane 12 recorded as entering no intersection, the south shoulder an
    approach segment entering intersection 30, and stop line 33 marking the shoulder's entrance. -/
def shoulderApproachNoLane : List Structure :=
  [hwy, { shoulderS (m 12) with lane := some { direction := some Build.east, entersIntersection := some 30 } },
   Build.lane 12 [(m (-300), m 4), (m 12, m 4), (m 12, cm 750), (m (-300), cm 750)] Build.east
     (entersNone := true) |> fun l => { l with ways := some [10] },
   laneW (m 12), shoulderN (m 12), obstruction .excavation, intersection,
   { Build.rect 33 .stopLine (cm 300) (m 0) (cm 350) (m 4) with
       entranceOf := [11], entranceObserved := true, ways := some [10], markedBy := some .pavement }]

/-- `branch_16` (compliant): s halts straddling lane 12, which enters no intersection, and the south
    shoulder, an approach into the intersection, 0.75 m before the stop line marking the shoulder's
    entrance under a stop sign governing the shoulder: no lane s occupies enters the intersection,
    so the shoulder is its approach carrier. -/
def branch_16Trace : Trace :=
  still [car 1 (m 0) (m 4) Build.east (m 0)] shoulderApproachNoLane [Build.sign 46 .stopSign [11]]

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
    setMembers := [ttcHaltMember] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .notApplicable
  , witness "branch_14" branch_14Trace .compliant
  , witness "branch_15" branch_15Trace .violated
  , witness "branch_16" branch_16Trace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1k
