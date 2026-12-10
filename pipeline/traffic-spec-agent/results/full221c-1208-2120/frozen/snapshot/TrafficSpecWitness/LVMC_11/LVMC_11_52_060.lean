/-
  Witnesses for LVMC_11_52_060.

  Geometry (witness figures only, none in the rule): a city street along x (east), its curb the
  road edge 11, a thin strip just below y = 0. The highway 10 spans y ∈ [-4, 14] (sidewalk and
  carriageway). Three eastbound lanes 21, 22, 23 lie at y ∈ [0, 3.5], [3.5, 7], [7, 10.5]; in
  `branch_2` the carriageway is instead one roadway 30, y ∈ [0, 10.5], designated eastbound, with
  no lanes. Fifteen feet is 4.572 m.
  - the ten-metre combination (half-length 5 m, half-width 1.25 m) heads north, centre (0, 5): its
    rear on the curb line, its front at y = 10 — 10 m across the curb;
  - the car (half-length 2.25 m, half-width 0.95 m) heads east, its near side 0.25 m from the curb:
    0.25 + 1.9 = 2.15 m;
  - the angled car heads (0.6, 0.8), centre (0, 3.37): its lowest corner 1 m from the curb;
  - the moving car drives east at 10 m/s with its near side 8 m from the curb.
  Three instants, one second apart.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_060
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_060

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def x0 : Q := m (-60)
def x1 : Q := m 120

def box (a b : Q) : List Vec := [(x0, a), (x1, a), (x1, b), (x0, b)]

def highway : Structure := Build.rect 10 .highway x0 (m (-4)) x1 (m 14)
def curb : Structure := Build.rect 11 .roadEdge x0 (cm (-20)) x1 (m 0)
def lane1 : Structure := Build.lane 21 (box (m 0) (cm 350)) Build.east
def lane2 : Structure := Build.lane 22 (box (cm 350) (m 7)) Build.east
def lane3 : Structure := Build.lane 23 (box (m 7) (cm 1050)) Build.east
def street : List Structure := [highway, curb, lane1, lane2, lane3]

def roadway : Structure :=
  { Build.rect 30 .roadway x0 (m 0) x1 (cm 1050) with lane := some { direction := some Build.east } }

def comboHalf : Q × Q × Q := (m 5, cm 125, cm 200)
def carHalf : Q × Q × Q := (cm 225, cm 95, cm 75)

/-- The combination at right angles to the curb, rear on it, at the given speed and y. -/
def combo (y speed : Q) : RoadUser :=
  Build.user 1 [.vehicleCombination, .motorVehicle] (m 0, y) Build.north speed comboHalf

/-- `forbid` (violated): A ten-metre vehicle combination is at rest at right angles to the curb, its rear at the curb, overlapping the lane beside it. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ combo (m 5) Q.zero ]
      street
      [ ]

/-- `permit` (compliant): A car is at rest parallel to the curb, its body a quarter metre from it, about two metres across. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m 0, cm 120) Build.east Q.zero carHalf ]
      street
      [ ]

/-- `idle` (not_applicable): A car stands in an off-street parking lot overlapping no highway. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m 0, m (-40)) Build.east Q.zero carHalf ]
      street
      [ ]

/-- `blind` (unknown): A car is at rest at an angle near the curb, its body a metre from it; the direction of the lane it occupies is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m 0, cm 337) (Units.ratio 3 5, Units.ratio 4 5) Q.zero carHalf ]
      street
      [ ]

/-- `branch_1` (compliant): A car drives along a lane eight metres from the curb. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (10 * k), cm 895) Build.east (m 10) carHalf ]
      street
      [ ]

/-- `branch_2` (violated): the combination at right angles to the curb, at rest, on a roadway
    designated eastbound with no lanes recorded: the roadway is the carrier. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ combo (m 5) Q.zero ]
      [ highway, curb, roadway ]
      [ ]

/-- `purpose_standing_or_parking_halt` (violated): The ten-metre vehicle combination at right angles to the curb, its rear at the curb, is at rest. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ combo (m 5) Q.zero ]
      street
      [ ]

/-- `purpose_standing_or_parking_move` (compliant): The same combination in the same place is moving. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ combo (Q.add (m 5) (Q.mul (cm 50) (Q.ofInt k))) (cm 50) ]
      street
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_060"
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
  , witness "blind" blindTrace (.unknown []) ["st.lane_direction"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_060
