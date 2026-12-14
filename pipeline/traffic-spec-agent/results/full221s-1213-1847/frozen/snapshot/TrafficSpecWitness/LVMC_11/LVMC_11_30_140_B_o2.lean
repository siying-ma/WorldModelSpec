/-
  Witnesses for LVMC_11_30_140_B_o2.

  Geometry (all figures are the witnesses' own; none appears in the rule). One observation per
  second. No structure is needed: the rule reads only the bodies.

  Vehicle scenes (forbid, permit, idle, blind): vehicle s (track 1, half-extent 2.3 × 0.9 m) stands
  at the origin heading east; a pedestrian p (track 2, half-extent 0.25 m) walks north at 1 m/s on
  the line x = 2.8 m, 0.25 m clear of the car's front, from y = −3.5 m at t = 0. While s stands, the
  centres approach within 3 s to 2.8 m (below the 3 m clearance): approach holds, s is not
  proceeding. s moves off at 1 m/s to x = 0.5 m:
    - forbid: at t = 2 s (p at y = −1.5 m): closest approach ≈ 0.57 m after 1.9 s; violated.
    - permit: at t = 7 s (p at y = 3.5 m, past the car): the centres recede, no conflict; compliant
      at the standing instants where p approaches.
    - idle: as forbid, p is an ordinary pedestrian; no blind person: not applicable.
    - blind: as forbid, whether p is of the blind class is unobserved: unknown.
  Pedestrian scenes (branch_1, branch_2): pedestrian s stands at (0.4, −0.6) beside blind p
  standing at (0.8, 0), both heading north, 0.1 m apart; at t = 2 s s steps north at 1 m/s to
  (0.4, 0.3), its body overlapping p's (contact) while its centre already recedes from p's
  (no closest-approach conflict): branch_1 violated by contact alone. branch_2: the same with s
  itself of the blind class: the words exclude it (not applicable).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_140_B_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_140_B_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 230, cm 90, cm 75)
def pedExtent : Q × Q × Q := (cm 25, cm 25, cm 90)

/-- The vehicle subject: at rest at the origin before observation `go`, moving off from it. -/
def car (go k : Nat) : RoadUser :=
  if k < go then Build.user 1 [.motorVehicle] (m 0, m 0) Build.east (Units.metresPerSecond 0) carExtent
  else Build.user 1 [.motorVehicle] (cm 50, m 0) Build.east (Units.metresPerSecond 1) carExtent

/-- The crossing pedestrian: north at 1 m/s on x = 2.8 m, from y = −3.5 m. -/
def crosser (classes : List RoadUserClass) (k : Nat) : RoadUser :=
  Build.user 2 classes (cm 280, cm (-350 + 100 * (k : Int))) Build.north (Units.metresPerSecond 1) pedExtent

def blindPed : List RoadUserClass := [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal]

/-- `forbid` (violated): Vehicle s is at rest before blind pedestrian p crossing ahead; s moves off while p is still in its path, the closest approach falling below the clearance within the horizon. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 2 k, crosser blindPed k ]
      [ ]
      [ ]

/-- `permit` (compliant): Same scene; s stays at rest until p has cleared its path, then moves off with no conflict. -/
def permitTrace : Trace :=
  Build.trace 8 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 7 k, crosser blindPed k ]
      [ ]
      [ ]

/-- `idle` (not_applicable): No blind pedestrian is in the scene; vehicle s moves off from a halt near an ordinary pedestrian. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 2 k, crosser [.pedestrian] k ]
      [ ]
      [ ]

/-- `blind` (unknown): Vehicle s moves off toward a crossing pedestrian p in conflict; whether p is of the blind class is unobserved. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 2 k
      , { crosser [.pedestrian] k with unobservedClasses := [.pedestrianWithWhiteCaneOrGuideAnimal] } ]
      [ ]
      [ ]

/-- A pedestrian subject beside blind p: standing before `go`, then stepping north into contact. -/
def walker (classes : List RoadUserClass) (k : Nat) : RoadUser :=
  if k < 2 then Build.user 1 classes (cm 40, cm (-60)) Build.north (Units.metresPerSecond 0) pedExtent
  else Build.user 1 classes (cm 40, cm 30) Build.north (Units.metresPerSecond 1) pedExtent

def standingBlind : RoadUser :=
  Build.user 2 blindPed (cm 80, m 0) Build.north (Units.metresPerSecond 0) pedExtent

/-- `branch_1` (violated): A sighted pedestrian subject, halted beside blind pedestrian p, steps off into contact with p. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ walker [.pedestrian] k, standingBlind ]
      [ ]
      [ ]

/-- `branch_2` (not_applicable): the same step into contact, by a subject pedestrian who is itself
    of the blind class: the words bind only a pedestrian who is not blind. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ walker blindPed k, standingBlind ]
      [ ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_140_B_o2"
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
  , witness "blind" blindTrace (.unknown []) ["ru.pedestrian_with_white_cane_or_guide_animal"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_30_140_B_o2
