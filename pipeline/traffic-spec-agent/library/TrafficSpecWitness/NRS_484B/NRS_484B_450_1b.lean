/-
  Witnesses for NRS_484B_450_1b.

  Geometry (the witness's own figures, none of them in the rule). +x east, +y north.
  - Curb lane 10: x −50…50, y 0…4, direction east; the curb is its south edge (y = 0). Lane 11 lies
    north of it (y 4…8), same direction.
  - Driveway entrance 20: x 0…6, y −3…0, just south of the curb, kind driveway (alley in branch_1).
  - s (track 1): a passenger car, half-extents 2.5 × 1 × 0.75 m, centred on y = 2, heading east.
    At x = 3 its body covers x 0.5…5.5, y 1…3: abreast of the entrance (gap along zero) and 1 m from
    it (curbside reach 4 m).
  - Intersection scenes: curb lane 10 runs x −50…20 and enters intersection 30 (x 20…40); stop line
    40 (x 18…19) or crosswalk 41 (x 17…20) records lane 10 as the carrier it marks; the entrance
    lies at x 10…16 with s at x = 13 (front at 15.5: 2.5 m from the stop line, 4.5 m from the
    intersection; stop-point tolerance 5 m), or at x 0…6 with s at x = 3 (12.5 m from the line).
  - Other road user (track 2): a passenger car of the same size.
  Three instants one second apart; the rule reads no window.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def ext : Q × Q × Q := (cm 250, m 1, cm 75)

/-- s, a passenger car on y = 2 heading east at centre x and the given speed. -/
def car (x : Int) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, m 2) Build.east speed ext

/-- Another passenger car (track 2) at (x, y) heading east. -/
def other (x y : Int) (speed : Q) : RoadUser :=
  Build.user 2 [.motorVehicle] (m x, m y) Build.east speed ext

def curbLane : Structure :=
  Build.lane 10 [(m (-50), m 0), (m 50, m 0), (m 50, m 4), (m (-50), m 4)] Build.east

def secondLane : Structure :=
  Build.lane 11 [(m (-50), m 4), (m 50, m 4), (m 50, m 8), (m (-50), m 8)] Build.east

def entrance (kind : EntranceKind) (x0 x1 : Int) : Structure :=
  { Build.rect 20 .drivewayOrAlleyEntrance (m x0) (m (-3)) (m x1) (m 0) with
      entranceKind := some kind, privateWay := some true }

def driveway : Structure := entrance .driveway 0 6

/-- The plain curbside scene: s at x, the curb lane, the driveway entrance. -/
def curbScene (t : Timestamp) (x : Int) (speed : Q) : Scene :=
  Build.scene t (some 1) [car x speed] [curbLane, driveway] []

-- Intersection geometry (h8).
def approachLane : Structure :=
  Build.lane 10 [(m (-50), m 0), (m 20, m 0), (m 20, m 4), (m (-50), m 4)] Build.east (enters := some 30)
def junction : Structure := Build.rect 30 .intersection (m 20) (m (-10)) (m 40) (m 14)
def stopLine : Structure :=
  { Build.rect 40 .stopLine (m 18) (m 0) (m 19) (m 4) with
      entranceOf := [10], entranceObserved := true, markedBy := some .pavement }
def crosswalk : Structure :=
  { Build.rect 41 .crosswalk (m 17) (m 0) (m 20) (m 4) with entranceOf := [10], entranceObserved := true }
def stopSign : Device := Build.sign 50 .stopSign [10]
def signalShowing (i : SignalIndication) : Device := Build.signal 51 [10] [i]

/-- s at rest at x before an intersection, the entrance at x0…x1, with the marks and devices given. -/
def junctionTrace (x x0 x1 : Int) (marks : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car x Q.zero] ([approachLane, junction, entrance .driveway x0 x1] ++ marks) devices

def person (role : HumanRole) (ind : HumanIndication) (governs : List RegionId) : Device :=
  { Build.device 52 .humanDirection governs with humanRole := some role, humanIndication := some ind }

/-- s at rest abreast of the driveway, with lanes 10 and 11 and one person directing traffic. -/
def directedTrace (d : Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car 3 Q.zero] [curbLane, secondLane, driveway] [d]

/-- The library a `requiredBy` ranges over here: a halt a flagger's stop direction requires. -/
def memberFlaggerStop : Rule :=
  { id := "witness_member_flagger_stop"
    laws := []
    binders := [{ name := "s", cls := .tt }]
    applicability :=
      .existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_human_direction_role" [.var "d", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "dev_governs" [.var "d", .var "r"] []) (.atom "rel_occupies" [.var "s", .var "r"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases := [{ name := "flagger_stop", kind := .requires .halt,
                shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] }] }

/-- `forbid` (violated): s, a passenger car, is at rest in the curb lane abreast of a driveway entrance, its body within the curbside reach of it; no other road user and no directing device is in the scene. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => curbScene t 3 Q.zero

/-- `permit` (compliant): s drives past the driveway entrance in the curb lane without halting. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => curbScene t (-7 + 10 * (k : Int)) (Units.metresPerSecond 10)

/-- `idle` (not_applicable): s is at rest in the curb lane where no driveway entrance lies abreast of it. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => curbScene t 30 Q.zero

/-- `blind` (unknown): s is at rest in the curb lane near a driveway entrance whose boundary is not recorded. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => curbScene t 3 Q.zero

/-- `branch_1` (not_applicable): s is at rest abreast of an alley entrance (kind alley), not a driveway. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car 3 Q.zero] [curbLane, entrance .alley 0 6] []

/-- `purpose_standing_or_parking_halt` (violated): The forbid scene: s at rest abreast of the driveway entrance within the curbside reach, no exception holding. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same situation with s moving past the driveway entrance. -/
def purpose_standing_or_parking_moveTrace : Trace := permitTrace

/-- `branch_2` (not_applicable): s halted abreast of the driveway behind a car at rest 2 m ahead of it in the lane (h5, in path ahead within the standstill gap). -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car 3 Q.zero, other 10 2 Q.zero] [curbLane, driveway] []

/-- `branch_3` (violated): the car ahead stands 12 m in front of s, beyond the standstill gap. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car 3 Q.zero, other 20 2 Q.zero] [curbLane, driveway] []

/-- `branch_4` (not_applicable): a car closes on s from behind in the same lane at 8 m/s and would reach it within the conflict horizon (h5, approach). -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car 3 Q.zero, other (-20 + 8 * (k : Int)) 2 (Units.metresPerSecond 8)]
      [curbLane, secondLane, driveway] []

/-- `branch_5` (violated): the car passes s in the next lane, its centre line 4 m from s's: the approach stays above the conflict clearance. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car 3 Q.zero, other (-20 + 8 * (k : Int)) 6 (Units.metresPerSecond 8)]
      [curbLane, secondLane, driveway] []

/-- `branch_6` (not_applicable): a flagger directs s's lane to stop: a halt the library requires (h6). -/
def branch_6Trace : Trace := directedTrace (person .flagger .stop [10])

/-- `branch_7` (not_applicable): a police officer directs s's lane to stop (h7). -/
def branch_7Trace : Trace := directedTrace (person .policeOfficer .stop [10])

/-- `branch_8` (violated): the police officer's stop direction governs the next lane only. -/
def branch_8Trace : Trace := directedTrace (person .policeOfficer .stop [11])

/-- `branch_9` (not_applicable): a stop sign governs s's approach lane; s halts 2.5 m short of the stop line marking it (h8). -/
def branch_9Trace : Trace := junctionTrace 13 10 16 [stopLine] [stopSign]

/-- `branch_10` (not_applicable): a signal head showing circular red governs the lane; s halts at the stop line. -/
def branch_10Trace : Trace := junctionTrace 13 10 16 [stopLine] [signalShowing .circularRed]

/-- `branch_11` (violated): the head shows circular green; s halts at the stop line abreast of the driveway. -/
def branch_11Trace : Trace := junctionTrace 13 10 16 [stopLine] [signalShowing .circularGreen]

/-- `branch_12` (not_applicable): a stop sign; the crosswalk marks the lane's entrance and s halts 1.5 m short of it. -/
def branch_12Trace : Trace := junctionTrace 13 10 16 [crosswalk] [stopSign]

/-- `branch_13` (not_applicable): a stop sign; no line or crosswalk is recorded and s halts 4.5 m short of the intersection. -/
def branch_13Trace : Trace := junctionTrace 13 10 16 [] [stopSign]

/-- `branch_14` (violated): a stop sign and its stop line, but s halts 12.5 m short of the line, abreast of the driveway. -/
def branch_14Trace : Trace := junctionTrace 3 0 6 [stopLine] [stopSign]

/-- `branch_15` (violated): s at rest abreast of the driveway on a one-way roadway carrying the direction, in its curbside part where no lane is written (lane 11 lies beside s, not under it). -/
def branch_15Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car 3 Q.zero]
      [{ Build.rect 12 .oneWayRoadway (m (-50)) (m 0) (m 50) (m 8) with
           lane := some { direction := some Build.east } }, secondLane, driveway] []

/-- A one-way roadway x −50…20, y 0…8, recorded as a directed approach segment into intersection 30. -/
def approachRoadway : Structure :=
  { Build.rect 12 .oneWayRoadway (m (-50)) (m 0) (m 20) (m 8) with
      lane := some { direction := some Build.east, entersIntersection := some 30 } }

/-- `branch_16` (violated): s halts in curb lane 10, which enters the intersection, over the approach roadway beneath it; the stop sign governs only the roadway: the roadway beneath an occupied entering lane is no approach carrier. -/
def branch_16Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car 13 Q.zero]
      [approachLane, approachRoadway, junction, entrance .driveway 10 16,
       { stopLine with entranceOf := [10, 12] }] [Build.sign 50 .stopSign [12]]

/-- `branch_17` (not_applicable): s halts on the approach roadway's curbside part, in no lane (entering lane 11 lies beside it); the stop sign governs the roadway and the stop line marks it, 2.5 m ahead of s. -/
def branch_17Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car 13 Q.zero]
      [Build.lane 11 [(m (-50), m 4), (m 20, m 4), (m 20, m 8), (m (-50), m 8)] Build.east (enters := some 30),
       approachRoadway, junction, entrance .driveway 10 16,
       { Build.rect 40 .stopLine (m 18) (m 0) (m 19) (m 8) with
           entranceOf := [11, 12], entranceObserved := true, markedBy := some .pavement }]
      [Build.sign 50 .stopSign [12]]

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
    setMembers := [memberFlaggerStop] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .notApplicable
  , witness "branch_13" branch_13Trace .notApplicable
  , witness "branch_14" branch_14Trace .violated
  , witness "branch_15" branch_15Trace .violated
  , witness "branch_16" branch_16Trace .violated
  , witness "branch_17" branch_17Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_450_1b
