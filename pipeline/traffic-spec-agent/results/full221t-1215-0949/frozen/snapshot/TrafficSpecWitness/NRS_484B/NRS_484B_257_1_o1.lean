/-
  Witnesses for NRS_484B_257_1_o1.

  Geometry (metres, +x east, +y north), the witness's own figures:
  - way hv (highway, id 1): north-south, x ∈ [-4, 4], y ∈ [-80, 40];
  - way hh (highway, id 2): east-west, the through highway, x ∈ [-80, 80], y ∈ [0, 8];
  - intersection X (id 3): x ∈ [-4, 4], y ∈ [0, 8], on both ways;
  - carrier C (id 4): s's northbound approach, x ∈ [0, 4], y ∈ [-80, 0], entering X, on hv: a lane,
    or (branch_3) a one-way roadway segment with no lane regions;
  - lane E (id 5): eastbound approach of hh, x ∈ [-80, -4], y ∈ [0, 4], entering X, no device;
  - stop line L (id 6): pavement, marks C, y ∈ [-15, -14.7];
  - crosswalk W (id 7): marks C, y ∈ [-5, -1];
  - stop line LE (id 8): pavement, marks E only, x ∈ [-10, -9.7];
  - crosswalk WE (id 9): marks E only, x ∈ [-9, -5];
  - stop line LS (id 10): marked by a sign (no pavement line), marks C, y ∈ [-30, -29.7];
  - lane N (id 11, branch_3): a lane over C's roadway, y ∈ [-80, -6], recorded as entering no
    intersection.
  Devices: a stop sign (1) or a yield sign (2) governing C; a police officer's direction (3) and a
  signal head showing circular_red (4) governing C where the narrative has them.
  s (track 1) is a car, half-length 2.5 m, driving north along x = 2 at 1 s spacing; its
  occupancy is derived from its footprint. The reading's p.stop_point_tolerance is 5 m,
  p.halt_speed_tolerance 0.1 m/s, p.deceleration_resolution 0.3 m/s².
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_1_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_257_1_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def rHv : RegionId := 1
def rHh : RegionId := 2
def rX : RegionId := 3
def rC : RegionId := 4
def rE : RegionId := 5
def rLine : RegionId := 6
def rWalk : RegionId := 7
def rLineE : RegionId := 8
def rWalkE : RegionId := 9
def rSignLine : RegionId := 10
def rLaneN : RegionId := 11

/-- What a scene holds besides the fixed ways, intersection and lane E. -/
structure Setup where
  carrierIsLane : Bool := true
  stop : Bool := true
  line : Bool := false
  walk : Bool := false
  lineE : Bool := false
  walkE : Bool := false
  signLine : Bool := false
  laneN : Bool := false
  officer : Bool := false
  signalRed : Bool := false

def rectPts (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def carrierC (isLane : Bool) : Structure :=
  if isLane then
    { Build.lane rC (rectPts (m 0) (m (-80)) (m 4) (m 0)) Build.north (enters := some rX) with
        ways := some [rHv] }
  else
    { Build.rect rC .oneWayRoadway (m 0) (m (-80)) (m 4) (m 0) with
        lane := some { direction := some Build.north, entersIntersection := some rX }
        ways := some [rHv] }

def opt (b : Bool) (x : Structure) : List Structure := if b then [x] else []

def structures (cfg : Setup) : List Structure :=
  [ Build.rect rHv .highway (m (-4)) (m (-80)) (m 4) (m 40)
  , Build.rect rHh .highway (m (-80)) (m 0) (m 80) (m 8)
  , { Build.rect rX .intersection (m (-4)) (m 0) (m 4) (m 8) with ways := some [rHh, rHv] }
  , carrierC cfg.carrierIsLane
  , { Build.lane rE (rectPts (m (-80)) (m 0) (m (-4)) (m 4)) Build.east (enters := some rX) with
        ways := some [rHh] } ]
  ++ opt cfg.line
      { Build.rect rLine .stopLine (m 0) (cm (-1500)) (m 4) (cm (-1470)) with
          markedBy := some .pavement, entranceOf := [rC], entranceObserved := true, ways := some [rHv] }
  ++ opt cfg.walk
      { Build.rect rWalk .crosswalk (m (-4)) (m (-5)) (m 4) (m (-1)) with
          marked := some true, entranceOf := [rC], entranceObserved := true, ways := some [rHv] }
  ++ opt cfg.lineE
      { Build.rect rLineE .stopLine (cm (-1000)) (m 0) (cm (-970)) (m 4) with
          markedBy := some .pavement, entranceOf := [rE], entranceObserved := true, ways := some [rHh] }
  ++ opt cfg.walkE
      { Build.rect rWalkE .crosswalk (m (-9)) (m 0) (m (-5)) (m 8) with
          marked := some true, entranceOf := [rE], entranceObserved := true, ways := some [rHh] }
  ++ opt cfg.signLine
      { Build.rect rSignLine .stopLine (m 0) (cm (-3000)) (m 4) (cm (-2970)) with
          markedBy := some .sign, entranceOf := [rC], entranceObserved := true, ways := some [rHv] }
  ++ opt cfg.laneN
      { Build.lane rLaneN (rectPts (m 0) (m (-80)) (m 4) (m (-6))) Build.north (entersNone := true) with
          ways := some [rHv] }

def devices (cfg : Setup) : List Device :=
  [ if cfg.stop then Build.sign 1 .stopSign [rC] else Build.sign 2 .yieldSign [rC] ]
  ++ (if cfg.officer then
        [{ Build.device 3 .humanDirection [rC] with
            humanRole := some .policeOfficer, humanIndication := some .proceed }]
      else [])
  ++ (if cfg.signalRed then
        [{ Build.signal 4 [rC] [.circularRed] with uncovered := some true, inoperative := some false }]
      else [])

/-- One observation of s: the y of its reference point (cm), its speed, its longitudinal
    acceleration, and whether it is backing (velocity against its heading). -/
structure Sample where
  y : Q
  v : Q
  a : Q
  back : Bool := false

def fw (yCm v a : Int) : Sample :=
  { y := cm yCm, v := Units.metresPerSecond v, a := Units.metresPerSecondSq a }
def bk (yCm v : Int) : Sample :=
  { y := cm yCm, v := Units.metresPerSecond v, a := Q.zero, back := true }

def car (smp : Sample) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (m 2, smp.y) Build.north smp.v (cm 250, m 1, cm 75))
    fun k => { k with
      accelLongitudinal := some smp.a
      velocity := if smp.back then some (Q.zero, Q.neg smp.v) else k.velocity }

def run (cfg : Setup) (samples : List Sample) : Trace :=
  Build.trace samples.length 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (samples.getD k (fw 0 0 0))] (structures cfg) (devices cfg)

/-- s at cruising speed through L into X (entry at the sixth observation, y = 2). -/
def cruise : List Sample :=
  [ fw (-4800) 10 0, fw (-3800) 10 0, fw (-2800) 10 0, fw (-1800) 10 0, fw (-800) 10 0
  , fw 200 10 0, fw 1200 10 0 ]

/-- s halts with its front 0.5 m short of L (reference point 3 m short), then enters X. -/
def halting : List Sample :=
  [ fw (-4800) 10 0, fw (-3800) 10 0, fw (-2900) 8 (-2), fw (-2200) 6 (-4), fw (-1850) 1 (-5)
  , fw (-1800) 0 0, fw (-1800) 0 0, fw (-1600) 4 4, fw (-1000) 8 4, fw (-400) 8 0
  , fw 400 8 0, fw 1200 8 0 ]

def lineScene : Setup := { line := true }

/-- `forbid` (violated): Highway h crosses at x with no device on its approaches; s's lane entering x is governed by a stop sign and marked by a pavement stop line. s, a car, passes the stop line at cruising speed and enters x without coming to rest; no officer, no signal. -/
def forbidTrace : Trace := run lineScene cruise

/-- `permit` (compliant): Same scene; s comes to rest short of the stop line with its body within p.stop_point_tolerance of it, then enters x. -/
def permitTrace : Trace := run lineScene halting

/-- `idle` (not_applicable): Same scene as forbid, but a police officer's direction governs s's lane when s enters x. -/
def idleTrace : Trace := run { lineScene with officer := true } cruise

/-- `blind` (unknown): Same scene as forbid, but s's speed is unobserved over the whole approach. -/
def blindTrace : Trace := run lineScene cruise

/-- `branch_1` (compliant): Only a yield sign governs s's lane; no stop line marks it, a crosswalk does; s decelerates firmly while short of the crosswalk and within p.stop_point_tolerance of it, without halting, and enters x. (A pavement stop line marks lane E only.) -/
def branch_1Trace : Trace :=
  run { stop := false, walk := true, lineE := true }
    [ fw (-4000) 10 0, fw (-3000) 10 0, fw (-2100) 8 (-2), fw (-1500) 5 (-3), fw (-1050) 4 (-3)
    , fw (-600) 5 1, fw 0 7 2, fw 800 8 0 ]

/-- `branch_2` (not_applicable): Same scene as forbid, but a traffic signal head showing circular_red governs s's lane at x (stop-and-go operation); s enters without stopping. -/
def branch_2Trace : Trace := run { lineScene with signalRed := true } cruise

/-- `history_boundary` (violated): The recording begins with s already within p.stop_point_tolerance of the stop line and moving; s enters x without coming to rest. The recording holds no halt before the entry. -/
def history_boundaryTrace : Trace :=
  run lineScene [ fw (-2000) 8 0, fw (-1200) 8 0, fw (-400) 8 0, fw 400 8 0, fw 1200 8 0 ]

/-- `branch_3` (compliant): s's approach carrier is a one-way roadway segment (no lane enters X under
    s; the lane N it overlaps enters no intersection), stop sign and pavement stop line on it; s
    halts at the line, then enters x. -/
def branch_3Trace : Trace := run { carrierIsLane := false, line := true, laneN := true } halting

/-- `branch_4` (compliant): stop sign; no pavement stop line marks C (only a sign-indicated one),
    no crosswalk marks it (one marks lane E); s halts off x with its body within
    p.stop_point_tolerance of it, then enters x. -/
def branch_4Trace : Trace :=
  run { signLine := true, walkE := true }
    [ fw (-4500) 10 0, fw (-3500) 10 0, fw (-2600) 8 (-2), fw (-1800) 6 (-3), fw (-1200) 4 (-3)
    , fw (-700) 2 (-2), fw (-500) 0 0, fw (-500) 0 0, fw (-300) 4 4, fw 300 7 3, fw 1100 8 0 ]

/-- `branch_5` (violated): stop line scene; s halts at the line, backs upstream out of the stopping
    zone (a new approach start), then drives in and enters x without halting again. -/
def branch_5Trace : Trace :=
  run lineScene
    [ fw (-4000) 8 0, fw (-3200) 8 (-2), fw (-2400) 6 (-4), fw (-1900) 2 (-4), fw (-1800) 0 0
    , bk (-2100) 3, bk (-2600) 3, fw (-2400) 4 2, fw (-1700) 7 3, fw (-900) 8 0, fw (-100) 8 0
    , fw 700 8 0 ]

/-- `branch_6` (violated): branch_1's yield and crosswalk scene; s slows firmly near the crosswalk,
    backs out of its stopping zone, then drives in and enters x without slowing again. -/
def branch_6Trace : Trace :=
  run { stop := false, walk := true, lineE := true }
    [ fw (-3500) 8 0, fw (-2700) 8 0, fw (-1900) 6 (-2), fw (-1200) 4 (-3), bk (-1500) 3
    , fw (-1400) 3 0, fw (-800) 6 3, fw (-100) 8 2, fw 700 8 0 ]

/-- `branch_7` (violated): branch_4's scene (the place is x's edge); s halts near x, backs out of
    the stopping zone, then enters x without halting again. -/
def branch_7Trace : Trace :=
  run { signLine := true, walkE := true }
    [ fw (-4000) 8 0, fw (-3200) 8 (-2), fw (-2500) 6 (-3), fw (-1900) 4 (-3), fw (-1000) 2 (-2)
    , fw (-600) 0 0, bk (-1100) 4, fw (-700) 4 2, fw (-100) 6 2, fw 700 8 0 ]

/-- `branch_8` (violated): branch_3's one-way roadway carrier (the lane N s overlaps enters no
    intersection); s passes the stop line at cruising speed and enters x without coming to rest. -/
def branch_8Trace : Trace := run { carrierIsLane := false, line := true, laneN := true } cruise

def fullWindow (τ : Trace) : Option (Timestamp × Timestamp) :=
  match τ.head?, τ.getLast? with
  | some a, some b => some (a.t, b.t)
  | _, _ => none

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_257_1_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := fullWindow τ
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "history_boundary" history_boundaryTrace .violated (boundary := "the approach start, at which s was outside the stopping zone upstream, lies before the recording's first observation")
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated ]

end TrafficSpecWitness.NRS_484B_257_1_o1
