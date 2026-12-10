/-
  Witnesses for LVMC_11_60_030_A4.

  Geometry (the witness's own figures; none appears in the rule): a highway region 100 spans
  x ∈ [-100, 100], y ∈ [-5, 10]. Lane 10 runs east, y ∈ [0, 4], on highway 100. The curb (road
  edge 20) is the strip y ∈ [-1, 0] along the lane's right side, on highway 100. A bus_stop curb
  zone 30 covers x ∈ [0, 30], y ∈ [0, 3], on highway 100.

  The bus (track 1, class bus) has half-length 6 m, half-width 1.25 m (width 2.5 m). Its reference
  point at y = Y heading east leaves Y − 1.25 m between the right side of its body and the curb:
  forbid/halt Y = 2.45 (1.2 m), permit/blind Y = 1.5 (0.25 m); the bound is 18 in = 0.4572 m.
  branch_1 heads (15/17, 8/17), about 28° off the lane (cos ≈ 0.88 < 0.98), Y = 1.64: the lateral
  offset is 1.64·15/17 ≈ 1.447 m, a clearance of ≈ 0.197 m. branch_2 has no curb zone; the source
  declares the lane the bus occupies an origin or destination point of its route.
  Three instants one second apart; the city-limits assumption is declared true throughout.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_60_030_A4
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_60_030_A4

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highwayId : RegionId := 100
def laneId : RegionId := 10
def edgeId : RegionId := 20
def stopId : RegionId := 30

def highway : Structure := Build.rect highwayId .highway (m (-100)) (m (-5)) (m 100) (m 10)

def lane : Structure :=
  { Build.lane laneId [(m (-100), m 0), (m 100, m 0), (m 100, m 4), (m (-100), m 4)] Build.east
    with ways := some [highwayId] }

def curbEdge : Structure :=
  { Build.rect edgeId .roadEdge (m (-100)) (m (-1)) (m 100) (m 0) with ways := some [highwayId] }

def busStop : Structure :=
  { Build.rect stopId .curbZone (m 0) (m 0) (m 30) (m 3)
    with curbKind := some .busStop, ways := some [highwayId] }

def withStop : List Structure := [highway, lane, curbEdge, busStop]
def noStop : List Structure := [highway, lane, curbEdge]

def busExtent : Q × Q × Q := (m 6, cm 125, m 2)

/-- The bus at (x, y) with heading h and speed v, doors as given. -/
def bus (x y : Q) (h : Vec) (v : Q) (doors : List DoorSide) : RoadUser :=
  Build.withSignals (Build.user 1 [.bus] (x, y) h v busExtent)
    (fun sg => { sg with doorsOpen := some doors })

def city : List (AsmId × Bool) := [("asm.within_city_limits", true)]

def sceneAt (t : Timestamp) (u : RoadUser) (ss : List Structure)
    (facts : List DeclaredFact := []) : Scene :=
  Build.scene t (some 1) [u] ss [] (assumptions := city) (facts := facts)

/-- `forbid` (violated): s, a bus, is at rest with its curb door open, its footprint overlapping a curb zone of kind bus_stop and a lane of a highway, heading along the lane; the road edge on its right lies 1.2 m from the right side of its body; asm.within_city_limits declared. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneAt t (bus (m 10) (cm 245) Build.east (m 0) [.curb]) withStop

/-- `permit` (compliant): The same stop with the right side of the body 0.25 m from the road edge and the heading along the lane. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneAt t (bus (m 10) (cm 150) Build.east (m 0) [.curb]) withStop

/-- `idle` (not_applicable): s, a bus, moves at 8 m/s through the lane beside the bus stop with doors closed. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneAt t (bus (m (5 + 8 * (k : Int))) (cm 150) Build.east (Units.metresPerSecond 8) []) withStop

/-- `blind` (unknown): s, a bus, stopped with the door open at a bus_stop curb zone, heading along the lane, but the road edge's boundary is not recorded, so its lateral offset is unknown. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneAt t (bus (m 10) (cm 150) Build.east (m 0) [.curb]) withStop

/-- `branch_1` (violated): s, a bus, stopped with the door open at the bus stop, its right side 0.2 m from the road edge but its heading 30 degrees off the lane's direction. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneAt t (bus (m 10) (cm 164) (Units.ratio 15 17, Units.ratio 8 17) (m 0) [.curb]) withStop

/-- `branch_2` (violated): no curb zone; the source declares the lane s occupies an origin or
    destination point of its route; s at rest, door open, its right side 1.2 m from the road edge. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneAt t (bus (m 10) (cm 245) Build.east (m 0) [.curb]) noStop
      [Build.fact "fact.route_terminus_at_region" [1] true [laneId]]

/-- `purpose_standing_or_parking_halt` (violated): s, a bus, comes to rest with its curb door open, its footprint on a bus_stop curb zone and a lane, heading along the lane, its right side 1.2 m from the road edge; asm.within_city_limits declared. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneAt t (bus (m 10) (cm 245) Build.east (m 0) [.curb]) withStop

/-- `purpose_standing_or_parking_move` (not_applicable): The same bus at the same place and offset, door open, keeps moving at 3 m/s and never comes to rest. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneAt t (bus (m (10 + 3 * (k : Int))) (cm 245) Build.east (Units.metresPerSecond 3) [.curb])
      withStop

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_60_030_A4"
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
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .notApplicable ]

end TrafficSpecWitness.LVMC_11_60_030_A4
