/-
  Witnesses for NRS_484B_627_2.

  Geometry (the witness's own figures; none appears in the rule). An eastbound carriageway along
  +x: a highway 100 (x from −60 m, or −10 m in branch_9, to 80 m; y −6 m … 9 m), its roadway 101
  (y −1.75 m … 5.25 m) with lane 102 (y −1.75 … 1.75) and lane 103 to its left (y 1.75 … 5.25),
  and a paved shoulder 104 (y −5 m … −1.75 m). Cars are 4.5 m × 1.8 m (half-extents 2.25, 0.9,
  0.75); trucks of branch_8 are 8 m × 2.6 m.

  s (track 1) stands at x = 0 in lane 102 (body x −2.25 … 2.25). In the forbid situation the car b
  (track 2) comes up behind it in the same lane: x −22 m at 8 m/s (closest approach in 2.75 s, at
  centre distance 0), −14 m at 5 m/s (2.8 s), −7 m at 1 m/s (no approach within the horizon; gap
  2.5 m), then halted at −6.5 m (gap 2 m) — observations 1 s apart. The witnesses that test the
  block limb alone (forbid, blind, branch_6, branch_7) name the instants after the approach as
  their window. Members of the `requiredBy` set: one small stop-sign rule (a stop sign governs the
  lane the road user occupies: halt required).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_627_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_627_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

/-- The rule-set member of the witnesses: a stop sign governing the lane a road user occupies
    requires it to halt. -/
def stopSignRule : Rule :=
  { id := "WITNESS_STOP_SIGN_HALT"
    laws := []
    binders := [ { name := "x", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "stop_sign") "d"
        (.existsRegion (.lit "lane") "l"
          (.and (.atom "dev_governs" [.var "d", .var "l"] []) (.atom "rel_occupies" [.var "x", .var "l"] [])))
    obligation := .tt
    cases :=
      [ { name := "stop", kind := .requires .halt
          shown := .cmp (.measure "kin_speed" [.var "x"]) .le (.lit Q.zero .metrePerSecond) } ] }

/-- The carriageway, its west end at `x0`. -/
def structs (x0 : Q) : List Structure :=
  [ Build.rect 100 .highway x0 (m (-6)) (m 80) (m 9)
  , Build.rect 101 .roadway x0 (cm (-175)) (m 80) (cm 525)
  , Build.lane 102 [(x0, cm (-175)), (m 80, cm (-175)), (m 80, cm 175), (x0, cm 175)] Build.east
      (left := some 103)
  , Build.lane 103 [(x0, cm 175), (m 80, cm 175), (m 80, cm 525), (x0, cm 525)] Build.east
      (right := some 102)
  , { Build.rect 104 .shoulder x0 (m (-5)) (m 80) (cm (-175)) with paved := some true } ]

def road : List Structure := structs (m (-60))

def carExt : Q × Q × Q := (cm 225, cm 90, cm 75)
def truckExt : Q × Q × Q := (cm 400, cm 130, cm 150)

def car (id : Nat) (x y : Q) (h : Vec) (v : Q) : RoadUser :=
  Build.user id [.motorVehicle] (x, y) h v carExt

/-- s, a car, recorded disabled or not. -/
def sCar (x y v : Q) (dis : Bool := false) : RoadUser :=
  { car 1 x y Build.east v with disabled := some dis }

def nth (l : List Int) (k : Nat) : Int := l.getD k 0

/-- b comes up behind s to a conflict and is held 2 m behind it. -/
def bX : List Int := [-2200, -1400, -700, -650, -650, -650]   -- cm
def bV : List Int := [8, 5, 1, 0, 0, 0]                         -- m/s
def bCar (k : Nat) (y : Q := Q.zero) : RoadUser := car 2 (cm (nth bX k)) y Build.east (mps (nth bV k))

def stopSign : Device := Build.sign 200 .stopSign [102]

/-- `forbid` (violated): s, a car recorded not disabled, is at rest in a lane of the roadway; no road user is ahead of it and no device or officer governs its lane. A car b in the same lane came up behind it, closed on it to a conflict, and is now halted with s in its path ahead, 2 m between their bodies. -/
def forbidTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sCar Q.zero Q.zero Q.zero, bCar k ]
      road
      [ ]

/-- `permit` (compliant): s, a car recorded not disabled, is at rest in a lane of the roadway with no other road user in the scene and no device governing its lane: no traffic is impeded. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sCar Q.zero Q.zero Q.zero ]
      road
      [ ]

/-- `idle` (not_applicable): s, a car, drives along a lane of the roadway at 12 m/s with a car following behind it. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sCar (m (12 * (k : Int))) Q.zero (mps 12)
      , car 2 (m (-20 + 12 * (k : Int))) Q.zero Build.east (mps 12) ]
      road
      [ ]

/-- `blind` (unknown): As forbid, but the source does not observe s's speed, so whether s is at rest is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): As forbid, but a pedestrian is crossing in s's path ahead 3 m in front of its body: the halt is necessary for safe operation. -/
def branch_1Trace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sCar Q.zero Q.zero Q.zero, bCar k
      , Build.user 3 [.pedestrian] (cm 550, cm (-100 + 40 * (k : Int))) Build.north (cm 40) (cm 25, cm 25, cm 90) ]
      road
      [ ]

/-- `branch_2` (not_applicable): As forbid, but the source records s disabled (it cannot move under its own power). -/
def branch_2Trace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sCar Q.zero Q.zero Q.zero (dis := true), bCar k ]
      road
      [ ]

/-- `branch_3` (not_applicable): As forbid, but s is halted at the stop line of its lane, which a stop sign governs, on its approach to an intersection: a rule requires s to halt there. -/
def branch_3Trace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sCar Q.zero Q.zero Q.zero, bCar k ]
      (road ++
        [ Build.rect 105 .stopLine (cm 250) (cm (-175)) (cm 280) (cm 175)
        , Build.rect 106 .intersection (m 5) (m (-6)) (m 25) (m 9) ])
      [ stopSign ]

/-- `branch_4` (not_applicable): As forbid, but s is at rest wholly on the paved shoulder, off the roadway, with b halted behind it on the shoulder. -/
def branch_4Trace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sCar Q.zero (cm (-350)) Q.zero, bCar k (cm (-350)) ]
      road
      [ ]

/-- `branch_5` (compliant): s is at rest in a lane of the roadway; a car b passes in the adjacent lane without s in its path ahead and without closing on it to a conflict. -/
def branch_5Trace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sCar Q.zero Q.zero Q.zero
      , car 2 (m (-20 + 10 * (k : Int))) (cm 350) Build.east (mps 10) ]
      road
      [ ]

/-- `branch_6` (not_applicable): As forbid, but a car c comes towards s in its own lane from ahead
    and closes on it to a conflict: the halt is necessary for safe operation (the approach limb of
    s7; c is still more than the standstill spacing away at the instants judged). -/
def branch_6Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sCar Q.zero Q.zero Q.zero, bCar k
      , car 3 (m (34 - 8 * (k : Int))) Q.zero Build.west (mps 8) ]
      road
      [ ]

/-- `branch_7` (compliant): As forbid, but b, after closing on s to a conflict, halts 6.5 m behind
    it, farther than the standstill spacing: it is not blocked at the instants judged. -/
def bX7 : List Int := [-2200, -1400, -1100, -1100, -1100, -1100]
def bV7 : List Int := [8, 5, 0, 0, 0, 0]
def branch_7Trace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sCar Q.zero Q.zero Q.zero, car 2 (cm (nth bX7 k)) Q.zero Build.east (mps (nth bV7 k)) ]
      road
      [ ]

/-- `branch_8` (compliant): s, a truck, stands in its lane; a truck b behind it, offset 2.55 m to
    the side, has s in its path ahead but its approach brings the centres no closer than 2.55 m:
    no conflict. -/
def branch_8Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ { Build.user 1 [.truck, .motorVehicle] (Q.zero, Q.zero) Build.east Q.zero truckExt with disabled := some false }
      , Build.user 2 [.truck, .motorVehicle] (m (-30 + 12 * (k : Int)), cm 255) Build.east (mps 12) truckExt ]
      road
      [ ]

/-- `branch_9` (compliant): s stands just past the start of the highway; b closes on it to a
    conflict from a private lot off the highway and halts there: b is not traffic using a highway. -/
def bX9 : List Int := [-3400, -2200, -1400, -1400, -1400, -1400]
def bV9 : List Int := [12, 8, 0, 0, 0, 0]
def branch_9Trace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sCar Q.zero Q.zero Q.zero, car 2 (cm (nth bX9 k)) Q.zero Build.east (mps (nth bV9 k)) ]
      (structs (m (-10)))
      [ ]

/-- `purpose_standing_or_parking_halt` (violated): s, a car recorded not disabled, is at rest in a lane of the roadway with no road user ahead and no device governing its lane; a car b came up behind it to a conflict and is held behind it at 2 m. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (not_applicable): The same situation, but s moves along the lane at 8 m/s ahead of b. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sCar (m (8 * (k : Int))) Q.zero (mps 8), bCar k ]
      road
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (window : Option (Timestamp × Timestamp) := none)
    (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_627_2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary
    setMembers := [stopSignRule] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := some (2000, 5000))
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"] (window := some (2000, 5000))
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .notApplicable (window := some (2000, 3000))
  , witness "branch_7" branch_7Trace .compliant (window := some (2000, 5000))
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_627_2
