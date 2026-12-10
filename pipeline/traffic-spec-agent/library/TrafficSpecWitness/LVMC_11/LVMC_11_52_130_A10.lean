/-
  Witnesses for LVMC_11_52_130_A10.

  Geometry (the witness's own figures, nowhere in the rule):
  - a highway region (10) x ∈ [-60, 60], y ∈ [-3, 10]; its road edge (11), a strip
    y ∈ [-0.2, 0] lying on it; the curb lane (12) y ∈ [0, 3] and the street-side lane (13)
    y ∈ [3, 6.5], both x ∈ [-60, 5], heading east.
  - b (track 2), a motor vehicle at (0, 1.1), half extents 2.4 × 0.9: body y ∈ [0.2, 2.0], 0.2 m
    from the edge (reach 0.6).
  - s (track 1), a motor vehicle at (0, 4) when halted, same extents: body y ∈ [3.1, 4.9], gap to
    b 1.1 m (bound 1.5), 3.1 m from the edge, overlap with b 4.8 m; doors closed. When moving it
    runs east at 5 m/s from x = -2 (bodies overlap at the first two instants).
  - marks at lane 13's entrance: stop line (40) x ∈ [4.7, 5] (2.3 m from s's front), crosswalk
    (41) x ∈ [3, 5] (0.6 m), intersection (42) x ∈ [5, 20] (2.6 m), railway crossing (43)
    x ∈ [6, 9] (3.6 m); tolerance 5.
  - queued vehicle (track 3) at (7.5, 4) at rest: 2.7 m ahead of s's front (bound 4).
  Three instants, 1 s apart.

  Set members: `flaggerHalt`, a small rule of this witness whose case requires a halt where a
  flagger directs stop over a travel region the road user occupies; it holds only in branch_4.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A10
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A10

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A set member: a flagger directing stop over a region the road user occupies requires a halt. -/
def flaggerHalt : Rule :=
  { id := "WITNESS_FLAGGER_STOP_HALT"
    laws := ["WITNESS-FLAGGER-STOP"]
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "d" (.and
        (.atom "dev_human_direction_role" [.var "d", .lit "flagger"] [])
        (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
          (.existsRegion (.lit "travel_region") "c" (.and
            (.atom "rel_occupies" [.var "s", .var "c"] [])
            (.atom "dev_governs" [.var "d", .var "c"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "flagger_stop", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

def halfExt : Q × Q × Q := (cm 240, cm 90, cm 75)

def highway : Structure := Build.rect 10 .highway (m (-60)) (m (-3)) (m 60) (m 10)
def roadEdge : Structure := { Build.rect 11 .roadEdge (m (-60)) (cm (-20)) (m 60) (m 0) with ways := some [10] }
def lane1 : Structure :=
  Build.lane 12 [(m (-60), m 0), (m 5, m 0), (m 5, m 3), (m (-60), m 3)] Build.east
    (left := some 13) (entersNone := true)
def lane2 (enters : Option RegionId := none) : Structure :=
  Build.lane 13 [(m (-60), m 3), (m 5, m 3), (m 5, cm 650), (m (-60), cm 650)] Build.east
    (right := some 12) (enters := enters) (entersNone := enters.isNone)
def stopLine : Structure :=
  { Build.rect 40 .stopLine (cm 470) (m 3) (m 5) (cm 650) with entranceOf := [13], entranceObserved := true }
def crosswalk : Structure :=
  { Build.rect 41 .crosswalk (m 3) (m 0) (m 5) (cm 650) with entranceOf := [13], entranceObserved := true }
def intersection : Structure := Build.rect 42 .intersection (m 5) (m (-3)) (m 20) (m 10)
def railwayCrossing : Structure := Build.rect 43 .railwayCrossing (m 6) (m (-3)) (m 9) (m 10)

/-- b, at the curb; `moving` gives it 5 m/s east from x = -2. -/
def bUser (k : Nat) (moving : Bool := false) : RoadUser :=
  if moving then
    Build.user 2 [.motorVehicle] (m (5 * (k : Int) - 2), cm 110) Build.east (Units.metresPerSecond 5) halfExt
  else
    Build.user 2 [.motorVehicle] (m 0, cm 110) Build.east (m 0) halfExt

/-- s, on the street side of b; `moving` gives it 5 m/s east from x = -2. Doors closed. -/
def sUser (k : Nat) (moving : Bool := false) : RoadUser :=
  let u :=
    if moving then
      Build.user 1 [.motorVehicle] (m (5 * (k : Int) - 2), m 4) Build.east (Units.metresPerSecond 5) halfExt
    else
      Build.user 1 [.motorVehicle] (m 0, m 4) Build.east (m 0) halfExt
  Build.withSignals u fun g => { g with doorsOpen := some [] }

/-- For `blind`: a narrow vehicle (a motorcycle) at rest against the edge, at (0, 0.45), half
    extents 1.1 × 0.35: body y ∈ [0.1, 0.8]. With extents unobserved, Core measures its ground
    distance to the edge from its reference point (0.45, within the 0.6 reach), so the masked
    overlap and gap are what leave the applicability undecided. -/
def narrowB : RoadUser := Build.user 2 [.motorcycle] (m 0, cm 45) Build.east (m 0) (cm 110, cm 35, cm 60)

def queued : RoadUser := Build.user 3 [.motorVehicle] (cm 750, m 4) Build.east (m 0) halfExt

/-- The street with the given users, extra structures, lane 13 entry and devices. -/
def streetTrace (users : Nat → List RoadUser) (extra : List Structure := [])
    (enters : Option RegionId := none) (devices : List Device := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (users k) ([highway, roadEdge, lane1, lane2 enters] ++ extra) devices

def policeStop : Device :=
  { Build.device 20 .humanDirection [13] with humanRole := some .policeOfficer, humanIndication := some .stop }
def flaggerStop : Device :=
  { Build.device 20 .humanDirection [13] with humanRole := some .flagger, humanIndication := some .stop }
def stopSign : Device := Build.sign 21 .stopSign [13]
def redSignal : Device := Build.signal 22 [13] [.circularRed]
def railLights : Device :=
  { Build.device 23 .railwaySignalOrGate [13] with railLights := some .flashing, gate := some .up }
def railGate (g : GateState) : Device :=
  { Build.device 23 .railwaySignalOrGate [13] with railLights := some .dark, gate := some g }

/-- `forbid` (violated): b, a vehicle, at rest with its body against the road edge of a highway; s at rest beside b on its far side from the edge, the gap between their bodies small; nothing in s's path ahead; no device or officer governs s's lane; no rule requires s to halt: violated -/
def forbidTrace : Trace := streetTrace fun k => [sUser k, bUser k]

/-- `permit` (compliant): the same curbside b; s drives past b on its street side at a speed well above p.halt_speed_tolerance: compliant -/
def permitTrace : Trace := streetTrace fun k => [sUser k (moving := true), bUser k]

/-- `idle` (not_applicable): s at rest on a lane with no vehicle beside it, alone in the scene: not_applicable -/
def idleTrace : Trace := streetTrace fun k => [sUser k]

/-- `blind` (unknown): b at rest at the curb and s at rest near it on the street side, but the source supplies no longitudinal overlap between their bodies: unknown -/
def blindTrace : Trace := streetTrace fun k => [sUser k, narrowB]

/-- `branch_1` (not_applicable): s at rest beside the curbside b on its street side, with another vehicle at rest directly in s's path ahead within p.queue_standstill_gap: necessary to avoid conflict: not_applicable -/
def branch_1Trace : Trace := streetTrace fun k => [sUser k, bUser k, queued]

/-- `branch_2` (not_applicable): s at rest beside b on its street side, but b is moving, not halted at the curb: not_applicable -/
def branch_2Trace : Trace := streetTrace fun k => [sUser k, bUser k (moving := true)]

/-- `purpose_standing_or_parking_halt` (violated): b at rest against the road edge; s at rest beside it on its street side with doors closed, nothing in s's path ahead: violated -/
def purpose_standing_or_parking_haltTrace : Trace := streetTrace fun k => [sUser k, bUser k]

/-- `purpose_standing_or_parking_move` (compliant): the same scene, s moving past b on its street side at a speed well above p.halt_speed_tolerance: compliant -/
def purpose_standing_or_parking_moveTrace : Trace := streetTrace fun k => [sUser k (moving := true), bUser k]

/-- `branch_3` (not_applicable): the forbid scene with a police officer directing stop over s's lane. -/
def branch_3Trace : Trace := streetTrace (fun k => [sUser k, bUser k]) (devices := [policeStop])

/-- `branch_4` (not_applicable): the forbid scene with a flagger directing stop over s's lane; a rule
    of the set requires s to halt there (in compliance with law). -/
def branch_4Trace : Trace := streetTrace (fun k => [sUser k, bUser k]) (devices := [flaggerStop])

/-- `branch_5` (not_applicable): a stop sign governs s's lane, s within tolerance of the stop line marking its entrance. -/
def branch_5Trace : Trace := streetTrace (fun k => [sUser k, bUser k]) [stopLine] (devices := [stopSign])

/-- `branch_6` (not_applicable): a signal head showing circular red governs s's lane, s within tolerance of the crosswalk marking its entrance. -/
def branch_6Trace : Trace := streetTrace (fun k => [sUser k, bUser k]) [crosswalk] (devices := [redSignal])

/-- `branch_7` (not_applicable): a railway signal with lights flashing governs s's lane, s within tolerance of the intersection the lane enters. -/
def branch_7Trace : Trace :=
  streetTrace (fun k => [sUser k, bUser k]) [intersection] (enters := some 42) (devices := [railLights])

/-- `branch_8` (not_applicable): a railway gate down governs s's lane, s within tolerance of the stop line marking its entrance. -/
def branch_8Trace : Trace := streetTrace (fun k => [sUser k, bUser k]) [stopLine] (devices := [railGate .down])

/-- `branch_9` (not_applicable): a railway signal with lights flashing governs s's lane, s within tolerance of the railway crossing. -/
def branch_9Trace : Trace := streetTrace (fun k => [sUser k, bUser k]) [railwayCrossing] (devices := [railLights])

/-- `branch_10` (not_applicable): a railway gate lowering governs s's lane, s within tolerance of the railway crossing. -/
def branch_10Trace : Trace :=
  streetTrace (fun k => [sUser k, bUser k]) [railwayCrossing] (devices := [railGate .lowering])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A10"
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
  , witness "blind" blindTrace (.unknown []) ["rel.longitudinal_overlap", "kin.extent", "rel.surface_gap"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_52_130_A10
