/-
  Witnesses for NRS_484B_450_1h.

  Geometry (metres, +x east, +y north; every vehicle heads east):
  - base street: south road edge 10 (y −1…0), curb lane 11 (y 0…4), safety zone 12 (x −10…10,
    y 4…6), lane 13 (y 6…10), lane 14 (y 10…14), north road edge 15 (y 14…15); all from x −100 to
    100, lanes directed east and recorded as entering no intersection.
  - intersection street: the same, cut at x = 20, the curb lane 11 entering intersection 20
    (x 20…40), stop line 21 (x 19.5…20, y 0…4) marking lane 11's entrance.
  - wide street: south road edge 10, lanes 11, 13, 14 (y 0…4, 4…8, 8…12), safety zone 12
    (x −10…10, y 12…14), north road edge 15 (y 26…27).
  s (track 1) is a car 5 m long, 2 m wide, doors closed. Abreast of the zone in the curb lane it
  sits at (0, 2): zone offset +2, curb offset −2, gap along 0. Beyond the zone's end at (14, 2): gap
  along 1.5, distance to the curb 1 (1.5² + 1² ≪ 9.144²). At (30, 2): gap along 17.5, beyond 30 ft.
  Three instants 1 s apart unless stated. A member rule (a flagger's stop direction requires a
  halt) is the library `requiredBy` ranges over in every witness.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1h
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1h

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

/-- The subject: a car at `pos` heading east at `speed`, doors closed. -/
def car (track : TrackId) (pos : Vec) (speed : Q) : RoadUser :=
  Build.withSignals (Build.user track [.motorVehicle] pos Build.east speed (cm 250, m 1, cm 75))
    (fun g => { g with doorsOpen := some [] })

def sAt (pos : Vec) : RoadUser := car 1 pos Q.zero

-- base street
def edgeS : Structure := Build.rect 10 .roadEdge (m (-100)) (m (-1)) (m 100) (m 0)
def lane1 : Structure := Build.lane 11 (box (m (-100)) (m 0) (m 100) (m 4)) Build.east (entersNone := true)
def zone : Structure := Build.rect 12 .safetyZone (m (-10)) (m 4) (m 10) (m 6)
def lane2 : Structure := Build.lane 13 (box (m (-100)) (m 6) (m 100) (m 10)) Build.east (entersNone := true)
def lane3 : Structure := Build.lane 14 (box (m (-100)) (m 10) (m 100) (m 14)) Build.east (entersNone := true)
def edgeN : Structure := Build.rect 15 .roadEdge (m (-100)) (m 14) (m 100) (m 15)
def baseStreet : List Structure := [edgeS, lane1, zone, lane2, lane3, edgeN]
def noZoneStreet : List Structure := [edgeS, lane1, lane2, lane3, edgeN]

-- intersection street
def edgeSi : Structure := Build.rect 10 .roadEdge (m (-100)) (m (-1)) (m 20) (m 0)
def lane1i : Structure := Build.lane 11 (box (m (-100)) (m 0) (m 20) (m 4)) Build.east (enters := some 20)
def lane2i : Structure := Build.lane 13 (box (m (-100)) (m 6) (m 20) (m 10)) Build.east
def lane3i : Structure := Build.lane 14 (box (m (-100)) (m 10) (m 20) (m 14)) Build.east
def edgeNi : Structure := Build.rect 15 .roadEdge (m (-100)) (m 14) (m 20) (m 15)
def inter : Structure := Build.rect 20 .intersection (m 20) (m (-1)) (m 40) (m 15)
def stopLine : Structure :=
  { Build.rect 21 .stopLine (cm 1950) (m 0) (m 20) (m 4) with
      entranceOf := [11], entranceObserved := true, markedBy := some .pavement }
def interStreet : List Structure := [edgeSi, lane1i, zone, lane2i, lane3i, edgeNi, inter, stopLine]

-- wide street: three lanes between the curb and the zone
def wlane1 : Structure := Build.lane 11 (box (m (-100)) (m 0) (m 100) (m 4)) Build.east (entersNone := true)
def wlane2 : Structure := Build.lane 13 (box (m (-100)) (m 4) (m 100) (m 8)) Build.east (entersNone := true)
def wlane3 : Structure := Build.lane 14 (box (m (-100)) (m 8) (m 100) (m 12)) Build.east (entersNone := true)
def wzone : Structure := Build.rect 12 .safetyZone (m (-10)) (m 12) (m 10) (m 14)
def wedgeN : Structure := Build.rect 15 .roadEdge (m (-100)) (m 26) (m 100) (m 27)
def wideStreet : List Structure := [edgeS, wlane1, wlane2, wlane3, wzone, wedgeN]

-- devices
def human (id : DeviceId) (role : HumanRole) (ind : HumanIndication) : Device :=
  { Build.device id .humanDirection [11] with humanRole := some role, humanIndication := some ind }
def railway (lights : RailLights) (gate : GateState) : Device :=
  { Build.device 31 .railwaySignalOrGate [11] with railLights := some lights, gate := some gate }

/-- A static scene: every user at rest, three instants 1 s apart. -/
def still (users : List RoadUser) (structs : List Structure) (devs : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) users structs devs

/-- s moving east at 4 m/s from x = −4 along the curb lane, abreast of the zone throughout. -/
def movingPast : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car 1 (m (-4 + 4 * (k : Int)), m 2) (Units.metresPerSecond 4)] baseStreet []

/-- `forbid` (violated): A vehicle s at rest in the curb lane, abreast of a safety zone on its left with the curb on its right; no other road user, police direction or halting device is in the scene. -/
def forbidTrace : Trace := still [sAt (m 0, m 2)] baseStreet []

/-- `permit` (compliant): The same place, s driving past the zone faster than p.halt_speed_tolerance. -/
def permitTrace : Trace := movingPast

/-- `idle` (not_applicable): s at rest at the curb of a street with no safety zone. -/
def idleTrace : Trace := still [sAt (m 0, m 2)] noZoneStreet []

/-- `blind` (unknown): s at rest in the curb lane beside a safety zone whose boundary is not recorded, so its offset and gap from s are unknown. -/
def blindTrace : Trace := still [sAt (m 0, m 2)] baseStreet []

/-- `purpose_standing_or_parking_halt` (violated): The forbid scene: s at rest between the zone and the curb, alone. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same scene with s moving faster than p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace := movingPast

/-- `branch_1` (compliant): s at rest between the zone and the curb, held behind a vehicle halted in its path ahead with the gap between their bodies within p.queue_standstill_gap. -/
def branch_1Trace : Trace := still [sAt (m 0, m 2), car 2 (m 8, m 2) Q.zero] baseStreet []

/-- `branch_2` (compliant): s at rest between the zone and the curb, a police officer's direction with indication stop governing the lane s occupies. -/
def branch_2Trace : Trace := still [sAt (m 0, m 2)] baseStreet [human 32 .policeOfficer .stop]

/-- `branch_3` (violated): s at rest at the curb beyond the end of the zone, its gap to the zone along the lane and its distance to the curb together within the literal of span p2; alone. -/
def branch_3Trace : Trace := still [sAt (m 14, m 2)] baseStreet []

/-- `branch_4` (not_applicable): s at rest in the lane on the far side of the zone from its curb, the zone between s and its adjacent curb. -/
def branch_4Trace : Trace := still [sAt (m 0, m 8)] baseStreet []

/-- `branch_5` (compliant): s at rest abreast of the zone, a car closing on it from behind in the
    curb lane at 6 m/s (12, 9, 6 m behind, 0.5 s apart). -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [sAt (m 0, m 2), car 2 (m (-12 + 3 * (k : Int)), m 2) (Units.metresPerSecond 6)] baseStreet []

/-- `branch_6` (violated): s at rest abreast of the zone, a car halted in its path 7 m ahead. -/
def branch_6Trace : Trace := still [sAt (m 0, m 2), car 2 (m 12, m 2) Q.zero] baseStreet []

/-- `branch_7` (violated): s at rest abreast of the zone, a car halted ahead in the next lane over
    the zone, about 3.2 m from s's body but not in its path. -/
def branch_7Trace : Trace := still [sAt (m 0, m 2), car 2 (m 6, m 7) Q.zero] baseStreet []

/-- `branch_8` (compliant): s at rest abreast of the zone, a flagger directing stop on its lane:
    the member rule requires s to halt. -/
def branch_8Trace : Trace := still [sAt (m 0, m 2)] baseStreet [human 33 .flagger .stop]

/-- `branch_9` (compliant): s at rest 3 m short of the stop line of its lane, beyond the zone's
    end, a stop sign governing the lane. -/
def branch_9Trace : Trace := still [sAt (m 14, m 2)] interStreet [Build.sign 30 .stopSign [11]]

/-- `branch_10` (compliant): as branch_9, a signal head showing circular red. -/
def branch_10Trace : Trace := still [sAt (m 14, m 2)] interStreet [Build.signal 34 [11] [.circularRed]]

/-- `branch_11` (violated): as branch_9, a signal head showing circular green. -/
def branch_11Trace : Trace := still [sAt (m 14, m 2)] interStreet [Build.signal 34 [11] [.circularGreen]]

/-- `branch_12` (violated): a stop sign governing the lane, s at rest abreast of the zone 15 m short
    of the stop line. -/
def branch_12Trace : Trace := still [sAt (m 2, m 2)] interStreet [Build.sign 30 .stopSign [11]]

/-- `branch_13` (compliant): s at rest abreast of the zone, a railway signal flashing governing its lane. -/
def branch_13Trace : Trace := still [sAt (m 0, m 2)] baseStreet [railway .flashing .up]

/-- `branch_14` (compliant): as branch_13, the lights dark and the gate down. -/
def branch_14Trace : Trace := still [sAt (m 0, m 2)] baseStreet [railway .dark .down]

/-- `branch_15` (violated): as branch_13, the lights dark and the gate up. -/
def branch_15Trace : Trace := still [sAt (m 0, m 2)] baseStreet [railway .dark .up]

/-- `branch_16` (violated): s at rest abreast of the zone, a police officer directing proceed. -/
def branch_16Trace : Trace := still [sAt (m 0, m 2)] baseStreet [human 32 .policeOfficer .proceed]

/-- `branch_17` (violated): s at rest abreast of the zone, a school crossing guard directing stop. -/
def branch_17Trace : Trace := still [sAt (m 0, m 2)] baseStreet [human 32 .schoolCrossingGuard .stop]

/-- `branch_18` (violated): wide street, s at rest abreast of the zone in the third lane from the
    curb, 9.5 m from it (beyond 30 ft): between the zone and its curb. -/
def branch_18Trace : Trace := still [sAt (m 0, cm 1050)] wideStreet []

/-- `branch_19` (not_applicable): s at rest at the curb 17.5 m beyond the zone's end. -/
def branch_19Trace : Trace := still [sAt (m 30, m 2)] baseStreet []

/-- `branch_20` (not_applicable): s at rest as in branch_3, beyond the zone's end, with a short
    road-edge stub 16 (x 40…41, y 0.5…1) ahead on its curb side: laterally nearer s (offset −1)
    than the curb (−2), so the stub is the edge nearest s on that side, and it lies far beyond 30 ft
    of s. -/
def stub : Structure := Build.rect 16 .roadEdge (m 40) (cm 50) (m 41) (m 1)
def branch_20Trace : Trace := still [sAt (m 14, m 2)] (baseStreet ++ [stub]) []

/-- `branch_21` (violated): the forbid scene with a short road-edge stub 17 (x 40…41, y 3…3.5)
    far ahead on the zone's side, laterally nearer s (offset +1) than the zone (+2): it lies on the
    zone's side but not beyond the zone, so the curb stays the zone's adjacent curb. -/
def zoneSideStub : Structure := Build.rect 17 .roadEdge (m 40) (m 3) (m 41) (cm 350)
def branch_21Trace : Trace := still [sAt (m 0, m 2)] (baseStreet ++ [zoneSideStub]) []

/-- The library `requiredBy` ranges over in these witnesses: a flagger's stop direction governing a
    travel region the road user occupies requires it to halt. -/
def memberFlaggerHalt : Rule :=
  let atRest : Formula := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
  { id := "member_flagger_halt"
    laws := ["member-flagger-halt"]
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "d"
        (.existsRegion (.lit "travel_region") "c"
          (.and (.and (.atom "rel_occupies" [.var "s", .var "c"] [])
                      (.atom "dev_governs" [.var "d", .var "c"] []))
                (.and (.atom "dev_human_direction_role" [.var "d", .lit "flagger"] [])
                      (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] []))))
    obligation := atRest
    cases := [ { name := "halt", kind := .requires .halt, shown := atRest } ] }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1h"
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
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .compliant
  , witness "branch_14" branch_14Trace .compliant
  , witness "branch_15" branch_15Trace .violated
  , witness "branch_16" branch_16Trace .violated
  , witness "branch_17" branch_17Trace .violated
  , witness "branch_18" branch_18Trace .violated
  , witness "branch_19" branch_19Trace .notApplicable
  , witness "branch_20" branch_20Trace .notApplicable
  , witness "branch_21" branch_21Trace .violated ]

end TrafficSpecWitness.NRS_484B_450_1h
