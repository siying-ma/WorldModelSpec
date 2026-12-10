/-
  Witnesses for NRS_484B_450_1l.

  Geometry (every figure is the witness's own and appears nowhere in the rule): an eastbound road,
  +x east, +y north. Highway 10 spans y ∈ [-3, 10]; the right curb is road edge 11, a strip
  y ∈ [-0.3, 0] lying on highway 10. Lane 12 (curb lane) spans y ∈ [0, 3.5], lane 13 y ∈ [3.5, 7].
  Every car is 4.5 m long and 1.8 m wide (half extents 2.25 / 0.9 / 0.75), heading east.
  v (track 2) stands at (0, 1): its body spans y ∈ [0.1, 1.9], its reference point 1.0 m left of
  the curb (offset −1.0 against p.pull_over_edge_offset 1.5). s (track 1) stands at (0, 3.3): its
  body spans y ∈ [2.4, 4.2], 0.5 m beside v (against p.free_passage_width 3.0), fully abreast
  (overlap 4.5 m), on v's left while the curb is on v's right.
  Junction variants (branch_6–8): lanes 12/13 end at the intersection 100; a stop line 101 spans
  x ∈ [4, 4.3], a crosswalk 102 x ∈ [5, 9], the intersection starts at x = 9 (or x = 5 where there
  is neither); s's front is at x = 2.25, so the line is 1.75 m, the crosswalk 2.75 m and the
  intersection 6.75 m (or 2.75 m) away, against p.stop_point_tolerance 5.0.
  The s6 exception ("in compliance with law") reads `setMembers`: a small rule requiring a halt
  where a flagger's direction stop governs a travel region the vehicle occupies.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1l
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1l

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A car heading east. -/
def car (t : TrackId) (x y : Q) (speed : Q) : RoadUser :=
  Build.user t [.motorVehicle] (x, y) Build.east speed (cm 225, cm 90, cm 75)

/-- The road: highway, right curb, two eastbound lanes ending at `laneEnd`, entering `enters`. -/
def road (laneEnd : Q) (enters : Option RegionId) : List Structure :=
  [ Build.rect 10 .highway (m (-60)) (m (-3)) (m 60) (m 10)
  , { Build.rect 11 .roadEdge (m (-60)) (cm (-30)) (m 60) (m 0) with ways := some [10] }
  , Build.lane 12 [(m (-60), m 0), (laneEnd, m 0), (laneEnd, cm 350), (m (-60), cm 350)] Build.east
      (left := some 13) (enters := enters)
  , Build.lane 13 [(m (-60), cm 350), (laneEnd, cm 350), (laneEnd, m 7), (m (-60), m 7)] Build.east
      (right := some 12) (enters := enters) ]

def plainRoad : List Structure := road (m 60) none

/-- The junction: lanes ending at `x0`, intersection 100 from `x0`; optionally a stop line and a
    crosswalk, each with the carriers whose entrance it marks. -/
def junction (x0 : Q) (line : Option (List RegionId)) (walk : Option (List RegionId)) : List Structure :=
  road x0 (some 100)
    ++ [ Build.rect 100 .intersection x0 (m 0) (Q.add x0 (m 15)) (m 7) ]
    ++ (match line with
        | some es => [ { Build.rect 101 .stopLine (cm 400) (m 0) (cm 430) (m 7) with
                          entranceOf := es, entranceObserved := true } ]
        | none => [])
    ++ (match walk with
        | some es => [ { Build.rect 102 .crosswalk (m 5) (m 0) (m 9) (m 7) with
                          entranceOf := es, entranceObserved := true } ]
        | none => [])

/-- v at the curb, s beside it, both at rest. -/
def parkedPair : List RoadUser := [ car 1 (m 0) (cm 330) Q.zero, car 2 (m 0) (m 1) Q.zero ]

def human (id : DeviceId) (role : HumanRole) : Device :=
  { Build.device id .humanDirection [13] with humanRole := some role, humanIndication := some .stop }

def still (users : List RoadUser) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) users structures devices

/-- `forbid` (violated): v, a car, stands at the right curb; s, a car, stands abreast v on its left, 0.5 m between their bodies; no third road user is in the scene and no device or officer directs s: double parked, violated. -/
def forbidTrace : Trace := still parkedPair plainRoad []

/-- `permit` (compliant): s drives past v at 8 m/s, abreast it on its left: on the highway side but not at rest. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 250) fun k t =>
    Build.scene t (some 1)
      [ car 1 (Q.add (m (-2)) (m (2 * k))) (cm 330) (Units.metresPerSecond 8), car 2 (m 0) (m 1) Q.zero ]
      plainRoad []

/-- `idle` (not_applicable): s stands in its lane with no other road user in the scene: no vehicle stands at the edge beside it, and the verdict is decided. -/
def idleTrace : Trace := still [ car 1 (m 0) (cm 330) Q.zero ] plainRoad []

/-- `blind` (unknown): As in forbid, but v's speed is not observed: whether v is stopped is unknown. -/
def blindTrace : Trace := Build.masked (Build.manifest ["kin.speed"]) forbidTrace

/-- `purpose_standing_or_parking_halt` (violated): The forbid situation: s comes to rest abreast v on v's highway side and stays there, no exception holding: it double parks, violated. -/
def purpose_standing_or_parking_haltTrace : Trace := still parkedPair plainRoad []

/-- `purpose_standing_or_parking_move` (compliant): The same situation with s creeping forward abreast v, faster than the halt tolerance: it neither stops, stands nor parks there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (Q.add (cm (-50)) (cm (50 * k))) (cm 330) (cm 50), car 2 (m 0) (m 1) Q.zero ]
      plainRoad []

/-- `branch_1` (not_applicable): v moves along the curb lane at 5 m/s while s stands abreast it on its left: v is not stopped or parked. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 200) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m 0) (cm 330) Q.zero, car 2 (Q.add (m (-1)) (m k)) (m 1) (Units.metresPerSecond 5) ]
      plainRoad []

/-- `branch_2` (compliant): As in forbid, with a police officer whose direction stop governs s's lane: halted in compliance with the officer's directions. -/
def branch_2Trace : Trace := still parkedPair plainRoad [ human 200 .policeOfficer ]

/-- `branch_3` (compliant): As in forbid, with a flagger whose direction stop governs s's lane: no
    officer directs s, but a rule of the law (the witness's member) requires its halt. -/
def branch_3Trace : Trace := still parkedPair plainRoad [ human 201 .flagger ]

/-- `branch_4` (compliant): As in forbid, with a car u at rest 2.5 m ahead of s in s's lane: s is
    held in place by the road user directly in its path. -/
def branch_4Trace : Trace := still (parkedPair ++ [ car 3 (m 7) (cm 330) Q.zero ]) plainRoad []

/-- `branch_5` (compliant): As in forbid, with a car u closing on s from behind at 10 m/s in s's
    lane, reaching it within 2.5 s: a conflicting course the halt is judged against. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      (parkedPair ++ [ car 3 (Q.add (m (-25)) (m (5 * k))) (cm 330) (Units.metresPerSecond 10) ])
      plainRoad []

/-- `branch_6` (compliant): As in forbid at a junction approach, a stop sign governing s's lanes and
    s 1.75 m short of the stop line marking their entrance: halted at the stop sign. -/
def branch_6Trace : Trace :=
  still parkedPair (junction (m 9) (some [12, 13]) (some [])) [ Build.sign 300 .stopSign [12, 13] ]

/-- `branch_7` (compliant): As in forbid at a junction approach, a red signal governing s's lanes and
    s 2.75 m short of the crosswalk marking their entrance (no stop line): halted at the red light. -/
def branch_7Trace : Trace :=
  still parkedPair (junction (m 9) none (some [12, 13])) [ Build.signal 301 [12, 13] [.circularRed] ]

/-- `branch_8` (compliant): As in forbid, a red signal governing s's lanes, no stop line or crosswalk,
    s 2.75 m short of the intersection: halted at the red light before the intersection. -/
def branch_8Trace : Trace :=
  still parkedPair (junction (m 5) none none) [ Build.signal 301 [12, 13] [.circularRed] ]

/-- The member the s6 exception ranges over: a halt a flagger's direction stop requires. -/
def flaggerStop : Rule :=
  { id := "W_flagger_stop"
    laws := []
    binders := [ { name := "s", cls := .atom "ru_aggregate" [.var "s", .lit "DEF-NRS-484A-320::vehicle"] [] } ]
    applicability :=
      .existsDevice (.lit "human_direction") "d" (.and
        (.atom "dev_human_direction_role" [.var "d", .lit "flagger"] [])
        (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
          (.existsRegion (.lit "travel_region") "r" (.and
            (.atom "dev_governs" [.var "d", .var "r"] [])
            (.atom "rel_occupies" [.var "s", .var "r"] [])))))
    obligation := TrafficSpec.Rules.NRS_484B_450_1l.atRest "s"
    cases := [ { name := "flagger_stop", kind := .requires .halt,
                 shown := TrafficSpec.Rules.NRS_484B_450_1l.atRest "s" } ] }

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
    setMembers := [flaggerStop] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1l
