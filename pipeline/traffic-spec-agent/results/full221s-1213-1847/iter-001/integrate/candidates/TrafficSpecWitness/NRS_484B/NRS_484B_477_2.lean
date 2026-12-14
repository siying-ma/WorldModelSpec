/-
  Witnesses for NRS_484B_477_2.

  Geometry (metres, +x east, +y north). An alley (region 1) runs east from x = 0 to x = 60, y 0..6.
  A garage entrance (region 2, kind property) opens on the alley's north side, x 20..26, y 4..8.
  The subject (track 1) is a car with half-extents 2.4 × 0.9 × 0.75, heading east; at (23, 4) its
  body (x 20.6..25.4, y 3.1..4.9) overlaps the entrance. Instants are 1 s apart unless stated.

  - forbid / purpose halt: s at rest at (23, 4); nobody else, no device.
  - permit / purpose move: s at 1 m/s (above the 0.1 m/s tolerance) at x = 21, 22, 23.
  - idle: s at rest at (5, 3): its body ends at x = 7.4, 12.6 m from the entrance (reach 4 m).
  - blind: the forbid scene with st.region_geometry masked.
  - branch_1: a halted car (track 2) at (30, 4) right ahead; surface gap 27.6 − 25.4 = 2.2 m ≤ 4 m.
  - branch_2: a car (track 2) behind s, at (16, 4) then (17.5, 4), 3 m/s east, dt 0.5 s: centres
    meet in 7/3 s and 11/6 s (horizon 3 s), closest-approach distance 0 < 2.5 m; not in s's path.
  - branch_3: s at (59, 3) straddles the alley's mouth onto a roadway (region 21, x 60..80);
    a police officer directing stop governs that roadway. Entrance x 52..58, y 5..8 (1.1 m away).
  - branch_4: a lane (region 12, x 40..58 in the alley) enters an intersection (region 11,
    x 60..72); a stop sign governs it; a stop line (region 13, x 58..59) records it; s at (54, 3)
    is 1.6 m from the line and does not reach the intersection. Entrance x 50..56, y 5..8.
  - branch_5: as branch_4, with a signal head showing circular_red and a crosswalk (x 58..60)
    recording the lane instead of a stop line.
  - branch_6: as branch_4 with no line or crosswalk recorded: s 3.6 m from the intersection.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_477_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_477_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 240, cm 90, cm 75)

def car (track : TrackId) (x y : Q) (speed : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, y) Build.east speed carExtent

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def alley : Structure := Build.rect 1 .alley (m 0) (m 0) (m 60) (m 6)

def entrance (x0 y0 x1 y1 : Q) : Structure :=
  { Build.rect 2 .drivewayOrAlleyEntrance x0 y0 x1 y1 with entranceKind := some .property }

def garage : Structure := entrance (m 20) (m 4) (m 26) (m 8)

/-- The scene of the forbid situation with the subject at `x` moving at `v`. -/
def garageScene (t : Timestamp) (x : Q) (v : Q) : Scene :=
  Build.scene t (some 1) [ car 1 x (m 4) v ] [ alley, garage ] [ ]

/-- `forbid` (violated): s is at rest in an alley with its body overlapping the entrance region of a garage (kind property) opening onto the alley; no other road user is in the scene and no officer or device governs its region. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => garageScene t (m 23) Q.zero

/-- `permit` (compliant): s drives along the alley past the garage entrance at a speed above p.halt_speed_tolerance. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    garageScene t (m (21 + (k : Int))) (Units.metresPerSecond 1)

/-- `idle` (not_applicable): s is at rest in the alley with every entrance farther than p.curbside_feature_reach from its body. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ car 1 (m 5) (m 3) Q.zero ] [ alley, garage ] [ ]

/-- `blind` (unknown): s is at rest in the alley beside an entrance whose boundary is not recorded. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): s is at rest overlapping the garage entrance directly behind a halted car in its path ahead in the alley, the surface gap within p.queue_standstill_gap. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ car 1 (m 23) (m 4) Q.zero, car 2 (m 30) (m 4) Q.zero ] [ alley, garage ] [ ]

/-- `branch_2` (compliant): s at rest on the garage entrance while a car closes on it from behind,
    its centre reaching s's within p.conflict_horizon (a conflict with traffic). -/
def branch_2Trace : Trace :=
  Build.trace 2 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m 23) (m 4) Q.zero
      , car 2 (Q.add (m 16) (Q.mul (cm 150) (Q.ofInt k))) (m 4) (Units.metresPerSecond 3) ]
      [ alley, garage ] [ ]

/-- `branch_3` (compliant): s at rest at the alley's mouth, in front of an entrance, its body on a
    roadway a police officer directing stop governs. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 59) (m 3) Q.zero ]
      [ alley, entrance (m 52) (m 5) (m 58) (m 8), Build.rect 21 .roadway (m 60) (m (-20)) (m 80) (m 26) ]
      [ { Build.device 40 .humanDirection [21] with
            humanRole := some .policeOfficer, humanIndication := some .stop } ]

def approachLane : Structure :=
  Build.lane 12 (box (m 40) (m 0) (m 58) (m 6)) Build.east (enters := some 11)
def junction : Structure := Build.rect 11 .intersection (m 60) (m (-10)) (m 72) (m 16)
def approachEntrance : Structure := entrance (m 50) (m 5) (m 56) (m 8)

/-- `branch_4` (compliant): s at rest in front of an entrance, on a lane entering an intersection
    under a stop sign, within p.stop_point_tolerance of the stop line recorded for that lane. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 54) (m 3) Q.zero ]
      [ alley, approachEntrance, approachLane, junction
      , { Build.rect 13 .stopLine (m 58) (m 0) (m 59) (m 6) with
            entranceOf := [12], entranceObserved := true } ]
      [ Build.sign 30 .stopSign [12] ]

/-- `branch_5` (compliant): as branch_4, a signal head showing circular_red governs the lane and a
    crosswalk records its entrance. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 54) (m 3) Q.zero ]
      [ alley, approachEntrance, approachLane, junction
      , { Build.rect 14 .crosswalk (m 58) (m 0) (m 60) (m 6) with
            entranceOf := [12], entranceObserved := true } ]
      [ Build.signal 31 [12] [.circularRed] ]

/-- `branch_6` (compliant): as branch_4 with no stop line or crosswalk recorded; s within
    p.stop_point_tolerance of the intersection. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 54) (m 3) Q.zero ]
      [ alley, approachEntrance, approachLane, junction ]
      [ Build.sign 30 .stopSign [12] ]

/-- `branch_7` (violated): as branch_4, but the stop sign governs only a roadway segment (region 15,
    recorded as an approach to the same intersection) beneath the lane s occupies: the lane, which
    enters the intersection, decides the approach, and no device governs it. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 54) (m 3) Q.zero ]
      [ alley, approachEntrance, approachLane, junction
      , { Build.rect 15 .roadway (m 40) (m 0) (m 58) (m 6) with
            lane := some { entersIntersection := some 11 } }
      , { Build.rect 13 .stopLine (m 58) (m 0) (m 59) (m 6) with
            entranceOf := [12, 15], entranceObserved := true } ]
      [ Build.sign 30 .stopSign [15] ]

/-- `purpose_standing_or_parking_halt` (violated): The external situation of the forbid scenario, alone in the scene: s is at rest at the place the rule governs. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same scene as purpose_standing_or_parking_halt, s moving through the place at a speed above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace := permitTrace

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_477_2"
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
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_477_2
