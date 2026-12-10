/-
  Witnesses for NRS_484B_507_1.

  Geometry (the witness's own figures, none in the rule): x east, y north. A freight_loading curb
  zone (region 10) is the strip 0 ≤ x ≤ 30, 0 ≤ y ≤ 3 along the curb; a lane (region 20) is the strip
  3 ≤ y ≤ 6.5 beside it and a second lane (region 21) the strip 6.5 ≤ y ≤ 10. The subject car
  (track 1, motor vehicle, 4 m × 1.8 m) heads east with its centre at (15, 1.5), wholly on the zone,
  or at (15, 3) where it straddles the zone and lane 20 (the device branches). Other road users are
  track 2. Every scene declares the zone's hours in effect.

  Reading values (substituted by the gate): halt tolerance 0.1 m/s (at rest is speed 0, moving is
  2 m/s or more); queue gap 4 m (2 m near, 8 m far); conflict horizon 3 s and clearance 2.5 m (a car
  10 m behind closing at 5 m/s meets s within 2 s; at 2 m/s it is still 4 m off at 3 s); material
  dwell 1200 s (a 210 s halt is within it, a 1230 s halt breaks it); passenger window 60 s.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_507_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_507_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def half : Q × Q × Q := (m 2, cm 90, cm 75)

/-- A car heading east at `pos` with `speed` and the doors `doors` open. -/
def car (track : TrackId) (pos : Vec) (speed : Q) (doors : List DoorSide := []) (heading : Vec := Build.east) : RoadUser :=
  Build.withSignals (Build.user track [.motorVehicle] pos heading speed half) fun g => { g with doorsOpen := some doors }

def zone : Structure := { Build.rect 10 .curbZone (m 0) (m 0) (m 30) (m 3) with curbKind := some .freightLoading }
def lane20 : Structure := Build.rect 20 .lane (m 0) (m 3) (m 30) (cm 650)
def lane21 : Structure := Build.rect 21 .lane (m 0) (cm 650) (m 30) (m 10)

def onZone : Vec := (m 15, cm 150)
def straddle : Vec := (m 15, m 3)

def scn (t : Timestamp) (users : List RoadUser) (structures : List Structure) (devices : List Device := []) : Scene :=
  Build.scene t (some 1) users structures devices
    (assumptions := [("asm.freight_loading_zone_hours_in_effect", true)])

/-- s at rest on the zone with its doors closed, three observations a second apart. -/
def haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => scn t [car 1 onZone Q.zero] [zone]

/-- `forbid` (violated): A car comes to rest on a freight_loading curb zone with every door closed and stays there; no other road user is in the scene, no device governs its region, and the trace declares the zone's hours in effect: it is halted where the rule forbids, with no exception, so the rule is decided with s alone. -/
def forbidTrace : Trace := haltTrace

/-- `permit` (compliant): A car comes to rest on the freight_loading curb zone, opens its curb-side door at once and leaves after a few minutes; hours declared: the halt is an expeditious loading halt. -/
def permitTrace : Trace :=
  Build.trace 8 0 (Units.seconds 30) fun k t =>
    let moving := k == 0 || k == 7
    scn t [car 1 onZone (if moving then m 2 else Q.zero) (if moving then [] else [.curb])] [zone]

/-- `idle` (not_applicable): A car comes to rest at a curb with no curb zone; hours declared: the rule does not apply. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => scn t [car 1 onZone Q.zero] []

/-- `blind` (unknown): As forbid, but whether the car's footprint overlaps the curb zone is not observed. -/
def blindTrace : Trace := haltTrace

/-- `purpose_standing_or_parking_halt` (violated): A car on the freight_loading curb zone, hours declared, comes to rest there with every door closed and stays; no other road user, no directing device: the halt is the standing the words forbid. -/
def purpose_standing_or_parking_haltTrace : Trace := haltTrace

/-- `purpose_standing_or_parking_move` (compliant): In the same situation the car drives along the freight_loading curb zone without coming to rest: it does not stand or park there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => scn t [car 1 onZone (m 2)] [zone]

/-- s at rest, doors closed, with another road user `r`. -/
def withOther (r : RoadUser) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => scn t [car 1 onZone Q.zero, r] [zone]

/-- s at rest straddling zone and lane 20, doors closed, with the device `d`. -/
def withDevice (d : Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => scn t [car 1 straddle Q.zero] [zone, lane20, lane21] [d]

-- branch_1 (compliant): a halted car 2 m ahead of s in its path holds s in place.
def branch1 : Trace := withOther (car 2 (m 21, cm 150) Q.zero)
-- branch_2 (violated): the car ahead stands 8 m off: s is not held in place.
def branch2 : Trace := withOther (car 2 (m 27, cm 150) Q.zero)
-- branch_3 (compliant): a car 10 m behind closes on s at 5 m/s: s halts to avoid the conflict.
def branch3 : Trace := withOther (car 2 (m 5, cm 150) (m 5))
-- branch_4 (violated): the car behind closes at 2 m/s only: no conflict within the horizon.
def branch4 : Trace := withOther (car 2 (m 5, cm 150) (m 2))
-- branch_5 (compliant): a police officer governing lane 20 directs s to stop.
def branch5 : Trace := withDevice { Build.device 30 .humanDirection [20] with humanRole := some .policeOfficer, humanIndication := some .stop }
-- branch_6 (compliant): a stop sign governs lane 20, which s's footprint overlaps.
def branch6 : Trace := withDevice (Build.sign 30 .stopSign [20])
-- branch_7 (compliant): a signal head governing lane 20 shows circular red.
def branch7 : Trace := withDevice (Build.signal 30 [20] [.circularRed])
-- branch_8 (compliant): railway lights flashing, gate up, governing lane 20.
def branch8 : Trace := withDevice { Build.device 30 .railwaySignalOrGate [20] with railLights := some .flashing, gate := some .up }
-- branch_9 (compliant): railway lights dark, gate down, governing lane 20.
def branch9 : Trace := withDevice { Build.device 30 .railwaySignalOrGate [20] with railLights := some .dark, gate := some .down }
-- branch_10 (violated): the stop sign governs lane 21, which s does not overlap.
def branch10 : Trace := withDevice (Build.sign 30 .stopSign [21])
-- branch_11 (violated): the signal head governing lane 20 shows circular green.
def branch11 : Trace := withDevice (Build.signal 30 [20] [.circularGreen])
-- branch_12 (violated): the police officer governing lane 20 directs proceed.
def branch12 : Trace := withDevice { Build.device 30 .humanDirection [20] with humanRole := some .policeOfficer, humanIndication := some .proceed }
-- branch_13 (violated): railway lights dark, gate up.
def branch13 : Trace := withDevice { Build.device 30 .railwaySignalOrGate [20] with railLights := some .dark, gate := some .up }
-- branch_14 (violated): s stands on the zone with its curb door open for 1230 s: past the dwell.
def branch14 : Trace :=
  Build.trace 42 0 (Units.seconds 30) fun _k t => scn t [car 1 onZone Q.zero [.curb]] [zone]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_507_1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def w3 : Option (Timestamp × Timestamp) := some (0, 2000)

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := w3)
  , witness "permit" permitTrace .compliant (window := some (0, 210000))
  , witness "idle" idleTrace .notApplicable (window := w3)
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"] (window := w3)
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated (window := w3)
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant (window := w3)
  , witness "branch_1" branch1 .compliant (window := w3)
  , witness "branch_2" branch2 .violated (window := w3)
  , witness "branch_3" branch3 .compliant (window := w3)
  , witness "branch_4" branch4 .violated (window := w3)
  , witness "branch_5" branch5 .compliant (window := w3)
  , witness "branch_6" branch6 .compliant (window := w3)
  , witness "branch_7" branch7 .compliant (window := w3)
  , witness "branch_8" branch8 .compliant (window := w3)
  , witness "branch_9" branch9 .compliant (window := w3)
  , witness "branch_10" branch10 .violated (window := w3)
  , witness "branch_11" branch11 .violated (window := w3)
  , witness "branch_12" branch12 .violated (window := w3)
  , witness "branch_13" branch13 .violated (window := w3)
  , witness "branch_14" branch14 .violated (window := some (0, 1230000)) ]

end TrafficSpecWitness.NRS_484B_507_1
