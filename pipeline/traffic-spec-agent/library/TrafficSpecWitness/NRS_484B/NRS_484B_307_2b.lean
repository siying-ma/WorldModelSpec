/-
  Witnesses for NRS_484B_307_2b.

  Geometry (the witness's own figures, none of them in the rule): highway h (100) spans
  x ∈ [-60, 60], y ∈ [-12, 12]; roadway (101) x ∈ [-60, 60], y ∈ [-7, 7], an east-west road; south
  sidewalk (102) y ∈ [-12, -7], north sidewalk (103) y ∈ [7, 12]. Crosswalk k (110) crosses the
  roadway at x ∈ [-2, 3], y ∈ [-7, 7], marked, lying on h. Crosswalk k2 (111), used where a second
  crossing is needed, lies at x ∈ [3.05, 15], y ∈ [-7, -3], 5 cm east of k's east edge, on h.
  Traffic signal head g (200) directs crossing on k; pedestrian heads q (201, on k) and q2 (202, on
  k2). Pedestrian s (track 1) is a 0.6 m × 0.6 m body; vehicle v (track 2) a 4.6 m × 1.8 m body in
  the eastbound half of the roadway at y = -3.5. Instants are 1 s apart unless stated.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_2b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_2b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highwayH : Structure := Build.rect 100 .highway (m (-60)) (m (-12)) (m 60) (m 12)
def roadwayR : Structure := { Build.rect 101 .roadway (m (-60)) (m (-7)) (m 60) (m 7) with ways := some [100] }
def sidewalkS : Structure := { Build.rect 102 .sidewalk (m (-60)) (m (-12)) (m 60) (m (-7)) with ways := some [100] }
def sidewalkN : Structure := { Build.rect 103 .sidewalk (m (-60)) (m 7) (m 60) (m 12) with ways := some [100] }
def crosswalkK : Structure :=
  { Build.rect 110 .crosswalk (m (-2)) (m (-7)) (m 3) (m 7) with ways := some [100], marked := some true }
def crosswalkK2 : Structure :=
  { Build.rect 111 .crosswalk (cm 305) (m (-7)) (m 15) (m (-3)) with ways := some [100], marked := some true }

def base : List Structure := [highwayH, roadwayR, sidewalkS, sidewalkN, crosswalkK]
def withK2 : List Structure := base ++ [crosswalkK2]

/-- Traffic signal head g showing `shows`, directing crossing on the crosswalks `crossing`. -/
def headG (shows : List SignalIndication) (crossing : Option (List RegionId) := some [110]) : Device :=
  { Build.signal 200 [101] shows with governsCrossing := crossing }

/-- A pedestrian signal head in a state, with or without its countdown, directing `crossing`. -/
def pedHead (id : DeviceId) (st : PedSignalState) (cd : Bool) (crossing : List RegionId) : Device :=
  { Build.device id .pedestrianSignal [] with pedState := some st, countdown := some cd, governsCrossing := some crossing }

def bodyS : Q × Q × Q := (cm 30, cm 30, cm 90)

/-- Pedestrian s at (x, y) heading `h` at speed `v`. -/
def ped (x y : Q) (h : Vec := Build.north) (v : Q := Units.metresPerSecond 1)
    (classes : List RoadUserClass := [.pedestrian]) : RoadUser :=
  Build.user 1 classes (x, y) h v bodyS

/-- s walking north within k at x = 0, y = -4 + k. -/
def walkInK (k : Nat) : RoadUser := ped Q.zero (Q.add (m (-4)) (Q.ofInt (Int.ofNat k)))

def sc (t : Timestamp) (users : List RoadUser) (structs : List Structure) (devs : List Device) : Scene :=
  Build.scene t (some 1) users structs devs

/-- `permit` (compliant): s (ru.aggregate pedestrian) walks within crosswalk k lying on highway h; traffic signal head g directing crossing on k shows circular_green alone; no pedestrian signal head directs k; no other road user is in the scene. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [walkInK k] base [headG [.circularGreen]]

/-- `idle` (not_applicable): s walks within crosswalk k; head g directing crossing on k shows circular_red. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [walkInK k] base [headG [.circularRed]]

/-- `blind` (unknown): as in permit, but which crosswalks head g directs is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [walkInK k] base [headG [.circularGreen] none]

/-- `branch_1` (not_applicable): head g directing crossing on crosswalk k shows circular_green alone, but pedestrian signal head q directing k shows dont_walk_steady; s steps into k: another device directs otherwise. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let ys : List Q := [m (-9), m (-6), m (-4)]
    sc t [ped Q.zero (ys.getD k (m (-4)))] base
      [headG [.circularGreen], pedHead 201 .dontWalkSteady false [110]]

/-- `branch_2` (compliant): head g directing crossing on crosswalk k shows circular_green alone and pedestrian signal head q directing k shows walk; s walks within k. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [walkInK k] base [headG [.circularGreen], pedHead 201 .walk false [110]]

/-- `branch_3` (not_applicable): as branch_2, but q shows dont_walk_flashing without its countdown. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [walkInK k] base [headG [.circularGreen], pedHead 201 .dontWalkFlashing false [110]]

/-- `branch_4` (compliant): as branch_2, but q shows dont_walk_flashing with its countdown: it directs no otherwise. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [walkInK k] base [headG [.circularGreen], pedHead 201 .dontWalkFlashing true [110]]

/-- `branch_5` (not_applicable): as permit, but g shows circular_green together with a left yellow arrow: not green alone. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [walkInK k] base [headG [.circularGreen, .yellowArrow .left]]

/-- `branch_6` (not_applicable): as permit, but s walks east on the south sidewalk, clear of k. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [ped (Q.add (m 10) (Q.ofInt (Int.ofNat k))) (cm (-950)) Build.east] base [headG [.circularGreen]]

/-- `branch_7` (not_applicable): as permit, but crosswalk k is recorded as lying on no highway. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [walkInK k] [highwayH, roadwayR, sidewalkS, sidewalkN, { crosswalkK with ways := some [] }]
      [headG [.circularGreen]]

/-- `branch_8` (not_applicable): g shows circular_green alone but directs crossing on k2 only; s walks within k. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [walkInK k] withK2 [headG [.circularGreen] (some [111])]

/-- `branch_9` (compliant): g directing k shows circular_green alone; a pedestrian head showing dont_walk_steady directs k2 only, not k; s walks within k. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [walkInK k] withK2 [headG [.circularGreen], pedHead 202 .dontWalkSteady false [111]]

/-- `branch_10` (not_applicable): as permit, but the subject is a bicycle, no pedestrian. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [ped Q.zero (Q.add (m (-4)) (Q.ofInt (Int.ofNat k))) Build.north (Units.metresPerSecond 3) [.bicycle]]
      base [headG [.circularGreen]]

/-- Vehicle v in the eastbound half of the roadway at y = -3.5, heading east. -/
def vehicle (x : Q) (v : Q) : RoadUser :=
  Build.user 2 [.motorVehicle] (x, cm (-350)) Build.east v (cm 230, cm 90, cm 75)

/-- s crossing k northward from y = -5 at 1 m/s. -/
def crossingS (k : Nat) : RoadUser := ped Q.zero (Q.add (m (-5)) (Q.ofInt (Int.ofNat k)))

/-- `no_effect_1_complied` (compliant): head g directing k shows circular_green alone and pedestrian head q directing k shows walk; s crosses within k; vehicle v approaching k halts and gives s the right-of-way. -/
def no_effect_1_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [crossingS k, vehicle (m (-30)) Q.zero] base
      [headG [.circularGreen], pedHead 201 .walk false [110]]

/-- `no_effect_1_broken` (compliant): the same scene as no_effect_1_complied, but vehicle v keeps its speed into conflict with s and does not give s the right-of-way. -/
def no_effect_1_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    -- v at 10 m/s reaches x = 0 when s reaches y = -3.5 (1.5 s after the first instant)
    sc t [crossingS k, vehicle (Q.add (m (-15)) (Q.mul (m 10) (Q.ofInt (Int.ofNat k)))) (Units.metresPerSecond 10)] base
      [headG [.circularGreen], pedHead 201 .walk false [110]]

/-- q's sequence walk, dont_walk_flashing with countdown (two instants), dont_walk_steady. -/
def countdownHead (k : Nat) : Device :=
  if k == 0 then pedHead 201 .walk false [110]
  else if k ≤ 2 then pedHead 201 .dontWalkFlashing true [110]
  else pedHead 201 .dontWalkSteady false [110]

/-- `no_effect_2_complied` (compliant): head g directing k shows circular_green alone; pedestrian head q directing k shows walk, then dont_walk_flashing with its countdown, then dont_walk_steady when the countdown reaches zero; s crosses within k and leaves the roadway before the countdown reaches zero. -/
def no_effect_2_compliedTrace : Trace :=
  Build.trace 4 0 (Units.seconds 3) fun k t =>
    let ys : List Q := [m (-6), m (-2), m 3, m 10]
    sc t [ped Q.zero (ys.getD k (m 10)) Build.north (Units.metresPerSecond 2)] base
      [headG [.circularGreen], countdownHead k]

/-- `no_effect_2_broken` (compliant): the same scene as no_effect_2_complied, but s is still on the roadway within k when the countdown reaches zero. -/
def no_effect_2_brokenTrace : Trace :=
  Build.trace 4 0 (Units.seconds 3) fun k t =>
    let ys : List Q := [m (-6), m (-5), m (-4), m (-3)]
    sc t [ped Q.zero (ys.getD k (m (-3))) Build.north (cm 33)] base
      [headG [.circularGreen], countdownHead k]

/-- `no_effect_3_complied` (compliant): s walks within crosswalk k whose traffic head g shows circular_green alone and which no pedestrian head directs; at the corner s is within reach of the crossing crosswalk k2, whose pedestrian head q2 shows dont_walk_flashing without countdown; s stays within k and does not step onto k2. -/
def no_effect_3_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [ped (cm 270) (Q.add (m (-6)) (Q.mul (cm 50) (Q.ofInt (Int.ofNat k)))) Build.north (cm 50)] withK2
      [headG [.circularGreen], pedHead 202 .dontWalkFlashing false [111]]

/-- `no_effect_3_broken` (compliant): the same scene as no_effect_3_complied, but s steps from k onto k2 at the corner while its footprint still overlaps k. -/
def no_effect_3_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [ped (Q.add (cm 250) (Q.mul (cm 20) (Q.ofInt (Int.ofNat k)))) (m (-5)) Build.east (cm 20)] withK2
      [headG [.circularGreen], pedHead 202 .dontWalkFlashing false [111]]

/-- q's sequence walk (two instants), dont_walk_flashing without countdown, dont_walk_steady. -/
def noCountdownHead (k : Nat) : Device :=
  if k ≤ 1 then pedHead 201 .walk false [110]
  else if k == 2 then pedHead 201 .dontWalkFlashing false [110]
  else pedHead 201 .dontWalkSteady false [110]

/-- `no_effect_4_complied` (compliant): head g directing k shows circular_green alone; pedestrian head q directing k shows walk, then dont_walk_flashing without countdown, then dont_walk_steady; s enters k under walk and reaches the far curb before the indication turns steady. -/
def no_effect_4_compliedTrace : Trace :=
  Build.trace 4 0 (Units.seconds 3) fun k t =>
    let ys : List Q := [m (-9), m (-5), m 2, m 10]
    sc t [ped Q.zero (ys.getD k (m 10)) Build.north (Units.metresPerSecond 2)] base
      [headG [.circularGreen], noCountdownHead k]

/-- `no_effect_4_broken` (compliant): the same scene as no_effect_4_complied, but s is still on the roadway within k when the indication turns steady. -/
def no_effect_4_brokenTrace : Trace :=
  Build.trace 4 0 (Units.seconds 3) fun k t =>
    let ys : List Q := [m (-9), m (-5), m (-3), m (-1)]
    sc t [ped Q.zero (ys.getD k (m (-1))) Build.north (cm 70)] base
      [headG [.circularGreen], noCountdownHead k]

/-- `no_effect_5_complied` (compliant): s walks within crosswalk k whose traffic head g shows circular_green alone and which no pedestrian head directs; at the corner s is within reach of crosswalk k2, whose pedestrian head q2 shows dont_walk_steady; s does not step onto k2. -/
def no_effect_5_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [ped (cm 270) (Q.add (m (-6)) (Q.mul (cm 50) (Q.ofInt (Int.ofNat k)))) Build.north (cm 50)] withK2
      [headG [.circularGreen], pedHead 202 .dontWalkSteady false [111]]

/-- `no_effect_5_broken` (compliant): the same scene as no_effect_5_complied, but s steps from k onto k2 at the corner while its footprint still overlaps k. -/
def no_effect_5_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sc t [ped (Q.add (cm 250) (Q.mul (cm 20) (Q.ofInt (Int.ofNat k)))) (m (-5)) Build.east (cm 20)] withK2
      [headG [.circularGreen], pedHead 202 .dontWalkSteady false [111]]

/-- q's sequence walk (two instants), then dont_walk_steady. -/
def steadyHead (k : Nat) : Device :=
  if k ≤ 1 then pedHead 201 .walk false [110] else pedHead 201 .dontWalkSteady false [110]

/-- `no_effect_6_complied` (compliant): head g directing k shows circular_green alone; pedestrian head q directing k shows walk, then dont_walk_steady; s enters k under walk and keeps walking to the far curb. -/
def no_effect_6_compliedTrace : Trace :=
  Build.trace 4 0 (Units.seconds 3) fun k t =>
    let ys : List Q := [m (-9), m (-5), m 1, m 10]
    sc t [ped Q.zero (ys.getD k (m 10)) Build.north (Units.metresPerSecond 2)] base
      [headG [.circularGreen], steadyHead k]

/-- `no_effect_6_broken` (compliant): the same scene as no_effect_6_complied, but after the indication turns steady s stands still on the roadway within k for longer than the pause time. -/
def no_effect_6_brokenTrace : Trace :=
  Build.trace 41 0 (Units.seconds 3) fun k t =>
    if k == 0 then sc t [ped Q.zero (m (-9)) Build.north (cm 133)] base [headG [.circularGreen], steadyHead k]
    else if k == 1 then sc t [ped Q.zero (m (-5)) Build.north (cm 67)] base [headG [.circularGreen], steadyHead k]
    else sc t [ped Q.zero (m (-3)) Build.north Q.zero] base [headG [.circularGreen], steadyHead k]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_2b"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs_crossing"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "no_effect_1_complied" no_effect_1_compliedTrace .compliant
  , witness "no_effect_1_broken" no_effect_1_brokenTrace .compliant
  , witness "no_effect_2_complied" no_effect_2_compliedTrace .compliant
  , witness "no_effect_2_broken" no_effect_2_brokenTrace .compliant
  , witness "no_effect_3_complied" no_effect_3_compliedTrace .compliant
  , witness "no_effect_3_broken" no_effect_3_brokenTrace .compliant
  , witness "no_effect_4_complied" no_effect_4_compliedTrace .compliant
  , witness "no_effect_4_broken" no_effect_4_brokenTrace .compliant
  , witness "no_effect_5_complied" no_effect_5_compliedTrace .compliant
  , witness "no_effect_5_broken" no_effect_5_brokenTrace .compliant
  , witness "no_effect_6_complied" no_effect_6_compliedTrace .compliant
  , witness "no_effect_6_broken" no_effect_6_brokenTrace .compliant ]

end TrafficSpecWitness.NRS_484B_307_2b
