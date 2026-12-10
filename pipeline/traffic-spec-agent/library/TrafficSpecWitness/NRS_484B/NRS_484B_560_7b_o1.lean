/-
  Witnesses for NRS_484B_560_7b_o1.

  Geometry (the witness's own figures): s (track 1) is a motor vehicle of half-extent 2 m × 1 m ×
  1 m driving east along y = 0, one observation per second. The level crossing (region 10) is the
  rectangle x ∈ [40, 50], y ∈ [-6, 6], of kind railroad (streetcar in branch_1), across the
  roadway (region 12, x ∈ [0, 60], y ∈ [-4, 4]) that a stop sign (device 20) governs. In `idle` the
  rectangle is an ordinary intersection (region 11) governed by the stop sign, and there is no
  crossing at all.

  The rule-set operator ranges, in every witness, over one small member rule declaring the
  device-instruction purpose: where s is on a roadway a stop sign governs and occupies a railway
  crossing, s has been at rest at some earlier observation (it halted before entering).

  The reading's queue reach (30 m) is met by a clear margin on the approach: s's front is at most
  18 m from the crossing at every approach instant, and the idle scene has no crossing.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_560_7b_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_560_7b_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The member rule the operator ranges over: a stop sign governing a crossing s occupies requires
    that s has halted at some earlier observation. -/
def stopSignMember : Rule :=
  { id := "member_stop_sign_at_crossing"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .and
        (.existsDevice (.lit "stop_sign") "d"
          (.existsRegion (.lit "roadway") "w"
            (.and (.atom "dev_governs" [.var "d", .var "w"] [])
              (.atom "rel_occupies" [.var "s", .var "w"] []))))
        (.existsRegion (.lit "railway_crossing") "x"
          (.atom "rel_occupies" [.var "s", .var "x"] []))
    obligation :=
      .since .tt (.cmp (.measure "kin_speed" [.var "s"]) .eq (.lit Q.zero .metrePerSecond))
    purposes := [.deviceInstruction] }

/-- s at `x` metres east, moving east at `v` m/s. -/
def car (x v : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, m 0) Build.east (Units.metresPerSecond v) (m 2, m 1, m 1)

def crossing (kind : RailwayCrossingKind) : Structure :=
  { Build.rect 10 .railwayCrossing (m 40) (m (-6)) (m 50) (m 6) with crossingKind := some kind }

/-- The roadway s drives on, x ∈ [0, 60], y ∈ [-4, 4]. -/
def roadway : Structure := Build.rect 12 .roadway (m 0) (m (-4)) (m 60) (m 4)

def stopSign (r : RegionId) : Device := Build.sign 20 .stopSign [r]

/-- A trace of s's (position, speed) per second, on the roadway, at the structures and devices given. -/
def run (path : List (Int × Int)) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace path.length 0 (Units.seconds 1) fun k t =>
    let (x, v) := path.getD k (0, 0)
    Build.scene t (some 1) [car x v] (roadway :: structures) devices

/-- Driving through without halting: front 18 m, then 6 m from the crossing, then on it. -/
def throughPath : List (Int × Int) := [(20, 12), (32, 12), (44, 12)]

/-- `forbid` (violated): s, a vehicle alone in the scene, approaches a railroad crossing governed by a stop sign and crosses the track without halting. The stop-sign rule stating that device's instruction is violated for s. -/
def forbidTrace : Trace :=
  run throughPath [crossing .railroad] [stopSign 12]

/-- `permit` (compliant): Same crossing. s halts at the stopping place before the track, then crosses. Every device-instruction rule engaged for s is complied with. -/
def permitTrace : Trace :=
  run [(20, 8), (30, 4), (36, 0), (36, 0), (44, 6)] [crossing .railroad] [stopSign 12]

/-- `idle` (not_applicable): s runs a stop sign at an ordinary intersection far from any railway crossing. -/
def idleTrace : Trace :=
  run throughPath [Build.rect 11 .intersection (m 40) (m (-6)) (m 50) (m 6)] [stopSign 11]

/-- `blind` (unknown): s crosses without halting as in forbid, but the source does not observe the level crossing, so whether s is at a railroad crossing is unknown. -/
def blindTrace : Trace :=
  run throughPath [crossing .railroad] [stopSign 12]

/-- `branch_1` (not_applicable): s runs a stop sign at a level crossing of kind streetcar, so there is no railroad crossing. -/
def branch_1Trace : Trace :=
  run throughPath [crossing .streetcar] [stopSign 12]

/-- `branch_2` (compliant): s comes to rest 2 m short of the railroad crossing and stays there; it
    is at the crossing only through the queue reach, never on it, and no device rule is broken. -/
def branch_2Trace : Trace :=
  run [(20, 8), (30, 4), (36, 0)] [crossing .railroad] [stopSign 12]

/-- `branch_3` (violated): s runs the stop sign across the railroad crossing as in forbid, but the
    source supplies no structure geometry (`st.region_geometry` absent), so every ground distance to
    the crossing is unknown; its occupancy of the crossing is observed, so it is at the crossing
    through `rel.occupies` alone. -/
def branch_3Trace : Trace :=
  run throughPath [crossing .railroad] [stopSign 12]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_560_7b_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [stopSignMember] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.railway_crossing"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated ["st.region_geometry"] ]

end TrafficSpecWitness.NRS_484B_560_7b_o1
