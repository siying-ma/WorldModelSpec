/-
  Witnesses for LVMC_11_52_130_A15.

  Geometry (the witness's own figures; none appears in the rule). World frame +x east, +y north.
  - Lane 100: an eastbound lane, x 0..40, y -2..2 (x 0..25 where it enters intersection 103).
  - s (track 1): a motor vehicle, half-extents 2 × 1 × 0.75 m, at rest at (20, 0) heading east
    (body x 18..22) unless stated.
  - b (track 2): a motor vehicle of the same size at rest at (14.5, 0) behind s: s in its path ahead,
    a 1.5 m gap between the bodies (bound 4 m).
  - Stop line 101 (x 24..24.3), crosswalk 102 (x 24..27), intersection 103 (x 25..40) or railway
    crossing 104 (x 25..28): each 2–3 m from s's front (bound 5 m).
  - Pedestrians (half-extents 0.25 × 0.25 × 0.9 m) stand 0.75 m from s's side (bound 1.5 m).
  - branch_2: motorist m at (0, 0) east at 10 m/s, pedestrian c at (20, 4) south at 2 m/s: they meet
    at (20, 0) after 2 s (horizon 3 s, clearance 2.5 m); s at rest at (15, 3), heading west, lies on
    the line between them; c is recorded not visible from m.
  - The set member for s5 is a small rule requiring a halt where a flagger directs a stop over a
    travel region the vehicle occupies; only branch_12 has a flagger.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A15
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A15

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

def vehicleAgg : String := "DEF-NRS-484A-320::vehicle"

/-- The set member s5 reads: a flagger's stop direction over a travel region the vehicle occupies
    requires it to halt. -/
def flaggerHalt : Rule :=
  { id := "W_FLAGGER_HALT"
    laws := []
    binders := [{ name := "x", cls := .atom "ru_aggregate" [.var "x", .lit vehicleAgg] [] }]
    applicability :=
      .existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_human_direction_role" [.var "d", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "dev_governs" [.var "d", .var "r"] []) (.atom "rel_occupies" [.var "x", .var "r"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "x"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "halt", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "x"] [.param "p.halt_speed_tolerance"] } ] }

def car (id : TrackId) (x y : Q) (h : Vec) (spd : Q) : RoadUser :=
  Build.user id [.motorVehicle] (x, y) h spd (m 2, m 1, cm 75)

def walker (id : TrackId) (x y : Q) (h : Vec) (spd : Q) : RoadUser :=
  Build.user id [.pedestrian] (x, y) h spd (cm 25, cm 25, cm 90)

def closedDoors (u : RoadUser) : RoadUser := Build.withSignals u fun g => { g with doorsOpen := some [] }

/-- s at rest at (20, 0), b at rest behind it with a 1.5 m gap. -/
def sAtRest : RoadUser := car 1 (m 20) (m 0) Build.east Q.zero
def bHeld : RoadUser := car 2 (cm 1450) (m 0) Build.east Q.zero

def lane (x1 : Int) (enters : Option RegionId := none) : Structure :=
  Build.lane 100 [(m 0, m (-2)), (m x1, m (-2)), (m x1, m 2), (m 0, m 2)] Build.east (enters := enters)

def stopLine : Structure :=
  { Build.rect 101 .stopLine (m 24) (m (-2)) (cm 2430) (m 2) with entranceOf := [100], entranceObserved := true }
def entranceCrosswalk : Structure :=
  { Build.rect 102 .crosswalk (m 24) (m (-2)) (m 27) (m 2) with entranceOf := [100], entranceObserved := true }
def junction : Structure := Build.rect 103 .intersection (m 25) (m (-10)) (m 40) (m 10)
def railCrossing : Structure := Build.rect 104 .railwayCrossing (m 25) (m (-2)) (m 28) (m 2)

def police : Device :=
  { Build.device 200 .humanDirection [100] with humanRole := some .policeOfficer, humanIndication := some .stop }
def flagger : Device :=
  { Build.device 205 .humanDirection [100] with humanRole := some .flagger, humanIndication := some .stop }
def stopSign : Device := Build.sign 201 .stopSign [100]
def redSignal : Device := Build.signal 202 [100] [.circularRed]
def railFlashing : Device :=
  { Build.device 203 .railwaySignalOrGate [100] with railLights := some .flashing, gate := some .up }
def railGateDown : Device :=
  { Build.device 204 .railwaySignalOrGate [100] with railLights := some .dark, gate := some .down }

/-- s and b at rest in lane-side geometry, with the given structures and devices, three instants. -/
def queueTrace (extra : List RoadUser) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) ([sAtRest, bHeld] ++ extra) structures devices

/-- `forbid` (violated): s, a vehicle, at rest in a travel lane with nothing in its path ahead; b, a vehicle behind it in the same lane, at rest with s directly in its path ahead and the gap between their bodies within p.queue_standstill_gap; no device or officer governs the lane; no rule requires s to halt: violated -/
def forbidTrace : Trace := queueTrace [] [lane 40] []

/-- `permit` (compliant): the same lane, s moving at a speed well above p.halt_speed_tolerance with b following it: compliant -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    let ki : Int := k
    Build.scene t (some 1)
      [ car 1 (cm (2000 + 150 * ki)) (m 0) Build.east (mps 3)
      , car 2 (cm (1000 + 400 * ki)) (m 0) Build.east (mps 8) ]
      [ lane 40 ]
      [ ]

/-- `idle` (not_applicable): s at rest at the curb of a roadway, no other road user in the scene: no obstruction, hazard or visual obstruction arises: not_applicable -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 20) (m 3) Build.east Q.zero ]
      [ Build.rect 106 .roadway (m 0) (m (-4)) (m 40) (m 4) ]
      [ ]

/-- `blind` (unknown): s at rest in a lane with b at rest behind it with s in b's path ahead, but the source supplies no gap between their bodies and no other condition holds: unknown -/
def blindTrace : Trace := queueTrace [] [lane 40] []

/-- Crosswalk 102 across s at (20, 0): x 18..22; a pedestrian at rest at (20, 2), 0.75 m off s's side. -/
def acrossCrosswalk : Structure := Build.rect 102 .crosswalk (m 18) (m (-4)) (m 22) (m 4)

/-- `branch_1` (violated): s at rest with its footprint on a crosswalk, a pedestrian beside it on the crosswalk within p.pedestrian_yield_clearance and not in s's path ahead: violated -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun _k t =>
    Build.scene t (some 1)
      [ sAtRest, walker 3 (m 20) (m 2) Build.north Q.zero ]
      [ acrossCrosswalk ]
      [ ]

/-- `branch_2` (violated): s at rest at the curb near a junction; a moving vehicle m and a pedestrian c converge within p.conflict_horizon to below p.conflict_clearance, c is not visible from m and s lies across the line between them: violated -/
def branch_2Trace : Trace :=
  Build.trace 2 0 (Units.milliseconds 200) fun k t =>
    let ki : Int := k
    Build.withRelations
      (Build.scene t (some 1)
        [ car 1 (m 15) (m 3) Build.west Q.zero
        , car 3 (cm (200 * ki)) (m 0) Build.east (mps 10)
        , walker 4 (m 20) (cm (400 - 40 * ki)) Build.south (mps 2) ]
        [ ]
        [ ])
      [ Build.relation 3 4 fun r => { r with visible := some false } ]

/-- `branch_3` (not_applicable): s at rest in a lane behind another vehicle at rest directly in its path ahead within p.queue_standstill_gap, with b held behind s: necessary to avoid conflict: not_applicable -/
def branch_3Trace : Trace := queueTrace [car 3 (cm 2550) (m 0) Build.east Q.zero] [lane 40] []

-- branch_4 (not_applicable): the forbid queue, a police officer directing stop over the lane s occupies.
def branch_4Trace : Trace := queueTrace [] [lane 40] [police]
-- branch_5 (not_applicable): the queue, a stop sign governing the lane, s 2 m short of its stop line.
def branch_5Trace : Trace := queueTrace [] [lane 40, stopLine] [stopSign]
-- branch_6 (not_applicable): the queue, a signal head showing circular red over the lane, s 2 m short of the crosswalk marking its entrance.
def branch_6Trace : Trace := queueTrace [] [lane 40, entranceCrosswalk] [redSignal]
-- branch_7 (not_applicable): the queue, a stop sign governing the lane, s 3 m short of the intersection the lane enters, no line.
def branch_7Trace : Trace := queueTrace [] [lane 25 (some 103), junction] [stopSign]
-- branch_8 (not_applicable): the queue, a railway signal flashing over the lane, s 2 m short of the stop line marking it.
def branch_8Trace : Trace := queueTrace [] [lane 40, stopLine] [railFlashing]
-- branch_9 (not_applicable): the queue, a railway gate down (lights dark) over the lane, s 2 m short of the stop line marking it.
def branch_9Trace : Trace := queueTrace [] [lane 40, stopLine] [railGateDown]
-- branch_10 (not_applicable): the queue, a railway signal flashing over the lane, s 3 m short of the railway crossing, no line.
def branch_10Trace : Trace := queueTrace [] [lane 40, railCrossing] [railFlashing]
-- branch_11 (not_applicable): the queue, a railway gate down (lights dark) over the lane, s 3 m short of the railway crossing, no line.
def branch_11Trace : Trace := queueTrace [] [lane 40, railCrossing] [railGateDown]
-- branch_12 (not_applicable): the queue, a flagger directing stop over the lane: the set member requires s to halt (s5).
def branch_12Trace : Trace := queueTrace [] [lane 40] [flagger]

-- branch_13 (violated): s at rest with its body on a sidewalk, a pedestrian on the sidewalk 0.75 m from it.
def branch_13Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 20) (cm 350) Build.east Q.zero, walker 3 (m 20) (cm 550) Build.east Q.zero ]
      [ Build.rect 106 .roadway (m 0) (m (-4)) (m 40) (m 3), Build.rect 105 .sidewalk (m 0) (m 3) (m 40) (m 6) ]
      [ ]

-- branch_14 (violated): s at rest at the curb of a roadway, a pedestrian standing in the roadway 1 m from its side, on no crosswalk (one lies 12 m ahead).
def branch_14Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 20) (cm 250) Build.east Q.zero, walker 3 (m 20) (cm 25) Build.east Q.zero ]
      [ Build.rect 106 .roadway (m 0) (m (-4)) (m 40) (m 4), Build.rect 102 .crosswalk (m 34) (m (-4)) (m 38) (m 4) ]
      [ ]

/-- `purpose_standing_or_parking_halt` (violated): s at rest with doors closed on a crosswalk, a pedestrian beside it within p.pedestrian_yield_clearance and not in its path ahead: violated -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun _k t =>
    Build.scene t (some 1)
      [ closedDoors sAtRest, walker 3 (m 20) (m 2) Build.north Q.zero ]
      [ acrossCrosswalk ]
      [ ]

/-- `purpose_standing_or_parking_move` (compliant): the same scene, s moving across the crosswalk at a speed well above p.halt_speed_tolerance: compliant -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    let ki : Int := k
    Build.scene t (some 1)
      [ closedDoors (car 1 (cm (1900 + 100 * ki)) (m 0) Build.east (mps 2)), walker 3 (m 20) (m 2) Build.north Q.zero ]
      [ acrossCrosswalk ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A15"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [flaggerHalt] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.surface_gap", "kin.extent"]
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
  , witness "branch_11" branch_11Trace .notApplicable
  , witness "branch_12" branch_12Trace .notApplicable
  , witness "branch_13" branch_13Trace .violated
  , witness "branch_14" branch_14Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A15
