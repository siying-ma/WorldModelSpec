/-
  Witnesses for NRS_484B_513.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - highway 10: x ∈ [-100, 100], y ∈ [-12, 12]; lane 11: x ∈ [-100, 100], y ∈ [-2, 2], heading east.
  - curb zone 12 (kind per witness): x ∈ [-10, 10], y ∈ [-3.5, -2], at the lane's south edge.
  - s (track 1), a bus or a taxicab, at (0, -1) heading east; the bus 12 m × 2.5 m, its footprint
    y ∈ [-2.25, 0.25], so it overlaps the highway, the lane and the curb zone. At rest (speed 0)
    unless stated; doors closed (`doorsOpen := some []`) unless stated.
  - Other road users (track 2) and devices (ids 20…) as each witness states.
  - Scenes every second from t = 0; the short traces judge t ∈ [0, 2] s, the long-dwell one
    t ∈ [65, 70] s (the loading window being 60 s).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_513
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_513

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The subject: a road user of `cls` at (0, -1) heading east at `speed`, doors open on `doors`. -/
def subj (cls : List RoadUserClass) (speed : Q) (doors : List DoorSide := []) : RoadUser :=
  let u := Build.user 1 cls (m 0, m (-1)) Build.east speed (m 6, cm 125, cm 160)
  { u with sig := { u.sig with doorsOpen := some doors } }

def highway : Structure := Build.rect 10 .highway (m (-100)) (m (-12)) (m 100) (m 12)
def lane : Structure := Build.rect 11 .lane (m (-100)) (m (-2)) (m 100) (m 2)
def curbZone (k : CurbZoneKind) : Structure :=
  { Build.rect 12 .curbZone (m (-10)) (cm (-350)) (m 10) (m (-2)) with curbKind := some k }

def road : List Structure := [highway, lane]

/-- A scene at `t`, the business-district assumption declared `inBD`. -/
def sc (t : Timestamp) (users : List RoadUser) (structs : List Structure) (devs : List Device := [])
    (inBD : Bool := true) : Scene :=
  Build.scene t (some 1) users structs devs (assumptions := [("asm.in_business_district", inBD)])

def tr (n : Nat) (f : Nat → Timestamp → Scene) : Trace := Build.trace n 0 (Units.seconds 1) f

/-- A standing-or-parking rule the `lawful` operator ranges over in these witnesses: no road user
    stands on a curb zone of kind no_stopping. -/
def memberNoStoppingZone : Rule :=
  { id := "member_no_stopping_zone"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability := .tt
    obligation :=
      .not (.existsRegion (.lit "curb_zone") "z"
        (.and (.atom "rel_occupies" [.var "s", .var "z"] [])
              (.atom "st_curb_zone_kind" [.var "z", .lit "no_stopping"] [])))
    purposes := [.standingOrParking] }

/-- `forbid` (violated): A bus comes to rest on a highway lane in a business district (assumption declared), away from any curb zone, with its doors closed; no other road user and no directing device: decided with s alone. -/
def forbidTrace : Trace :=
  tr 3 fun _k t => sc t [subj [.bus] Q.zero] road

/-- `permit` (compliant): A bus comes to rest on a bus_stop curb zone of the highway in a business district: excepted at the bus stop. -/
def permitTrace : Trace :=
  tr 3 fun _k t => sc t [subj [.bus] Q.zero] (road ++ [curbZone .busStop])

/-- `idle` (not_applicable): A bus comes to rest on a highway, but the trace does not lie in a business district (asm.in_business_district declared false): the rule does not apply. -/
def idleTrace : Trace :=
  tr 3 fun _k t => sc t [subj [.bus] Q.zero] road (inBD := false)

/-- `blind` (unknown): As forbid, but the bus's speed is not observed, so whether it is at rest is unknown. -/
def blindTrace : Trace :=
  tr 3 fun _k t => sc t [subj [.bus] Q.zero] road

/-- `branch_1` (violated): A taxicab comes to rest on a bus_stop curb zone in a business district with doors closed: a bus stop excepts a bus only, respectively. -/
def branch_1Trace : Trace :=
  tr 3 fun _k t => sc t [subj [.taxicab] Q.zero] (road ++ [curbZone .busStop])

/-- `branch_2` (compliant): a taxicab at rest on a taxicab_stand curb zone: excepted at its stand. -/
def branch_2Trace : Trace :=
  tr 3 fun _k t => sc t [subj [.taxicab] Q.zero] (road ++ [curbZone .taxicabStand])

/-- `branch_3` (compliant): a bus at rest in the lane, curb door open for 3 s, complying with the
    standing-or-parking rules: expeditious loading. -/
def branch_3Trace : Trace :=
  tr 3 fun _k t => sc t [subj [.bus] Q.zero [.curb]] road

/-- `branch_4` (violated): a bus at rest in the lane with its curb door open for 70 s: past the
    passenger time, no longer expeditious loading. -/
def branch_4Trace : Trace :=
  tr 71 fun _k t => sc t [subj [.bus] Q.zero [.curb]] road

/-- `branch_5` (violated): a bus at rest with its curb door open on a no_stopping curb zone: the
    loading halt breaks a standing-or-parking rule. -/
def branch_5Trace : Trace :=
  tr 3 fun _k t => sc t [subj [.bus] Q.zero [.curb]] (road ++ [curbZone .noStopping])

/-- A car at rest in s's path ahead, its rear 2 m from s's front. -/
def carAhead : RoadUser :=
  Build.user 2 [.motorVehicle] (cm 1025, m (-1)) Build.east Q.zero (cm 225, cm 90, cm 75)

/-- `branch_6` (compliant): a bus at rest queued 2 m behind a car at rest in its path ahead. -/
def branch_6Trace : Trace :=
  tr 3 fun _k t => sc t [subj [.bus] Q.zero, carAhead] road

/-- A motorcycle passing s on its left at 3 m/s, centres 2 m apart laterally. -/
def passing (k : Nat) : RoadUser :=
  Build.user 2 [.motorcycle] (m (-6 + 3 * (k : Int)), m 1) Build.east (Units.metresPerSecond 3)
    (cm 110, cm 40, cm 70)

/-- `branch_7` (compliant): a bus at rest while a motorcycle closes on it, to pass 2 m centre to
    centre within the conflict horizon. -/
def branch_7Trace : Trace :=
  tr 3 fun k t => sc t [subj [.bus] Q.zero, passing k] road

/-- `branch_8` (compliant): a bus at rest at a police officer's stop direction governing its lane. -/
def branch_8Trace : Trace :=
  tr 3 fun _k t => sc t [subj [.bus] Q.zero] road
    [{ Build.device 20 .humanDirection [11] with
        humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_9` (compliant): a bus at rest at a stop sign governing its lane. -/
def branch_9Trace : Trace :=
  tr 3 fun _k t => sc t [subj [.bus] Q.zero] road [Build.sign 21 .stopSign [11]]

/-- `branch_10` (compliant): a bus at rest at a signal head showing circular red over its lane. -/
def branch_10Trace : Trace :=
  tr 3 fun _k t => sc t [subj [.bus] Q.zero] road [Build.signal 22 [11] [.circularRed]]

/-- `branch_11` (compliant): a bus at rest at a railway signal flashing, its gate up. -/
def branch_11Trace : Trace :=
  tr 3 fun _k t => sc t [subj [.bus] Q.zero] road
    [{ Build.device 23 .railwaySignalOrGate [11] with railLights := some .flashing, gate := some .up }]

/-- `branch_12` (compliant): a bus at rest at a railway gate down, its lights dark. -/
def branch_12Trace : Trace :=
  tr 3 fun _k t => sc t [subj [.bus] Q.zero] road
    [{ Build.device 23 .railwaySignalOrGate [11] with railLights := some .dark, gate := some .down }]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := some (0, 2000)) : Scenario :=
  { name := name
    rule := "NRS_484B_513"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary
    setMembers := [memberNoStoppingZone] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .violated (window := some (65000, 70000))
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .compliant ]

end TrafficSpecWitness.NRS_484B_513
