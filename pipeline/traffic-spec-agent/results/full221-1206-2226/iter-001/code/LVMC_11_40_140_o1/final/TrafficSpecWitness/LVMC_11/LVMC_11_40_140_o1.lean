/-
  Witnesses for LVMC_11_40_140_o1.

  Geometry (x east, y north, metres): a sidewalk (region 10) spans x ∈ [-20, 20], y ∈ [0, 4]; north
  of it lies the property side, south of it the roadway. A driveway or alley entrance (region 20)
  is x ∈ [-3, 3], y ∈ [4, 8], meeting the sidewalk at y = 4; in `branch_2` it is y ∈ [5.5, 9], so
  that the rider has just left it when it enters the sidewalk. The subject (track 1) is 2 m long
  (half-length 1 m), 0.6 m wide, ridden along x = 0, one observation per second at 2 m/s, its path
  length the distance it has covered since the first observation. Its footprint first overlaps the
  sidewalk at y = 4 (footprint y ∈ [3, 5]); at the observation before, y = 6 (footprint [5, 7]) it
  is 1 m clear of it. Against the reading's 5 m stop-point tolerance, the window behind the entry
  holds the last three observations; a halt 1 m short of the sidewalk lies inside it, one 9 m back
  in the alley (`branch_1`) lies 5 m outside it. The halt speed is 0, against a 0.1 m/s tolerance;
  moving speeds are 2 m/s. Every scene declares asm.in_business_or_residence_district (true, but
  false in `branch_4`). Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_40_140_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_40_140_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def sidewalk : Structure := Build.rect 10 .sidewalk (m (-20)) (m 0) (m 20) (m 4)

def entrance (kind : EntranceKind) (x0 y0 x1 y1 : Q) : Structure :=
  { Build.rect 20 .drivewayOrAlleyEntrance x0 y0 x1 y1 with entranceKind := some kind }

def drivewayEntrance : Structure := entrance .driveway (m (-3)) (m 4) (m 3) (m 8)
def alleyEntrance : Structure := entrance .alley (m (-3)) (m 4) (m 3) (m 8)

/-- The subject at (0, y), with speed and path length, all in centimetres. -/
def mover (cls : List RoadUserClass) (heading : Vec) (yCm speedCm pathCm : Int) : RoadUser :=
  Build.user 1 cls (m 0, cm yCm) heading (cm speedCm) (m 1, cm 30, cm 50) (some (cm pathCm))

/-- A trace of the subject's samples `(y, speed, path)`, one per second. -/
def motionTrace (cls : List RoadUserClass) (heading : Vec) (asm : Bool)
    (structs : List Structure) (pts : List (Int × Int × Int)) : Trace :=
  Build.trace pts.length 0 (Units.seconds 1) fun k t =>
    let p := pts.getD k (0, 0, 0)
    Build.scene t (some 1) [mover cls heading p.1 p.2.1 p.2.2] structs []
      (assumptions := [("asm.in_business_or_residence_district", asm)])

/-- Riding south out of the entrance onto the sidewalk at 2 m/s, never halting. -/
def rollThrough : List (Int × Int × Int) :=
  [ (1400, 200, 0), (1200, 200, 200), (1000, 200, 400), (800, 200, 600)
  , (600, 200, 800), (400, 200, 1000), (200, 200, 1200), (0, 200, 1400) ]

/-- `forbid` (violated): An electric scooter emerges from a driveway entrance and rolls onto the sidewalk area across it without coming to rest. -/
def forbidTrace : Trace :=
  motionTrace [.electricScooter] Build.south true [sidewalk, drivewayEntrance] rollThrough

/-- `permit` (compliant): The scooter comes to rest just short of the sidewalk, then rides onto it across the driveway. -/
def permitTrace : Trace :=
  motionTrace [.electricScooter] Build.south true [sidewalk, drivewayEntrance]
    [ (1400, 200, 0), (1200, 200, 200), (1000, 200, 400), (800, 200, 600)
    , (600, 200, 800), (600, 0, 800), (400, 200, 1000), (200, 200, 1200) ]

/-- `idle` (not_applicable): A bicycle rides from the roadway onto a sidewalk away from any driveway or alley entrance. -/
def idleTrace : Trace :=
  motionTrace [.bicycle] Build.north true
    [ sidewalk, Build.rect 30 .roadway (m (-20)) (m (-12)) (m 20) (m 0)
    , entrance .driveway (m 30) (m 4) (m 36) (m 8) ]
    [ (-1200, 200, 0), (-1000, 200, 200), (-800, 200, 400), (-600, 200, 600)
    , (-400, 200, 800), (-200, 200, 1000), (0, 200, 1200), (200, 200, 1400) ]

/-- `blind` (unknown): A bicycle emerges from an alley onto the sidewalk, but its speed is not observed in the stretch before the sidewalk, so a halt cannot be found or excluded. -/
def blindTrace : Trace :=
  motionTrace [.bicycle] Build.south true [sidewalk, alleyEntrance] rollThrough

/-- `branch_1` (violated): The bicycle halts well back in the alley, farther than the stop-point tolerance from the sidewalk, then rides onto the sidewalk without halting again. -/
def branch_1Trace : Trace :=
  motionTrace [.bicycle] Build.south true [sidewalk, alleyEntrance]
    [ (1400, 0, 0), (1400, 0, 0), (1200, 200, 200), (1000, 200, 400)
    , (800, 200, 600), (600, 200, 800), (400, 200, 1000), (200, 200, 1200) ]

/-- `branch_2` (violated): an electric bicycle leaves a driveway entrance set back from the
    sidewalk and, at the next observation, is on the sidewalk without having halted: the entrance
    is occupied at the observation before the entry only. -/
def branch_2Trace : Trace :=
  motionTrace [.electricBicycle] Build.south true
    [sidewalk, entrance .driveway (m (-3)) (cm 550) (m 3) (m 9)] rollThrough

/-- `branch_3` (violated): a bicycle rolls out of a driveway and comes to rest only once its
    front is already on the sidewalk; its halt overlaps the sidewalk entered. -/
def branch_3Trace : Trace :=
  motionTrace [.bicycle] Build.south true [sidewalk, drivewayEntrance]
    [ (1400, 200, 0), (1200, 200, 200), (1000, 200, 400), (800, 200, 600)
    , (600, 200, 800), (450, 0, 950), (250, 200, 1150), (50, 200, 1350) ]

/-- `branch_4` (not_applicable): the forbid ride, in a scene declared outside any business or
    residence district. -/
def branch_4Trace : Trace :=
  motionTrace [.electricScooter] Build.south false [sidewalk, drivewayEntrance] rollThrough

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_40_140_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 7000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_40_140_o1
