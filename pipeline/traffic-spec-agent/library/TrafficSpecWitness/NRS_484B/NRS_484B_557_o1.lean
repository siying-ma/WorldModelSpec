/-
  Witnesses for NRS_484B_557_o1.

  Geometry (world frame, +x east): an eastbound lane `1` (y from -2 to 2 m, direction east) runs
  from x = -150 m to x = 60 m through a railroad crossing `2` (x from 0 to 6 m, y from -10 to 10 m,
  kind railroad). The lane is recorded as entering no intersection; an intersection `3` lies
  further east (x from 80 to 100 m), which the lane does not enter. A stop sign `10` governs lane 1.
  In `permit` the lane is cut at the crossing: lane `1` from -150 to 0 m (governed) and lane `5`
  from 6 to 60 m beyond it. In `idle` the stop sign governs only a westbound lane `4` (y from 2 to
  6 m) that the car never occupies.

  The car (track 1) heads east, half-length 2 m, half-width 0.9 m; its front is 2 m ahead of its
  position. Observations are 1 s apart; each witness's list gives the car's x position and speed per
  observation. 50 ft = 15.24 m, 15 ft = 4.572 m: every distance a witness rests at is well inside or
  well outside that band (8 m inside; 2 m, 3 m, 17 m, 25 m outside), except where noted.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_557_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_557_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

/-- The car at an x position (m) with a speed (m/s), heading east on y = 0. -/
def car (p : Q × Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (p.1, Q.zero) Build.east p.2 (m 2, cm 90, cm 75)

/-- An eastbound lane between two x positions. -/
def eastLane (id : RegionId) (x0 x1 : Int) (enters : Option RegionId := none) : Structure :=
  Build.lane id [(m x0, m (-2)), (m x1, m (-2)), (m x1, m 2), (m x0, m 2)] Build.east
    (enters := enters) (entersNone := enters.isNone)

def westLane : Structure :=
  Build.lane 4 [(m (-150), m 2), (m 60, m 2), (m 60, m 6), (m (-150), m 6)] Build.west
    (entersNone := true)

def crossing : Structure :=
  { Build.rect 2 .railwayCrossing (m 0) (m (-10)) (m 6) (m 10) with crossingKind := some .railroad }

def intersection : Structure := Build.rect 3 .intersection (m 80) (m (-10)) (m 100) (m 10)

def stopSign (governs : List RegionId) : Device := Build.sign 10 .stopSign governs

/-- The standard world: lane 1 through the crossing, the intersection ahead, the stop sign on lane 1. -/
def through : List Structure := [eastLane 1 (-150) 60, crossing, intersection]

def mkTrace (ps : List (Q × Q)) (structs : List Structure) (devs : List Device) : Trace :=
  Build.trace ps.length 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (ps.getD k (Q.zero, Q.zero))] structs devs

/-- forbid: from about 100 m out at 10 m/s, a rest with the front 17 m (56 ft) from the crossing,
    outside the band, then on without a halt; entry at k = 13. -/
def forbidPs : List (Q × Q) :=
  [ (m (-104), mps 10), (m (-94), mps 10), (m (-84), mps 10), (m (-74), mps 10), (m (-64), mps 10)
  , (m (-54), mps 10), (m (-44), mps 10), (m (-34), mps 10), (m (-24), mps 10)
  , (m (-19), mps 0), (m (-19), mps 0)
  , (m (-16), mps 6), (m (-8), mps 10), (m 2, mps 10), (m 12, mps 10) ]

/-- `forbid` (violated): A car drives along a lane governed by a stop sign, recorded as entering no intersection, approaches a railroad crossing from 100 m away and enters it without coming to rest anywhere within 15 to 50 feet of it. -/
def forbidTrace : Trace := mkTrace forbidPs through [stopSign [1]]

/-- permit: the car comes to rest with its front 8 m (26 ft) from the crossing, then enters it
    (k = 14); the lane is cut at the crossing, so at the entry the car overlaps the crossing only. -/
def permitPs : List (Q × Q) :=
  [ (m (-100), mps 10), (m (-90), mps 10), (m (-80), mps 10), (m (-70), mps 10), (m (-60), mps 10)
  , (m (-50), mps 10), (m (-40), mps 10), (m (-30), mps 10), (m (-20), mps 10)
  , (cm (-1250), mps 5), (m (-10), mps 0), (m (-10), mps 0), (cm (-750), mps 5), (cm (-250), mps 5)
  , (cm 350, mps 7), (m 11, mps 8) ]

/-- `permit` (compliant): The same car comes to rest about 8 m (26 ft) from the crossing, then proceeds and enters it. -/
def permitTrace : Trace :=
  mkTrace permitPs [eastLane 1 (-150) 0, eastLane 5 6 60, crossing, intersection] [stopSign [1]]

def idlePs : List (Q × Q) :=
  [ (m (-43), mps 10), (m (-33), mps 10), (m (-23), mps 10), (m (-13), mps 10), (m (-3), mps 10)
  , (m 7, mps 10), (m 17, mps 10) ]

/-- `idle` (not_applicable): A car enters a railroad crossing from a lane no stop sign governs. -/
def idleTrace : Trace := mkTrace idlePs (through ++ [westLane]) [stopSign [4]]

/-- `blind` (unknown): As forbid, but the crossing's outline is not recorded, so the distance from the car to it is unknown throughout the approach. -/
def blindTrace : Trace := mkTrace forbidPs through [stopSign [1]]

/-- branch_1: rest with the front 2 m from the crossing, then entry at k = 11. -/
def branch_1Ps : List (Q × Q) :=
  [ (m (-89), mps 10), (m (-79), mps 10), (m (-69), mps 10), (m (-59), mps 10), (m (-49), mps 10)
  , (m (-39), mps 10), (m (-29), mps 10), (m (-19), mps 10), (m (-9), mps 10)
  , (m (-4), mps 0), (m (-4), mps 0), (m (-1), mps 6), (m 7, mps 10), (m 17, mps 10) ]

/-- `branch_1` (violated): The car comes to rest only 2 m from the crossing (closer than 15 feet), then enters it: the halt is outside the band. -/
def branch_1Trace : Trace := mkTrace branch_1Ps through [stopSign [1]]

/-- history_boundary: the recording starts with the front 10.5 m from the crossing, moving at
    5 m/s; entry at k = 3. -/
def history_boundaryPs : List (Q × Q) :=
  [ (cm (-1250), mps 5), (cm (-750), mps 5), (cm (-250), mps 5), (cm 250, mps 5), (cm 750, mps 5)
  , (cm 1250, mps 5) ]

/-- `history_boundary` (violated): The recording begins with the car moving on the governed lane 10 m from the crossing; it enters the crossing without a recorded halt in the band. -/
def history_boundaryTrace : Trace := mkTrace history_boundaryPs through [stopSign [1]]

/-- `branch_2` (not_applicable): as forbid, but the governed lane is recorded as entering the
    intersection ahead: the stop sign is the junction's, not the crossing's. -/
def branch_2Trace : Trace :=
  mkTrace forbidPs [eastLane 1 (-150) 60 (enters := some 3), crossing, intersection] [stopSign [1]]

/-- branch_3: halt in the band (front 10 m), then backing out to 25 m (a new approach start), then
    on to the crossing without a new halt; entry at k = 12. -/
def branch_3Ps : List (Q × Q) :=
  [ (m (-32), mps 10), (m (-22), mps 10), (cm (-1450), mps 5), (m (-12), mps 0), (m (-12), mps 0)
  , (cm (-1450), mps 5), (cm (-1950), mps 5), (cm (-2450), mps 5), (m (-27), mps 0)
  , (cm (-2450), mps 5), (m (-17), mps 10), (m (-7), mps 10), (m 3, mps 10), (m 13, mps 10) ]

/-- `branch_3` (violated): the car halts in the band, backs up beyond 50 feet (a new approach
    begins) and returns into the crossing without halting again. -/
def branch_3Trace : Trace := mkTrace branch_3Ps through [stopSign [1]]

/-- branch_4: halt in the band (front 10 m), entry at k = 7 (met), backing out of the crossing to
    a rest 3 m from it, re-entry at k = 13 without a new halt in the band. -/
def branch_4Ps : List (Q × Q) :=
  [ (m (-32), mps 10), (m (-22), mps 10), (cm (-1450), mps 5), (m (-12), mps 0), (m (-12), mps 0)
  , (cm (-950), mps 5), (cm (-350), mps 7), (m 2, mps 4), (m 3, mps 0), (m 0, mps 4)
  , (m (-4), mps 4), (m (-5), mps 0), (m (-3), mps 4), (m 2, mps 6), (m 10, mps 10) ]

/-- `branch_4` (violated): the car halts in the band and enters the crossing (that entry complies),
    backs out without going beyond 50 feet, and re-enters: the search for the second entry ends at
    the first entry, and no halt in the band follows it. -/
def branch_4Trace : Trace := mkTrace branch_4Ps through [stopSign [1]]

/-- The last instant (ms) of a trace of `ps.length` observations 1 s apart. -/
def lastInstant (ps : List (Q × Q)) : Timestamp := (ps.length - 1) * 1000

def witness (name : String) (τ : Trace) (ps : List (Q × Q)) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_557_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, lastInstant ps)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace forbidPs .violated
  , witness "permit" permitTrace permitPs .compliant
  , witness "idle" idleTrace idlePs .notApplicable
  , witness "blind" blindTrace forbidPs (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace branch_1Ps .violated
  , witness "history_boundary" history_boundaryTrace history_boundaryPs .violated (boundary := "the approach start (the car more than 50 feet upstream of the crossing) lies before the first observation of the recording")
  , witness "branch_2" branch_2Trace forbidPs .notApplicable
  , witness "branch_3" branch_3Trace branch_3Ps .violated
  , witness "branch_4" branch_4Trace branch_4Ps .violated ]

end TrafficSpecWitness.NRS_484B_557_o1
