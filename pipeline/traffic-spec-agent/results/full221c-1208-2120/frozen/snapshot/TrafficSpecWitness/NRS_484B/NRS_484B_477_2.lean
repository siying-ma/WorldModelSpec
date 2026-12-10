/-
  Witnesses for NRS_484B_477_2.

  Geometry (world frame, +x east, +y north). The alley (region 1) is the strip x ∈ [-40, 40],
  y ∈ [0, 8]; where a carrier is needed, its roadway is a lane (region 2) over y ∈ [0, 6] with
  direction east. An entrance (region 3) lies on the north side of the alley. Vehicles are
  5 m × 2 m (half-extents 2.5, 1.0, 0.75 m); the subject s (track 1) stands at (0, 4.5) heading
  east, its body covering x ∈ [-2.5, 2.5], y ∈ [3.5, 5.5].
    - blocking driveway: x ∈ [-3, 3], y ∈ [5, 10] — s's footprint overlaps it;
    - entrance beside the roadway: x ∈ [-3, 3], y ∈ [7.5, 10] — abreast of s along the lane,
      2.0 m from its body (reach 3.5 m);
    - far entrance: x ∈ [32.5, 38.5], y ∈ [7.5, 10] — 30 m along from s's body.
  Halts are at 0 m/s (tolerance 0.1), moves at 3 m/s. The queue vehicle stands 2.0 m ahead of s
  (gap bound 4.0 m); the approaching vehicle comes from 12 m behind at 5 m/s (reaches s's centre
  in 2.4 s, horizon 3 s, clearance 2.5 m). For the intersection approach, the alley lane ends at
  x = 10 and enters the intersection (region 6, x ∈ [10, 30]); a pavement stop line (region 7,
  x ∈ [7.5, 8]) marks the lane's entrance, and s stands at (3, 4.5), 2.0 m short of it
  (tolerance 5 m). Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_477_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_477_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def poly (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def body : Q × Q × Q := (cm 250, cm 100, cm 75)

def veh (track : TrackId) (x y : Q) (h : Vec) (v : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, y) h v body

/-- The subject, doors closed, at `x` on the alley's centre of travel. -/
def subj (x : Q) (v : Q) : RoadUser :=
  Build.withSignals (veh 1 x (cm 450) Build.east v) fun g => { g with doorsOpen := some [] }

def alley : Structure := Build.rect 1 .alley (m (-40)) (m 0) (m 40) (m 8)
def alleyLane : Structure := Build.lane 2 (poly (m (-40)) (m 0) (m 40) (m 6)) Build.east (entersNone := true)

def entrance (k : EntranceKind) (x0 y0 x1 y1 : Q) : Structure :=
  { Build.rect 3 .drivewayOrAlleyEntrance x0 y0 x1 y1 with entranceKind := some k }

def blockingDriveway : Structure := entrance .driveway (m (-3)) (m 5) (m 3) (m 10)
def besideEntrance (k : EntranceKind) : Structure := entrance k (m (-3)) (cm 750) (m 3) (m 10)

/-- A static trace: three observations, one second apart, of the same scene. -/
def still (users : List RoadUser) (structs : List Structure) (devs : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) users structs devs

/-- `forbid` (violated): s, a vehicle, is at rest with its doors closed, its footprint overlapping an alley and a driveway entrance (st.driveway_or_alley_entrance kind driveway) where the driveway meets the alley; no other road user is in the scene. -/
def forbidTrace : Trace := still [subj (m 0) (m 0)] [alley, blockingDriveway] []

/-- `permit` (compliant): As forbid, but s moves through the alley at 3 m/s across the entrance. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [subj (Q.add (m (-3)) (m (3 * Int.ofNat k))) (Units.metresPerSecond 3)]
      [alley, blockingDriveway] []

/-- `idle` (not_applicable): s is at rest with its doors closed on a street roadway overlapping no alley, abreast of a driveway entrance 1 m from it. -/
def idleTrace : Trace :=
  still [subj (m 0) (m 0)]
    [ Build.lane 2 (poly (m (-40)) (m 0) (m 40) (m 7)) Build.east (entersNone := true)
    , Build.rect 1 .alley (m (-40)) (m 50) (m 40) (m 58)
    , entrance .driveway (m (-3)) (cm 650) (m 3) (m 10) ] []

/-- `blind` (unknown): s is at rest in an alley, its footprint observed not to overlap a driveway entrance beside the alley roadway, but the entrance's outline is not observed, so whether s's body is abreast of it and within reach cannot be decided. -/
def blindTrace : Trace := still [subj (m 0) (m 0)] [alley, alleyLane, besideEntrance .driveway] []

/-- `purpose_standing_or_parking_halt` (violated): s, a vehicle, is at rest with its doors closed in an alley, its footprint overlapping a driveway entrance of kind driveway; no other road user is in the scene. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subj (m 0) (m 0)] [alley, blockingDriveway] []

/-- `purpose_standing_or_parking_move` (compliant): As purpose_standing_or_parking_halt, but s drives through the alley across the entrance at 3 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [subj (Q.add (m (-3)) (m (3 * Int.ofNat k))) (Units.metresPerSecond 3)]
      [alley, blockingDriveway] []

/-- `branch_1` (violated): s is at rest in an alley on a roadway with a designated direction, its body abreast of an entrance of kind property along that roadway, 2.0 m from it, not overlapping it. -/
def branch_1Trace : Trace := still [subj (m 0) (m 0)] [alley, alleyLane, besideEntrance .property] []

/-- `branch_2` (not_applicable): As branch_1, but the entrance abreast of s is of kind alley (another alley joining), no entrance to abutting property. -/
def branch_2Trace : Trace := still [subj (m 0) (m 0)] [alley, alleyLane, besideEntrance .alley] []

/-- `branch_3` (not_applicable): s is at rest in an alley 30 m along from every entrance (bodies not abreast along its roadway). -/
def branch_3Trace : Trace :=
  still [subj (m 0) (m 0)]
    [alley, alleyLane, entrance .property (cm 3250) (cm 750) (cm 3850) (m 10)] []

/-- `branch_4` (compliant): As forbid, but another vehicle lies in s's path ahead 2.0 m from it, holding s in a queue in the alley. -/
def branch_4Trace : Trace :=
  still [subj (m 0) (m 0), veh 2 (m 7) (cm 450) Build.east (m 0)] [alley, blockingDriveway] []

/-- `branch_5` (compliant): As forbid, but another vehicle comes up behind s along the alley at
    5 m/s, its centre reaching s's within the conflict horizon: s halts to avoid conflict. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ subj (m 0) (m 0)
      , veh 2 (Q.add (m (-12)) (cm (250 * Int.ofNat k))) (cm 450) Build.east (Units.metresPerSecond 5) ]
      [alley, blockingDriveway] []

/-- `branch_6` (compliant): As forbid, on the alley lane, a police officer directing traffic on
    that lane signals s to stop. -/
def branch_6Trace : Trace :=
  still [subj (m 0) (m 0)] [alley, alleyLane, blockingDriveway]
    [{ Build.device 10 .humanDirection [2] with
        humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- The intersection approach: the alley lane enters intersection 6, its entrance marked by a stop
    line; s stands 2.0 m short of the line, overlapping a driveway entrance. -/
def approachStructures : List Structure :=
  [ Build.rect 1 .alley (m (-40)) (m 0) (m 10) (m 8)
  , Build.lane 2 (poly (m (-40)) (m 0) (m 10) (m 6)) Build.east (enters := some 6)
  , Build.rect 6 .intersection (m 10) (m (-10)) (m 30) (m 20)
  , { Build.rect 7 .stopLine (cm 750) (m 0) (m 8) (m 6) with
        entranceOf := [2], entranceObserved := true, markedBy := some .pavement }
  , entrance .driveway (m 1) (m 5) (m 7) (m 10) ]

/-- `branch_7` (compliant): s is at rest in the alley at the stop line of its lane's entrance into
    an intersection, the lane governed by a stop sign, its body across a driveway entrance. -/
def branch_7Trace : Trace :=
  still [subj (m 3) (m 0)] approachStructures [Build.sign 10 .stopSign [2]]

/-- `branch_8` (compliant): As branch_7, the lane governed by a traffic signal showing circular red. -/
def branch_8Trace : Trace :=
  still [subj (m 3) (m 0)] approachStructures [Build.signal 10 [2] [.circularRed]]

/-- `branch_9` (compliant): As forbid, on the alley lane, a railway signal governing the lane
    flashes its lights (gate up). -/
def branch_9Trace : Trace :=
  still [subj (m 0) (m 0)] [alley, alleyLane, blockingDriveway]
    [{ Build.device 10 .railwaySignalOrGate [2] with railLights := some .flashing, gate := some .up }]

/-- `branch_10` (compliant): As branch_9, its lights dark but its gate down. -/
def branch_10Trace : Trace :=
  still [subj (m 0) (m 0)] [alley, alleyLane, blockingDriveway]
    [{ Build.device 10 .railwaySignalOrGate [2] with railLights := some .dark, gate := some .down }]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_477_2"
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
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant ]

end TrafficSpecWitness.NRS_484B_477_2
