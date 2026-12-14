/-
  Witnesses for NRS_484B_450_1l.

  Geometry (every figure here is the witness's own and appears nowhere in the rule). An eastbound
  street along +x: a highway region 10 spanning y ∈ [−3, 10]; its right road edge (curb) 11, the
  strip y ∈ [−0.2, 0] lying on highway 10; curb lane 12 (y ∈ [0, 3.5]) and lane 13 (y ∈ [3.5, 7]),
  both eastbound. On the plain street both lanes are recorded to enter no intersection; on the
  approach scenes they end at x = 8 (or 6) and enter intersection 21, which begins there.

  Bodies: cars of half-extent 2.25 × 0.9 m. The parked vehicle v (track 2) stands at (0, 1.0),
  1.0 m from the curb laterally, at rest. The subject s (track 1) stands abreast of it at (0, 3.3),
  its right side 0.5 m from v's left side, on v's side away from the curb. In the purpose pair v is
  a van (half-extent 2.5 × 1.0 m) at (0, 1.1) and s at (0, 3.6), 0.6 m from it.

  Instants: three scenes 1 s apart (0.2 s in `permit`, 0.5 s in `branch_3`). Nothing looks back.

  The rule reads `requiredBy .halt`: every witness names one set member, a small rule whose single
  case requires a halt of its subject where a school bus ahead of it shows flashing red lamps; that
  case holds only in `branch_4`.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1l
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1l

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def car : List RoadUserClass := [.motorVehicle]
def carHalf : Q × Q × Q := (cm 225, cm 90, cm 75)
def vanHalf : Q × Q × Q := (cm 250, cm 100, cm 120)

def rectPts (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def highway : Structure := Build.rect 10 .highway (m (-60)) (m (-3)) (m 60) (m 10)
def curb : Structure := { Build.rect 11 .roadEdge (m (-60)) (cm (-20)) (m 60) (m 0) with ways := some [10] }

def lane1 (xEnd : Q) (enters : Option RegionId) : Structure :=
  Build.lane 12 (rectPts (m (-60)) (m 0) xEnd (cm 350)) Build.east (enters := enters) (entersNone := enters.isNone)
def lane2 (xEnd : Q) (enters : Option RegionId) : Structure :=
  Build.lane 13 (rectPts (m (-60)) (cm 350) xEnd (m 7)) Build.east (enters := enters) (entersNone := enters.isNone)

/-- The plain street: lanes entering no intersection. -/
def street : List Structure := [highway, curb, lane1 (m 60) none, lane2 (m 60) none]

/-- The approach to intersection 21, which begins at `xEnd` where the lanes end. -/
def approach (xEnd xFar : Q) : List Structure :=
  [highway, curb, lane1 xEnd (some 21), lane2 xEnd (some 21),
   Build.rect 21 .intersection xEnd (m (-3)) xFar (m 10)]

/-- v: a car at rest at the curb. -/
def parkedCar : RoadUser := Build.user 2 car (m 0, cm 100) Build.east Q.zero carHalf
/-- s: a car at rest abreast of v, 0.5 m from it on its side away from the curb. -/
def sBeside : RoadUser := Build.user 1 car (m 0, cm 330) Build.east Q.zero carHalf

/-- A set member for `requiredBy .halt`: its case requires its subject to halt where a school bus
    ahead of it shows flashing red lamps. -/
def memberRule : Rule :=
  let w : Arg := .var "w"
  let rest : Formula := .derived "drv_motion_at_rest" [w] [.param "p.halt_speed_tolerance"]
  let busHalting : Formula :=
    .existsUser "b"
      (.and (.not (.same (.var "b") w))
        (.and (.atom "ru_school_bus" [.var "b"] [])
          (.and (.atom "sig_warning_lamp" [.var "b", .lit "red", .lit "flashing", .lit "front"] [])
            (.atom "rel_bearing" [w, .var "b", .lit "ahead"] []))))
  { id := "member_school_bus_halt"
    laws := []
    binders := [{ name := "w", cls := .tt }]
    applicability := .tt
    obligation := .implies busHalting rest
    cases := [{ name := "school_bus_signal", kind := .requires .halt, shown := rest, when := busHalting }] }

/-- `forbid` (violated): v, a car, is at rest at the curb of a highway; s, a car, is at rest abreast of v on v's side away from the curb, 0.5 m from it; no other road user, officer or device: s double parks, violating the duty. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sBeside, parkedCar] street []

/-- `permit` (compliant): s drives past v, parked at the curb, at 7 m/s: it is not at rest. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 200) fun k t =>
    Build.scene t (some 1)
      [Build.user 1 car (cm (140 * ((k : Int) - 1)), cm 330) Build.east (Units.metresPerSecond 7) carHalf, parkedCar]
      street []

/-- `idle` (not_applicable): s is at rest in a lane with no other vehicle in the scene: no halted vehicle stands beside it, and the verdict is decided without one. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [Build.user 1 car (m 0, cm 530) Build.east Q.zero carHalf] street []

/-- `blind` (unknown): s is at rest near v, parked at the curb, but the source does not record whether their bodies' projections overlap: whether s is beside v is unknown. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sBeside, parkedCar] street []

/-- v in the purpose pair: a van parked at the curb. -/
def parkedVan : RoadUser := Build.user 2 car (m 0, cm 110) Build.east Q.zero vanHalf

/-- `purpose_standing_or_parking_halt` (violated): v, a van, is parked at the curb; s, a car, draws alongside it on its side away from the curb and comes to rest abreast of it 0.6 m from it, nothing else in the scene: it remains at rest beside the parked van, which the rule forbids. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [Build.user 1 car (m 0, cm 360) Build.east Q.zero carHalf, parkedVan] street []

/-- `purpose_standing_or_parking_move` (compliant): beside the same van parked at the same curb, s creeps past it at 1 m/s, above p.halt_speed_tolerance, 0.6 m from it: it does not remain at rest there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [Build.user 1 car (m ((k : Int) - 1), cm 360) Build.east (Units.metresPerSecond 1) carHalf, parkedVan]
      street []

/-- `branch_1` (not_applicable): v moves at 5 m/s along the curb lane while s is at rest beside it: v is neither stopped nor parked. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [sBeside, Build.user 2 car (m (5 * ((k : Int) - 1)), cm 100) Build.east (Units.metresPerSecond 5) carHalf]
      street []

/-- `branch_2` (compliant): s is at rest beside v, parked at the curb, with a halted car directly in its path ahead within p.queue_standstill_gap, waiting at a queue: the halt is necessary to avoid conflict. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [sBeside, parkedCar, Build.user 3 car (cm 650, cm 330) Build.east Q.zero carHalf] street []

/-- `branch_3` (compliant): s is at rest beside v while a car in lane 13 closes on it from behind at
    5 m/s on a line 2.0 m to its left, reaching closest approach within 1–2 s: the halt avoids a
    conflict (closest-approach limb of s4). -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [sBeside, parkedCar,
       Build.user 3 car (cm (-1000 + 250 * (k : Int)), cm 530) Build.east (Units.metresPerSecond 5) carHalf]
      street []

/-- The school bus of `branch_4`: at rest 30 m ahead, facing west, red lamps flashing. -/
def schoolBus : RoadUser :=
  Build.withSignals
    (Build.user 4 [.motorVehicle, .bus, .schoolBus] (m 30, cm 850) Build.west Q.zero (m 6, cm 125, cm 150))
    (fun g => { g with warningLamps := some [{ colour := .red, mode := .flashing, facing := .front }] })

/-- `branch_4` (compliant): s is at rest beside v while a school bus ahead shows flashing red lamps,
    which the set member requires s to halt for: in compliance with law (s5). -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sBeside, parkedCar, schoolBus] street []

/-- `branch_5` (compliant): s is at rest beside v as a police officer directing traffic signals stop
    to lane 13, which s occupies (s6). -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sBeside, parkedCar] street
      [{ Build.device 33 .humanDirection [13] with humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_6` (compliant): s is at rest beside v at a stop line 2.75 m ahead marking its lanes'
    entrance, a stop sign governing them; the intersection begins 5.75 m ahead (s7, stop line). -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sBeside, parkedCar]
      (approach (m 8) (m 23) ++
        [{ Build.rect 20 .stopLine (m 5) (m 0) (cm 530) (m 7) with entranceOf := [12, 13], entranceObserved := true }])
      [Build.sign 30 .stopSign [12, 13]]

/-- `branch_7` (compliant): s is at rest beside v before a crosswalk 2.75 m ahead marking its lanes'
    entrance, a signal head showing circular red governing them; the intersection begins 5.75 m
    ahead (s7, crosswalk, signal). -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sBeside, parkedCar]
      (approach (m 8) (m 23) ++
        [{ Build.rect 22 .crosswalk (m 5) (m 0) (m 8) (m 7) with entranceOf := [12, 13], entranceObserved := true }])
      [Build.signal 31 [12, 13] [.circularRed]]

/-- `branch_8` (compliant): s is at rest beside v 3.75 m short of the intersection its lanes enter,
    no line or crosswalk marked, a stop sign governing them (s7, the intersection itself). -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sBeside, parkedCar] (approach (m 6) (m 21))
      [Build.sign 30 .stopSign [12, 13]]

/-- `branch_9` (compliant): s is at rest beside v while a railway signal governing its lanes flashes,
    its gate up (s7, railway lights). -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sBeside, parkedCar] street
      [{ Build.device 32 .railwaySignalOrGate [12, 13] with railLights := some .flashing, gate := some .up }]

/-- `branch_10` (compliant): s is at rest beside v while a railway gate governing its lanes is down,
    its lights dark (s7, railway gate). -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sBeside, parkedCar] street
      [{ Build.device 32 .railwaySignalOrGate [12, 13] with railLights := some .dark, gate := some .down }]

/-- `branch_11` (compliant): an unmarked approach. s is at rest beside v on roadway segment 15,
    recorded as an approach entering intersection 21 (3.75 m ahead) and governed by a stop sign; the
    curb lane 12 s also occupies is recorded to enter no intersection, and the turn bay 14 that
    enters 21 lies beyond s's footprint: no lane s occupies enters 21, so the roadway is s's
    approach carrier (s7, the lane-first guard of st.lane_enters). -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sBeside, parkedCar]
      [highway, curb, lane1 (m 6) none,
       { Build.rect 15 .roadway (m (-60)) (m 0) (m 6) (m 7) with
           lane := some { direction := some Build.east, entersIntersection := some 21 } },
       Build.lane 14 (rectPts (m (-60)) (m 7) (m 6) (cm 950)) Build.east (enters := some 21),
       Build.rect 21 .intersection (m 6) (m (-3)) (m 21) (m 10)]
      [Build.sign 30 .stopSign [15]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1l"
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
  , witness "blind" blindTrace (.unknown []) ["kin.extent", "rel.longitudinal_overlap", "rel.surface_gap"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1l
