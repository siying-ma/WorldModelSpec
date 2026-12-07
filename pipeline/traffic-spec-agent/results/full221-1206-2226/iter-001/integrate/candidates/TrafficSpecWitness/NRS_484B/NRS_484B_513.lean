/-
  Witnesses for NRS_484B_513.

  Geometry (the witness's own figures; none appears in the rule). +x east, +y north.
  - Highway 10: the rectangle (0,-10)–(200,10), every scene.
  - Curb zone 20: (40,-10)–(60,-6), of kind no_parking (forbid, blind), bus_stop (idle) or
    taxicab_stand (branch_9).
  - The bus, track 1: centre (50,-7) heading east, half-extents 6 m × 1.25 m × 1.5 m, speed 0,
    doors observed closed. The taxicab, track 1: same centre, half-extents 2.4 m × 0.9 m × 0.75 m,
    speed 0, curb door open.
  - Approach scene (branches 4–8): lane 11 (0,-10)–(100,-4), direction east, entering
    intersection 40 (100,-10)–(120,10); stop line 41 (98,-10)–(99,-4) marks lane 11's entrance.
    The bus stands at (90,-7), its front 2 m short of the stop line, off the intersection.
  - branch_2: a car, track 2, at rest with its rear 2 m ahead of the bus's front.
  - branch_3: a car, track 2, behind the bus, closing at 5 m/s on the bus's line, 5.75 m to 3.75 m
    gap: centres meet within 2.8 s.
  Reading: halt tolerance 0.1 m/s, queue gap 4 m, conflict horizon 3 s, clearance 2.5 m, stop
  point tolerance 5 m, loading stop 180 s, door open 60 s.
  The `lawful` scope is one witness rule of purpose standing_or_parking (no stopping on a
  no_stopping curb zone), engaged nowhere here.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_513
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_513

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asms : List (AsmId × Bool) := [("asm.in_business_district", true)]

def highway : Structure := Build.rect 10 .highway (m 0) (m (-10)) (m 200) (m 10)

def curbZone (k : CurbZoneKind) : Structure :=
  { Build.rect 20 .curbZone (m 40) (m (-10)) (m 60) (m (-6)) with curbKind := some k }

def bus (pos : Vec) : RoadUser :=
  Build.withSignals (Build.user 1 [.bus] pos Build.east (m 0) (m 6, cm 125, cm 150))
    (fun s => { s with doorsOpen := some [] })

def taxi : RoadUser :=
  Build.withSignals (Build.user 1 [.taxicab] (m 50, m (-7)) Build.east (m 0) (cm 240, cm 90, cm 75))
    (fun s => { s with doorsOpen := some [.curb] })

def busAtCurb : RoadUser := bus (m 50, m (-7))

/-- A trace of `n` scenes every `dt`, the same structures and devices throughout. -/
def mkTrace (n : Nat) (dt : Q) (users : Nat → List RoadUser) (structs : List Structure)
    (devs : List Device := []) : Trace :=
  Build.trace n 0 dt fun k t =>
    Build.scene t (some 1) (users k) structs devs (assumptions := asms)

-- The approach scene.
def lane11 : Structure :=
  Build.lane 11 [(m 0, m (-10)), (m 100, m (-10)), (m 100, m (-4)), (m 0, m (-4))] Build.east
    (enters := some 40)
def intersection40 : Structure := Build.rect 40 .intersection (m 100) (m (-10)) (m 120) (m 10)
def stopLine41 : Structure :=
  { Build.rect 41 .stopLine (m 98) (m (-10)) (m 99) (m (-4)) with
      entranceOf := [11], entranceObserved := true, markedBy := some .pavement }
def approachStructs : List Structure := [highway, lane11, intersection40, stopLine41]
def busAtLine : RoadUser := bus (m 90, m (-7))

/-- `forbid` (violated): A bus is at rest for three minutes, doors closed, on a highway in a business district, on a curb zone of kind no_parking (no bus stop); no other road user, officer or device. -/
def forbidTrace : Trace :=
  mkTrace 7 (Units.seconds 30) (fun _ => [busAtCurb]) [highway, curbZone .noParking]

/-- `permit` (compliant): A taxicab halts on the highway in a business district outside any stand, opens its curb door and is at rest 40 s while a passenger alights; it engages no other standing or parking rule it breaks. -/
def permitTrace : Trace :=
  mkTrace 5 (Units.seconds 10) (fun _ => [taxi]) [highway]

/-- `idle` (not_applicable): A bus is at rest with its footprint on a bus_stop curb zone in a business district. -/
def idleTrace : Trace :=
  mkTrace 3 (Units.seconds 10) (fun _ => [busAtCurb]) [highway, curbZone .busStop]

/-- `blind` (unknown): As forbid, but the bus's speed is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): As permit, but the taxicab stays at rest with the door open for 400 s. -/
def branch_1Trace : Trace :=
  mkTrace 9 (Units.seconds 50) (fun _ => [taxi]) [highway]

/-- `branch_2` (compliant): A bus is at rest on the highway in a business district, doors closed, held behind a car stopped 2 m ahead in its path. -/
def branch_2Trace : Trace :=
  mkTrace 3 (Units.seconds 1)
    (fun _ => [busAtCurb, Build.user 2 [.motorVehicle] (cm 6025, m (-7)) Build.east (m 0) (cm 225, cm 90, cm 75)])
    [highway]

/-- `branch_3` (compliant): the bus at rest, doors closed; a car closes on it from behind on its
    line at 5 m/s, the centres meeting within the conflict horizon. -/
def branch_3Trace : Trace :=
  mkTrace 3 (Units.milliseconds 200)
    (fun k => [busAtCurb, Build.user 2 [.motorVehicle] (m (36 + (k : Int)), m (-7)) Build.east (m 5) (cm 225, cm 90, cm 75)])
    [highway]

/-- `branch_4` (compliant): the bus at rest in lane 11 under a police officer's stop direction
    governing the lane. -/
def branch_4Trace : Trace :=
  mkTrace 3 (Units.seconds 1) (fun _ => [busAtLine]) approachStructs
    [{ Build.device 30 .humanDirection [11] with
        humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_5` (compliant): the bus at rest 2 m short of the stop line of lane 11, a stop sign
    governing the lane. -/
def branch_5Trace : Trace :=
  mkTrace 3 (Units.seconds 1) (fun _ => [busAtLine]) approachStructs
    [Build.sign 32 .stopSign [11]]

/-- `branch_6` (compliant): as branch_5, a signal head showing circular red governing the lane in
    place of the stop sign. -/
def branch_6Trace : Trace :=
  mkTrace 3 (Units.seconds 1) (fun _ => [busAtLine]) approachStructs
    [Build.signal 31 [11] [.circularRed]]

/-- `branch_7` (compliant): the bus at rest in lane 11, a railway signal governing the lane with
    its lights flashing and its gate up. -/
def branch_7Trace : Trace :=
  mkTrace 3 (Units.seconds 1) (fun _ => [busAtLine]) approachStructs
    [{ Build.device 33 .railwaySignalOrGate [11] with railLights := some .flashing, gate := some .up }]

/-- `branch_8` (compliant): as branch_7, lights dark and the gate down. -/
def branch_8Trace : Trace :=
  mkTrace 3 (Units.seconds 1) (fun _ => [busAtLine]) approachStructs
    [{ Build.device 33 .railwaySignalOrGate [11] with railLights := some .dark, gate := some .down }]

/-- `branch_9` (not_applicable): a taxicab at rest, door closed, on a taxicab stand. -/
def branch_9Trace : Trace :=
  mkTrace 3 (Units.seconds 10)
    (fun _ => [Build.withSignals taxi (fun s => { s with doorsOpen := some [] })])
    [highway, curbZone .taxicabStand]

/-- The `lawful` scope of the witnesses: no stopping on a no_stopping curb zone. -/
def memberNoStoppingZone : Rule :=
  { id := "W_NRS_484B_513_member_no_stopping_zone"
    laws := []
    binders := [ { name := "v", cls := .tt } ]
    applicability :=
      .existsRegion (.lit "curb_zone") "z"
        (.and (.atom "rel_occupies" [.var "v", .var "z"] [])
              (.atom "st_curb_zone_kind" [.var "z", .lit "no_stopping"] []))
    obligation := .not (.derived "drv_motion_at_rest" [.var "v"] [.param "p.halt_speed_tolerance"])
    purposes := [.standingOrParking] }

def witness (name : String) (τ : Trace) (expected : Verdict) (last : Nat)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_513"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary
    setMembers := [memberNoStoppingZone] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated 180000
  , witness "permit" permitTrace .compliant 40000
  , witness "idle" idleTrace .notApplicable 20000
  , witness "blind" blindTrace (.unknown []) 180000 ["kin.speed"]
  , witness "branch_1" branch_1Trace .violated 400000
  , witness "branch_2" branch_2Trace .compliant 2000
  , witness "branch_3" branch_3Trace .compliant 400
  , witness "branch_4" branch_4Trace .compliant 2000
  , witness "branch_5" branch_5Trace .compliant 2000
  , witness "branch_6" branch_6Trace .compliant 2000
  , witness "branch_7" branch_7Trace .compliant 2000
  , witness "branch_8" branch_8Trace .compliant 2000
  , witness "branch_9" branch_9Trace .notApplicable 20000 ]

end TrafficSpecWitness.NRS_484B_513
