/-
  Witnesses for NRS_484B_223_3c.

  The highway runs east–west (x east, y north), from x = -100 m to x = 100 m:
    region 1  eastbound through lane (the near lane for a car leaving a south-side driveway),
              y ∈ [0, 4] m, direction east;
    region 2  centre turn lane, y ∈ [4, 8] m (no designated direction);
    region 3  westbound through lane, y ∈ [8, 12] m, direction west;
    region 4  a driveway south of the highway, x ∈ [-3, 3], y ∈ [-10, 0] m.
  The car (track 1, a motor vehicle) is 4 m × 1.8 m (half-extents 2 m, 0.9 m). Scenes are 50 ms
  apart (the carla_scene_graph sampling), the car travels 0.25 m between scenes (5 m/s) along its
  heading, so its path length is 0.25 m × the scene index. Headings are exact unit vectors
  (Pythagorean triples), so a turn by a quarter is taken in five steps of about 16.3° and 20.6°;
  the yaw rate at a scene (325 or 412 °/s over the 50 ms before it) carries each step, and is zero
  wherever the heading is unchanged. A left turn from north to west through those steps
  integrates to about 89.95°, well beyond the turn threshold (45°).

  forbid   from the driveway north across lane 1 into the centre turn lane (entry at scene 20,
           heading north, moving across lane 1), the turn to the west in the centre lane (fully in
           it from the fourth turning step, heading change ≈ 73.7°), 30 m west in the centre lane,
           then into lane 3: ≈ 33.5 m counted, against 15.24 m (50 ft).
  permit   the same, but 2 m west in the centre lane before moving over: ≈ 5.75 m counted until the
           body first overlaps lane 3; it then rides the line between the centre lane and lane 3
           for 20 m before completing the merge.
  idle     the car runs east in lane 1 and never touches the centre lane.
  blind    as forbid, with kin.path_length unobserved.
  branch_1 the car drifts from lane 1 into the centre lane along the highway (heading 16.3° off
           east, cos 0.96 ≥ 0.9: it moves along lane 1 at the entry), runs east, then turns left
           out of it to the north: the heading change since entry passes the threshold while it is
           in the centre lane, but it came onto the lane along the highway — not applicable.
  branch_2 the car crosses the highway straight north from the driveway through all three lanes,
           without turning — not applicable (no left-hand turn onto the highway).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_223_3c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_223_3c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The map: the same in every scene. -/
def lane1 : Structure :=
  Build.lane 1 [(m (-100), m 0), (m 100, m 0), (m 100, m 4), (m (-100), m 4)] Build.east
def ctl : Structure := Build.rect 2 .centreTurnLane (m (-100)) (m 4) (m 100) (m 8)
def lane3 : Structure :=
  Build.lane 3 [(m (-100), m 8), (m 100, m 8), (m 100, m 12), (m (-100), m 12)] Build.west
def driveway : Structure := Build.rect 4 .drivewayOrAlleyEntrance (m (-3)) (m (-10)) (m 3) (m 0)
def structures : List Structure := [lane1, ctl, lane3, driveway]

/-- Exact unit headings between the cardinal ones. -/
def u (a : Int) (b : Int) (d : Nat) : Vec := (Q.mk' a d, Q.mk' b d)
-- heading left of north by ≈16.3°, 36.9°, 53.1°, 73.7°
def nw1 : Vec := u (-7) 24 25
def nw2 : Vec := u (-3) 4 5
def nw3 : Vec := u (-4) 3 5
def nw4 : Vec := u (-24) 7 25
-- heading left of east by ≈16.3°, 36.9°, 53.1°, 73.7°
def ne1 : Vec := u 24 7 25
def ne2 : Vec := u 4 3 5
def ne3 : Vec := u 3 4 5
def ne4 : Vec := u 7 24 25

def yawSmall : Q := Units.degrees 325   -- ≈16.26° over 50 ms
def yawLarge : Q := Units.degrees 412   -- ≈20.61° over 50 ms

/-- The distance travelled between two scenes. -/
def stepLen : Q := cm 25
def speed : Q := Units.metresPerSecond 5
def halfExtent : Q × Q × Q := (m 2, cm 90, cm 75)

/-- A move: the heading after it, and the yaw rate at the scene it reaches. -/
def straight (h : Vec) (n : Nat) : List (Vec × Q) := List.replicate n (h, Q.zero)

/-- North to west, to the left. -/
def turnNorthToWest : List (Vec × Q) :=
  [(nw1, yawSmall), (nw2, yawLarge), (nw3, yawSmall), (nw4, yawLarge), (Build.west, yawSmall)]

/-- East to north, to the left. -/
def turnEastToNorth : List (Vec × Q) :=
  [(ne1, yawSmall), (ne2, yawLarge), (ne3, yawSmall), (ne4, yawLarge), (Build.north, yawSmall)]

/-- The states (position, heading, yaw rate) from a start and a list of moves. -/
def states (start : Vec) (h0 : Vec) (moves : List (Vec × Q)) : List (Vec × Vec × Q) :=
  (moves.foldl (fun (acc : List (Vec × Vec × Q) × Vec) (mv : Vec × Q) =>
      let p := acc.2
      let p' : Vec := (Q.add p.1 (Q.mul mv.1.1 stepLen), Q.add p.2 (Q.mul mv.1.2 stepLen))
      (acc.1 ++ [(p', mv.1, mv.2)], p'))
    ([(start, h0, Q.zero)], start)).1

/-- The car at the k-th state. -/
def car (k : Nat) (st : Vec × Vec × Q) : RoadUser :=
  Build.withKin
    (Build.user 1 [.motorVehicle] st.1 st.2.1 speed halfExtent
      (some (Q.mul (Q.ofInt (Int.ofNat k)) stepLen)))
    (fun kn => { kn with yawRate := some st.2.2 })

/-- A trace of the car's states, one scene every 50 ms. -/
def drive (sts : List (Vec × Vec × Q)) : Trace :=
  Build.trace sts.length 0 (Units.milliseconds 50) fun k t =>
    Build.scene t (some 1) [car k (sts.getD k ((m 0, m 0), Build.north, Q.zero))] structures []

/-- From the driveway north across lane 1, the left turn in the centre lane, `run` steps west in
    it, then the move over into lane 3 (`straddle` steps on the line between the two). -/
def leftTurnIn (run straddle : Nat) : List (Vec × Vec × Q) :=
  if straddle == 0 then
    states (m 0, m (-3)) Build.north
      (straight Build.north 32 ++ turnNorthToWest ++ straight Build.west run
        ++ [(nw4, Q.neg yawSmall)] ++ straight nw4 61
        ++ [(Build.west, yawSmall)] ++ straight Build.west 10)
  else
    states (m 0, m (-3)) Build.north
      (straight Build.north 32 ++ turnNorthToWest ++ straight Build.west run
        ++ [(nw4, Q.neg yawSmall)] ++ straight nw4 25
        ++ [(Build.west, yawSmall)] ++ straight Build.west straddle
        ++ [(nw4, Q.neg yawSmall)] ++ straight nw4 35
        ++ [(Build.west, yawSmall)] ++ straight Build.west 10)

/-- `forbid` (violated): A car leaves a driveway, turns left across the near lanes into the centre turn lane, completes its turn there and travels along it about twice 50 feet before moving into the through lane. -/
def forbidTrace : Trace := drive (leftTurnIn 120 0)

/-- `permit` (compliant): The same manoeuvre, the car moving into the through lane well within 50 feet of completing its turn. -/
def permitTrace : Trace := drive (leftTurnIn 8 80)

/-- `idle` (not_applicable): The car keeps to its through lane and never enters the centre turn lane. -/
def idleTrace : Trace := drive (states (m (-20), m 2) Build.east (straight Build.east 40))

/-- `blind` (unknown): As forbid, but the path length is not observed while the car is in the centre turn lane. -/
def blindTrace : Trace := drive (leftTurnIn 120 0)

/-- `branch_1` (not_applicable): The car moves along its through lane into the centre turn lane, travels in it and turns left out of it: it came onto the lane along the highway, the case of NRS_484B_223_3b. -/
def branch_1Trace : Trace :=
  drive (states (m (-30), cm 208) Build.east
    (straight Build.east 20 ++ [(ne1, yawSmall)] ++ straight ne1 55 ++ [(Build.east, Q.neg yawSmall)]
      ++ straight Build.east 20 ++ turnEastToNorth ++ straight Build.north 20))

/-- `branch_2` (not_applicable): the car crosses the highway straight from the driveway, through the
    centre turn lane, without turning: no left-hand turn onto the highway. -/
def branch_2Trace : Trace :=
  drive (states (m 0, m (-3)) Build.north (straight Build.north 64))

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_223_3c"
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
  , witness "blind" blindTrace (.unknown []) ["kin.path_length"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_223_3c
