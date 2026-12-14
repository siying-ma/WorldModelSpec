/-
  Witnesses for NRS_484B_450_1n.

  Geometry (the witness's own figures, none of them in the rule): a curb lane (region 20) runs east
  along x ∈ [-60, 10] m, y ∈ [0, 3.5] m, the curb at y = 0; a driveway entrance (region 10) lies on
  the curb side, x ∈ [0, 5] m, y ∈ [-2, 0] m. The subject s (track 1), a passenger car with half
  extents 2.25 × 0.9 × 0.75 m, heads east with its centre at y = 0.8 m, so its body reaches
  y = -0.1 m and overlaps the entrance where its x-span meets [0, 5]. Parked at x = 4.5 m its body is
  x ∈ [2.25, 6.75] m. Where an intersection is built (region 30) it lies at x ∈ [10, 24] m,
  y ∈ [0, 7] m, lane 20 entering it; a stop line (40) at x ∈ [8, 8.3] m or a crosswalk (41) at
  x ∈ [8, 10] m marks lane 20's entrance, 1.25 m ahead of s's front, and the intersection is 3.25 m
  ahead of it. The idle scene parks s at x = -40 m, about 38 m from the entrance.

  Every witness carries one small set member for `requiredBy halt`: a halt required where a signal
  showing circular_red governs a travel region the road user occupies.

  Instants: three scenes at 1 s (0.5 s for branch_4, where a car closes from behind at 4 m/s).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1n
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1n

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- An axis-aligned rectangle as a polygon. -/
def rectPoly (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

/-- The car's half extents. -/
def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- The subject: a passenger car heading east at x, y = 0.8 m. -/
def subj (classes : List RoadUserClass) (x : Q) (speed : Q) : RoadUser :=
  Build.user 1 classes (x, cm 80) Build.east speed carExtent

/-- A postal vehicle. -/
def postal (x : Q) : RoadUser :=
  { subj [.motorVehicle, .officialVehicle] x Q.zero with officialKind := some .postal }

/-- An entrance of a kind at the curb. -/
def entrance (k : EntranceKind) : Structure :=
  { Build.rect 10 .drivewayOrAlleyEntrance (m 0) (m (-2)) (m 5) (m 0) with entranceKind := some k }

/-- The curb lane, with its entrance record. -/
def curbLane (enters : Option RegionId := none) (entersNone : Bool := false) : Structure :=
  Build.lane 20 (rectPoly (m (-60)) (m 0) (m 10) (cm 350)) Build.east
    (enters := enters) (entersNone := entersNone)

/-- The westbound lane on the far side of the intersection. -/
def farLane : Structure :=
  Build.lane 21 (rectPoly (m 24) (cm 350) (m 60) (m 7)) Build.west (enters := some 30)

def intersection : Structure := Build.rect 30 .intersection (m 10) (m 0) (m 24) (m 7)

def stopLine : Structure :=
  { Build.rect 40 .stopLine (m 8) (m 0) (cm 830) (cm 350) with
      entranceOf := [20], entranceObserved := true, markedBy := some .pavement }

def crosswalk : Structure :=
  { Build.rect 41 .crosswalk (m 8) (m 0) (m 10) (m 7) with
      entranceOf := [20], entranceObserved := true, marked := some true }

/-- The far approach's marks: they mark lane 21 only. -/
def farStopLine : Structure :=
  { Build.rect 42 .stopLine (m 26) (cm 350) (cm 2630) (m 7) with
      entranceOf := [21], entranceObserved := true, markedBy := some .pavement }

def farCrosswalk : Structure :=
  { Build.rect 43 .crosswalk (m 24) (m 0) (cm 2550) (m 7) with
      entranceOf := [21], entranceObserved := true, marked := some true }

/-- A scene of three instants at 1 s with a static layout. -/
def still (users : Nat → List RoadUser) (structures : List Structure) (devices : List Device)
    (facts : List DeclaredFact := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (users k) structures devices (facts := facts)

/-- `forbid` (violated): s, a passenger car carrying no official_vehicle class, is at rest at the curb with its body overlapping the entrance region of a driveway (kind driveway); no other road user is in the scene and no officer or device governs its lane. -/
def forbidTrace : Trace :=
  still (fun _ => [subj [.motorVehicle] (cm 450) Q.zero]) [curbLane, entrance .driveway] []

/-- `permit` (compliant): s drives past the driveway entrance, its body overlapping the entrance region, at a speed above p.halt_speed_tolerance. -/
def permitTrace : Trace :=
  still (fun k => [subj [.motorVehicle] (cm (250 + 200 * (k : Int))) (Units.metresPerSecond 2)])
    [curbLane, entrance .driveway] []

/-- `idle` (not_applicable): s is at rest at the curb with every driveway or property entrance far beyond the literal distance from its body. -/
def idleTrace : Trace :=
  still (fun _ => [subj [.motorVehicle] (m (-40)) Q.zero]) [curbLane, entrance .driveway] []

/-- `blind` (unknown): s is at rest near a driveway entrance whose boundary is not recorded, so the distance from its body is unknown. -/
def blindTrace : Trace :=
  still (fun _ => [subj [.motorVehicle] (cm 450) Q.zero]) [curbLane, entrance .driveway] []

/-- `branch_1` (not_applicable): s carries ru.official_vehicle of kind postal and the source declares fact.on_official_business of s true; s is at rest overlapping a driveway entrance. -/
def branch_1Trace : Trace :=
  still (fun _ => [postal (cm 450)]) [curbLane, entrance .driveway] []
    (facts := [Build.fact "fact.on_official_business" [1] true])

/-- `branch_2` (violated): s carries ru.official_vehicle of kind postal, the source declares fact.on_official_business of s false (out of service), and s is at rest overlapping a driveway entrance, alone in the scene. -/
def branch_2Trace : Trace :=
  still (fun _ => [postal (cm 450)]) [curbLane, entrance .driveway] []
    (facts := [Build.fact "fact.on_official_business" [1] false])

/-- `branch_3` (compliant): s is at rest overlapping a property entrance directly behind a halted car in its path ahead, the surface gap within p.queue_standstill_gap. -/
def branch_3Trace : Trace :=
  still (fun _ =>
      [ subj [.motorVehicle] (cm 450) Q.zero
      , Build.user 2 [.motorVehicle] (m 11, cm 80) Build.east Q.zero carExtent ])
    [curbLane, entrance .property] []

/-- `branch_4` (compliant): s is at rest overlapping a driveway entrance while a car closes on it
    from behind at 4 m/s, its centre reaching s's within p.conflict_horizon. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ subj [.motorVehicle] (cm 450) Q.zero
      , Build.user 2 [.motorVehicle] (cm (-650 + 200 * (k : Int)), cm 80) Build.east
          (Units.metresPerSecond 4) carExtent ]
      [curbLane, entrance .driveway] []

/-- `branch_5` (compliant): s is at rest at a driveway on a lane entering an intersection whose stop
    sign governs the lane, within the tolerance of the stop line marking the lane's entrance. -/
def branch_5Trace : Trace :=
  still (fun _ => [subj [.motorVehicle] (cm 450) Q.zero])
    [curbLane (enters := some 30), entrance .driveway, intersection, stopLine]
    [Build.sign 50 .stopSign [20]]

/-- `branch_6` (compliant): as branch_5, a signal governing the intersection shows circular_red and
    a crosswalk marks the lane's entrance. -/
def branch_6Trace : Trace :=
  still (fun _ => [subj [.motorVehicle] (cm 450) Q.zero])
    [curbLane (enters := some 30), entrance .driveway, intersection, crosswalk]
    [Build.signal 51 [30] [.circularRed]]

/-- `branch_7` (compliant): a stop sign governs the intersection; the scene's stop line and
    crosswalk mark only the far approach, so s halts within the tolerance of the intersection. -/
def branch_7Trace : Trace :=
  still (fun _ => [subj [.motorVehicle] (cm 450) Q.zero])
    [curbLane (enters := some 30), farLane, entrance .driveway, intersection, farStopLine, farCrosswalk]
    [Build.sign 50 .stopSign [30]]

/-- `branch_8` (compliant): a signal governing the lane shows circular_yellow; s halts within the
    tolerance of the stop line marking the lane's entrance. -/
def branch_8Trace : Trace :=
  still (fun _ => [subj [.motorVehicle] (cm 450) Q.zero])
    [curbLane (enters := some 30), entrance .driveway, intersection, stopLine]
    [Build.signal 51 [20] [.circularYellow]]

/-- `branch_9` (compliant): a police officer directing stop governs s's lane; s is at rest at the
    driveway. -/
def branch_9Trace : Trace :=
  still (fun _ => [subj [.motorVehicle] (cm 450) Q.zero])
    [curbLane, entrance .driveway]
    [{ Build.device 60 .humanDirection [20] with
        humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_10` (compliant): a mid-block signal showing circular_red governs s's lane, which enters
    no intersection; the set member requires the halt. -/
def branch_10Trace : Trace :=
  still (fun _ => [subj [.motorVehicle] (cm 450) Q.zero])
    [curbLane (entersNone := true), entrance .driveway]
    [Build.signal 61 [20] [.circularRed]]

/-- `branch_11` (not_applicable): s is at rest overlapping an alley entrance, which the words leave
    out. -/
def branch_11Trace : Trace :=
  still (fun _ => [subj [.motorVehicle] (cm 450) Q.zero]) [curbLane, entrance .alley] []

/-- `branch_12` (compliant): s is at rest at the driveway on a roadway recorded as the directed
    approach segment entering the intersection, overlapping an auxiliary lane that enters no
    intersection; a stop sign governs the segment and a stop line marks its entrance within the
    tolerance. The far lane, which enters the intersection, is not occupied by s. -/
def branch_12Trace : Trace :=
  still (fun _ => [subj [.motorVehicle] (cm 450) Q.zero])
    [ { Build.rect 22 .roadway (m (-60)) (m 0) (m 10) (m 7) with
          lane := some { direction := some Build.east, entersIntersection := some 30 } }
    , Build.lane 24 (rectPoly (m (-20)) (m 0) (m 6) (cm 350)) Build.east (entersNone := true)
    , farLane, entrance .driveway, intersection
    , { Build.rect 44 .stopLine (m 8) (m 0) (cm 830) (m 7) with
          entranceOf := [22], entranceObserved := true, markedBy := some .pavement } ]
    [Build.sign 50 .stopSign [22]]

/-- `purpose_standing_or_parking_halt` (violated): The external situation of the forbid scenario, alone in the scene: s is at rest at the place the rule governs. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  still (fun _ => [subj [.motorVehicle] (cm 450) Q.zero]) [curbLane, entrance .driveway] []

/-- `purpose_standing_or_parking_move` (compliant): The same scene as purpose_standing_or_parking_halt, s moving through the place at a speed above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  still (fun k => [subj [.motorVehicle] (cm (250 + 200 * (k : Int))) (Units.metresPerSecond 2)])
    [curbLane, entrance .driveway] []

/-- The set member `requiredBy halt` ranges over: a halt required where a signal showing
    circular_red governs a travel region the road user occupies. -/
def memberHaltAtRed : Rule :=
  { id := "WITNESS_halt_at_red_signal"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "traffic_signal") "d"
        (.and (.atom "dev_traffic_signal_shows" [.var "d", .lit "circular_red"] [])
          (.existsRegion (.lit "travel_region") "r"
            (.and (.atom "dev_governs" [.var "d", .var "r"] [])
              (.atom "rel_occupies" [.var "s", .var "r"] []))))
    obligation := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance")
    cases :=
      [ { name := "halt_at_red"
          kind := .requires .halt
          shown := .cmp (.measure "kin_speed" [.var "s"]) .le (.param "p.halt_speed_tolerance") } ] }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1n"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberHaltAtRed] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .notApplicable
  , witness "branch_12" branch_12Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1n
