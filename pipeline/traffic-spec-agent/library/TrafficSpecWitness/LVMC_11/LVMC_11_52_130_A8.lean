/-
  Witnesses for LVMC_11_52_130_A8.

  Geometry (all figures the witness's own, none in the rule): a highway (region 10) runs east–west,
  x ∈ [-100, 100], y ∈ [-10, 10]; its eastbound lane (region 11) is y ∈ [0, 4], recorded as entering
  no intersection (except in branch_7, where it enters intersection 50). A railroad track (region
  20, the outline of its outermost rails) crosses north–south at x ∈ [20, 22]; the level crossing
  (region 21) is x ∈ [18, 24], y ∈ [-10, 10]. The crossing's railway signal and gate (device 30)
  governs lane 11. The subject (track 1), a motor vehicle 5 m long and 2 m wide, stands with its
  reference point at (8, 2), its body x ∈ [5.5, 10.5]: 9.5 m from the track, inside fifty feet
  (15.24 m) by more than 5 m, and 7.5 m short of the crossing. Doors are recorded closed.
  Instants: three observations one second apart (0, 1000, 2000 ms).

  The rule-set operator `requiredBy .halt` ranges, in every witness, over one small rule of the
  witness's own (`flaggerRule`): a vehicle shall halt where a railroad flagger directing stop governs
  a travel region it occupies; its case `halt_for_flagger` requires the halt.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A8
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A8

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The set member read by `requiredBy .halt`: a halt required where a railroad flagger directs stop. -/
def flaggerAtRest : Formula :=
  .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]

def flaggerRule : Rule :=
  { id := "W_LVMC_11_52_130_A8_FLAGGER_HALT"
    laws := ["witness"]
    binders := [ { name := "s", cls := .atom "ru_aggregate" [.var "s", .lit "DEF-NRS-484A-320::vehicle"] [] } ]
    applicability :=
      .existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_human_direction_role" [.var "d", .lit "railroad_flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                (.atom "rel_occupies" [.var "s", .var "r"] [])))))
    obligation := flaggerAtRest
    cases := [ { name := "halt_for_flagger", kind := .requires .halt, shown := flaggerAtRest } ] }

def vehicleExtent : Q × Q × Q := (cm 250, m 1, cm 75)

/-- The subject at `x` (reference point), heading east at `speed`, doors closed. -/
def subjectAt (x : Q) (speed : Q) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (x, m 2) Build.east speed vehicleExtent)
    (fun sg => { sg with doorsOpen := some [] })

def highway : Structure := Build.rect 10 .highway (m (-100)) (m (-10)) (m 100) (m 10)
def laneNone : Structure :=
  Build.lane 11 [(m (-100), m 0), (m 100, m 0), (m 100, m 4), (m (-100), m 4)] Build.east (entersNone := true)
def railroadTrack : Structure :=
  { Build.rect 20 .railwayTrack (m 20) (m (-30)) (m 22) (m 30) with railwayKind := some .railroad }
def crossing : Structure :=
  { Build.rect 21 .railwayCrossing (m 18) (m (-10)) (m 24) (m 10) with crossingKind := some .railroad }

def railDevice (lights : RailLights) (gate : GateState) : Device :=
  { Build.device 30 .railwaySignalOrGate [11] with railLights := some lights, gate := some gate, bell := some false }

def quietRail : Device := railDevice .dark .up

def baseStructures : List Structure := [highway, laneNone, railroadTrack, crossing]

/-- A scene of the base geometry with the subject at rest at x = 8. -/
def restScene (t : Timestamp) (others : List RoadUser := []) (extra : List Structure := [])
    (devices : List Device := [quietRail]) (structures : List Structure := baseStructures) : Scene :=
  Build.scene t (some 1) (subjectAt (m 8) (m 0) :: others) (structures ++ extra) devices

/-- `forbid` (violated): The subject, a vehicle, is at rest at the roadside within fifty feet of a railroad track; the crossing's devices are dark and up, and no other road user or officer is in the scene: violated on the subject alone. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => restScene t

/-- `permit` (compliant): The subject drives over the crossing and away at a speed well above the halt tolerance, within fifty feet of the track. Reference point at x = 8, 18, 28 at 10 m/s. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectAt (m (8 + 10 * (k : Int))) (Units.metresPerSecond 10)]
      baseStructures [quietRail]

/-- `idle` (not_applicable): The subject is at rest farther than fifty feet from every railway track; or the only track within that distance is of kind streetcar. The railroad track lies at x ∈ [60, 62] (49.5 m away); a streetcar track lies at x ∈ [20, 22]. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    restScene t (structures :=
      [ highway, laneNone
      , { Build.rect 20 .railwayTrack (m 60) (m (-30)) (m 62) (m 30) with railwayKind := some .railroad }
      , { Build.rect 22 .railwayTrack (m 20) (m (-30)) (m 22) (m 30) with railwayKind := some .streetcar } ])

/-- `blind` (unknown): The subject is at rest near a railroad track, but the source records no body outline for it, so its distance to the track is unknown. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => restScene t

/-- `branch_1` (not_applicable): The subject is at rest within fifty feet of the track on its lane, the railway gate governing that lane down and its lights flashing, the subject not on the crossing. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => restScene t (devices := [railDevice .flashing .down])

/-- `branch_2` (not_applicable): The subject is at rest within fifty feet of the track behind another vehicle at rest directly in its path ahead within the standstill gap. The other (track 2) stands at x = 15, body x ∈ [12.5, 17.5]: 2 m ahead. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    restScene t (others := [Build.user 2 [.motorVehicle] (m 15, m 2) Build.east (m 0) vehicleExtent])

/-- `branch_3` (not_applicable): a5 — a railroad flagger directing stop governs the subject's lane:
    the witness's set rule requires the halt; no police officer, and the crossing devices are quiet. -/
def flagger (role : HumanRole) : Device :=
  { Build.device 31 .humanDirection [11] with humanRole := some role, humanIndication := some .stop }

def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    restScene t (devices := [quietRail, flagger .railroadFlagger])

/-- `branch_4` (not_applicable): a6 (i) — a police officer directing stop governs the subject's lane. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    restScene t (devices := [quietRail, flagger .policeOfficer])

/-- A stop line marking lane 11's entrance at x ∈ [x0, x0 + 0.5]. -/
def stopLine (x0 : Int) : Structure :=
  { Build.rect 40 .stopLine (m x0) (m 0) (Q.add (m x0) (cm 50)) (m 4) with
      entranceOf := [11], entranceObserved := true, markedBy := some .pavement }

def stopSign : Device := Build.sign 32 .stopSign [11]

/-- `branch_5` (not_applicable): a6 (ii) — a stop sign governs the lane; its stop line, marking the
    lane's entrance, lies at x = 11, 0.5 m ahead of the subject's front. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    restScene t (extra := [stopLine 11]) (devices := [quietRail, stopSign])

/-- `branch_6` (not_applicable): a6 (ii) — a signal showing circular red governs the lane; a crosswalk
    marking the lane's entrance lies at x ∈ [11, 14]. -/
def crosswalk : Structure :=
  { Build.rect 41 .crosswalk (m 11) (m (-10)) (m 14) (m 10) with
      entranceOf := [11], entranceObserved := true, marked := some true }

def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    restScene t (extra := [crosswalk]) (devices := [quietRail, Build.signal 33 [11] [.circularRed]])

/-- `branch_7` (not_applicable): a6 (ii) — a signal showing flashing red governs the lane, which enters
    intersection 50 (x ∈ [12, 17]) with no stop line or crosswalk marking it; the subject's front is
    1.5 m short of the intersection, not in it. -/
def laneEnters : Structure :=
  Build.lane 11 [(m (-100), m 0), (m 100, m 0), (m 100, m 4), (m (-100), m 4)] Build.east (enters := some 50)
def intersection : Structure := Build.rect 50 .intersection (m 12) (m (-10)) (m 17) (m 10)

def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    restScene t (structures := [highway, laneEnters, railroadTrack, crossing, intersection])
      (devices := [quietRail, Build.signal 33 [11] [.flashingRed]])

/-- `branch_8` (violated): as branch_7, but a stop line marking the lane's entrance lies at
    x ∈ [-20, -19.5], 25 m behind the subject's body: the halt point is that line, the subject is
    not at it, and with a mark recorded the intersection's edge is no halt point. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    restScene t (structures := [highway, laneEnters, railroadTrack, crossing, intersection, stopLine (-20)])
      (devices := [quietRail, Build.signal 33 [11] [.flashingRed]])

/-- `branch_9` (violated): as branch_8, the far mark a crosswalk at x ∈ [-25, -22] instead. -/
def farCrosswalk : Structure :=
  { Build.rect 41 .crosswalk (m (-25)) (m (-10)) (m (-22)) (m 10) with
      entranceOf := [11], entranceObserved := true, marked := some true }

def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    restScene t (structures := [highway, laneEnters, railroadTrack, crossing, intersection, farCrosswalk])
      (devices := [quietRail, Build.signal 33 [11] [.flashingRed]])

/-- `purpose_standing_or_parking_halt` (violated): The situation of the forbid scenario: the subject is at rest with its doors closed at the place the rule names, no other road user, device or officer in the scene and no exception holding. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => restScene t

/-- `purpose_standing_or_parking_move` (compliant): The same scene and place as purpose_standing_or_parking_halt, but the subject moves through the place at a speed well above the halt tolerance: it neither stands nor parks there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectAt (m (8 + 10 * (k : Int))) (Units.metresPerSecond 10)]
      baseStructures [quietRail]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A8"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [flaggerRule] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A8
