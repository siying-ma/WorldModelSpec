/-
  Witnesses for NRS_484B_400_2b.

  The map (metres, +x east, +y north), the same in every scene:
    highway 1 (east–west) the band y ∈ [-10, 10]; highway 2 (north–south) the band x ∈ [-10, 10];
    intersection 3 the square [-10, 10]², lying on both highways;
    lane 10: northbound approach on highway 2, x ∈ [0, 10], y ∈ [-60, -10], enters 3;
    lane 11: eastbound lane of highway 1's west arm, y ∈ [-10, 0], x ∈ [-60, -10], enters 3
             (the half beyond the centreline for a road user leaving 3 westwards);
    lane 12: westbound lane of highway 1's west arm, y ∈ [0, 10], x ∈ [-60, -10], enters none.
  The subject (track 1, a motor vehicle, half-length 2 m, half-width 1 m) is observed every 50 ms
  (25 scenes, t = 0 … 1200 ms). Scenes 0–1: on lane 10 at (5, -14), outside 3. Scenes 2–22: inside 3
  (entry at scene 2); on a turn its heading goes from north to west through distinct directions and
  its yaw rate is 90 deg/s from scene 3 to 22, so the heading change since entry is 90 deg at
  leaving (bound 45 deg). Scene 23: it has left 3 westwards, at (-14, -5) on lane 11 (forbid) or
  (-14, 5) on lane 12 (permit); scene 24 further west. A straight crossing keeps heading north and
  zero yaw and leaves 3 northwards at (5, 14).
  The left-turn intention at 3 is declared (true or false) at every scene.
  branch_5/6 add a second intersection 4 with the same square, lying only on highway 5 (which
  carries a median, or a one-way roadway), and lane 13 over lane 12 entering 4: s leaves 3 and 4
  together onto lanes 12 and 13; the duty is owed at 3 only, so the obligation's repeated selection
  of x (two-directional highways) is what keeps the verdict compliant.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_400_2b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_400_2b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Int) : List Vec := [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

def baseMap : List Structure :=
  [ Build.rect 1 .highway (m (-60)) (m (-10)) (m 60) (m 10)
  , Build.rect 2 .highway (m (-10)) (m (-60)) (m 10) (m 60)
  , { Build.rect 3 .intersection (m (-10)) (m (-10)) (m 10) (m 10) with ways := some [1, 2] }
  , { Build.lane 10 (box 0 (-60) 10 (-10)) Build.north (enters := some 3) with ways := some [2] }
  , { Build.lane 11 (box (-60) (-10) (-10) 0) Build.east (enters := some 3) with ways := some [1] }
  , { Build.lane 12 (box (-60) 0 (-10) 10) Build.west (entersNone := true) with ways := some [1] } ]

/-- Highway 1's west arm is a one-way roadway. -/
def oneWayMap : List Structure :=
  baseMap ++ [ { Build.rect 20 .oneWayRoadway (m (-60)) (m (-10)) (m (-10)) (m 10) with ways := some [1] } ]

/-- Highway 1 carries a median on its west arm. -/
def medianMap : List Structure :=
  baseMap ++ [ { Build.rect 21 .medianOrDivider (m (-60)) (cm (-20)) (m (-10)) (cm 20) with ways := some [1] } ]

/-- A second intersection 4, coinciding with 3, lying only on highway 5, which carries `extra`
    (a median or a one-way roadway); lane 13 (over lane 12) is an approach to 4. -/
def secondJunctionMap (extra : Structure) : List Structure :=
  baseMap ++
  [ Build.rect 5 .highway (m (-60)) (m (-10)) (m 60) (m 10)
  , { Build.rect 4 .intersection (m (-10)) (m (-10)) (m 10) (m 10) with ways := some [5] }
  , { Build.lane 13 (box (-60) 0 (-10) 10) Build.east (enters := some 4) with ways := some [5] }
  , extra ]

def medianOn5 : Structure :=
  { Build.rect 22 .medianOrDivider (m (-60)) (cm (-20)) (m (-10)) (cm 20) with ways := some [5] }

def oneWayOn5 : Structure :=
  { Build.rect 23 .oneWayRoadway (m 10) (m (-10)) (m 60) (m 10) with ways := some [5] }

def car (pos : Vec) (heading : Vec) (yaw : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] pos heading (Units.metresPerSecond 5) (m 2, m 1, m 1))
    (fun k => { k with yawRate := some yaw })

def intentAt3 (v : Bool) : List DeclaredIntent :=
  [ { vehicle := 1, target := 3, values := [("int.left_turn", v)] } ]

/-- A left turn through 3, leaving westwards at `exitY`. -/
def turnTrace (exitY : Int) (intends : Bool) (map : List Structure)
    (intents : List DeclaredIntent := intentAt3 intends) : Trace :=
  Build.trace 25 0 (Units.milliseconds 50) fun k t =>
    let u :=
      if k < 2 then car (m 5, m (-14)) Build.north Q.zero
      else if k ≤ 22 then
        let i : Int := (k : Int) - 2
        car (cm (500 - 50 * i), m 0) (m (-i), m (20 - i))
          (if i == 0 then Q.zero else Units.degrees 90)
      else car (m (-14 - 4 * ((k : Int) - 23)), m exitY) Build.west Q.zero
    Build.scene t (some 1) [u] map [] (intents := intents)

/-- A straight crossing of 3 northwards. -/
def straightTrace (intends : Bool) : Trace :=
  Build.trace 25 0 (Units.milliseconds 50) fun k t =>
    let u :=
      if k < 2 then car (m 5, m (-14)) Build.north Q.zero
      else if k ≤ 22 then car (m 5, cm (-600 + 60 * ((k : Int) - 2))) Build.north Q.zero
      else car (m 5, m (14 + 4 * ((k : Int) - 23))) Build.north Q.zero
    Build.scene t (some 1) [u] baseMap [] (intents := intentAt3 intends)

/-- `forbid` (violated): Both highways at x two-way and undivided; s, declared to intend a left turn at x, turns left through x and leaves it with its footprint on a lane of the entered highway that runs into x (cutting into the opposing half). -/
def forbidTrace : Trace := turnTrace (-5) true baseMap

/-- `permit` (compliant): As forbid, but s leaves x into the outbound lane, overlapping no lane that enters x. -/
def permitTrace : Trace := turnTrace 5 true baseMap

/-- `idle` (not_applicable): s, declared to go straight, crosses x with a small heading change. -/
def idleTrace : Trace := straightTrace false

/-- `blind` (unknown): As forbid, but the entry of the lane s overlaps on leaving is unobserved. -/
def blindTrace : Trace := turnTrace (-5) true baseMap

/-- `branch_1` (not_applicable): The intersecting highway is a one-way roadway. -/
def branch_1Trace : Trace := turnTrace (-5) true oneWayMap

/-- `branch_2` (not_applicable): As forbid, but the entered highway carries a median (divided). -/
def branch_2Trace : Trace := turnTrace (-5) true medianMap

/-- `branch_3` (not_applicable): As forbid, but no left turn is declared at x. -/
def branch_3Trace : Trace := turnTrace (-5) false baseMap

/-- `branch_4` (not_applicable): s declares a left turn at x but crosses it straight (no turn made). -/
def branch_4Trace : Trace := straightTrace true

def intentsAt3And4 : List DeclaredIntent :=
  intentAt3 true ++ [ { vehicle := 1, target := 4, values := [("int.left_turn", true)] } ]

/-- `branch_5` (compliant): As permit; s also leaves, after a declared left turn, the coinciding
    intersection 4 onto lane 13 that runs into 4, but 4 lies on a divided highway: no duty at 4. -/
def branch_5Trace : Trace := turnTrace 5 true (secondJunctionMap medianOn5) intentsAt3And4

/-- `branch_6` (compliant): As branch_5, the highway of 4 carrying a one-way roadway, not a median. -/
def branch_6Trace : Trace := turnTrace 5 true (secondJunctionMap oneWayOn5) intentsAt3And4

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_400_2b"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 1200)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.lane_enters"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant ]

end TrafficSpecWitness.NRS_484B_400_2b
