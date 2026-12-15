/-
  Witnesses for NRS_484B_440_1_o2.

  Geometry (every figure is the witness's own and appears nowhere in the rule). The way runs east
  along +x. A highway region (10) contains a roadway region (11, recorded on way 10) from y = 0 to
  y = 5 (narrow) or y = 12 (wide), with a thin road-edge strip on each side: 12 below y = 0 and 13
  above the roadway's left boundary. s (track 1) is a car 4.8 m long and 1.8 m wide heading east,
  doors closed, not disabled; every scene declares asm.in_business_or_residence_district false.
  - narrow: s at y = 2: right edge 2 m, left edge 3 m away; the open side is the left, clear width
    3 − 0.9 = 2.1 m, below the 3.0 m free passage width.
  - wide: s at y = 1.5: left edge 10.5 m away, clear width 9.6 m.
  Three scenes at 1 s spacing; s stands (speed 0) or moves at 10 m/s, its position following.
  Exception witnesses (not_applicable) put s on the wide roadway, where it would comply.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_440_1_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_440_1_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def outside : List (AsmId × Bool) := [("asm.in_business_or_residence_district", false)]

/-- A car, doors closed, not disabled. -/
def car (track : TrackId) (pos : Vec) (speed : Q) : RoadUser :=
  { Build.user track [.motorVehicle] pos Build.east speed (cm 240, cm 90, cm 75) with
    disabled := some false
    sig := { doorsOpen := some [] } }

def highway (yTop : Q) : Structure := Build.rect 10 .highway (m (-100)) (m (-3)) (m 200) yTop
def roadway (xEnd yTop : Q) : Structure :=
  { Build.rect 11 .roadway (m (-100)) (m 0) xEnd yTop with ways := some [10] }
def edgeR : Structure := Build.rect 12 .roadEdge (m (-100)) (cm (-20)) (m 200) (m 0)
def edgeL (y : Q) : Structure := Build.rect 13 .roadEdge (m (-100)) y (m 200) (Q.add y (cm 20))

def narrowWay : List Structure := [highway (m 8), roadway (m 200) (m 5), edgeR, edgeL (m 5)]
def wideWay : List Structure := [highway (m 15), roadway (m 200) (m 12), edgeR, edgeL (m 12)]

/-- The wide way whose roadway is an approach segment ending at x = `xEnd`, entering intersection 30. -/
def approachWay (xEnd : Q) : List Structure :=
  [ highway (m 15)
  , { roadway xEnd (m 12) with lane := some { entersIntersection := some 30 } }
  , edgeR, edgeL (m 12)
  , Build.rect 30 .intersection xEnd (m 0) (Q.add xEnd (m 20)) (m 12) ]

def sNarrow (speed : Q) (k : Nat) : RoadUser :=
  car 1 (Q.mul speed (Q.ofInt (Int.ofNat k)), m 2) speed
def sWide : RoadUser := car 1 (m 0, cm 150) (m 0)

def sceneOf (t : Timestamp) (users : List RoadUser) (structs : List Structure)
    (devices : List Device := []) : Scene :=
  Build.scene t (some 1) users structs devices (assumptions := outside)

/-- `forbid` (violated): Outside any district, s stands on the roadway of a narrow rural highway so that the clear width from its body to the far road edge is below the free passage width; not disabled; no other road user. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneOf t [sNarrow (m 0) k] narrowWay

/-- `permit` (compliant): s stands at the right edge of a wide rural roadway, the clear width to the far edge well beyond the free passage width. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => sceneOf t [sWide] wideWay

/-- `idle` (not_applicable): s drives along the narrow roadway without halting. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneOf t [sNarrow (m 10) k] narrowWay

/-- `blind` (unknown): s stands on the narrow roadway while the road edges are not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneOf t [sNarrow (m 0) k] narrowWay

/-- `branch_1` (violated): s stands on a wide roadway beside another standing vehicle abreast of it on its open side, the gap between their bodies below the free passage width. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sWide, car 2 (m 0, cm 480) (m 0)] wideWay

/-- `branch_2` (violated): s stands on the wide roadway beside a barrier abreast of it on its open
    side, 1.1 m from its body. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sWide]
      (wideWay ++ [{ Build.rect 20 .obstruction (m (-1)) (cm 350) (m 1) (cm 450) with
                      obstructionKind := some .barrier }])

/-- `branch_3` (not_applicable): s on the wide roadway is held behind a standing car 2 m ahead of
    it in its path (a queue). -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sWide, car 2 (cm 680, cm 150) (m 0)] wideWay

/-- `branch_4` (not_applicable): s on the wide roadway halts as a car closes on it from behind at
    10 m/s along its line (a conflict avoided). -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t [sWide, car 2 (m (-25 + 10 * Int.ofNat k), cm 150) (m 10)] wideWay

/-- `branch_5` (not_applicable): s on the wide roadway halts at a police officer's stop direction
    governing the roadway. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sWide] wideWay
      [{ Build.device 53 .humanDirection [11] with
          humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_6` (not_applicable): s halts 1.6 m short of the stop line of its approach, governed by
    a stop sign; the intersection is 7.6 m ahead. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sWide]
      (approachWay (m 10) ++
        [{ Build.rect 40 .stopLine (m 4) (m 0) (cm 430) (m 12) with
            entranceOf := [11], entranceObserved := true }])
      [Build.sign 50 .stopSign [11]]

/-- `branch_7` (not_applicable): s halts 1.6 m short of the crosswalk of its approach at a red
    signal; the intersection is 7.6 m ahead. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sWide]
      (approachWay (m 10) ++
        [{ Build.rect 41 .crosswalk (m 4) (m 0) (m 7) (m 12) with
            entranceOf := [11], entranceObserved := true }])
      [Build.signal 51 [11] [.circularRed]]

/-- `branch_8` (not_applicable): s halts 2.6 m short of the intersection its approach enters,
    governed by a railway signal with flashing lights (gate up). -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sWide] (approachWay (m 5))
      [{ Build.device 52 .railwaySignalOrGate [11] with
          railLights := some .flashing, gate := some .up }]

/-- `branch_9` (not_applicable): as branch_8, the railway gate down and its lights dark. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sWide] (approachWay (m 5))
      [{ Build.device 52 .railwaySignalOrGate [11] with
          railLights := some .dark, gate := some .down }]

/-- A lane (15) of the approach, under s, entering intersection 30 (the roadway ends at x = 10). -/
def approachLane : Structure :=
  Build.lane 15 [(m (-100), m 0), (m 10, m 0), (m 10, m 4), (m (-100), m 4)] Build.east
    (enters := some 30)

/-- `branch_10` (not_applicable): s halts in a lane entering the intersection, 1.6 m short of the
    lane's stop line, governed by a stop sign: the lane is the approach carrier. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sWide]
      (approachWay (m 10) ++
        [ approachLane
        , { Build.rect 40 .stopLine (m 4) (m 0) (cm 430) (m 4) with
            entranceOf := [15], entranceObserved := true } ])
      [Build.sign 50 .stopSign [15]]

/-- `branch_11` (compliant): as branch_10, but the stop sign and the stop line are recorded for the
    roadway beneath s's lane; the lane s occupies enters the intersection, so the roadway is no
    approach carrier and the halt is not excepted; the wide roadway leaves free passage. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sWide]
      (approachWay (m 10) ++
        [ approachLane
        , { Build.rect 40 .stopLine (m 4) (m 0) (cm 430) (m 12) with
            entranceOf := [11], entranceObserved := true } ])
      [Build.sign 50 .stopSign [11]]

/-- `purpose_standing_or_parking_halt` (violated): The forbid scene: s standing on the narrow roadway, the clear width beside it below the free passage width. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneOf t [sNarrow (m 0) k] narrowWay

/-- `purpose_standing_or_parking_move` (not_applicable): The same situation with s moving along the narrow roadway. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneOf t [sNarrow (m 10) k] narrowWay

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_440_1_o2"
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
  , witness "blind" blindTrace (.unknown []) ["st.road_edge"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "branch_11" branch_11Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_440_1_o2
