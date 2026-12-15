/-
  Witnesses for NRS_484B_208_1.

  Geometry (the witness's own figures, none of them in the rule). An eastbound carriageway of three
  lanes, each 3.6 m wide, from x = -300 m to x = 900 m: lane 11 (ordinal 1, the leftmost, y 7.2 …
  10.8 m, a broken white line on its right), lane 12 (ordinal 2, y 3.6 … 7.2 m) and lane 13
  (ordinal 3, y 0 … 3.6 m). Every lane lies on the highway region 1 and on the controlled-access
  region 2 (both rectangles covering the carriageway). A maximum speed limit sign (65 mph,
  29.06 m/s) governs the lanes. Bodies are 5 m long and 2 m wide.

  The subject (track 1) drives east along y = 9 m in lane 11 at 22 m/s from x = 0; the follower
  (track 2), a motor vehicle, drives behind it in lane 11 at 27 m/s from x = -100 m (still 40 m
  behind at the last instant). Twelve observations, one per second (0 … 11 s); the continuation
  window is 8 s, so the forbid scene is judged from 8 s on. The trace declares the scene outside
  any city (assumption false) and no highway works by the subject (fact false).

  Split geometry (some branches): lanes 11 and 12 end at x = 100 m and continue as lanes 15 and 16
  (ordinals 1 and 2); the subject crosses into lane 15 at 5 s, the follower (22.5 m/s, from
  x = -12 m) just after; a device or a designation on the first segment only lifts the duty for the
  first five observations.

  Not-applicable branches: an exception holds at every observation. Compliant branches 18 … 31:
  an exception holds for the first five observations (0 … 4 s) and then lapses, so at every judged
  observation after it the situation has held for less than the continuation window.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_208_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_208_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n
def umps (n : Int) : Q := Units.micrometresPerSecond n

-- Binders ↦ tracks: s ↦ 1

def hwyId : RegionId := 1
def caId : RegionId := 2
def l1Id : RegionId := 11
def l2Id : RegionId := 12
def l3Id : RegionId := 13
def l1bId : RegionId := 15
def l2bId : RegionId := 16
def obsId : RegionId := 21
def ixId : RegionId := 31

def body : Q × Q × Q := (cm 250, m 1, cm 75)

/-- Position along x after k seconds at speed v from x0. -/
def xAt (x0 v : Q) (k : Nat) : Q := Q.add x0 (Q.mul v (Q.ofInt (Int.ofNat k)))

def laneS (id : RegionId) (kind : StructureKind) (x0 x1 y0 y1 : Q) (left right : Option RegionId)
    (ord : Nat) (markL markR : Option (MarkingType × MarkingColour))
    (rc : Option ReservedClass) (leadsTo : Option (List RegionId) := none) : Structure :=
  { id := id
    kind := kind
    boundary := some [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
    lane := some { direction := some Build.east
                   leftNeighbour := left
                   rightNeighbour := right
                   ordinalFromLeft := some ord
                   countInDirection := some 3
                   leadsTo := leadsTo
                   markingLeft := markL
                   markingRight := markR
                   width := some (cm 360) }
    ways := some [hwyId, caId]
    reservedClass := rc }

structure Cfg where
  n : Nat := 12
  split : Bool := false
  sSpeed : Q := mps 22
  sClasses : List RoadUserClass := [.motorVehicle]
  sOccupants : Option Nat := none
  follower : Bool := true
  bSpeed : Nat → Q := fun _ => mps 27
  bX : Nat → Q := fun k => xAt (m (-100)) (mps 27) k
  others : Nat → List RoadUser := fun _ => []
  leftKind : StructureKind := .lane
  leftClass : Option ReservedClass := none
  extraStructures : List Structure := []
  extraDevices : Nat → List Device := fun _ => []
  city : Bool := false
  works : Bool := false
  official : Nat → Option Bool := fun _ => none
  intents : Nat → List DeclaredIntent := fun _ => []
  civil : Option CivilTime := none

def white : Option (MarkingType × MarkingColour) := some (.broken, .white)

def lanesOf (c : Cfg) : List Structure :=
  if c.split then
    [ laneS l1Id c.leftKind (m (-300)) (m 100) (cm 720) (cm 1080) none (some l2Id) 1
        (some (.solid, .yellow)) white c.leftClass (some [l1bId])
    , laneS l1bId .lane (m 100) (m 900) (cm 720) (cm 1080) none (some l2bId) 1
        (some (.solid, .yellow)) white none
    , laneS l2Id .lane (m (-300)) (m 100) (cm 360) (cm 720) (some l1Id) (some l3Id) 2
        white white none (some [l2bId])
    , laneS l2bId .lane (m 100) (m 900) (cm 360) (cm 720) (some l1bId) (some l3Id) 2
        white white none
    , laneS l3Id .lane (m (-300)) (m 900) (m 0) (cm 360) none none 3
        white (some (.solid, .white)) none ]
  else
    [ laneS l1Id c.leftKind (m (-300)) (m 900) (cm 720) (cm 1080) none (some l2Id) 1
        (some (.solid, .yellow)) white c.leftClass
    , laneS l2Id .lane (m (-300)) (m 900) (cm 360) (cm 720) (some l1Id) (some l3Id) 2
        white white none
    , laneS l3Id .lane (m (-300)) (m 900) (m 0) (cm 360) (some l2Id) none 3
        white (some (.solid, .white)) none ]

def structuresOf (c : Cfg) : List Structure :=
  [ Build.rect hwyId .highway (m (-300)) (m (-3)) (m 900) (m 14)
  , Build.rect caId .controlledAccess (m (-300)) (m (-3)) (m 900) (m 14) ]
  ++ lanesOf c ++ c.extraStructures

def devicesOf (c : Cfg) (k : Nat) : List Device :=
  [ Build.speedLimit 101 (if c.split then [l1Id, l1bId, l2Id, l2bId, l3Id] else [l1Id, l2Id, l3Id])
      (Units.mph 65) .maximum ] ++ c.extraDevices k

def subjectUser (c : Cfg) (k : Nat) : RoadUser :=
  { Build.user 1 c.sClasses (xAt (m 0) c.sSpeed k, cm 900) Build.east c.sSpeed body with
    occupants := c.sOccupants }

def followerUser (c : Cfg) (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (c.bX k, cm 900) Build.east (c.bSpeed k) body

def sceneOf (c : Cfg) (k : Nat) (t : Timestamp) : Scene :=
  Build.scene t (some 1)
    ([subjectUser c k] ++ (if c.follower then [followerUser c k] else []) ++ c.others k)
    (structuresOf c)
    (devicesOf c k)
    (env := { civilTime := c.civil })
    (assumptions := [("asm.within_city_or_town_limits", c.city)])
    (intents := c.intents k)
    (facts := [Build.fact "fact.highway_works_on_region" [1] c.works [hwyId]] ++
      (match c.official k with
       | some v => [Build.fact "fact.on_official_business" [1] v]
       | none => []))

def traceOf (c : Cfg) : Trace :=
  Build.trace c.n 0 (Units.seconds 1) fun k t => sceneOf c k t

/-- A road user in lane 12 starting at x0, at speed v. -/
def inLane2 (x0 v : Q) (k : Nat) : RoadUser :=
  Build.user 3 [.motorVehicle] (xAt x0 v k, cm 540) Build.east v body

/-- A road user in lane 13 starting at x0, at speed v. -/
def inLane3 (x0 v : Q) (k : Nat) : RoadUser :=
  Build.user 4 [.motorVehicle] (xAt x0 v k, cm 180) Build.east v body

/-- The split geometry, with the follower keeping close behind the subject. -/
def splitCfg : Cfg :=
  { split := true
    bSpeed := fun _ => umps 22500000
    bX := fun k => xAt (m (-12)) (umps 22500000) k }

/-- The first five observations. -/
def early (k : Nat) : Bool := k ≤ 4

def obstructionUntil60 (kind : ObstructionKind) (prot : Option Bool) : Structure :=
  { Build.rect obsId .obstruction (m (-50)) (cm 450) (m 60) (cm 650) with
    obstructionKind := some kind, isProtected := prot }

def hovZoneSign : Device :=
  Build.zoneSign 102 [l1Id] .highOccupancyLane false
    (some { windows := [{ weekdays := [0, 1, 2, 3, 4, 5, 6] }], minOccupancy := some 2 })

def civilNoon : CivilTime := { year := 2026, month := 12, day := 7, weekday := 0, minuteOfDay := 600 }

def intersectionAhead : Structure :=
  { Build.rect ixId .intersection (m 850) (m (-3)) (m 880) (m 14) with ways := some [hwyId] }

def leftTurnIntent (v : Bool) : DeclaredIntent :=
  { vehicle := 1, target := ixId, values := [("int.left_turn", v)] }

/-- `forbid` (violated): On a controlled-access highway with three painted-marked lanes in the subject's direction, the subject motor vehicle holds the leftmost lane below the maximum shown by the speed limit sign governing that lane, while a faster motor vehicle follows it immediately behind in that lane. The right neighbour lane is empty and unobstructed, no device or officer closes it, the subject declares no left turn, is no emergency vehicle and has no works record, the lane is no high-occupancy lane, and the trace declares the scene outside any city or town. The situation has lasted longer than the continuation window. -/
def forbidTrace : Trace := traceOf {}

/-- `permit` (compliant): As forbid, but the faster motor vehicle has only just closed up behind the subject, so the conditions have held for less than the continuation window at the judged observation. -/
def permitTrace : Trace :=
  traceOf { bSpeed := fun k => if k ≤ 5 then mps 22 else mps 27
            bX := fun k => if k ≤ 5 then xAt (m (-100)) (mps 22) k else xAt (m 10) (mps 27) (k - 5) }

/-- `idle` (not_applicable): The subject travels alone in the leftmost lane of the controlled-access highway below the posted maximum; no other road user is in the scene, so no motor vehicle follows it. -/
def idleTrace : Trace := traceOf { follower := false }

/-- `blind` (unknown): As forbid, but the subject's speed is not observed, so whether it travels below the posted limit and slower than its follower is unknown. -/
def blindTrace : Trace := traceOf {}

/-- `branch_1` (not_applicable): As forbid, but a vehicle travels abreast of the subject in the right neighbour lane, so traffic makes it necessary to stay in the leftmost lane. -/
def branch_1Trace : Trace := traceOf { others := fun k => [inLane2 (m 0) (mps 22) k] }

/-- `branch_2` (not_applicable): As forbid, but the trace declares the scene within the geographical limits of a city. -/
def branch_2Trace : Trace := traceOf { city := true }

/-- `branch_3` (not_applicable): As forbid, but the subject is passing alongside a slower vehicle in the right neighbour lane, travelling the same way. -/
def branch_3Trace : Trace := traceOf { others := fun k => [inLane2 (m 15) (mps 17) k] }

/-- `branch_4` (not_applicable): As forbid, but a lane control signal governing the right neighbour lane shows red_x. -/
def branch_4Trace : Trace :=
  traceOf { extraDevices := fun _ =>
              [{ Build.device 103 .laneControlSignal [l2Id] with laneControl := some .redX }] }

/-- `branch_5` (not_applicable): A vehicle travels 20 m ahead of the subject in the right neighbour lane at its speed: not abreast, nearer than the critical gap. -/
def branch_5Trace : Trace := traceOf { others := fun k => [inLane2 (m 20) (mps 22) k] }

/-- `branch_6` (not_applicable): Slow traffic: subject 0.5 m/s, follower 1 m/s, a vehicle abreast in the right neighbour lane 1.6 m beside the subject (beyond the 1 m covered over the critical gap): abreast only. -/
def branch_6Trace : Trace :=
  traceOf { sSpeed := umps 500000
            bSpeed := fun _ => mps 1
            bX := fun k => xAt (m (-15)) (mps 1) k
            others := fun k => [inLane2 (m 0) (umps 500000) k] }

/-- `branch_7` (not_applicable): A barrier lies along the right neighbour lane beside the subject. -/
def branch_7Trace : Trace :=
  traceOf { extraStructures :=
              [{ Build.rect obsId .obstruction (m (-50)) (cm 450) (m 400) (cm 650) with
                 obstructionKind := some .barrier }] }

/-- `branch_8` (not_applicable): A bare (unprotected) hose lies along the right neighbour lane beside the subject. -/
def branch_8Trace : Trace :=
  traceOf { extraStructures :=
              [{ Build.rect obsId .obstruction (m (-50)) (cm 450) (m 400) (cm 650) with
                 obstructionKind := some .hose, isProtected := some false }] }

/-- `branch_9` (not_applicable): A closed-to-traffic sign governs the right neighbour lane. -/
def branch_9Trace : Trace :=
  traceOf { extraDevices := fun _ =>
              [{ Build.device 104 .regulatorySign [l2Id] with
                 code := some .closedToTraffic, conditions := some {} }] }

/-- `branch_10` (not_applicable): Temporary traffic control (cones) governs the right neighbour lane. -/
def branch_10Trace : Trace :=
  traceOf { extraDevices := fun _ => [Build.device 105 .temporaryTrafficControl [l2Id]] }

/-- `branch_11` (not_applicable): A police officer stops traffic in the right neighbour lane. -/
def branch_11Trace : Trace :=
  traceOf { extraDevices := fun _ =>
              [{ Build.device 106 .humanDirection [l2Id] (some (m 300, cm 540)) with
                 humanRole := some .policeOfficer, humanIndication := some .stop }] }

/-- `branch_12` (not_applicable): An intersection lies ahead on the highway and the subject declares a left turn there. -/
def branch_12Trace : Trace :=
  traceOf { extraStructures := [intersectionAhead]
            intents := fun _ => [leftTurnIntent true] }

/-- `branch_13` (not_applicable): The leftmost lane is a high-occupancy lane, its zone sign's conditions (two occupants, every day) hold, and the subject carries two occupants. -/
def branch_13Trace : Trace :=
  traceOf { leftKind := .reservedLane
            leftClass := some .highOccupancy
            sOccupants := some 2
            civil := some civilNoon
            extraDevices := fun _ => [hovZoneSign] }

/-- `branch_14` (not_applicable): The source records the subject engaged in maintenance work on the highway. -/
def branch_14Trace : Trace := traceOf { works := true }

/-- `branch_15` (not_applicable): The subject is an authorized emergency vehicle on official business. -/
def branch_15Trace : Trace :=
  traceOf { sClasses := [.motorVehicle, .emergencyVehicle], official := fun _ => some true }

/-- `branch_16` (not_applicable): A speed limit beacon governing the leftmost lane is dark, so the posted maximum is not in effect. -/
def branch_16Trace : Trace :=
  traceOf { extraDevices := fun _ =>
              [{ Build.device 107 .speedLimitBeacon [l1Id] with flashing := some false }] }

/-- `branch_17` (not_applicable): The subject slowly passes, abreast, a slightly slower vehicle in the third lane; the right neighbour lane stays empty. -/
def branch_17Trace : Trace :=
  traceOf { others := fun k => [inLane3 (cm 250) (umps 21500000) k] }

/-- `branch_18` (compliant): A declared left turn at the intersection ahead for the first five observations, then withdrawn. -/
def branch_18Trace : Trace :=
  traceOf { extraStructures := [intersectionAhead]
            intents := fun k => [leftTurnIntent (early k)] }

/-- `branch_19` (compliant): The speed limit beacon of the leftmost lane is dark for five observations, then flashes. -/
def branch_19Trace : Trace :=
  traceOf { extraDevices := fun k =>
              [{ Build.device 107 .speedLimitBeacon [l1Id] with flashing := some (!early k) }] }

/-- `branch_20` (violated): As forbid, with a flashing beacon on the leftmost lane and a second speed limit sign (a minimum) governing only the right neighbour lane: the maximum is the only sign of the leftmost lane and in effect. -/
def branch_20Trace : Trace :=
  traceOf { extraDevices := fun _ =>
              [ { Build.device 107 .speedLimitBeacon [l1Id] with flashing := some true }
              , Build.speedLimit 108 [l2Id] (Units.mph 40) .minimum ] }

/-- `branch_21` (compliant): Split geometry; the first leftmost segment is a high-occupancy lane whose conditions hold for the subject (two occupants); the second is not. -/
def branch_21Trace : Trace :=
  traceOf { splitCfg with
            leftKind := .reservedLane
            leftClass := some .highOccupancy
            sOccupants := some 2
            civil := some civilNoon
            extraDevices := fun _ => [hovZoneSign] }

/-- `branch_22` (compliant): A vehicle abreast in the right neighbour lane at the start falls back at 10 m/s; beyond the critical gap from the sixth observation. -/
def branch_22Trace : Trace := traceOf { others := fun k => [inLane2 (m 0) (mps 10) k] }

/-- `branch_23` (compliant): Slow traffic as branch_6; the vehicle abreast pulls ahead at 5 m/s after 4 s, no longer abreast from the seventh observation. -/
def branch_23Trace : Trace :=
  traceOf { sSpeed := umps 500000
            bSpeed := fun _ => mps 1
            bX := fun k => xAt (m (-15)) (mps 1) k
            others := fun k =>
              if early k then [inLane2 (m 0) (umps 500000) k]
              else [Build.user 3 [.motorVehicle] (xAt (m 2) (mps 5) (k - 4), cm 540) Build.east (mps 5) body] }

/-- `branch_24` (compliant): A barrier along the right neighbour lane ends at x = 60 m; the subject is beyond the critical gap from it from the sixth observation. -/
def branch_24Trace : Trace := traceOf { extraStructures := [obstructionUntil60 .barrier none] }

/-- `branch_25` (compliant): As branch_24 with a bare hose. -/
def branch_25Trace : Trace := traceOf { extraStructures := [obstructionUntil60 .hose (some false)] }

/-- `branch_26` (compliant): The lane control signal of the right neighbour lane shows red_x for five observations, then a green down arrow. -/
def branch_26Trace : Trace :=
  traceOf { extraDevices := fun k =>
              [{ Build.device 103 .laneControlSignal [l2Id] with
                 laneControl := some (if early k then .redX else .greenDownArrow) }] }

/-- `branch_27` (compliant): Split geometry; a closed-to-traffic sign governs the first right-neighbour segment only. -/
def branch_27Trace : Trace :=
  traceOf { splitCfg with
            extraDevices := fun _ =>
              [{ Build.device 104 .regulatorySign [l2Id] with
                 code := some .closedToTraffic, conditions := some {} }] }

/-- `branch_28` (compliant): Split geometry; temporary traffic control governs the first right-neighbour segment only. -/
def branch_28Trace : Trace :=
  traceOf { splitCfg with extraDevices := fun _ => [Build.device 105 .temporaryTrafficControl [l2Id]] }

/-- `branch_29` (compliant): A police officer stops traffic in the right neighbour lane for five observations, then waves it on. -/
def branch_29Trace : Trace :=
  traceOf { extraDevices := fun k =>
              [{ Build.device 106 .humanDirection [l2Id] (some (m 300, cm 540)) with
                 humanRole := some .policeOfficer
                 humanIndication := some (if early k then .stop else .proceed) }] }

/-- `branch_30` (compliant): The subject passes, abreast, a vehicle at 20 m/s in the third lane for five observations, then draws ahead of it. -/
def branch_30Trace : Trace := traceOf { others := fun k => [inLane3 (m 4) (mps 20) k] }

/-- `branch_31` (compliant): The subject, an authorized emergency vehicle, is on official business for five observations, then the source records it off its run. -/
def branch_31Trace : Trace :=
  traceOf { sClasses := [.motorVehicle, .emergencyVehicle], official := fun k => some (early k) }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := some (0, 11000)) : Scenario :=
  { name := name
    rule := "NRS_484B_208_1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := some (8000, 11000))
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"] (window := some (8000, 11000))
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "branch_11" branch_11Trace .notApplicable
  , witness "branch_12" branch_12Trace .notApplicable
  , witness "branch_13" branch_13Trace .notApplicable
  , witness "branch_14" branch_14Trace .notApplicable
  , witness "branch_15" branch_15Trace .notApplicable
  , witness "branch_16" branch_16Trace .notApplicable
  , witness "branch_17" branch_17Trace .notApplicable
  , witness "branch_18" branch_18Trace .compliant
  , witness "branch_19" branch_19Trace .compliant
  , witness "branch_20" branch_20Trace .violated (window := some (8000, 11000))
  , witness "branch_21" branch_21Trace .compliant
  , witness "branch_22" branch_22Trace .compliant
  , witness "branch_23" branch_23Trace .compliant
  , witness "branch_24" branch_24Trace .compliant
  , witness "branch_25" branch_25Trace .compliant
  , witness "branch_26" branch_26Trace .compliant
  , witness "branch_27" branch_27Trace .compliant
  , witness "branch_28" branch_28Trace .compliant
  , witness "branch_29" branch_29Trace .compliant
  , witness "branch_30" branch_30Trace .compliant
  , witness "branch_31" branch_31Trace .compliant ]

end TrafficSpecWitness.NRS_484B_208_1
