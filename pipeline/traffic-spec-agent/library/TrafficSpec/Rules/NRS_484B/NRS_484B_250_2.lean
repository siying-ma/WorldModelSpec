/-
  NRS_484B_250_2 — NRS-484B-250-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b0 (boilerplate): 2. When
    t (trigger): two vehicles enter an intersection from different highways
    std1 (standard): at approximately the same time
    subj (subject): the driver of the vehicle on the left
    ob (obligation): shall yield
    std2 (standard): the right-of-way
    c (condition): to the vehicle on the right
    b5 (boilerplate): 5.
    ref (reference): Except as otherwise provided in subsection 4 [NRS-484B-250-4]
    ex1 (exception): this section does not apply at intersections controlled by official traffic-control devices
    ex2 (exception): or to vehicles approaching each other from opposite directions
    ex3 (exception): when the driver of one of the vehicles is intending to
    ex4 (exception): or is making a left turn

  Elements (span → atoms, derived):
    t: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.on_way', 'st.highway', 'st.travel_region'], derived ['drv.position.enters_region']
    subj: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    ob: atoms ['rel.occupies'], derived ['drv.position.enters_region']
    c: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.bearing'], derived []
    ex1: atoms ['dev.governs', 'dev.traffic_signal', 'dev.stop_sign', 'dev.yield_sign', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    ex2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.lane_enters', 'st.lane_direction', 'st.travel_region'], derived []
    ex4: atoms ['rel.occupies', 'st.intersection', 'sig.turn_indicator', 'sig.hand_signal'], derived ['drv.motion.heading_change_since_entry']

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    ref: NRS_484B_250_4_o1 disjoint map {'s': 's'} — witnesses no_effect_1_target, no_effect_1_node
    ref: NRS_484B_250_4_o2 disjoint map {'s': 's'} — witnesses no_effect_2_target, no_effect_2_node

  How each span is written:
    subj: the binder s, class `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    t (the subject's entry): applicability ∃ intersection x, ∃ travel region c:
      `drv_position_enters_region s x`, `st_lane_enters c x`, and s occupied c at the observation
      before (`approachVia`: strong `since (occ s x) (¬occ s x ∧ occ s c)`, which at an entry is
      exactly "outside x and on c at the previous observation").
      t ("from different highways", the other vehicle): in the obligation, v's approach carrier cv
      (`approachVia v cv x`: on cv outside x now, or on cv at the observation before its latest
      entry into x, as the record states) enters x (`st_lane_enters`), and no highway h has both
      `st_on_way c h` and `st_on_way cv h`.
    ex1 (lifts_duty): `controlled x`: some traffic signal head, stop sign or yield sign
      (`existsDevice` of each kind) governs x, or governs a travel region entering x that is no
      intersection (`st_lane_enters`'s contract: a carrier is never an intersection, and Core reads
      the relation of an intersection region, which has no lane record, as unknown; without the
      `¬st_intersection` a device governing a neighbouring intersection would leave the control of
      every other intersection unknown). Negated in the
      applicability, and, because it speaks of the selected intersection, in the obligation's
      re-selection of (x, c) as well (one region across formulas).
    ob / std1 / std2 / c: obligation ∀ x, c with the whole selection → no vehicle v ≠ s such that
      the carrier conditions above hold; std1: `onceWithin .time p.simultaneous_arrival_window`
      of v's entry into x, or v outside x on cv with `st_region_geometry_distance v x ≤
      kin_speed v × p.simultaneous_arrival_window`; c: `rel_bearing s v right`; std2:
      `prim_closest_approach_within s v p.conflict_horizon` and the closest-approach distance
      `< p.conflict_clearance`; and the pair not excepted.
    ex2–ex4 (lifts_duty, of the pair): excepted where the dot product of `st_lane_direction` of c
      and cv is `< -p.oncoming_heading_tolerance` and (the declared `int.left_turn` of s at x, or
      v's `sig_turn_indicator left`, or v's `sig_hand_signal left`, or v in x with
      `drv_motion_heading_change_since_entry v x` (step p.heading_since_step_carla_scene_graph)
      `≥ p.turn_heading_min`). They speak of the pair (s, v), so they sit inside v's quantifier in
      the obligation, as the record's obligation places them.
    ref: no formula (no_effect, disjoint).
  No choice beyond the record's own was made; `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"
def pSimultaneousArrivalWindow : Term := .param "p.simultaneous_arrival_window"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleId : String := "DEF-NRS-484A-320::vehicle"

def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []
def lane_enters (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []

/-- `u` approaches `x` through carrier `c`: it occupies `c` now outside `x`, or, in `x` now, it
    occupied `c` at the observation before its latest entry into `x` (strong since, the current
    observation included: ψ at the last observation at which `u` was outside `x`). -/
def approachVia (u c x : String) : Formula :=
  .since (occ u x) (.and (.not (occ u x)) (occ u c))

/-- ex1: a traffic signal head, stop sign or yield sign governs `x`, or a carrier entering `x`. -/
def controlledBy (kind x : String) : Formula :=
  .existsDevice (.lit kind) "d"
    (.or (.atom "dev_governs" [.var "d", .var x] [])
         (.existsRegion (.lit "travel_region") "cg"
            (.and (.atom "dev_governs" [.var "d", .var "cg"] [])
              (.and (.not (.atom "st_intersection" [.var "cg"] [])) (lane_enters "cg" x)))))

def controlled (x : String) : Formula :=
  .or (controlledBy "traffic_signal" x) (.or (controlledBy "stop_sign" x) (controlledBy "yield_sign" x))

/-- The selection of the intersection `x` and the subject's carrier `c`: s enters `x` here, having
    occupied `c` (which enters `x`) at the observation before, and no device controls `x` (ex1). -/
def selection (x c : String) : Formula :=
  .and (.derived "drv_position_enters_region" [vS, .var x] [])
    (.and (lane_enters c x)
      (.and (approachVia "s" c x)
        (.not (controlled x))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit vehicleId] []

/-- Applicability: t (trigger, the subject's entry), ex1 negated. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c" (selection "x" "c"))

def dirComp (c k : String) : Term := .measure "st_lane_direction" [.var c, .lit k]

/-- ex2: the designated directions of the two approach carriers are opposed. -/
def opposed (c cv : String) : Formula :=
  .cmp (.add (.mul (dirComp c "x") (dirComp cv "x")) (.mul (dirComp c "y") (dirComp cv "y")))
    .lt (.neg pOncomingHeadingTolerance)

/-- ex3/ex4: s's declared intention to turn left at `x`, or v's left signal, or v's turn under way
    within `x`. -/
def leftTurn (v x : String) : Formula :=
  .or (.intent "int.left_turn" vS (.var x))
    (.or (.atom "sig_turn_indicator" [.var v, .lit "left"] [])
      (.or (.atom "sig_hand_signal" [.var v, .lit "left"] [])
        (.and (occ v x)
          (.cmp (.quantity "drv_motion_heading_change_since_entry" [.var v, .var x]
                   [pHeadingSinceStepCarlaSceneGraph])
                .ge pTurnHeadingMin))))

/-- ex2–ex4: the pair approaches from opposite directions and one of them turns left. -/
def excepted (c cv v x : String) : Formula := .and (opposed c cv) (leftTurn v x)

/-- std1: v arrives at approximately the same time. -/
def simultaneous (v cv x : String) : Formula :=
  .or (.onceWithin .time pSimultaneousArrivalWindow "s"
         (.derived "drv_position_enters_region" [.var v, .var x] []))
    (.and (.not (occ v x))
      (.and (occ v cv)
        (.cmp (.measure "st_region_geometry_distance" [.var v, .var x]) .le
              (.mul (.measure "kin_speed" [.var v]) pSimultaneousArrivalWindow))))

/-- std2: danger of a crash by the traffic-conflict technique. -/
def conflict (v : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var v] [pConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, .var v] [pConflictHorizon]) .lt pConflictClearance)

/-- A vehicle `v` on s's right, arriving from another highway at about the same time on a
    conflicting path, the pair not excepted (ex2–ex4). -/
def owed (x c : String) : Formula :=
  .existsUser "v"
    (.and (.atom "ru_aggregate" [.var "v", .lit vehicleId] [])
      (.and (.not (.same (.var "v") vS))
        (.existsRegion (.lit "travel_region") "cv"
          (.and (approachVia "v" "cv" x)
            (.and (lane_enters "cv" x)
              (.and (.not (.existsRegion (.lit "highway") "h"
                        (.and (.atom "st_on_way" [.var c, .var "h"] [])
                              (.atom "st_on_way" [.var "cv", .var "h"] []))))
                (.and (simultaneous "v" "cv" x)
                  (.and (.atom "rel_bearing" [vS, .var "v", .lit "right"] [])
                    (.and (conflict "v")
                      (.not (excepted c "cv" "v" x)))))))))))

/-- Obligation: at the entry (the applicability's whole selection again), no vehicle is owed the
    right-of-way. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.implies (selection "x" "c") (.not (owed "x" "c"))))

def rule : Rule :=
  { id := "NRS_484B_250_2"
    laws := ["NRS-484B-250-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations :=
      [ { standard := "at approximately the same time"
          concepts := ["drv.position.enters_region", "kin.speed", "rel.occupies", "st.lane_enters", "st.region_geometry"]
          params := ["p.simultaneous_arrival_window"]
          convention := "arrival-time coincidence by follow-up headway: the other vehicle arrives at approximately the same time as the subject where it entered the intersection at some observation of the window of length p.simultaneous_arrival_window behind the subject's entry (drv.position.enters_region), or, not yet in it, occupies a carrier entering it (rel.occupies, st.lane_enters) and its body's ground distance to the intersection (st.region_geometry) is at most its speed (kin.speed) times p.simultaneous_arrival_window."
          surrogate := false }
      , { standard := "the right-of-way: precedence owed where vehicles approach 'under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other' (DEF-NRS-484A-210)"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance"]
          convention := "traffic-conflict technique: the danger of a crash is a closest approach of the two centres, under constant velocities, within p.conflict_horizon (prim.closest_approach_within) to a centre distance below p.conflict_clearance (prim.closest_approach_distance)."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_250_2
