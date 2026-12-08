/-
  Witnesses for NRS_484B_250_4_o1.

  Geometry (metres, +x east, +y north; every figure is the witness's own and appears nowhere in the
  rule):
  - lane c (10): x ∈ [-100, 0], y ∈ [0, 4], direction east, enters intersection i (20); on highway
    h1 (50).
  - lane c2 (11): x ∈ [20, 120], y ∈ [-4, 0], direction west, enters i; on h1.
  - intersection i (20): x ∈ [0, 20], y ∈ [-10, 10]; on h1 and h2 (51), the crossing highway.
  - highways h1 (50): x ∈ [-100, 120], y ∈ [-10, 10]; h2 (51): x ∈ [0, 20], y ∈ [-100, 100].
  - stop line m (40): x ∈ [-9, -8.5], y ∈ [0, 4], marked on the pavement; its entrance list is c
    (present only where a line marks c).
  - crosswalk w (30): x ∈ [-4, 0], y ∈ [-4, 4], marked; its entrance list is c (present only where a
    crosswalk marks c).
  - far side: crosswalk w2 (31) x ∈ [20, 24] and pavement stop line m2 (41) x ∈ [26, 26.5], both
    recording c2 only (complete lists): marks that exclude c.
  - signal head 60: governs c (or i in `branch_4`); dark and inoperative, or circular green and not
    inoperative in `idle`.
  - x (track 1): a motor vehicle 4 m long, 2 m wide (half extents 2, 1), heading east along y = 2;
    its reference point's x coordinate and its speed are listed per second. Its body spans
    [px − 2, px + 2]; it occupies i once px + 2 ≥ 0.
  With p.stop_point_tolerance 3 m, p.speed_resolution 0.1 m/s and p.stop_view_sight_distance 100 m,
  a rest at the line has px = -12 (body 1.5 m short of the line), a rest before the crosswalk px = -7
  (1 m short), a rest at the edge of i px = -3 (1 m short); approach starts lie 5 m and more
  upstream of the zone; the rest past the line in `branch_3` (px = -2.5) is 4 m beyond it.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_4_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_250_4_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1

def highway1 : Structure := Build.rect 50 .highway (m (-100)) (m (-10)) (m 120) (m 10)
def highway2 : Structure := Build.rect 51 .highway (m 0) (m (-100)) (m 20) (m 100)

def laneC : Structure :=
  { Build.lane 10 [(m (-100), m 0), (m 0, m 0), (m 0, m 4), (m (-100), m 4)] Build.east
      (enters := some 20) with ways := some [50] }
def laneC2 : Structure :=
  { Build.lane 11 [(m 20, m (-4)), (m 120, m (-4)), (m 120, m 0), (m 20, m 0)] Build.west
      (enters := some 20) with ways := some [50] }
def inter : Structure :=
  { Build.rect 20 .intersection (m 0) (m (-10)) (m 20) (m 10) with ways := some [50, 51] }
def lineM : Structure :=
  { Build.rect 40 .stopLine (m (-9)) (m 0) (cm (-850)) (m 4) with
      markedBy := some .pavement, entranceOf := [10], entranceObserved := true, ways := some [50] }
def crossW : Structure :=
  { Build.rect 30 .crosswalk (m (-4)) (m (-4)) (m 0) (m 4) with
      marked := some true, entranceOf := [10], entranceObserved := true, ways := some [50] }
def crossW2 : Structure :=
  { Build.rect 31 .crosswalk (m 20) (m (-4)) (m 24) (m 4) with
      marked := some true, entranceOf := [11], entranceObserved := true, ways := some [50] }
def lineM2 : Structure :=
  { Build.rect 41 .stopLine (m 26) (m (-4)) (cm 2650) (m 0) with
      markedBy := some .pavement, entranceOf := [11], entranceObserved := true, ways := some [50] }

/-- The structures: c's stop line and crosswalk present where they mark c. -/
def structures (lineMarks crossMarks : Bool) : List Structure :=
  [laneC, laneC2, inter, crossW2, lineM2, highway1, highway2]
    ++ (if lineMarks then [lineM] else []) ++ (if crossMarks then [crossW] else [])

def deadHead (governs : List RegionId) : Device :=
  { Build.signal 60 governs [.dark] with inoperative := some true, uncovered := some true }
def greenHead : Device :=
  { Build.signal 60 [10] [.circularGreen] with inoperative := some false, uncovered := some true }

def userAt (px v : Q) (sight : Option (List (RegionId × Q))) : RoadUser :=
  { Build.user 1 [.motorVehicle] (px, m 2) Build.east v (m 2, m 1, m 1) with sightAlongWay := sight }

/-- One scene per second, x at the listed reference x coordinate and speed. -/
def traceOf (sts : List Structure) (dvs : List Device) (sight : Option (List (RegionId × Q)))
    (steps : List (Q × Q)) : Trace :=
  Build.trace steps.length 0 (Units.seconds 1) fun k t =>
    let (px, v) := steps[k]?.getD (m 0, m 0)
    Build.scene t (some 1) [userAt px v sight] sts dvs

/-- Approach at speed, past the line without a rest, into i. -/
def throughSteps : List (Q × Q) :=
  [(m (-40), m 12), (m (-28), m 12), (m (-16), m 11), (m (-6), m 6), (m (-1), m 4)]

/-- `forbid` (violated): A signal head governing x's lane c is dev.inoperative at t; a pavement-marked stop line marks c (st.entrance_of). x is observed upstream outside the stop zone, passes the line at speed above p.speed_resolution and enters i: no rest between the approach start and t. -/
def forbidTrace : Trace :=
  traceOf (structures true true) [deadHead [10]] none throughSteps

/-- `permit` (compliant): Same scene; x comes to rest (kin.speed at most p.speed_resolution) with its body within p.stop_point_tolerance of the line, short of it, then enters i. -/
def permitTrace : Trace :=
  traceOf (structures true true) [deadHead [10]] none
    [(m (-40), m 10), (m (-26), m 10), (m (-16), m 5), (m (-12), m 0), (m (-1), m 6)]

/-- `idle` (not_applicable): The head governing c shows circular_green and dev.inoperative is false at t; x enters i without stopping. -/
def idleTrace : Trace :=
  traceOf (structures true true) [greenHead] none throughSteps

/-- `blind` (unknown): As in forbid, but dev.inoperative is not observed for the head at t: whether the duty arises is unknown and x made no rest. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): No stop line marks c (complete entrance lists exclude it); a crosswalk marks c; x rests short of the crosswalk, not overlapping it, within p.stop_point_tolerance of it, then enters. -/
def branch_1Trace : Trace :=
  traceOf (structures false true) [deadHead [10]] none
    [(m (-40), m 10), (m (-26), m 10), (m (-12), m 4), (m (-7), m 0), (m (-1), m 6)]

/-- `branch_2` (compliant): Neither a stop line nor a crosswalk marks c; x rests on c outside i within p.stop_point_tolerance of i where st.sight_along_way along the crossing highway is at least p.stop_view_sight_distance. -/
def branch_2Trace : Trace :=
  traceOf (structures false false) [deadHead [10]] (some [(51, m 150)])
    [(m (-40), m 10), (m (-26), m 10), (m (-12), m 6), (m (-3), m 0), (m (-1), m 4)]

/-- `branch_3` (violated): A stop line marks c; x rolls past it and rests only inside the crosswalk beyond it, more than p.stop_point_tolerance past the line, then enters i: no rest at the line. -/
def branch_3Trace : Trace :=
  traceOf (structures true true) [deadHead [10]] none
    [(m (-40), m 10), (m (-25), m 10), (m (-12), m 6), (cm (-250), m 0), (m (-1), m 3)]

/-- `history_boundary` (violated): The recording begins with x already on c inside the stop zone of the line, moving; no rest is recorded and x enters i at an inoperative signal. History before the recording is not counted: the search over what the recording holds finds no rest, and the verdict is decided from the recording. -/
def history_boundaryTrace : Trace :=
  traceOf (structures true true) [deadHead [10]] none
    [(m (-13), m 5), (m (-8), m 6), (m (-1), m 7)]

/-- `branch_4` (violated): the inoperative head governs the intersection i itself, not c; x passes the line without a rest and enters i. -/
def branch_4Trace : Trace :=
  traceOf (structures true true) [deadHead [20]] none throughSteps

/-- `branch_5` (violated): x leaves c and is wholly inside i at the entry observation (it occupied c only at the observation before); no rest at the line. -/
def branch_5Trace : Trace :=
  traceOf (structures true true) [deadHead [10]] none
    [(m (-40), m 12), (m (-28), m 12), (m (-16), m 11), (m (-6), m 10), (m 4, m 10)]

/-- `branch_6` (violated): x rests at the line, backs out of the zone upstream (a new approach), comes back and passes the line without a rest into i. -/
def branch_6Trace : Trace :=
  traceOf (structures true true) [deadHead [10]] none
    [(m (-40), m 10), (m (-26), m 10), (m (-12), m 0), (m (-30), m 6), (m (-16), m 8),
     (m (-6), m 10), (m (-1), m 9)]

/-- `branch_7` (violated): no mark records c; x rests on c within p.stop_point_tolerance of i, but the sight along the crossing highway is short of p.stop_view_sight_distance there. -/
def branch_7Trace : Trace :=
  traceOf (structures false false) [deadHead [10]] (some [(51, m 50)])
    [(m (-40), m 10), (m (-26), m 10), (m (-12), m 6), (m (-3), m 0), (m (-1), m 4)]

/-- `branch_8` (violated): no stop line marks c, a crosswalk does; x rests overlapping the crosswalk (not before entering it), then enters i. -/
def branch_8Trace : Trace :=
  traceOf (structures false true) [deadHead [10]] none
    [(m (-40), m 10), (m (-26), m 10), (m (-12), m 6), (m (-3), m 0), (m (-1), m 3)]

/-- `branch_9` (violated): a crosswalk alone marks c; x rests before it, backs out of the zone upstream, comes back and enters i without a rest. -/
def branch_9Trace : Trace :=
  traceOf (structures false true) [deadHead [10]] none
    [(m (-40), m 10), (m (-26), m 10), (m (-7), m 0), (m (-30), m 6), (m (-16), m 8),
     (m (-6), m 8), (m (-1), m 6)]

/-- `branch_10` (violated): no mark records c; x rests near i with the sight, backs out of the zone upstream, comes back and enters i without a rest. -/
def branch_10Trace : Trace :=
  traceOf (structures false false) [deadHead [10]] (some [(51, m 150)])
    [(m (-40), m 10), (m (-26), m 10), (m (-3), m 0), (m (-30), m 6), (m (-14), m 8),
     (m (-5), m 8), (m (-1), m 6)]

/-- `branch_11` (violated): x rests at the line and enters i (compliant at that entry), backs out onto c within the zone and enters i again without a new rest: the search ends at the previous entry. -/
def branch_11Trace : Trace :=
  traceOf (structures true true) [deadHead [10]] none
    [(m (-40), m 10), (m (-26), m 10), (m (-12), m 0), (m (-1), m 5), (m (-6), m 3), (m (-1), m 4)]

def witness (name : String) (τ : Trace) (expected : Verdict) (last : Timestamp)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_250_4_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated 4000
  , witness "permit" permitTrace .compliant 4000
  , witness "idle" idleTrace .notApplicable 4000
  , witness "blind" blindTrace (.unknown []) 4000 ["dev.inoperative"]
  , witness "branch_1" branch_1Trace .compliant 4000
  , witness "branch_2" branch_2Trace .compliant 4000
  , witness "branch_3" branch_3Trace .violated 4000
  , witness "history_boundary" history_boundaryTrace .violated 2000 (boundary := "the approach start upstream of the stop line, and any rest x made there, lie before the recording begins")
  , witness "branch_4" branch_4Trace .violated 4000
  , witness "branch_5" branch_5Trace .violated 4000
  , witness "branch_6" branch_6Trace .violated 6000
  , witness "branch_7" branch_7Trace .violated 4000
  , witness "branch_8" branch_8Trace .violated 4000
  , witness "branch_9" branch_9Trace .violated 6000
  , witness "branch_10" branch_10Trace .violated 6000
  , witness "branch_11" branch_11Trace .violated 5000 ]

end TrafficSpecWitness.NRS_484B_250_4_o1
