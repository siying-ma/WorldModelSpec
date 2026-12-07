/-
  Witnesses for LVMC_11_12_070_A_o1.

  Geometry (metres, +x east, +y north). Two public ways cross at the origin:
    - `hMain`, the main street (highway), x ∈ [-50, 50], y ∈ [-6, 6];
    - `hSide`, the side street (highway), x ∈ [-6, 6], y ∈ [-50, 50];
    - `x`, the intersection, x, y ∈ [-6, 6], on both ways.
  Approach lanes, each entering `x`:
    - `sideN` (on hSide), x ∈ [0, 6], y ∈ [-50, -6], northbound;
    - `sideS` (on hSide), x ∈ [-6, 0], y ∈ [6, 50], southbound;
    - `mainE` (on hMain), x ∈ [-50, -6], y ∈ [-6, 0], eastbound;
    - `mainW` (on hMain), x ∈ [6, 50], y ∈ [0, 6], westbound.
  The subject (track 1, a motor vehicle, half-extents 2.5 × 1 × 0.8) is in `sideN`, heading north,
  its front at most at y = -7.5, short of `x`. Moving it does 5 m/s (50 × the 0.1 m/s tolerance),
  from y = -20 to y = -10 over three scenes 1 s apart; at rest it stands at y = -15 with speed 0.
  Devices: a stop sign (or, in branch_1, a yield sign) governing `sideN` and `sideS`; none on the
  main street's lanes; none at all in `idle`.
  The rule set the witnesses range over is one small member rule: a vehicle occupying a travel
  region a stop sign governs is required to be at rest there (case `stop`).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_12_070_A_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_12_070_A_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- An axis-aligned rectangle as a polygon. -/
def box (x0 y0 x1 y1 : Int) : List Vec := [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

/-- The two ways, the intersection and the four approach lanes. -/
def hMain : RegionId := 10
def hSide : RegionId := 11
def xId : RegionId := 20
def sideN : RegionId := 31
def sideS : RegionId := 32
def mainE : RegionId := 33
def mainW : RegionId := 34

def structures : List Structure :=
  [ Build.rect hMain .highway (m (-50)) (m (-6)) (m 50) (m 6)
  , Build.rect hSide .highway (m (-6)) (m (-50)) (m 6) (m 50)
  , { Build.rect xId .intersection (m (-6)) (m (-6)) (m 6) (m 6) with ways := some [hMain, hSide] }
  , { Build.lane sideN (box 0 (-50) 6 (-6)) Build.north (enters := some xId) with ways := some [hSide] }
  , { Build.lane sideS (box (-6) 6 0 50) Build.south (enters := some xId) with ways := some [hSide] }
  , { Build.lane mainE (box (-50) (-6) (-6) 0) Build.east (enters := some xId) with ways := some [hMain] }
  , { Build.lane mainW (box 6 0 50 6) Build.west (enters := some xId) with ways := some [hMain] } ]

def stopSign : Device := Build.sign 50 .stopSign [sideN, sideS]
def yieldSign : Device := Build.sign 51 .yieldSign [sideN, sideS]

/-- The subject moving north at 5 m/s, its centre at y = -20 + 5k. -/
def moving (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 3, m (-20 + 5 * (k : Int))) Build.north (Units.metresPerSecond 5)
    (cm 250, m 1, cm 80)

/-- The subject at rest at y = -15. -/
def resting : RoadUser :=
  Build.user 1 [.motorVehicle] (m 3, m (-15)) Build.north Q.zero (cm 250, m 1, cm 80)

/-- `forbid` (violated): s occupies a side-street lane governed by a stop sign that enters intersection x, short of x; the main street's lanes into x carry no stop sign, yield sign or flashing-red head; a rule of the library declares a case requiring s to be at rest that holds here; s moves well above the halt tolerance. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [moving k] structures [stopSign]

/-- `permit` (compliant): The same scene, s at rest at the entrance while the case requiring it to be at rest holds. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [resting] structures [stopSign]

/-- `idle` (not_applicable): s occupies a lane entering an intersection where no approach is governed by a stop sign, a yield sign or a flashing-red head. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [moving k] structures []

/-- `blind` (unknown): The forbid scene, but the source does not report which regions the stop sign governs, so whether s is at an entrance to a through highway is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): s approaches a through highway through a lane governed by a yield sign, moving; no rule of the library requires it to be at rest here, so no stop is owed. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [moving k] structures [yieldSign]

/-- The rule set's one member: a vehicle on a travel region a stop sign governs is to be at rest. -/
def memberStop : Rule :=
  { id := "member_stop_sign"
    laws := []
    binders := [ { name := "s", cls := .atom "ru_aggregate" [.var "s", .lit "DEF-NRS-484A-320::vehicle"] [] } ]
    applicability :=
      .existsRegion (.lit "travel_region") "c"
        (.and (.atom "rel_occupies" [.var "s", .var "c"] [])
          (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", .var "c"] [])))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "stop", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_12_070_A_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberStop] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .compliant ]

end TrafficSpecWitness.LVMC_11_12_070_A_o1
