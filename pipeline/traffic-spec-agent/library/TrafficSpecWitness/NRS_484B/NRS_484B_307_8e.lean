/-
  Witnesses for NRS_484B_307_8e.

  Geometry (metres, +x east, +y north), the witness's own figures:
  - highway H1 (region 2), north–south, x ∈ [-15, 15] (roadway ±10, sidewalks to ±15);
  - highway H2 (region 3), east–west, y ∈ [-15, 15];
  - intersection x (region 1), [-10, 10]², lying on H1 and H2;
  - carrier c (region 10): northbound lane of H1, x ∈ [0, 10], y ∈ [-60, -10], entering x;
  - lane E (region 11): eastbound lane of H2 east of x, x ∈ [10, 60], y ∈ [-10, 0], on H2 only;
  - the service-station lot at the south-east corner (x ≥ 15, y ≤ -15) lies on no highway region.
  - head hC (100) governs c; head hE (101) governs E.
  The subject (track 1) is a motor vehicle, half-extents 2 m × 1 m × 1 m; one scene per second.
  forbid: halted on c (y = -30) under hC red alone for two scenes, then in the lot at (20, -30),
  then (30, -20), then entering E at (30, -8) while hC still shows red alone and hE green.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_8e
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_8e

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def body : Q × Q × Q := (m 2, m 1, m 1)

def structures : List Structure :=
  [ { Build.rect 1 .intersection (m (-10)) (m (-10)) (m 10) (m 10) with ways := some [2, 3] }
  , Build.rect 2 .highway (m (-15)) (m (-100)) (m 15) (m 100)
  , Build.rect 3 .highway (m (-100)) (m (-15)) (m 100) (m 15)
  , { Build.lane 10 [(m 0, m (-60)), (m 10, m (-60)), (m 10, m (-10)), (m 0, m (-10))] Build.north
        (enters := some 1) with ways := some [2] }
  , { Build.lane 11 [(m 10, m (-10)), (m 60, m (-10)), (m 60, m 0), (m 10, m 0)] Build.east
        with ways := some [3] } ]

/-- The heads: hC on c, hE on E. -/
def heads (cShows eShows : List SignalIndication) : List Device :=
  [ Build.signal 100 [10] cShows, Build.signal 101 [11] eShows ]

/-- One scene: the subject at a pose, the heads as given. -/
def sceneOf (t : Timestamp) (pos : Vec) (hd : Vec) (spd : Q) (devs : List Device) : Scene :=
  Build.scene t (some 1)
    [ Build.user 1 [.motorVehicle] pos hd spd body ]
    structures devs
    (assumptions := [("asm.within_city_limits", true)])

/-- The subject's poses in `forbid`: halted on c, through the lot, into E. -/
def forbidPose : Nat → Vec × Vec × Q
  | 0 => ((m 5, m (-30)), Build.north, m 0)
  | 1 => ((m 5, m (-30)), Build.north, m 0)
  | 2 => ((m 20, m (-30)), Build.east, m 5)
  | 3 => ((m 30, m (-20)), Build.north, m 5)
  | _ => ((m 30, m (-8)), Build.north, m 5)

def forbidScenes (withDevices : Bool) : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    let (p, h, v) := forbidPose k
    sceneOf t p h v (if withDevices then heads [.circularRed] [.circularGreen] else [])

/-- `forbid` (violated): s halts on c facing a steady red alone at x, turns into a service-station driveway, crosses the lot off every highway region, and enters a lane of the intersecting highway h2 whose head shows circular_green while c's head still shows circular_red. -/
def forbidTrace : Trace := forbidScenes true

/-- `permit` (compliant): s waits on c facing the steady red alone and stays on the public way; it enters no region of h2 off the highway. -/
def permitTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun _k t =>
    sceneOf t (m 5, m (-30)) Build.north (m 0) (heads [.circularRed] [.circularGreen])

/-- The subject's poses in `idle`: straight north through x. -/
def idlePos : Nat → Vec
  | 0 => (m 5, m (-30))
  | 1 => (m 5, m (-15))
  | 2 => (m 5, m 0)
  | 3 => (m 5, m 15)
  | _ => (m 5, m 30)

/-- `idle` (not_applicable): c's head shows circular_green; s drives straight through x. -/
def idleTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    sceneOf t (idlePos k) Build.north (m 15) (heads [.circularGreen] [.circularRed])

/-- `blind` (unknown): As forbid, but the occupancy of the subject relative to the highway regions is not observed while it crosses the lot. -/
def blindTrace : Trace := forbidScenes true

/-- `purpose_device_instruction_on` (violated): Scenes of forbid with the traffic signal heads present. -/
def purpose_device_instruction_onTrace : Trace := forbidScenes true

/-- `purpose_device_instruction_off` (not_applicable): The same scenes with no traffic signal head in the scene. -/
def purpose_device_instruction_offTrace : Trace := forbidScenes false

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_8e"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 4000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_8e
