/-
  Witnesses for NRS_484B_413_2.

  Geometry: one straight carrier, 4 m wide (y from -2 m to 2 m), from x = -20 m to x = 400 m, its
  designated direction east (+x): a lane (region 10) in most witnesses, a roadway carrying a
  direction (region 20) in branch_5. Vehicle x (track 1, a motor vehicle, half-extent 2 m × 1 m ×
  0.75 m) runs along y = 0 at 10 m/s, one observation a second, its path length 10 m per second
  from 0 at the first observation. In the departing witnesses its heading is east up to the
  observation at 15 s (path 150 m) and turns at 16 s (path 160 m) to (1, ±0.08): a component across
  the lane's direction of about ±0.08 (the reading's bound is 0.05), kept to the end (18 s), so the
  departure rises once, at 16 s, with x inside the carrier then and before. The last 300 ft before it
  run from path 68.56 m to 160 m, the last 100 ft from 129.52 m to 160 m. A signal "from path P"
  is shown at every observation whose path is at least P (and is off, or no arm signal, before).
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_413_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_413_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1

def asmId : AsmId := "asm.business_or_residential_district"

/-- The lane: direction east. -/
def laneL : Structure :=
  Build.lane 10 [(m (-20), m (-2)), (m 400, m (-2)), (m 400, m 2), (m (-20), m 2)] Build.east

/-- The roadway (branch_5): same strip, a roadway whose designated direction is east. -/
def roadwayW : Structure :=
  { Build.rect 20 .roadway (m (-20)) (m (-2)) (m 400) (m 2) with
    lane := some { direction := some Build.east } }

/-- Headings: along the carrier, rotated left, rotated right. -/
def along : Vec := Build.east
def leftward : Vec := (Units.ratio 1 1, Units.ratio 8 100)
def rightward : Vec := (Units.ratio 1 1, Units.ratio (-8) 100)

/-- Departure observation (s) and the length of the traces. -/
def kDepart : Nat := 16
def nScenes : Nat := 19

/-- x at observation k: heading `h`, indicator `ti`, arm signal `hs`. -/
def body (k : Nat) (h : Vec) (ti : TurnIndicatorState) (hs : HandSignal) : RoadUser :=
  Build.withSignals
    (Build.user 1 [.motorVehicle] (m (10 * (k : Int)), Q.zero) h (Units.metresPerSecond 10)
      (m 2, m 1, cm 75) (some (m (10 * (k : Int)))))
    fun s => { s with turnIndicator := some ti, handSignal := some hs }

/-- A departing trace: heading `turned` from `kDepart` on; the indicator `ti` and the arm signal
    `hs` from observation `kFrom` on (off / no signal before); the district assumption `asm`. -/
def departing (carrier : Structure) (turned : Vec) (ti : TurnIndicatorState) (hs : HandSignal)
    (kFrom : Nat) (asm : Bool) : Trace :=
  Build.trace nScenes 0 (Units.seconds 1) fun k t =>
    let h := if k < kDepart then along else turned
    let on := decide (kFrom ≤ k)
    Build.scene t (some 1)
      [ body k h (if on then ti else .off) (if on then hs else .noSignal) ]
      [ carrier ]
      [ ]
      (assumptions := [(asmId, asm)])

/-- `forbid` (violated): Straight lane l (st.lane_direction +x) on which x (ru.aggregate vehicle) travels 150 m with sig.turn_indicator off; asm.business_or_residential_district declared false; x's heading then rotates left so drv.motion.heading_across_carrier(x, l) rises from 0.0 to 0.08 while x overlaps l: no left signal over the last 300 ft. -/
def forbidTrace : Trace := departing laneL leftward .off .noSignal 0 false

/-- `permit` (compliant): As forbid, but sig.turn_indicator is left at every observation of the last 120 m travelled before the departure. -/
def permitTrace : Trace := departing laneL leftward .left .noSignal 4 false

/-- `idle` (not_applicable): x travels 200 m along l with its heading along l's direction (component 0): no change of course. -/
def idleTrace : Trace :=
  Build.trace 21 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ body k along .off .noSignal ]
      [ laneL ]
      [ ]
      (assumptions := [(asmId, false)])

/-- `blind` (unknown): As forbid, but st.lane_direction of l is not observed: whether x's heading leaves l's direction cannot be decided. -/
def blindTrace : Trace := departing laneL leftward .off .noSignal 0 false

/-- `branch_1` (compliant): asm.business_or_residential_district declared true; sig.turn_indicator left over the last 40 m only before the left departure (beyond 100 ft, short of 300 ft). -/
def branch_1Trace : Trace := departing laneL leftward .left .noSignal 12 true

/-- `branch_2` (violated): asm declared false; sig.turn_indicator right over the last 120 m, but the departure is to the left: the signal given is not the signal of the change made. -/
def branch_2Trace : Trace := departing laneL leftward .right .noSignal 4 false

/-- `branch_3` (violated): asm declared true; sig.turn_indicator left over the last 20 m only before the left departure (short of 100 ft). -/
def branch_3Trace : Trace := departing laneL leftward .left .noSignal 14 true

/-- `branch_4` (compliant): asm false; indicator off, an arm signal left over the last 120 m before
    the left departure from the lane: the arm signal is the signal. -/
def branch_4Trace : Trace := departing laneL leftward .off .left 4 false

/-- `branch_5` (compliant): asm false; on a roadway carrying a direction (no lane), indicator right
    over the last 120 m before a departure to the right. -/
def branch_5Trace : Trace := departing roadwayW rightward .right .noSignal 4 false

/-- `branch_6` (violated): asm false; departure to the right from the lane with the indicator off
    throughout. -/
def branch_6Trace : Trace := departing laneL rightward .off .noSignal 0 false

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_413_2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    window := some (0, (τ.getLast?.map (·.t)).getD 0)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.lane_direction"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .violated ]

end TrafficSpecWitness.NRS_484B_413_2
