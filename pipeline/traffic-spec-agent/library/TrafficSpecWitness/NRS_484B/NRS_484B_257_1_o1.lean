/-
  Witnesses for NRS_484B_257_1_o1.

  Geometry (cm in the code, metres here; +x east, +y north):
    - intersection x (2): the square [-5, 5] × [-5, 5], on the highways H1 (10, through, east–west,
      [-60, 60] × [-5, 5]) and H2 (11, side street, north–south, [-5, 5] × [-60, 60]);
    - approach lane c (3): x ∈ [0, 4], y ∈ [-60, -5], northbound, enters x, on H2;
      a second approach lane c2 (7): x ∈ [-4, 0], same span, northbound, enters x, on H2 (two-lane
      witnesses only);
    - through lane e (6): x ∈ [-60, -5], y ∈ [-4, 0], eastbound, enters x, on H1, no device;
    - stop line L (4): x ∈ [0, 4], y ∈ [-10, -9.5], pavement, marks c (list complete);
      stop line L2 (8): x ∈ [-4, 0], y ∈ [-22, -21.5], pavement, marks c2;
    - crosswalk K (5): x ∈ [-5, 5], y ∈ [-9, -6], marks c (list complete);
    - s (track 1): a motor vehicle, half-length 2.25, half-width 0.9, northbound at x = 2 (x = 0.5
      straddling c and c2 in the two-lane witnesses); its front is its reference y + 2.25, so it
      enters x when its reference passes y = -7.25;
    - v (track 2): a motor vehicle eastbound at y = -2 (yield witnesses).
  One observation per second; positions move by the mean of the sampled speeds. With the reading's
  stop-point tolerance (5 m), a body whose front lies within 5 m short of a place is in the stopping
  zone; each approach start is at least 1.75 m beyond it, each halt at most 1.75 m from its place.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_257_1_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_257_1_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def pt (x y : Int) : Vec := (cm x, cm y)

-- Binders ↦ tracks: s ↦ 1

-- ---------------------------------------------------------------------------------------------
-- The road
-- ---------------------------------------------------------------------------------------------
def hwThrough : Structure := Build.rect 10 .highway (cm (-6000)) (cm (-500)) (cm 6000) (cm 500)
def hwSide : Structure := Build.rect 11 .highway (cm (-500)) (cm (-6000)) (cm 500) (cm 6000)
def isec : Structure :=
  { Build.rect 2 .intersection (cm (-500)) (cm (-500)) (cm 500) (cm 500) with ways := some [10, 11] }
def laneC : Structure :=
  { Build.lane 3 [pt 0 (-6000), pt 400 (-6000), pt 400 (-500), pt 0 (-500)] Build.north (enters := some 2)
    with ways := some [11] }
def laneC2 : Structure :=
  { Build.lane 7 [pt (-400) (-6000), pt 0 (-6000), pt 0 (-500), pt (-400) (-500)] Build.north (enters := some 2)
    with ways := some [11] }
def laneE : Structure :=
  { Build.lane 6 [pt (-6000) (-400), pt (-500) (-400), pt (-500) 0, pt (-6000) 0] Build.east (enters := some 2)
    with ways := some [10] }
def stopLineL : Structure :=
  { Build.rect 4 .stopLine (cm 0) (cm (-1000)) (cm 400) (cm (-950))
    with markedBy := some .pavement, entranceOf := [3], entranceObserved := true, ways := some [11] }
def stopLineL2 : Structure :=
  { Build.rect 8 .stopLine (cm (-400)) (cm (-2200)) (cm 0) (cm (-2150))
    with markedBy := some .pavement, entranceOf := [7], entranceObserved := true, ways := some [11] }
def crosswalkK : Structure :=
  { Build.rect 5 .crosswalk (cm (-500)) (cm (-900)) (cm 500) (cm (-600))
    with marked := some true, entranceOf := [3], entranceObserved := true, ways := some [11] }

def road : List Structure := [hwThrough, hwSide, isec, laneC, laneE]
def withLine : List Structure := road ++ [stopLineL]
def withCrosswalk : List Structure := road ++ [crosswalkK]
def twoLanes : List Structure := road ++ [laneC2, stopLineL, stopLineL2]

-- ---------------------------------------------------------------------------------------------
-- The devices
-- ---------------------------------------------------------------------------------------------
def stopSign : Device := Build.sign 20 .stopSign [3]
def yieldSign : Device := Build.sign 21 .yieldSign [3]
def stopSignOnE : Device := Build.sign 22 .stopSign [6]
def stopSignBoth : Device := Build.sign 20 .stopSign [3, 7]
def officerOn (rs : List RegionId) : Device :=
  { Build.device 30 .humanDirection rs with humanRole := some .policeOfficer, humanIndication := some .proceed }
def stopGoSignal : Device :=
  { Build.signal 31 [3] [.circularGreen] with uncovered := some true, inoperative := some false }

-- ---------------------------------------------------------------------------------------------
-- The motion of s: (reference y in cm, speed in m/s, reversing)
-- ---------------------------------------------------------------------------------------------
def halfExt : Q × Q × Q := (cm 225, cm 90, cm 75)

def sAt (sx y spd : Int) (rev : Bool) : RoadUser :=
  let u := Build.user 1 [.motorVehicle] (pt sx y) Build.north (Units.metresPerSecond spd) halfExt
  if rev then Build.withKin u (fun k => { k with velocity := some (Build.scale Build.south (Units.metresPerSecond spd)) })
  else u

def vAt (x : Int) (spd : Int) : RoadUser :=
  Build.user 2 [.motorVehicle] (pt x (-200)) Build.east (Units.metresPerSecond spd) halfExt

/-- A trace from the motion of s, the road, the devices and the other road users per instant. -/
def mkTrace (sx : Int) (traj : List (Int × Int × Bool)) (structs : List Structure) (devs : List Device)
    (others : Nat → List RoadUser := fun _ => []) : Trace :=
  Build.trace traj.length 0 (Units.seconds 1) fun k t =>
    let (y, spd, rev) := traj.getD k (0, 0, false)
    Build.scene t (some 1) (sAt sx y spd rev :: others k) structs devs

def fw (l : List (Int × Int)) : List (Int × Int × Bool) := l.map fun (y, v) => (y, v, false)

/-- Halts with its front 0.75 m short of L (1.75 m short of K), then enters x at instant 9. -/
def haltAtLine : List (Int × Int × Bool) :=
  fw [(-3700, 8), (-2900, 8), (-2200, 6), (-1700, 4), (-1400, 2), (-1300, 0), (-1300, 0), (-1200, 2), (-900, 4), (-400, 6)]
/-- Never halts; approach start at instants 0–2, enters x at instant 4. -/
def driveThrough : List (Int × Int × Bool) :=
  fw [(-3700, 8), (-2900, 8), (-2100, 8), (-1300, 8), (-500, 8)]
/-- Recorded from within the stopping zone of L, moving; enters x at instant 2. -/
def fromWithinZone : List (Int × Int × Bool) :=
  fw [(-1500, 4), (-1100, 4), (-700, 4)]
/-- Halts with its front 1.75 m short of x (overlapping K where K is built), then enters x at 8. -/
def haltAtEdge : List (Int × Int × Bool) :=
  fw [(-3300, 8), (-2500, 8), (-1800, 6), (-1300, 4), (-1000, 2), (-900, 0), (-900, 0), (-800, 2), (-500, 4)]
/-- Brakes hard and comes to rest with its front 0.75 m inside x (the entry, instant 5). -/
def noseIn : List (Int × Int × Bool) :=
  fw [(-3100, 8), (-2300, 8), (-1600, 6), (-1100, 5), (-750, 2), (-650, 0), (-650, 0)]
/-- Halts with its reference point 1.5 m past L, body still short of x; enters x at instant 7. -/
def pastLine : List (Int × Int × Bool) :=
  fw [(-3200, 8), (-2400, 8), (-1700, 6), (-1200, 4), (-900, 2), (-800, 0), (-800, 0), (-700, 2)]
/-- Halts with its front 6.75 m short of L, then drives on and enters x at instant 7. -/
def farHalt : List (Int × Int × Bool) :=
  fw [(-3500, 8), (-2800, 6), (-2300, 4), (-2000, 2), (-1900, 0), (-1700, 4), (-1200, 6), (-500, 8)]
/-- Halts at L (instant 5), reverses beyond the stopping zone, drives on and enters x at instant 12;
    `shift` moves the whole path north. -/
def reverseAfterHalt (shift : Int) : List (Int × Int × Bool) :=
  ([(-3700, 8, false), (-2900, 8, false), (-2200, 6, false), (-1700, 4, false), (-1400, 2, false),
    (-1300, 0, false), (-1400, 2, true), (-1700, 4, true), (-2000, 2, true), (-2100, 0, false),
    (-1900, 4, false), (-1400, 6, false), (-700, 8, false)] : List (Int × Int × Bool)).map
    fun (y, v, r) => (y + shift, v, r)
/-- Halts at L, enters x (instant 7), backs out of x (instant 9), enters it again (instant 11)
    without another halt. -/
def reenter : List (Int × Int × Bool) :=
  [(-3700, 8, false), (-2900, 8, false), (-2200, 6, false), (-1700, 4, false), (-1400, 2, false),
   (-1300, 0, false), (-1100, 3, false), (-600, 5, false), (-550, 0, false), (-800, 2, true),
   (-900, 0, false), (-700, 3, false)]
/-- Slows to 4 m/s and enters x at instant 5 without halting (yield approach). -/
def slowThrough : List (Int × Int × Bool) :=
  fw [(-3700, 8), (-2900, 8), (-2200, 6), (-1600, 5), (-1100, 4), (-700, 4)]

-- ---------------------------------------------------------------------------------------------
-- The planned witnesses
-- ---------------------------------------------------------------------------------------------

/-- `forbid` (violated): A stop sign governs lane c, whose entrance a pavement stop line marks; s passes the line without coming to rest and enters intersection x; the whole approach is recorded; no officer and no operating signal. -/
def forbidTrace : Trace := mkTrace 200 driveThrough withLine [stopSign]

/-- `permit` (compliant): Same scene: s comes to rest within the stop-point tolerance short of the stop line, then enters x. -/
def permitTrace : Trace := mkTrace 200 haltAtLine withLine [stopSign]

/-- `idle` (not_applicable): No stop or yield sign governs s's approach lane; s enters x. (A stop
    sign governs the through lane e only.) -/
def idleTrace : Trace := mkTrace 200 driveThrough withLine [stopSignOnE]

/-- `blind` (unknown): s passes the stop line without halting and enters x; what the stop sign governs is not observed. -/
def blindTrace : Trace := mkTrace 200 driveThrough withLine [stopSign]

/-- `history_boundary` (violated): The recording begins with s already within the stopping zone of the stop line of its stop-sign approach, moving; it enters x; no halt is recorded and no approach start lies in the recording, so the recording alone shows the entry without the act. -/
def history_boundaryTrace : Trace := mkTrace 200 fromWithinZone withLine [stopSign]

/-- `purpose_device_instruction_on` (violated): The stop sign governs s's approach lane; s passes the stop line without halting and enters x. -/
def purpose_device_instruction_onTrace : Trace := mkTrace 200 driveThrough withLine [stopSign]

/-- `purpose_device_instruction_off` (not_applicable): The same scenes without the stop sign: s passes the line without halting and enters x. -/
def purpose_device_instruction_offTrace : Trace := mkTrace 200 driveThrough withLine []

-- ---------------------------------------------------------------------------------------------
-- Branch witnesses (the rule's tests)
-- ---------------------------------------------------------------------------------------------

/-- branch_1 (not_applicable): a police officer directs traffic at x; s drives through a stop-sign approach. -/
def branch1Trace : Trace := mkTrace 200 driveThrough withLine [stopSign, officerOn [2]]
/-- branch_2 (not_applicable): a signal head in stop-and-go operation governs c; s drives through. -/
def branch2Trace : Trace := mkTrace 200 driveThrough withLine [stopSign, stopGoSignal]
/-- branch_3 (compliant): s straddles c and c2, both stop-sign approaches; an officer directs c2
    only; s halts at c's line (not at c2's line, which lies behind it), then enters x. -/
def branch3Trace : Trace := mkTrace 50 haltAtLine twoLanes [stopSignBoth, officerOn [7]]
/-- branch_4 (violated): the same scene; s never halts. -/
def branch4Trace : Trace := mkTrace 50 driveThrough twoLanes [stopSignBoth, officerOn [7]]
/-- branch_5 (compliant): a yield sign governs c; no vehicle on the through highway; s slows and enters x without halting. -/
def branch5Trace : Trace := mkTrace 200 slowThrough withLine [yieldSign]
/-- branch_6 (violated): the same, with v approaching x on the through lane e on a collision course at the entry. -/
def branch6Trace : Trace :=
  mkTrace 200 slowThrough withLine [yieldSign] fun k => [vAt (-1050 - 1000 * (5 - (k : Int))) 10]
/-- branch_7 (violated): the same, with v already within x, having entered it from e, on a collision course at the entry. -/
def branch7Trace : Trace :=
  mkTrace 200 slowThrough withLine [yieldSign] fun k => [vAt (-100 - 300 * (5 - (k : Int))) 3]
/-- branch_8 (compliant): no stop line; s halts short of the crosswalk marking c, then enters x. -/
def branch8Trace : Trace := mkTrace 200 haltAtLine withCrosswalk [stopSign]
/-- branch_9 (violated): no stop line; s halts on the crosswalk, then enters x. -/
def branch9Trace : Trace := mkTrace 200 haltAtEdge withCrosswalk [stopSign]
/-- branch_10 (compliant): no stop line, no crosswalk; s halts at the entrance end of c, short of x. -/
def branch10Trace : Trace := mkTrace 200 haltAtEdge road [stopSign]
/-- branch_11 (violated): no stop line, no crosswalk; s comes to rest with its front already in x. -/
def branch11Trace : Trace := mkTrace 200 noseIn road [stopSign]
/-- branch_12 (violated): s halts with its reference point past the stop line, then enters x. -/
def branch12Trace : Trace := mkTrace 200 pastLine withLine [stopSign]
/-- branch_13 (violated): s halts farther from the stop line than the tolerance, then enters x without another halt. -/
def branch13Trace : Trace := mkTrace 200 farHalt withLine [stopSign]
/-- branch_14 (violated): s halts at the line, reverses out of the stopping zone (a new approach), then enters x without another halt. -/
def branch14Trace : Trace := mkTrace 200 (reverseAfterHalt 0) withLine [stopSign]
/-- branch_15 (violated): as branch_14, at the crosswalk (no stop line). -/
def branch15Trace : Trace := mkTrace 200 (reverseAfterHalt 0) withCrosswalk [stopSign]
/-- branch_16 (violated): as branch_14, at the entrance end of c (no stop line, no crosswalk). -/
def branch16Trace : Trace := mkTrace 200 (reverseAfterHalt 400) road [stopSign]
/-- branch_17 (violated): s halts at the line and enters x, backs out of x and enters it again without another halt. -/
def branch17Trace : Trace := mkTrace 200 reenter withLine [stopSign]

/-- Every trace here is at most 13 s long: the window covers all its instants. -/
def lastTs : Timestamp := 60000

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_257_1_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, lastTs)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "history_boundary" history_boundaryTrace .violated (boundary := "the approach of s on c before it came within the stop-point tolerance of the stop line, which lies before the recording begins")
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch1Trace .notApplicable
  , witness "branch_2" branch2Trace .notApplicable
  , witness "branch_3" branch3Trace .compliant
  , witness "branch_4" branch4Trace .violated
  , witness "branch_5" branch5Trace .compliant
  , witness "branch_6" branch6Trace .violated
  , witness "branch_7" branch7Trace .violated
  , witness "branch_8" branch8Trace .compliant
  , witness "branch_9" branch9Trace .violated
  , witness "branch_10" branch10Trace .compliant
  , witness "branch_11" branch11Trace .violated
  , witness "branch_12" branch12Trace .violated
  , witness "branch_13" branch13Trace .violated
  , witness "branch_14" branch14Trace .violated
  , witness "branch_15" branch15Trace .violated
  , witness "branch_16" branch16Trace .violated
  , witness "branch_17" branch17Trace .violated ]

end TrafficSpecWitness.NRS_484B_257_1_o1
