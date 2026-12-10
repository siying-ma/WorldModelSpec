/-
  Witnesses for NRS_484B_560_7b_o2.

  Geometry (the witness's own figures, none of them in the rule):
  - an eastbound lane (region 100), x ∈ [-100, 100] m, y ∈ [-2, 2] m;
  - a railroad level crossing (region 200), x ∈ [0, 10] m, y ∈ [-6, 6] m, kind railroad;
  - a police officer (device 300, human direction) at (5, 4) governing the lane, indication stop
    (or proceed in `branch_1`; absent in `idle`);
  - vehicle s (track 1), a motor vehicle, half-extent 2.5 × 1 × 0.75 m, heading east, always on the
    lane and with its body within 30 m (the reading's queue reach) of the crossing or on it.
  Instants: 21 observations, every 0.5 s from 0 to 10 s; the immediate-stop window (4.5 s) has
  elapsed from t = 4.5 s onwards, so the stop direction has held over it from then.
  Speeds: drive and forbid 5 m/s, creep 0.5 m/s, both far above the 0.1 m/s halt tolerance; the
  permit vehicle brakes at 2 m/s² from 5 m/s and is at rest (0 m/s) from t = 2.5 s.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_560_7b_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_560_7b_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneId : RegionId := 100
def crossingId : RegionId := 200

def theLane : Structure :=
  Build.lane laneId [(m (-100), m (-2)), (m 100, m (-2)), (m 100, m 2), (m (-100), m 2)] Build.east

def theCrossing : Structure :=
  { Build.rect crossingId .railwayCrossing (m 0) (m (-6)) (m 10) (m 6) with
      crossingKind := some .railroad }

def officer (ind : HumanIndication) : Device :=
  { Build.device 300 .humanDirection [laneId] (some (m 5, m 4)) with
      humanRole := some .policeOfficer
      humanIndication := some ind }

def car (x : Q) (v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, Q.zero) Build.east v (cm 250, m 1, cm 75)

/-- Every scene of a witness: s at `x` with speed `v`, the lane, the crossing and the devices. -/
def sceneAt (t : Timestamp) (x v : Q) (devs : List Device) : Scene :=
  Build.scene t (some 1) [car x v] [theLane, theCrossing] devs

def n : Nat := 21
def dt : Q := Units.milliseconds 500

/-- Moving east at 5 m/s from x = -25 m. -/
def driveX (k : Nat) : Q := Q.mk' (-50 + 5 * (k : Int)) 2

/-- `forbid` (violated): At a railroad crossing a police officer directs stop over s's lane for longer than the immediate-stop window; s, alone, keeps moving onto the crossing. -/
def forbidTrace : Trace :=
  Build.trace n 0 dt fun k t =>
    sceneAt t (driveX k) (Units.metresPerSecond 5) [officer .stop]

/-- Braking at 2 m/s² from 5 m/s at x = -25 m: x = -25 + 5t - t², at rest from t = 2.5 s. -/
def permitX (k : Nat) : Q :=
  if k ≤ 5 then Q.mk' (-100 + 10 * (k : Int) - (k : Int) * (k : Int)) 4 else Q.mk' (-75) 4

def permitV (k : Nat) : Q :=
  if k ≤ 5 then Q.ofInt (5 - (k : Int)) else Q.zero

/-- `permit` (compliant): Same direction; s comes to rest within the window and remains at rest. -/
def permitTrace : Trace :=
  Build.trace n 0 dt fun k t =>
    sceneAt t (permitX k) (permitV k) [officer .stop]

/-- `idle` (not_applicable): s crosses a railroad crossing where no police officer directs traffic. -/
def idleTrace : Trace :=
  Build.trace n 0 dt fun k t =>
    sceneAt t (driveX k) (Units.metresPerSecond 5) []

/-- `blind` (unknown): s keeps moving at the crossing, but whether a police officer's direction governs its lane is not observed. -/
def blindTrace : Trace :=
  Build.trace n 0 dt fun k t =>
    sceneAt t (driveX k) (Units.metresPerSecond 5) [officer .stop]

/-- `branch_1` (compliant): At the crossing a police officer directs proceed over s's lane; s moves across. -/
def branch_1Trace : Trace :=
  Build.trace n 0 dt fun k t =>
    sceneAt t (driveX k) (Units.metresPerSecond 5) [officer .proceed]

/-- `stop_officer_directs_stop_halt` (compliant): Officer's stop direction over s's lane at the crossing held beyond the window; s at rest. -/
def stop_officer_directs_stop_haltTrace : Trace :=
  Build.trace n 0 dt fun _k t =>
    sceneAt t (m (-15)) Q.zero [officer .stop]

/-- `stop_officer_directs_stop_drive` (violated): Same external situation; s drives on at road speed. -/
def stop_officer_directs_stop_driveTrace : Trace :=
  Build.trace n 0 dt fun k t =>
    sceneAt t (Q.mk' (-30 + 5 * (k : Int)) 2) (Units.metresPerSecond 5) [officer .stop]

/-- `stop_officer_directs_stop_creep` (violated): Same external situation; s creeps forward slowly, above the halt speed tolerance. -/
def stop_officer_directs_stop_creepTrace : Trace :=
  Build.trace n 0 dt fun k t =>
    sceneAt t (Q.mk' (-60 + (k : Int)) 4) (Q.mk' 1 2) [officer .stop]

/-- `branch_2` (violated): the source observes occupancy but not region geometry (its manifest
    leaves `st.region_geometry` unobserved, so no ground distance is known): s, on the crossing at
    1 m/s from x = 1 m, keeps moving under the officer's stop direction held beyond the window;
    occupancy alone places it at the crossing. -/
def branch_2Trace : Trace :=
  Build.trace n 0 dt fun k t =>
    sceneAt t (Q.mk' (2 + (k : Int)) 2) (Units.metresPerSecond 1) [officer .stop]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_560_7b_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 10000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.human_direction"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated ["st.region_geometry"]
  , witness "stop_officer_directs_stop_halt" stop_officer_directs_stop_haltTrace .compliant
  , witness "stop_officer_directs_stop_drive" stop_officer_directs_stop_driveTrace .violated
  , witness "stop_officer_directs_stop_creep" stop_officer_directs_stop_creepTrace .violated ]

end TrafficSpecWitness.NRS_484B_560_7b_o2
