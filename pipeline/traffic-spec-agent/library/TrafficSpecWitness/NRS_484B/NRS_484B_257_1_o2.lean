/-
  Witnesses for NRS_484B_257_1_o2.

  Geometry (metres, +x east, +y north; every figure here is the witness's own):
    intersection i (100): the square [-10, 10] × [-10, 10], lying on both highways;
    highway NS (101): [-10, 10] × [-200, 200]; highway EW (102): [-200, 200] × [-10, 10];
    x's approach cS (103): the northbound lane [0, 10] × [-200, -10], entering i, on NS;
    y's approach cW (104): the eastbound lane [-200, -10] × [-10, 0], entering i, on EW;
    stop line (105): [0, 10] × [-13, -12.5], pavement-marked, marking cS;
    crosswalk (106, only where named): [-10, 10] × [-14, -10], marking cS.
  Bodies: half-length 2.5, half-width 1, half-height 0.75. x (track 1) drives north on x = 5;
  y (track 2) drives east on y = -5. Observations one second apart; x enters i at the last one
  (the rise of its occupancy of i) and every lookback the rule reads lies inside the trace.
  Against the reading: the critical gap 6.5 s at y's 15 m/s is 97.5 m, y's gap to i is 27.5 m;
  the conflict closest approach (branch_1) is about 2.5 m at 1.7 s; a rest is at speed 0 within
  0.5 m of the place; the slowing is −2 m/s².
  Added scenes: a near crosswalk (106) or one marking cW (110), a highway not meeting i (107), a
  sign-indicated stop place on cS (111) and a painted line on cW (112), a southbound approach (113)
  with its stop sign, and a second intersection region (109, on NS only) entered through a second
  carrier (108) overlapping cS, so that an exception lifting the duty through cS alone is seen
  apart from the duty through the other carrier (branch_13, branch_14).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_1_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_257_1_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: x ↦ 1

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def intersectionI : Structure :=
  { Build.rect 100 .intersection (m (-10)) (m (-10)) (m 10) (m 10) with ways := some [101, 102] }
def highwayNS : Structure := Build.rect 101 .highway (m (-10)) (m (-200)) (m 10) (m 200)
def highwayEW : Structure := Build.rect 102 .highway (m (-200)) (m (-10)) (m 200) (m 10)
def laneS : Structure :=
  { Build.lane 103 (box (m 0) (m (-200)) (m 10) (m (-10))) Build.north (enters := some 100) with
    ways := some [101] }
def laneW : Structure :=
  { Build.lane 104 (box (m (-200)) (m (-10)) (m (-10)) (m 0)) Build.east (enters := some 100) with
    ways := some [102] }
def stopLine : Structure :=
  { Build.rect 105 .stopLine (m 0) (cm (-1300)) (m 10) (cm (-1250)) with
    markedBy := some .pavement, entranceOf := [103], entranceObserved := true, ways := some [101] }
def crosswalk : Structure :=
  { Build.rect 106 .crosswalk (m (-10)) (m (-14)) (m 10) (m (-10)) with
    marked := some true, entranceOf := [103], entranceObserved := true, ways := some [101] }

def base : List Structure := [intersectionI, highwayNS, highwayEW, laneS, laneW]
def withLine : List Structure := base ++ [stopLine]

def stopS : Device := Build.sign 10 .stopSign [103]
def yieldS : Device := Build.sign 11 .yieldSign [103]
def stopW : Device := Build.sign 12 .stopSign [104]
def yieldW : Device := Build.sign 13 .yieldSign [104]
def police (governs : List RegionId) : Device :=
  { Build.device 20 .humanDirection governs with
    humanRole := some .policeOfficer, humanIndication := some .proceed }
def signalOn (governs : List RegionId) : Device :=
  { Build.signal 21 governs [.circularGreen] with inoperative := some false, uncovered := some true }

def car (track : TrackId) (px py : Int) (heading : Vec) (speed : Int) : RoadUser :=
  Build.user track [.motorVehicle] (m px, m py) heading (mps speed) (cm 250, m 1, cm 75)
/-- x on x = 5 at northing `py`, heading north. -/
def xAt (py : Int) (speed : Int) : RoadUser := car 1 5 py Build.north speed
/-- y on y = -5 at easting `px`, heading east. -/
def yAt (px : Int) (speed : Int) : RoadUser := car 2 px (-5) Build.east speed
def withAccel (u : RoadUser) (a : Int) : RoadUser :=
  Build.withKin u (fun k => { k with accelLongitudinal := some (Units.metresPerSecondSq a) })
def withSight (u : RoadUser) : RoadUser := { u with sightAlongWay := some [(102, m 150)] }

def pair (xs ys : List RoadUser) : List (List RoadUser) := List.zipWith (fun a b => [a, b]) xs ys
def solo (xs : List RoadUser) : List (List RoadUser) := xs.map fun a => [a]

def traceOf (frames : List (List RoadUser)) (structs : List Structure) (devs : List Device) : Trace :=
  Build.trace frames.length 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (frames.getD k []) structs devs

def windowOf (n : Nat) : Option (Timestamp × Timestamp) := some (0, ((n : Int) - 1) * 1000)

/-- x approaches, rests twice at the stop line (front 0.5 m short of it), and enters i. -/
def xStopAtLine : List RoadUser := [xAt (-30) 8, xAt (-16) 0, xAt (-16) 0, xAt (-11) 4]
/-- y on cW at 15 m/s, outside i, 27.5 m short of it at x's entry. -/
def yHazard : List RoadUser := [yAt (-85) 15, yAt (-70) 15, yAt (-55) 15, yAt (-40) 15]
def forbidFrames : List (List RoadUser) := pair xStopAtLine yHazard

/-- `forbid` (violated): Stop sign on x's approach; the crossing highway's approaches carry no sign. x rests at its stop line, then enters i while vehicle y on the through highway's approach is outside i with gap to i below its speed times p.minor_entry_critical_gap. -/
def forbidTrace : Trace := traceOf forbidFrames withLine [stopS]

/-- `permit` (compliant): Same, but x waits until y has passed and enters when no through-highway vehicle is within the gap or in conflict in i. -/
def permitTrace : Trace :=
  traceOf
    (pair
      [xAt (-30) 8, xAt (-16) 0, xAt (-16) 0, xAt (-16) 0, xAt (-16) 0, xAt (-16) 0, xAt (-16) 0,
        xAt (-11) 4]
      [yAt (-70) 15, yAt (-55) 15, yAt (-40) 15, yAt (-25) 15, yAt (-10) 15, yAt 5 15, yAt 20 15,
        yAt 35 15])
    withLine [stopS]

/-- `idle` (not_applicable): No stop or yield sign governs x's approach; x enters i ahead of y. -/
def idleTrace : Trace := traceOf forbidFrames withLine []

/-- `blind` (unknown): As in forbid, but y's speed is not observed: whether it is an immediate hazard is unknown. -/
def blindTrace : Trace := traceOf forbidFrames withLine [stopS]

/-- `branch_1` (violated): x rests, then enters while vehicle y, having entered i from the through highway, is in i with closest approach within p.conflict_horizon below p.conflict_clearance.
    x has left cS at its entry (it occupied cS at the observation before). -/
def branch_1Trace : Trace :=
  traceOf
    (pair [xAt (-30) 8, xAt (-16) 0, xAt (-16) 0, xAt (-6) 2]
      [yAt (-24) 6, yAt (-18) 6, yAt (-12) 6, yAt (-6) 6])
    withLine [stopS]

/-- `branch_2` (compliant): x rests and enters with no other road user present: decided without a party. -/
def branch_2Trace : Trace := traceOf (solo xStopAtLine) withLine [stopS]

/-- `branch_3` (not_applicable): As in forbid, but x made no rest at the place (it rolled through): the act the condition refers to did not occur, so this yield duty does not arise (NRS_484B_257_1_o1 is violated). -/
def branch_3Trace : Trace :=
  traceOf (pair [xAt (-30) 10, xAt (-22) 7, xAt (-16) 3, xAt (-11) 4] yHazard) withLine [stopS]

/-- `branch_4` (compliant): Yield sign on x's approach; x slows on the approach, enters with the through highway clear (y far out on cW, its gap well beyond its speed times the critical gap). -/
def branch_4Trace : Trace :=
  traceOf
    (pair
      [withAccel (xAt (-40) 10) (-2), withAccel (xAt (-30) 8) (-2), withAccel (xAt (-20) 6) 0,
        withAccel (xAt (-11) 6) 0]
      [yAt (-180) 10, yAt (-170) 10, yAt (-160) 10, yAt (-150) 10])
    withLine [yieldS]

/-- `branch_5` (not_applicable): as forbid, but a police officer directs the traffic of x's approach. -/
def branch_5Trace : Trace := traceOf forbidFrames withLine [stopS, police [103]]

/-- `branch_6` (not_applicable): as forbid, but a police officer directs the intersection. -/
def branch_6Trace : Trace := traceOf forbidFrames withLine [stopS, police [100]]

/-- `branch_7` (not_applicable): as forbid, but an operating traffic signal governs x's approach. -/
def branch_7Trace : Trace := traceOf forbidFrames withLine [stopS, signalOn [103]]

/-- `branch_8` (not_applicable): as forbid, but an operating traffic signal governs the intersection. -/
def branch_8Trace : Trace := traceOf forbidFrames withLine [stopS, signalOn [100]]

/-- `branch_9` (violated): no stop line; x rests before the near crosswalk, then enters while y is within the gap. -/
def branch_9Trace : Trace :=
  traceOf (pair [xAt (-30) 8, xAt (-17) 0, xAt (-17) 0, xAt (-11) 4] yHazard)
    (base ++ [crosswalk]) [stopS]

/-- A crosswalk on the west side of i, marking cW (not x's approach). -/
def crosswalkWest : Structure :=
  { Build.rect 110 .crosswalk (m (-14)) (m (-10)) (m (-10)) (m 10) with
    marked := some true, entranceOf := [104], entranceObserved := true, ways := some [102] }
/-- A highway that does not meet i (x's view along it is short). -/
def farHighway : Structure := Build.rect 107 .highway (m (-200)) (m 150) (m 200) (m 160)

/-- `branch_10` (violated): no stop line, and no crosswalk on x's approach (one marks cW); x rests 0.5 m short of i with a 150 m view along the through highway (20 m along a highway that does not meet i), then enters while y is within the gap. -/
def branch_10Trace : Trace :=
  traceOf
    (pair
      ([xAt (-30) 8, xAt (-13) 0, xAt (-13) 0, xAt (-8) 4].map fun u =>
        { u with sightAlongWay := some [(102, m 150), (107, m 20)] })
      yHazard)
    (base ++ [crosswalkWest, farHighway]) [stopS]

/-- A second intersection region (109) on highway NS only, at the place of i, and a second
    northbound carrier (108) entering it, overlapping cS; the stop line and the stop sign serve
    both carriers. -/
def intersectionI2 : Structure :=
  { Build.rect 109 .intersection (m (-10)) (m (-10)) (m 10) (m 10) with ways := some [101] }
def laneS2 : Structure :=
  { Build.lane 108 (box (m 0) (m (-200)) (m 10) (m (-10))) Build.north (enters := some 109) with
    ways := some [101] }
def twinLine : Structure := { stopLine with entranceOf := [103, 108] }
def twin : List Structure := base ++ [intersectionI2, laneS2, twinLine]
def stopTwin : Device := Build.sign 10 .stopSign [103, 108]

/-- `branch_13` (compliant): x enters i (through cS) and i2 (through the second carrier) at once;
    a police officer directs cS, lifting the duty through it; through the second carrier no through
    highway meets i2. -/
def branch_13Trace : Trace := traceOf forbidFrames twin [stopTwin, police [103]]

/-- `branch_14` (compliant): as branch_13, but an operating signal governs cS instead. -/
def branch_14Trace : Trace := traceOf forbidFrames twin [stopTwin, signalOn [103]]

/-- `branch_15` (violated): as forbid, but a police officer directs cW only (not x's approach). -/
def branch_15Trace : Trace := traceOf forbidFrames withLine [stopS, police [104]]

/-- `branch_16` (violated): as forbid, but an operating signal governs cW only. -/
def branch_16Trace : Trace := traceOf forbidFrames withLine [stopS, signalOn [104]]

/-- The southbound approach from the north (113), on highway NS, entering i, with a stop sign. -/
def laneN : Structure :=
  { Build.lane 113 (box (m (-10)) (m 10) (m 0) (m 200)) Build.south (enters := some 100) with
    ways := some [101] }
def stopN : Device := Build.sign 14 .stopSign [113]

/-- `branch_17` (violated): yield sign on x's approach (the opposite approach has a stop sign; the
    crossing highway none); x slows, then enters while y is within the gap. -/
def branch_17Trace : Trace :=
  traceOf
    (pair
      [withAccel (xAt (-40) 10) (-2), withAccel (xAt (-30) 8) (-2), withAccel (xAt (-20) 6) 0,
        withAccel (xAt (-11) 6) 0]
      yHazard)
    (withLine ++ [laneN]) [yieldS, stopN]

/-- A stop place a sign indicates on cS (not a pavement line), and a pavement line marking cW. -/
def signLineS : Structure :=
  { Build.rect 111 .stopLine (m 0) (cm (-2500)) (m 10) (cm (-2450)) with
    markedBy := some .sign, entranceOf := [103], entranceObserved := true, ways := some [101] }
def paintedLineW : Structure :=
  { Build.rect 112 .stopLine (cm (-1300)) (m (-10)) (cm (-1250)) (m 0) with
    markedBy := some .pavement, entranceOf := [104], entranceObserved := true, ways := some [102] }

/-- `branch_18` (violated): no pavement line marks cS (a sign-indicated stop place does, and a painted
    line marks cW); x rests before the near crosswalk, then enters while y is within the gap. -/
def branch_18Trace : Trace :=
  traceOf (pair [xAt (-30) 8, xAt (-17) 0, xAt (-17) 0, xAt (-11) 4] yHazard)
    (base ++ [crosswalk, signLineS, paintedLineW]) [stopS]

/-- `branch_11` (compliant): as forbid, but y's approach carries a stop sign too: no through highway. -/
def branch_11Trace : Trace := traceOf forbidFrames withLine [stopS, stopW]

/-- `branch_12` (compliant): as forbid, but y's approach carries a yield sign: no through highway. -/
def branch_12Trace : Trace := traceOf forbidFrames withLine [stopS, yieldW]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") (frames : Nat := 4) : Scenario :=
  { name := name
    rule := "NRS_484B_257_1_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    window := windowOf frames
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant (frames := 8)
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .compliant
  , witness "branch_13" branch_13Trace .compliant
  , witness "branch_14" branch_14Trace .compliant
  , witness "branch_15" branch_15Trace .violated
  , witness "branch_16" branch_16Trace .violated
  , witness "branch_17" branch_17Trace .violated
  , witness "branch_18" branch_18Trace .violated ]

end TrafficSpecWitness.NRS_484B_257_1_o2
