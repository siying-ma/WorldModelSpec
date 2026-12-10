/-
  Witnesses for NRS_484B_913.

  Geometry (the witness's own figures; none appears in the rule). A roadway (region 10) runs east
  from x = -50 m to 50 m between y = -5 m and y = 5 m, with a shoulder (region 11) on its north side
  from y = 5 m to y = 8 m. A fire hose (region 20, an obstruction of kind hose) lies across the
  roadway as a strip 20 cm wide, x ∈ [0, 0.2] m, y ∈ [-5, 5] m; in `idle` the hose (region 21) lies
  instead along the shoulder, y ∈ [6, 6.2] m. The car (track 1, a motor vehicle) heads east along
  y = 0 with half-extents 2.5 m × 1 m × 0.75 m. Three observations 100 ms apart; at observation k the
  car's centre is at x = v·(k − 1)·0.1 s, so with v ≤ 10 m/s its body ([x − 2.5, x + 2.5]) covers
  the hose strip at every observation. Speeds: 10 m/s (36 km/h, driving), 4 km/h (≈ 1.1 m/s,
  creeping), 0 (at rest); the reading's tolerance is 0.1 m/s.
  The consent fact is declared of the car and the hose region at every scene.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_913
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_913

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def roadway : Structure := Build.rect 10 .roadway (m (-50)) (m (-5)) (m 50) (m 5)
def shoulder : Structure := Build.rect 11 .shoulder (m (-50)) (m 5) (m 50) (m 8)

/-- The hose across the roadway, protected or bare. -/
def hoseAcross (prot : Bool) : Structure :=
  { Build.rect 20 .obstruction (cm 0) (m (-5)) (cm 20) (m 5) with
    obstructionKind := some .hose, isProtected := some prot }

/-- The hose along the shoulder, clear of the car. -/
def hoseOnShoulder : Structure :=
  { Build.rect 21 .obstruction (m (-20)) (m 6) (m 20) (cm 620) with
    obstructionKind := some .hose, isProtected := some false }

def drivingSpeed : Q := Units.kmh 36
def creepSpeed : Q := Units.kmh 4
def restSpeed : Q := Q.zero

/-- The car at observation k, moving east at `v`. -/
def car (v : Q) (k : Nat) : RoadUser :=
  let x := Q.mul v (Q.mk' ((k : Int) - 1) 10)
  Build.user 1 [.motorVehicle] (x, Q.zero) Build.east v (cm 250, m 1, cm 75)

def consentFact (hoseId : RegionId) (v : Bool) : DeclaredFact :=
  Build.fact "fact.consent_to_drive_over_hose" [1] v [hoseId]

/-- The car at speed `v` over the hose across the roadway, with the consent declared `c`. -/
def overHose (v : Q) (prot c : Bool) : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1)
      [ car v k ]
      [ roadway, shoulder, hoseAcross prot ]
      [ ]
      (facts := [consentFact 20 c])

/-- `forbid` (violated): s, a car of the vehicle aggregate, moves (speed above p.halt_speed_tolerance) with its body overlapping the outline of an st.obstruction of kind hose, protected false, lying across a roadway; the source declares fact.consent_to_drive_over_hose false for s and that hose. -/
def forbidTrace : Trace := overHose drivingSpeed false false

/-- `permit` (compliant): The same scene, but the source declares fact.consent_to_drive_over_hose true for s and that hose: s drives over the hose with the consent of the official in command. -/
def permitTrace : Trace := overHose drivingSpeed false true

/-- `idle` (not_applicable): s, a car, moves along a roadway; an st.obstruction of kind hose, protected false, lies on the shoulder and s's body touches no hose outline. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1)
      [ car drivingSpeed k ]
      [ roadway, shoulder, hoseOnShoulder ]
      [ ]
      (facts := [consentFact 21 false])

/-- `blind` (unknown): s moves across the place where a hose obstruction, protected false, is recorded, but the hose's boundary polygon is not recorded, so whether s's body touches it cannot be decided; consent is declared false. (The geometry is masked by the manifest.) -/
def blindTrace : Trace := overHose drivingSpeed false false

/-- `branch_1` (not_applicable): s moves with its body overlapping a hose obstruction whose protected attribute is true (a hose bridge laid over it): the hose is protected and the duty does not arise. -/
def branch_1Trace : Trace := overHose drivingSpeed true false

/-- `branch_2` (compliant): s stands at rest (speed within p.halt_speed_tolerance) with its body touching the outline of an unprotected hose; consent is declared false: s is not being driven over the hose. -/
def branch_2Trace : Trace := overHose restSpeed false false

/-- `stop_on_unprotected_hose_halt` (compliant): s, a car, has its body overlapping the outline of an unprotected hose lying across a roadway, consent declared false, and stands at rest there, its speed within p.halt_speed_tolerance. -/
def stop_on_unprotected_hose_haltTrace : Trace := overHose restSpeed false false

/-- `stop_on_unprotected_hose_drive` (violated): The same hose and the same declaration; s drives across the hose at an ordinary urban speed. -/
def stop_on_unprotected_hose_driveTrace : Trace := overHose drivingSpeed false false

/-- `stop_on_unprotected_hose_creep` (violated): The same hose and the same declaration; s creeps over the hose at a walking pace, its speed just above p.halt_speed_tolerance. -/
def stop_on_unprotected_hose_creepTrace : Trace := overHose creepSpeed false false

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_913"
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
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "stop_on_unprotected_hose_halt" stop_on_unprotected_hose_haltTrace .compliant
  , witness "stop_on_unprotected_hose_drive" stop_on_unprotected_hose_driveTrace .violated
  , witness "stop_on_unprotected_hose_creep" stop_on_unprotected_hose_creepTrace .violated ]

end TrafficSpecWitness.NRS_484B_913
