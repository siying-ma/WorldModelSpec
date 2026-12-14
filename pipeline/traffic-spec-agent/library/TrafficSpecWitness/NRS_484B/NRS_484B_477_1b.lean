/-
  Witnesses for NRS_484B_477_1b.

  Geometry (the witness's own figures, nowhere in the rule). Every alley runs east along the x axis,
  from x = −50 m to x = 50 m; its road edges are 0.2 m strips just outside its sides.
  - Narrow alley (region 10): y ∈ [−2.5, 2.5] m, edges 11 (left, y ∈ [2.5, 2.7]) and 12 (right,
    y ∈ [−2.7, −2.5]). `s` (track 1), a motor vehicle 4.5 m × 1.8 m heading east, stands at the
    origin: each edge lies 2.5 m from its reference point, 1.6 m from its body side, below 10 ft
    (3.048 m) on both sides.
  - Wide alley: y ∈ [−6, 6] m, edges at y ∈ [6, 6.2] and [−6.2, −6]: 10.1 m or more beside a body
    standing on the centre line.
  Every trace is three scenes one second apart; the declarations are asm.local_alley_ordinance
  false and asm.in_business_district false unless stated. Other bodies are motor vehicles of the
  same size (track 2). The exception witnesses (branch_5 … branch_11) put `s` at rest in the narrow
  alley of `forbid` with one exception of DEF-NRS-484A-260 present; an approach lane 20
  (x ∈ [−50, end], the alley's width) enters intersection 30 just ahead.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_477_1b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_477_1b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asms (business : Bool := false) : List (AsmId × Bool) :=
  [("asm.local_alley_ordinance", false), ("asm.in_business_district", business)]

def car (track : TrackId) (pos : Vec) (heading : Vec) (speed : Q) : RoadUser :=
  Build.user track [.motorVehicle] pos heading speed (cm 225, cm 90, cm 75)

/-- The narrow alley and its two edges. -/
def narrowAlley : List Structure :=
  [ Build.rect 10 .alley (m (-50)) (cm (-250)) (m 50) (cm 250)
  , Build.rect 11 .roadEdge (m (-50)) (cm 250) (m 50) (cm 270)
  , Build.rect 12 .roadEdge (m (-50)) (cm (-270)) (m 50) (cm (-250)) ]

/-- The wide alley and its two edges. -/
def wideAlley : List Structure :=
  [ Build.rect 10 .alley (m (-50)) (m (-6)) (m 50) (m 6)
  , Build.rect 11 .roadEdge (m (-50)) (m 6) (m 50) (cm 620)
  , Build.rect 12 .roadEdge (m (-50)) (cm (-620)) (m 50) (m (-6)) ]

/-- `s` standing at the origin of the narrow alley. -/
def sAtRest : RoadUser := car 1 (m 0, m 0) Build.east Q.zero

/-- A three-scene trace of the narrow alley with `s` at rest and the given extras. -/
def narrowWith (others : List RoadUser) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) (sAtRest :: others) (narrowAlley ++ structures) devices
      (assumptions := asms)

/-- `forbid` (violated): The trace declares asm.in_business_district false and asm.local_alley_ordinance false; s is at rest in the middle of a narrow alley, the lateral offsets of the road edges on both sides less its half width below the literal; no other road user is in the scene and no officer or device governs its region. -/
def forbidTrace : Trace := narrowWith [] [] []

/-- `permit` (compliant): Same declarations and alley; s drives through the narrow alley at a speed above p.halt_speed_tolerance. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (Q.add (m (-3)) (m (3 * (k : Int))), m 0) Build.east (Units.metresPerSecond 3) ]
      narrowAlley [] (assumptions := asms)

/-- `idle` (not_applicable): Same declarations; s is at rest against one edge of a wide alley, the width to the other edge beyond the literal. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 0, cm (-490)) Build.east Q.zero ]
      wideAlley [] (assumptions := asms)

/-- `blind` (unknown): Same declarations; s is at rest in the alley and the boundaries of the road edges are not recorded, so the width left is unknown. -/
def blindTrace : Trace := narrowWith [] [] []

/-- `branch_1` (violated): Same declarations; s is at rest beside one edge of an alley whose width would otherwise suffice, but another car at rest lies abreast on the other side, its lateral surface gap to s below the literal. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 0, cm (-490)) Build.east Q.zero    -- right side: edge 0.2 m from the body
      , car 2 (m 0, m (-1)) Build.east Q.zero ]     -- left side: abreast, lateral gap 2.1 m
      wideAlley [] (assumptions := asms)

/-- `branch_2` (not_applicable): The trace declares asm.in_business_district true; s is at rest in the middle of a narrow alley. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ sAtRest ] narrowAlley [] (assumptions := asms true)

/-- `branch_3` (violated): s at rest on the centre line of the wide alley; an obstruction abreast on
    its left 1.1 m from its body, a car at rest abreast on its right 1.2 m from its body. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ sAtRest, car 2 (m 0, m (-3)) Build.east Q.zero ]
      (wideAlley ++ [ Build.rect 50 .obstruction (m (-1)) (m 2) (m 1) (m 3) ])
      [] (assumptions := asms)

/-- `branch_4` (violated): s at rest against the left edge of the wide alley; an obstruction abreast
    on its right 1.0 m from its body. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 0, cm 490) Build.east Q.zero ]
      (wideAlley ++ [ Build.rect 50 .obstruction (m (-1)) (m 2) (m 1) (m 3) ])
      [] (assumptions := asms)

/-- `branch_5` (compliant): forbid, with a car at rest in s's path 2 m ahead of its body (a queue). -/
def branch_5Trace : Trace := narrowWith [ car 2 (cm 650, m 0) Build.east Q.zero ] [] []

/-- `branch_6` (compliant): forbid, with a car 12 m ahead driving towards s at 5 m/s (a conflict). -/
def branch_6Trace : Trace := narrowWith [ car 2 (m 12, m 0) Build.west (Units.metresPerSecond 5) ] [] []

/-- `branch_7` (compliant): forbid, the alley's surface recorded as a roadway, which a police officer
    directing stop governs. -/
def branch_7Trace : Trace :=
  narrowWith [] [ Build.rect 13 .roadway (m (-50)) (cm (-250)) (m 50) (cm 250) ]
    [ { Build.device 60 .humanDirection [13] with
        humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- The approach lane 20 up to `x1`, entering intersection 30 from `x1` to `x1 + 15`. -/
def approach (x1 : Int) : List Structure :=
  [ Build.lane 20 [(m (-50), cm (-250)), (m x1, cm (-250)), (m x1, cm 250), (m (-50), cm 250)]
      Build.east (enters := some 30)
  , Build.rect 30 .intersection (m x1) (cm (-250)) (m (x1 + 15)) (cm 250) ]

/-- A stop line or crosswalk across the alley from `x0` to `x1` (cm), marking the listed carriers. -/
def mark (id : RegionId) (kind : StructureKind) (x0 x1 : Int) (marks : List RegionId) : Structure :=
  { Build.rect id kind (cm x0) (cm (-250)) (cm x1) (cm 250) with
    entranceOf := marks, entranceObserved := true }

/-- `branch_8` (compliant): forbid, s on lane 20 halted 2.75 m before the stop line recorded for it,
    a stop sign governing the lane. -/
def branch_8Trace : Trace :=
  narrowWith [] (approach 10 ++ [ mark 40 .stopLine 500 530 [20] ]) [ Build.sign 61 .stopSign [20] ]

/-- `branch_9` (compliant): forbid, s halted 3.75 m before the crosswalk recorded for lane 20, a
    signal governing the intersection showing circular red. -/
def branch_9Trace : Trace :=
  narrowWith [] (approach 10 ++ [ mark 41 .crosswalk 600 900 [20] ]) [ Build.signal 62 [30] [.circularRed] ]

/-- `branch_10` (compliant): forbid, s halted 3.75 m before the intersection, the stop line and
    crosswalk of the scene recorded as marking no carrier, a stop sign governing the intersection. -/
def branch_10Trace : Trace :=
  narrowWith []
    (approach 6 ++ [ mark 40 .stopLine 3000 3030 [], mark 41 .crosswalk 3100 3400 [] ])
    [ Build.sign 61 .stopSign [30] ]

/-- `branch_11` (compliant): forbid, s halted 2.75 m before the stop line recorded for lane 20, a
    signal governing the lane showing circular yellow. -/
def branch_11Trace : Trace :=
  narrowWith [] (approach 10 ++ [ mark 40 .stopLine 500 530 [20] ]) [ Build.signal 62 [20] [.circularYellow] ]

/-- `branch_12` (violated): forbid, s on lane 20 entering intersection 30, 7.75 m before it; the
    alley's surface is also recorded as roadway 13, an approach segment entering 30, whose stop line
    lies 2.75 m ahead of s; no mark is recorded for lane 20; a stop sign governs both. The lane decides
    the approach, and the roadway beneath it is no approach carrier. -/
def branch_12Trace : Trace :=
  narrowWith []
    (approach 10 ++
      [ { Build.rect 13 .roadway (m (-50)) (cm (-250)) (m 10) (cm 250) with
          lane := some { entersIntersection := some 30 } }
      , mark 40 .stopLine 500 530 [13] ])
    [ Build.sign 61 .stopSign [20, 13] ]

/-- `purpose_standing_or_parking_halt` (violated): The external situation of the forbid scenario, alone in the scene: s is at rest at the place the rule governs. -/
def purpose_standing_or_parking_haltTrace : Trace := forbidTrace

/-- `purpose_standing_or_parking_move` (compliant): The same scene as purpose_standing_or_parking_halt, s moving through the place at a speed above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace := permitTrace

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_477_1b"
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
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_477_1b
