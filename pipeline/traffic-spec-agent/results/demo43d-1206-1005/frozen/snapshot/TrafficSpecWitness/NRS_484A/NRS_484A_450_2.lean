/-
  Witnesses for NRS_484A_450_2.

  The map (metres, +x east, +y north): a north–south highway g (40, x ∈ [-8, 8]) meets an
  east–west highway h (41, y ∈ [-4, 14]) at intersection i (10, x ∈ [-5, 5], y ∈ [0, 10]),
  which lies on both. The northbound lane c (20, x ∈ [0, 5], y ∈ [-100, 0], direction north,
  on g) enters i; the southbound lane 22 (x ∈ [-5, 0], y ∈ [10, 110]) enters i from the north.
  The near-side crosswalk k (30, y ∈ [-4, 0]) marks c; the far-side crosswalk 32 (y ∈ [10, 14])
  marks lane 22. Where a stop line l (31, y ∈ [-5, -4.5]) is built, k is not. The stop sign 50
  governs c (or, in branch_5, i).

  x (track 1) is a motor vehicle, half-length 2 m, half-width 1 m, centred at x = 2.5 m, heading
  north; one observation a second. With the stop-point tolerance (3 m) and the view bound (100 m)
  of the reading: a halt with the front 1 m (or 1.5 m) short of the mark is within reach by a
  clear margin, the approach start is the observation at which the body is 4 m or more short of
  the mark, and the sight along h is 150 m (permit) or 60 m (forbid).

  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484A.NRS_484A_450_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484A_450_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1

/-- x at northing `y` moving at `s` m/s. -/
def car (y s : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm 250, y) Build.north s (m 2, m 1, cm 75)

/-- x as `car`, with the sight along h. -/
def carSight (sight : Q) (y s : Q) : RoadUser :=
  { car y s with sightAlongWay := some [(41, sight)] }

-- Regions.
def intersectionI : Structure :=
  { Build.rect 10 .intersection (m (-5)) (m 0) (m 5) (m 10) with ways := some [40, 41] }
def laneC : Structure :=
  { Build.lane 20 [(m 0, m (-100)), (m 5, m (-100)), (m 5, m 0), (m 0, m 0)] Build.north
      (enters := some 10) with ways := some [40] }
/-- The same approach stretch, recorded as a directed roadway segment. -/
def roadwayC : Structure :=
  { Build.lane 21 [(m 0, m (-100)), (m 5, m (-100)), (m 5, m 0), (m 0, m 0)] Build.north
      (enters := some 10) with kind := .roadway, ways := some [40] }
def laneS : Structure :=
  { Build.lane 22 [(m (-5), m 10), (m 0, m 10), (m 0, m 110), (m (-5), m 110)] Build.south
      (enters := some 10) with ways := some [40] }
def crosswalkNear (marks : List RegionId) : Structure :=
  { Build.rect 30 .crosswalk (m (-5)) (m (-4)) (m 5) (m 0) with
      marked := some true, entranceOf := marks, entranceObserved := true, ways := some [40] }
def crosswalkFar : Structure :=
  { Build.rect 32 .crosswalk (m (-5)) (m 10) (m 5) (m 14) with
      marked := some true, entranceOf := [22], entranceObserved := true, ways := some [40] }
def stopLine (by_ : StopLineMarking) : Structure :=
  { Build.rect 31 .stopLine (m 0) (m (-5)) (m 5) (cm (-450)) with
      markedBy := some by_, entranceOf := [20], entranceObserved := true, ways := some [40] }
def highwayG : Structure := Build.rect 40 .highway (m (-8)) (m (-120)) (m 8) (m 130)
def highwayH : Structure := Build.rect 41 .highway (m (-60)) (m (-4)) (m 60) (m 14)
/-- A highway far behind x, on which neither i nor c lies. -/
def highwayFar : Structure := Build.rect 42 .highway (m (-60)) (m (-300)) (m 60) (m (-290))

def stopSign (governs : List RegionId) : Device := Build.sign 50 .stopSign governs

/-- The map with the near-side crosswalk. -/
def crosswalkMap : List Structure :=
  [intersectionI, laneC, laneS, crosswalkNear [20], crosswalkFar, highwayG, highwayH]
/-- The map with a stop line in place of the near-side crosswalk. -/
def stopLineMap (by_ : StopLineMarking) : List Structure :=
  [intersectionI, laneC, laneS, stopLine by_, crosswalkFar, highwayG, highwayH]

/-- One scene a second, x at the listed (northing, speed). -/
def drive (mk : Q → Q → RoadUser) (steps : List (Q × Q)) (structs : List Structure)
    (devs : List Device) : Trace :=
  Build.trace steps.length 0 (Units.seconds 1) fun k t =>
    let (y, s) := steps.getD k (Q.zero, Q.zero)
    Build.scene t (some 1) [mk y s] structs devs

/-- No halt: 6 m/s throughout, from 35 m short of i into it (entry at the seventh observation). -/
def throughSteps : List (Q × Q) :=
  [(m (-37), m 6), (m (-31), m 6), (m (-25), m 6), (m (-19), m 6), (m (-13), m 6),
   (m (-7), m 6), (m (-1), m 6), (m 5, m 6)]

/-- A halt with the body 1 m short of the near crosswalk (front at -5), then the entry. -/
def haltShortSteps : List (Q × Q) :=
  [(m (-37), m 6), (m (-31), m 6), (m (-25), m 6), (m (-19), m 5), (m (-14), m 4),
   (m (-10), m 3), (m (-7), m 0), (m (-7), m 0), (m (-4), m 3), (m (-1), m 4), (m 5, m 6)]

/-- `forbid` (violated): x (a car, vehicle aggregate) drives along lane c, which enters intersection i and which a stop sign governs; a marked crosswalk k is recorded by st.entrance_of as marking c. x starts far upstream of k, keeps kin.speed well above the resolution throughout, crosses k and enters i without a halt. -/
def forbidTrace : Trace := drive car throughSteps crosswalkMap [stopSign [20]]

/-- `permit` (compliant): Same map; x comes to rest with its front just short of k, its body within the stop-point tolerance and not overlapping k, then proceeds and enters i. -/
def permitTrace : Trace := drive car haltShortSteps crosswalkMap [stopSign [20]]

/-- `idle` (not_applicable): Same map but no stop sign governs c or i; x drives through i without halting. -/
def idleTrace : Trace := drive car throughSteps crosswalkMap []

/-- `blind` (unknown): As forbid, but x's kin.speed is not observed on the approach, so no halt can be found or excluded. -/
def blindTrace : Trace := drive car throughSteps crosswalkMap [stopSign [20]]

/-- `history_boundary` (violated): The recording begins with x on c just outside the stop-point zone of k upstream, moving; at the next observation x is inside the zone and it then crosses k and enters i without a halt. The first observation is the approach start, so the search ends there without the halt; whatever x did before the recording (a halt farther back included) is no halt at the place for this entry. -/
def history_boundaryTrace : Trace :=
  drive car [(m (-10), m 4), (m (-7), m 4), (m (-3), m 4), (m 1, m 4)] crosswalkMap [stopSign [20]]

/-- `branch_1` (compliant): No crosswalk marks c (associations observed); a stop line marked_by pavement is recorded as marking c; x halts with its body within the tolerance of the line, outside i, then enters i. -/
def branch_1Trace : Trace :=
  drive car
    [(m (-37), m 6), (m (-31), m 6), (m (-25), m 6), (m (-19), m 5), (m (-14), m 4),
     (m (-11), m 3), (m (-8), m 0), (m (-8), m 0), (m (-4), m 3), (m (-1), m 4), (m 5, m 6)]
    (stopLineMap .pavement) [stopSign [20]]

/-- `branch_2` (violated): As permit, but x halts with its footprint overlapping k, and nowhere before k, then enters i. -/
def branch_2Trace : Trace :=
  drive car
    [(m (-37), m 6), (m (-31), m 6), (m (-25), m 6), (m (-19), m 5), (m (-14), m 4),
     (m (-10), m 3), (m (-7), m 2), (m (-5), m 0), (m (-5), m 0), (m (-1), m 4), (m 5, m 6)]
    crosswalkMap [stopSign [20]]

/-- `branch_3` (compliant): No crosswalk and no pavement stop line mark c (associations observed); x halts outside i with its body within the tolerance of the intersecting highway, where st.sight_along_way along that highway is above the view bound, then enters i. (The only stop line marking c is marked_by sign.) -/
def branch_3Trace : Trace :=
  drive (carSight (m 150)) haltShortSteps (stopLineMap .sign) [stopSign [20]]

/-- `purpose_device_instruction_on` (violated): The forbid trace, with the stop sign governing c. -/
def purpose_device_instruction_onTrace : Trace := drive car throughSteps crosswalkMap [stopSign [20]]

/-- `purpose_device_instruction_off` (not_applicable): The forbid trace with the stop sign removed. -/
def purpose_device_instruction_offTrace : Trace := drive car throughSteps crosswalkMap []

/-- `branch_4` (violated): the approach carrier is a roadway recorded as a directed approach
    segment entering i (no lane recorded), the crosswalk marks it and the stop sign governs it;
    x drives through without a halt. -/
def branch_4Trace : Trace :=
  drive car throughSteps
    [intersectionI, roadwayC, laneS, crosswalkNear [21], crosswalkFar, highwayG, highwayH]
    [stopSign [21]]

/-- `branch_5` (violated): the stop sign governs i itself, not c; x drives through without a halt. -/
def branch_5Trace : Trace := drive car throughSteps crosswalkMap [stopSign [10]]

/-- `branch_6` (compliant): the pavement stop line governs; x halts straddling it, its reference
    point 30 cm past the line's far edge (x on l), outside i, then enters i. -/
def branch_6Trace : Trace :=
  drive car
    [(m (-37), m 6), (m (-31), m 6), (m (-25), m 6), (m (-19), m 5), (m (-14), m 4),
     (m (-10), m 3), (cm (-420), m 0), (cm (-420), m 0), (m (-1), m 4), (m 5, m 6)]
    (stopLineMap .pavement) [stopSign [20]]

/-- `branch_7` (violated): the pavement stop line governs; x drives through without a halt. -/
def branch_7Trace : Trace := drive car throughSteps (stopLineMap .pavement) [stopSign [20]]

/-- `branch_8` (violated): the third place governs (the only stop line is marked_by sign); x
    halts as in branch_3, but the sight along h there is 60 m, below the view bound; a highway far
    behind, on which neither i nor c lies, is in the map. -/
def branch_8Trace : Trace :=
  drive (carSight (m 60)) haltShortSteps (stopLineMap .sign ++ [highwayFar]) [stopSign [20]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484A_450_2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "history_boundary" history_boundaryTrace .violated (boundary := "x's travel on c before the recording begins, upstream of the approach start")
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated ]

end TrafficSpecWitness.NRS_484A_450_2
