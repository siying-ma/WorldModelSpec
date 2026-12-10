/-
  Witnesses for LVMC_11_22_050.

  Geometry (world frame, metres; +x east, +y north). Every figure is the witness's own.
  - Region 1: the controlled-access highway, a rectangle x 0..100, y 0..20 (kind controlled_access).
  - Region 10: a ramp lane, 4 m wide (x 10..14), lying on region 1 (`ways := [1]`); where it is an
    on-ramp it runs y -20..6 (half inside the highway), where it is an off-ramp it is placed as the
    scenario says, leading into street lane 11.
  - Region 11: a street lane (kind lane); region 3: a frontage road (kind roadway); region 2: a
    shoulder (kind shoulder) between the frontage road and the highway.
  - Track 1: a motor vehicle, half-length 2 m, half-width 1 m, at x = 12 (on the ramp's axis) or
    x = 40 (away from any ramp), moving north (entering) or south (leaving), 3 observations 1 s apart.
    At the middle observation the footprint crosses the highway's boundary with metres to spare on
    each side; at the first and last it lies wholly on one side.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_22_050
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_22_050

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- An axis-aligned box polygon. -/
def box (x0 y0 x1 y1 : Int) : List Vec := [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

/-- The y coordinate at observation k: a, then b, then c. -/
def yAt (k : Nat) (a b c : Int) : Q := m (match k with | 0 => a | 1 => b | _ => c)

/-- The car, track 1, at (x, y) with heading h. -/
def car (x : Int) (y : Q) (h : Vec) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, y) h (m 10) (m 2, m 1, m 1)

/-- The controlled-access highway. -/
def highway : Structure := Build.rect 1 .controlledAccess (m 0) (m 0) (m 100) (m 20)

/-- A ramp lane on the highway (region 1), over box `b`, heading `d`, leading into `leads`. -/
def rampLane (id : Nat) (b : List Vec) (d : Vec) (leads : List Nat) : Structure :=
  { Build.lane id b d (leadsTo := some leads) with kind := .rampLane, ways := some [1] }

def shoulder : Structure := Build.rect 2 .shoulder (m 0) (m (-4)) (m 100) (m 0)
def frontage : Structure := Build.rect 3 .roadway (m 0) (m (-20)) (m 100) (m (-5))

/-- `forbid` (violated): A car on a frontage road drives across the shoulder onto the controlled-access highway, entering its region on no ramp lane. The on-ramp lies at x 60..64; the car crosses at x 40 (y -10 → 3 → 10). -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 40 (yAt k (-10) 3 10) Build.north ]
      [ highway, shoulder, frontage, rampLane 10 (box 60 (-20) 64 6) Build.north [] ]
      [ ]

/-- `permit` (compliant): A car enters the controlled-access highway on its on-ramp: at the entry its footprint overlaps the ramp lane lying on that highway. Ramp x 10..14, y -20..6; the car at x 12, y -10 → 3 → 12. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 12 (yAt k (-10) 3 12) Build.north ]
      [ highway, rampLane 10 (box 10 (-20) 14 6) Build.north [] ]
      [ ]

/-- `idle` (not_applicable): A car drives on a surface street and never enters or leaves a controlled-access region. The street lane lies at y -60..-56, far south of the highway; the car drives east along it. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (20 + 10 * (k : Int)), m (-58)) Build.east (m 10) (m 2, m 1, m 1) ]
      [ highway, Build.lane 11 (box 0 (-60) 100 (-56)) Build.east (leadsTo := some []) ]
      [ ]

/-- `blind` (unknown): A car enters the controlled-access region over a lane whose kind is unrecorded, so whether it is a ramp lane is undecided. As `permit`, the lane's ramp-lane kind unobserved. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 12 (yAt k (-10) 3 12) Build.north ]
      [ highway
      , { Build.lane 10 (box 10 (-20) 14 6) Build.north (leadsTo := some []) with
            ways := some [1], unobservedKinds := [.rampLane] } ]
      [ ]

/-- `branch_1` (compliant): A car leaves the controlled-access highway at the end of its off-ramp, its footprint on the street lane the ramp lane leads into. Off-ramp x 10..14, y 0..20 (inside the highway), leading into street lane 11 (x 10..14, y -30..0); the car southbound at x 12, y 10 → -5 → -20. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 12 (yAt k 10 (-5) (-20)) Build.south ]
      [ highway
      , rampLane 10 (box 10 0 14 20) Build.south [11]
      , Build.lane 11 (box 10 (-30) 14 0) Build.south (leadsTo := some []) ]
      [ ]

/-- `branch_2` (violated): A car leaves the controlled-access highway across the shoulder onto a frontage road, on no ramp lane and no lane a ramp lane leads into. The off-ramp (x 60..64) leads into street lane 11 (x 60..64, y -30..0); the car southbound at x 40, y 10 → -10 → -15. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 40 (yAt k 10 (-10) (-15)) Build.south ]
      [ highway, shoulder, frontage
      , rampLane 10 (box 60 0 64 20) Build.south [11]
      , Build.lane 11 (box 60 (-30) 64 0) Build.south (leadsTo := some []) ]
      [ ]

/-- `branch_3` (compliant): A car leaves the controlled-access highway still on its off-ramp: the ramp lane (x 10..14, y -30..4) reaches beyond the highway's boundary, and at the observation of leaving the car's footprint lies on it (southbound at x 12, y 10 → -10 → -25). -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 12 (yAt k 10 (-10) (-25)) Build.south ]
      [ highway, rampLane 10 (box 10 (-30) 14 4) Build.south [] ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_22_050"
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
  , witness "blind" blindTrace (.unknown []) ["st.ramp_lane"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant ]

end TrafficSpecWitness.LVMC_11_22_050
