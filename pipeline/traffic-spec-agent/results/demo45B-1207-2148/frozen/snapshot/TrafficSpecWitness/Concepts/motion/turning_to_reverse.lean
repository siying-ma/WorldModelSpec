/-
  Witnesses for drv.motion.turning_to_reverse.

  One road user, track 1 (a motor vehicle, half-extent 2 m × 1 m × 1 m, speed 3 m/s), observed
  nine times 1 s apart (t = 0 … 8000 ms). Headings are written as (cos, sin) of the turn angle
  to three decimals (millimetre-scaled rationals); a formula reads them normalised.
  The instance gives yaw_tolerance 1 deg/s, reverse_cosine 0.866 (about 30° off exactly opposed)
  and window 10 s.
  - holds: lane l, the rectangle (-50, -5)–(50, 25) m with direction east. x starts at (0, 0)
    heading east and yaws left at 20 deg/s along a circle of radius 9 m, so its heading at
    observation k is 20k°; it stays inside l. At k = 8 (160°) the cosine with east is -0.94, below
    -0.866: against l. Roadway w, the same rectangle with direction east, carries l (a one-way
    roadway). Beyond a median lies the other roadway of the divided highway, w' (-50, 30)–(50, 60)
    m, and its lane l', both with direction west: x points against them from the start but never
    overlaps them, so they count for nothing. At k = 0 … 7 (up to 140°, cosine ≥ -0.766) x turns, points against no lane,
    and reaches the 160° heading (against l and against w) within the 10 s ahead while turning: the concept holds there. The
    scenario's window is t = 0 … 7000 ms, the observations before the reversal.
  - fails: a bend written as three lane segments, s0 (-10, -5)–(8, 4) m direction east, s1
    (6, 0)–(16, 9) m direction 30°, s2 (12, 6)–(22, 20) m direction 60°. x yaws left at 10 deg/s
    along a circle of radius 17 m, heading 10k° at observation k (0° … 80°); every segment it
    overlaps has a direction within 90° of its heading, so it never points against one: false.
  - blind: the holds scene with kin.yaw_rate masked by the manifest: turning is unknown.
-/
import TrafficSpec.Concepts.motion.turning_to_reverse
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.turning_to_reverse

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mm (n : Int) : Q := Units.millimetres n

-- Formals ↦ tracks: x ↦ 1
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about: yaw_tolerance 1 deg/s, reverse_cosine 0.866,
    window 10 s. -/
def inst : Concept.Instance :=
  { name := "drv.motion.turning_to_reverse@w"
    concept := "drv.motion.turning_to_reverse"
    literals := []
    nats := []
    params := [("yaw_tolerance", .lit (Units.degrees 1) .degreePerSecond),
               ("reverse_cosine", .lit (Units.ratio 866 1000) .ratio),
               ("window", .lit (Units.seconds 10) .second)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- Cosine and sine (× 1000) of 20k°, k = 0 … 8. -/
def cos20 : List Int := [1000, 940, 766, 500, 174, -174, -500, -766, -940]
def sin20 : List Int := [0, 342, 643, 866, 985, 985, 866, 643, 342]
/-- Cosine and sine (× 1000) of 10k°, k = 0 … 8. -/
def cos10 : List Int := [1000, 985, 940, 866, 766, 643, 500, 342, 174]
def sin10 : List Int := [0, 174, 342, 500, 643, 766, 866, 940, 985]

/-- A unit-ish direction from (cos, sin) × 1000. -/
def dir (c s : Int) : Vec := (Units.ratio c 1000, Units.ratio s 1000)

/-- Track 1 on a left-hand circle of radius `r` m from the origin, heading east at the start,
    at the observation whose turn angle has (cos, sin) × 1000 = (c, s), yawing at `yaw` deg/s. -/
def turner (r : Int) (c s : Int) (yaw : Int) : RoadUser :=
  Build.withKin
    (Build.user 1 [.motorVehicle] (mm (r * s), mm (r * (1000 - c))) (dir c s)
      (Units.metresPerSecond 3) (m 2, m 1, m 1))
    (fun k => { k with yawRate := some (Units.degrees yaw) })

/-- Lane l: direction east, wide enough to hold the whole turn. -/
def laneL : Structure :=
  Build.lane 10 [(m (-50), m (-5)), (m 50, m (-5)), (m 50, m 25), (m (-50), m 25)] Build.east

/-- Roadway w that carries lane l: the same rectangle, its designated direction east. -/
def roadwayW : Structure :=
  { Build.rect 11 .roadway (m (-50)) (m (-5)) (m 50) (m 25) with
    lane := some { direction := some Build.east } }

/-- The other roadway of the divided highway, beyond a median: roadway w' (30 … 60 m north) and
    its lane l', both with direction west. x never overlaps them. -/
def roadwayW' : Structure :=
  { Build.rect 13 .roadway (m (-50)) (m 30) (m 50) (m 60) with
    lane := some { direction := some Build.west } }
def laneL' : Structure :=
  Build.lane 12 [(m (-50), m 30), (m 50, m 30), (m 50, m 60), (m (-50), m 60)] Build.west

/-- The bend's segments, each a lane with the direction of its part of the bend. -/
def seg0 : Structure :=
  Build.lane 20 [(m (-10), m (-5)), (m 8, m (-5)), (m 8, m 4), (m (-10), m 4)] Build.east
def seg1 : Structure :=
  Build.lane 21 [(m 6, m 0), (m 16, m 0), (m 16, m 9), (m 6, m 9)] (dir 866 500)
def seg2 : Structure :=
  Build.lane 22 [(m 12, m 6), (m 22, m 6), (m 22, m 20), (m 12, m 20)] (dir 500 866)

/-- `holds` (compliant): x in lane l (direction (1, 0)) yaws left at 20 deg/s from heading (1, 0); 8 s later, still yawing and still overlapping l, its heading is within 30 deg of (-1, 0): at the first observation the concept holds. -/
def holdsTrace : Trace :=
  Build.trace 9 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ turner 9 (cos20.getD k 0) (sin20.getD k 0) 20 ]
      [ laneL, roadwayW, laneL', roadwayW' ]
      [ ]

/-- `fails` (violated): x follows a bend written as lane segments, yawing at 10 deg/s, its heading along each segment it overlaps: it never points against a lane it overlaps. -/
def failsTrace : Trace :=
  Build.trace 9 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ turner 17 (cos10.getD k 0) (sin10.getD k 0) 10 ]
      [ seg0, seg1, seg2 ]
      [ ]

/-- `blind` (unknown): As holds, but the yaw rate of x is not observed. -/
def blindTrace : Trace := holdsTrace

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    window := window }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant [] (some (0, 7000))
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"] (some (0, 7000)) ]

end TrafficSpecWitness.Concepts.motion.turning_to_reverse
