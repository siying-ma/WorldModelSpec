/-
  Witnesses for NRS_486_351_1.

  Geometry (the witness's own figures; none appears in the rule). Lanes are 4 m wide strips from
  x = 0 to x = 200 m. The two-lane eastbound carriageway: lane 10 (y 4..8, ordinal 1, right
  neighbour 11) and lane 11 (y 0..4, ordinal 2, left neighbour 10), two lanes in the direction.
  The motorcycle s (track 1) is 2 m long and 0.8 m wide; the cars (tracks 2, 3) are 4.6 m long and
  1.8 m wide. Three instants one second apart; every road user moves east at 10 m/s from x = 40
  unless stated otherwise, so the bodies keep their relative places.
  - forbid: s on the lane line (y = 4, footprint y 3.6..4.4, on both lanes), car 2 at y = 6 in
    lane 10 (left of s), car 3 at y = 2 in lane 11 (right of s), all abreast (same x).
  - permit: s within lane 11 at y = 2.8, 20 m behind the two cars (no longitudinal overlap).
  - idle: s is a car in lane 10, abreast of cars in lane 11.
  - blind: the forbid scene, occupancy stated; heading, bearing and overlap masked.
  - branch_1: the forbid scene, the police-duty fact declared true.
  - branch_2: s alone in lane 11.
  - branch_3: s rides west against the lanes' direction within lane 10 only (y = 5), car 3 on its
    right in lane 10 (y = 6.8), car 2 on its left (y = 3.2, footprint 2.3..4.1, on both lanes):
    the lanes are neighbours (lane 11's left neighbour is lane 10) and s straddles nothing.
  - branch_4: an eastbound lane 10 (y 4..8) and a westbound lane 12 (y 0..4), each the only lane of
    its direction, no neighbour recorded: s straddles the centre between them, abreast of car 2 in
    lane 10 and of a stationary westbound car 3 in lane 12.
  - branch_5: three eastbound lanes 20 (y 8..12), 21 (y 4..8), 22 (y 0..4); s within the middle
    lane, abreast of car 2 in lane 20 and car 3 in lane 22: the two cars' lanes are not neighbours
    and s overlaps neither.
  - branch_6: the forbid scene with a bicycle (no vehicle of the aggregate) in place of car 3.
-/
import TrafficSpec.Rules.NRS_486.NRS_486_351_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_486_351_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def factId : FactId := "fact.driven_by_police_officer_on_duty"

/-- An axis-aligned box as a polygon, corners in centimetres. -/
def box (x0 y0 x1 y1 : Int) : List Vec :=
  [(cm x0, cm y0), (cm x1, cm y0), (cm x1, cm y1), (cm x0, cm y1)]

def motoExt : Q × Q × Q := (m 1, cm 40, cm 70)
def carExt : Q × Q × Q := (cm 230, cm 90, cm 80)
def bikeExt : Q × Q × Q := (cm 90, cm 30, cm 80)
def v10 : Q := Units.metresPerSecond 10

/-- x position (cm) at instant k, moving east at 10 m/s from x0 (m). -/
def xAt (x0 : Int) (k : Nat) : Q := cm (x0 * 100 + 1000 * (k : Int))
/-- x position (cm) at instant k, moving west at 10 m/s from x0 (m). -/
def xWest (x0 : Int) (k : Nat) : Q := cm (x0 * 100 - 1000 * (k : Int))

/-- The two-lane eastbound carriageway. -/
def twoLanes : List Structure :=
  [ Build.lane 10 (box 0 400 20000 800) Build.east none (some 11) (some 1) (some 2)
  , Build.lane 11 (box 0 0 20000 400) Build.east (some 10) none (some 2) (some 2) ]

def factFalse : List DeclaredFact := [Build.fact factId [1] false]
def factTrue : List DeclaredFact := [Build.fact factId [1] true]

/-- The forbid users: s on the lane line, car 2 on its left, car 3 on its right, abreast. -/
def forbidUsers (k : Nat) : List RoadUser :=
  [ Build.user 1 [.motorcycle] (xAt 40 k, cm 400) Build.east v10 motoExt
  , Build.user 2 [.motorVehicle] (xAt 40 k, cm 600) Build.east v10 carExt
  , Build.user 3 [.motorVehicle] (xAt 40 k, cm 200) Build.east v10 carExt ]

/-- `forbid` (violated): s, a motorcycle, rides on the line between lanes L1 and L2, same-direction neighbours, abreast of a car v1 in L1 on its left and a car v2 in L2 on its right; the source declares fact.driven_by_police_officer_on_duty false for s. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (forbidUsers k) twoLanes [] (facts := factFalse)

/-- `permit` (compliant): s rides within L2 wholly behind the car v2 and not abreast of any vehicle; the fact is declared false. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (xAt 20 k, cm 280) Build.east v10 motoExt
      , Build.user 2 [.motorVehicle] (xAt 40 k, cm 600) Build.east v10 carExt
      , Build.user 3 [.motorVehicle] (xAt 40 k, cm 200) Build.east v10 carExt ]
      twoLanes [] (facts := factFalse)

/-- `idle` (not_applicable): s, a car (neither motorcycle nor moped), travels in L1 abreast of other cars. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (xAt 40 k, cm 600) Build.east v10 carExt
      , Build.user 2 [.motorVehicle] (xAt 40 k, cm 200) Build.east v10 carExt
      , Build.user 3 [.motorVehicle] (xAt 50 k, cm 200) Build.east v10 carExt ]
      twoLanes []

/-- `blind` (unknown): s rides abreast of a car in L1 and a car in L2, neighbouring lanes, but the bearing of the cars from s is not observed; the fact is declared false. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (forbidUsers k) twoLanes []
      (occupies := some [(1, 10), (1, 11), (2, 10), (3, 11)]) (facts := factFalse)

/-- `branch_1` (not_applicable): The forbid scene, but the source declares fact.driven_by_police_officer_on_duty true for s. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (forbidUsers k) twoLanes [] (facts := factTrue)

/-- `branch_2` (compliant): s rides alone on a multilane highway; no other vehicle is in the scene; the fact is declared false. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (xAt 40 k, cm 200) Build.east v10 motoExt ]
      twoLanes [] (facts := factFalse)

/-- `branch_3` (violated): s rides west within one lane between a car on its left (partly in the
    neighbouring lane) and a car on its right; the lanes are recorded neighbours (left side). -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (xWest 60 k, cm 500) Build.west v10 motoExt
      , Build.user 2 [.motorVehicle] (xWest 60 k, cm 320) Build.west v10 carExt
      , Build.user 3 [.motorVehicle] (xWest 60 k, cm 680) Build.west v10 carExt ]
      twoLanes [] (facts := factFalse)

/-- `branch_4` (violated): s straddles the centre between an eastbound and a westbound lane (no
    recorded neighbours), abreast of a car in each. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (cm (4800 + 200 * (k : Int)), cm 400) Build.east (Units.metresPerSecond 2) motoExt
      , Build.user 2 [.motorVehicle] (cm (4800 + 200 * (k : Int)), cm 600) Build.east (Units.metresPerSecond 2) carExt
      , Build.user 3 [.motorVehicle] (m 50, cm 200) Build.west Q.zero carExt ]
      [ Build.lane 10 (box 0 400 20000 800) Build.east none none (some 1) (some 1)
      , Build.lane 12 (box 0 0 20000 400) Build.west none none (some 1) (some 1) ]
      [] (facts := factFalse)

/-- `branch_5` (compliant): s within the middle of three lanes, abreast of cars in the outer two
    lanes, which are not neighbours and which s does not overlap. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (xAt 40 k, cm 600) Build.east v10 motoExt
      , Build.user 2 [.motorVehicle] (xAt 40 k, cm 1000) Build.east v10 carExt
      , Build.user 3 [.motorVehicle] (xAt 40 k, cm 200) Build.east v10 carExt ]
      [ Build.lane 20 (box 0 800 20000 1200) Build.east none (some 21) (some 1) (some 3)
      , Build.lane 21 (box 0 400 20000 800) Build.east (some 20) (some 22) (some 2) (some 3)
      , Build.lane 22 (box 0 0 20000 400) Build.east (some 21) none (some 3) (some 3) ]
      [] (facts := factFalse)

/-- `branch_6` (compliant): the forbid scene with a bicycle, no vehicle of the aggregate, on the right. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorcycle] (xAt 40 k, cm 400) Build.east v10 motoExt
      , Build.user 2 [.motorVehicle] (xAt 40 k, cm 600) Build.east v10 carExt
      , Build.user 3 [.bicycle] (xAt 40 k, cm 200) Build.east v10 bikeExt ]
      twoLanes [] (facts := factFalse)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_486_351_1"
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
  , witness "blind" blindTrace (.unknown []) ["rel.bearing", "kin.heading", "rel.longitudinal_overlap"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant ]

end TrafficSpecWitness.NRS_486_351_1
