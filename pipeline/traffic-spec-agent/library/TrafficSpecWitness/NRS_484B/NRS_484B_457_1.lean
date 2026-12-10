/-
  Witnesses for NRS_484B_457_1.

  Geometry (metres, +x east, +y north). A highway (region 10) spans x 0..100, y -6..6.
  - Two-way road: eastbound lane 11 (y -3.5..0, direction east), westbound lane 12 (y 0..3.5,
    direction west), a road edge 13 along the south side (y -3.7..-3.5) and a road edge 14 along
    the north side (y 3.5..3.7), all lying on 10.
  - One-way road (branch_3, branch_11): a one-way roadway 16 (y -3.5..3.5, direction east) in
    place of the lanes, the same two road edges.
  - Device scenes (branch_5..7): the lanes stop at x 60, an intersection 17 (x 60..80) follows;
    lane 11 enters it; a stop line 18 (x 57..57.3) or a crosswalk 19 (x 56..59) marks lane 11's
    entrance.
  - s (track 1) is a motor vehicle 4.8 m long and 1.8 m wide (half-extents 2.4, 0.9, 0.75).
    Far from the curb: centre y -1.5, body 1.1 m from edge 13. At the curb: centre y -2.4,
    body 0.2 m from edge 13 (18 in is 0.4572 m).
  Halted scenes hold s at speed 0 for three instants 1 s apart; moving scenes have s drive east
  at 5 m/s. Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_457_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_457_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asmLeft : AsmId := "asm.local_ordinance_left_curb_parking"

/-- An axis-aligned box as a polygon. -/
def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def onHw (st : Structure) : Structure := { st with ways := some [10] }

def carExtent : Q × Q × Q := (cm 240, cm 90, cm 75)

/-- s at rest at (x, y) heading east. -/
def sAt (x y : Q) : RoadUser := Build.user 1 [.motorVehicle] (x, y) Build.east Q.zero carExtent

def highway : Structure := Build.rect 10 .highway (m 0) (m (-6)) (m 100) (m 6)
def edgeRight : Structure := onHw (Build.rect 13 .roadEdge (m 0) (cm (-370)) (m 100) (cm (-350)))
def edgeLeft : Structure := onHw (Build.rect 14 .roadEdge (m 0) (cm 350) (m 100) (cm 370))

/-- The two-way road; the lanes end at `xEnd`, the eastbound one entering `enters`. -/
def twoWay (xEnd : Q := m 100) (enters : Option RegionId := none) : List Structure :=
  [ highway
  , onHw (Build.lane 11 (box (m 0) (cm (-350)) xEnd (m 0)) Build.east (enters := enters))
  , onHw (Build.lane 12 (box (m 0) (m 0) xEnd (cm 350)) Build.west)
  , edgeRight, edgeLeft ]

def oneWay : List Structure :=
  [ highway
  , onHw { Build.rect 16 .oneWayRoadway (m 0) (cm (-350)) (m 100) (cm 350) with
           lane := some { direction := some Build.east } }
  , edgeRight, edgeLeft ]

def intersection : Structure := onHw (Build.rect 17 .intersection (m 60) (m (-6)) (m 80) (m 6))

def halted (users : List RoadUser) (structures : List Structure) (devices : List Device := [])
    (assumptions : List (AsmId × Bool) := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) users structures devices (assumptions := assumptions)

/-- `forbid` (violated): s at rest on a lane of a two-way highway with a road edge region lying on that highway to its right, s's body far beyond the stated distance from that edge; no other road user, no device, no parking space; s on no one-way roadway. -/
def forbidTrace : Trace := halted [sAt (m 50) (cm (-150))] (twoWay)

/-- `permit` (compliant): s at rest with its body within the stated distance of the road edge on its right, heading aligned with the lane it occupies. -/
def permitTrace : Trace := halted [sAt (m 50) (cm (-240))] (twoWay)

/-- `idle` (not_applicable): s moving on the same highway above p.halt_speed_tolerance. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [Build.user 1 [.motorVehicle] (m (20 + 5 * k), cm (-150)) Build.east (Units.metresPerSecond 5) carExtent]
      (twoWay) []

/-- `blind` (unknown): As forbid, but the road edge's boundary and s's distance to it are not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): As forbid, but s's footprint overlaps a parking space lying on the highway whose angle_marking is true. -/
def branch_1Trace : Trace :=
  halted [sAt (m 50) (cm (-150))]
    (twoWay ++ [onHw { Build.rect 15 .parkingSpace (m 46) (cm (-350)) (m 54) (cm (-20)) with
                       angleMarking := some true }])

/-- `branch_2` (not_applicable): As forbid, but another vehicle at rest lies directly in s's path ahead with a body gap below p.queue_standstill_gap: s is halted in a queue, an excepted halt. -/
def branch_2Trace : Trace :=
  halted [sAt (m 50) (cm (-150)),
          Build.user 2 [.motorVehicle] (cm 5680, cm (-150)) Build.east Q.zero carExtent]
    (twoWay)

/-- `branch_3` (compliant): The trace declares asm.local_ordinance_left_curb_parking; s at rest on a one-way roadway with its body within the stated distance of a road edge on its left. -/
def branch_3Trace : Trace :=
  halted [sAt (m 50) (cm 240)] oneWay (assumptions := [(asmLeft, true)])

/-- `branch_4` (not_applicable): as forbid, but a police officer directing stop governs the lane s occupies. -/
def branch_4Trace : Trace :=
  halted [sAt (m 50) (cm (-150))] (twoWay)
    [{ Build.device 30 .humanDirection [11] with
        humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_5` (not_applicable): s halted 2.6 m short of the stop line marking its lane's entrance into an intersection, a stop sign governing the lane. -/
def branch_5Trace : Trace :=
  halted [sAt (m 52) (cm (-150))]
    (twoWay (m 60) (some 17) ++
      [ intersection
      , onHw { Build.rect 18 .stopLine (m 57) (cm (-350)) (cm 5730) (m 0) with
               entranceOf := [11], entranceObserved := true } ])
    [Build.sign 31 .stopSign [11]]

/-- `branch_6` (not_applicable): s halted 1.6 m short of the crosswalk marking its lane's entrance, a signal showing circular red governing the lane. -/
def branch_6Trace : Trace :=
  halted [sAt (m 52) (cm (-150))]
    (twoWay (m 56) (some 17) ++
      [ intersection
      , onHw { Build.rect 19 .crosswalk (m 56) (m (-6)) (m 59) (m 6) with
               entranceOf := [11], entranceObserved := true } ])
    [Build.signal 32 [11] [.circularRed]]

/-- `branch_7` (not_applicable): s halted 1.6 m short of the intersection its lane enters, no line or crosswalk, a signal flashing red governing the lane. -/
def branch_7Trace : Trace :=
  halted [sAt (m 56) (cm (-150))]
    (twoWay (m 60) (some 17) ++ [intersection])
    [Build.signal 32 [11] [.flashingRed]]

/-- `branch_8` (not_applicable): as forbid, but a vehicle behind s in its lane closes on it at 5 m/s, 10 m away: s halted to avoid a conflict. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1)
      [ sAt (m 50) (cm (-150))
      , Build.user 2 [.motorVehicle] (cm (4000 + 50 * k), cm (-150)) Build.east (Units.metresPerSecond 5) carExtent ]
      (twoWay) []

/-- `branch_9` (compliant): as forbid, but s stands in a parking space on the highway not marked for angle parking, governed by an angle_parking sign with an unconditional legend. -/
def branch_9Trace : Trace :=
  halted [sAt (m 50) (cm (-150))]
    (twoWay ++ [onHw { Build.rect 15 .parkingSpace (m 46) (cm (-350)) (m 54) (cm (-20)) with
                       angleMarking := some false }])
    [{ Build.sign 33 .regulatorySign [] with
        code := some .angleParking, governsParkingSpace := some [15], conditions := some {} }]

/-- `branch_10` (violated): s at rest with its body 0.15 m from the right road edge but turned about 14° from its lane's direction: not parallel. -/
def branch_10Trace : Trace :=
  halted [Build.user 1 [.motorVehicle] (m 50, cm (-190)) (m 4, m (-1)) Q.zero carExtent] (twoWay)

/-- `branch_11` (violated): as branch_3, but the trace declares no local ordinance permitting left-curb parking. -/
def branch_11Trace : Trace :=
  halted [sAt (m 50) (cm 240)] oneWay (assumptions := [(asmLeft, false)])

/-- `branch_12` (compliant): s at rest at the right curb straddling its lane and a shoulder whose direction is not recorded: the lane's direction decides. -/
def branch_12Trace : Trace :=
  halted [sAt (m 50) (cm (-240))]
    [ highway
    , onHw (Build.lane 11 (box (m 0) (cm (-300)) (m 100) (m 0)) Build.east)
    , onHw (Build.lane 12 (box (m 0) (m 0) (m 100) (cm 350)) Build.west)
    , onHw (Build.rect 20 .shoulder (m 0) (cm (-350)) (m 100) (cm (-300)))
    , edgeRight, edgeLeft ]

/-- `branch_13` (not_applicable): s halted at the curb straddling lane 11, recorded to enter no
    intersection, and a shoulder recorded as an approach segment into intersection 17, 2.6 m short
    of the stop line marking the shoulder's entrance, a stop sign governing the shoulder; lane 12,
    which s does not occupy, also enters 17. The shoulder is s's approach carrier (no lane s
    occupies enters 17). -/
def branch_13Trace : Trace :=
  halted [sAt (m 52) (cm (-240))]
    [ highway
    , onHw { Build.rect 20 .shoulder (m 0) (cm (-350)) (m 60) (cm (-300)) with
             lane := some { entersIntersection := some 17 } }
    , onHw (Build.lane 11 (box (m 0) (cm (-300)) (m 60) (m 0)) Build.east (entersNone := true))
    , onHw (Build.lane 12 (box (m 0) (m 0) (m 60) (cm 350)) Build.east (enters := some 17))
    , edgeRight, edgeLeft, intersection
    , onHw { Build.rect 18 .stopLine (m 57) (cm (-350)) (cm 5730) (cm (-300)) with
             entranceOf := [20], entranceObserved := true } ]
    [Build.sign 31 .stopSign [20]]

/-- `purpose_standing_or_parking_halt` (violated): s at rest on a lane of a two-way highway, its body far beyond the stated distance from the road edge on its right; no other road user, no device, no parking space. -/
def purpose_standing_or_parking_haltTrace : Trace := halted [sAt (m 50) (cm (-150))] (twoWay)

/-- `purpose_standing_or_parking_move` (not_applicable): The same place; s drives along the lane above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [Build.user 1 [.motorVehicle] (m (50 + 5 * k), cm (-150)) Build.east (Units.metresPerSecond 5) carExtent]
      (twoWay) []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_457_1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .compliant
  , witness "branch_13" branch_13Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_457_1
