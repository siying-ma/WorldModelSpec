/-
  NRS_484B_250_1 — NRS-484B-250-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    subj (subject): 1. The driver of a vehicle
    t (trigger): approaching an intersection
    ob (obligation): shall yield
    std (standard): the right-of-way
    c (condition): to a vehicle which has entered the intersection from a different highway
    b5 (boilerplate): 5.
    ref (reference): Except as otherwise provided in subsection 4 [NRS-484B-250-4]
    ex1 (exception): this section does not apply at intersections controlled by official traffic-control devices
    ex2 (exception): or to vehicles approaching each other from opposite directions
    ex3 (exception): when the driver of one of the vehicles is intending to
    ex4 (exception): or is making a left turn

  Elements (span → atoms, derived):
    subj: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']
    ob: atoms ['rel.occupies'], derived ['drv.position.enters_region']
    c: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.on_way', 'st.highway', 'st.travel_region'], derived ['drv.position.enters_region']
    ex1: atoms ['dev.governs', 'dev.traffic_signal', 'dev.stop_sign', 'dev.yield_sign', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    ex2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.lane_enters', 'st.lane_direction', 'st.travel_region'], derived []
    ex4: atoms ['rel.occupies', 'st.intersection', 'sig.turn_indicator', 'sig.hand_signal'], derived ['drv.motion.heading_change_since_entry']

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    ref: NRS_484B_250_4_o1 disjoint map {'s': 's'} — witnesses no_effect_1_target, no_effect_1_node
    ref: NRS_484B_250_4_o2 disjoint map {'s': 's'} — witnesses no_effect_2_target, no_effect_2_node

  How each span is written:
    subj: the binder's class, ru_aggregate s "DEF-NRS-484A-320::vehicle".
    t: some intersection x (st.intersection) that s enters here (drv.position.enters_region s x),
       through some carrier c (st.travel_region) that enters x (st.lane_enters c x) and that s
       occupied at the observation before. The language has no "previous observation" operator, so
       this is written `since (occupies s x) (occupies s c and not occupies s x)`
       (`occupiedBeforeEntry`): at the observation where s enters x, the last observation at which
       s was outside x is exactly the one before, so this is s's occupancy of c there.
    ex1 (lifts_duty): negated in the applicability: no traffic signal head (dev.traffic_signal,
       whatever its indication), stop sign or yield sign governs x (dev.governs) or a carrier
       (st.travel_region) entering x. It speaks of the selected intersection, so the obligation,
       which restates the selection, carries it again (rule 3c).
    ob/std: at each selected (x, c), no road user v exists that is a vehicle, is not s, occupies x
       here and did not enter it here (it has entered x), came from a different highway (c below)
       and whose centre and s's approach within p.conflict_horizon
       (prim.closest_approach_within) to a closest centre distance below p.conflict_clearance
       (prim.closest_approach_distance).
    c: some carrier e (st.travel_region) entering x that v occupied at the observation before
       its latest entry into x: v, in x now, has been in x at every observation since the last one
       at which it was outside x, and it occupied e there (`occupiedBeforeEntry v x e`). An
       entry before the recording began is not seen, so a v in x from the first observation is
       not counted. No highway h (st.highway) has both c and e on it (st.on_way).
    ex2-ex4 (lifts_duty): they speak of the pair (s, v), which only the obligation binds, so they
       are negated inside v's condition, per carrier e: the designated directions of c and e
       (st.lane_direction, components x and y) have a dot product below minus
       p.oncoming_heading_tolerance, and either s's declared int.left_turn at x holds, or v shows a
       left turn indicator or left hand signal, or v's heading change since its entry into x
       (drv.motion.heading_change_since_entry, step p.heading_since_step_carla_scene_graph) is at
       least p.turn_heading_min.
  Choices the record left open: none beyond the frame-free writing of "the observation before"
  described under t; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-- The aggregate the node admits for "vehicle". -/
def aggVehicle : Arg := .lit "DEF-NRS-484A-320::vehicle"

/-- `u` is a vehicle (ru.aggregate DEF-NRS-484A-320::vehicle). -/
def isVehicle (u : String) : Formula := .atom "ru_aggregate" [.var u, aggVehicle] []

/-- rel.occupies: `u`'s footprint overlaps region `r`. -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []

/-- drv.position.enters_region: `u` enters `r` at this observation. -/
def entersRegion (u r : String) : Formula := .derived "drv_position_enters_region" [.var u, .var r] []

/-- `u`, which occupies `x` here, occupied `r` at the observation before its current stay in `x`
    began (the observation before its latest entry into `x`): `u` has occupied `x` at every
    observation since one at which it occupied `r` and not `x`. At an observation where `u` enters
    `x` this is `u`'s occupancy of `r` at the observation before. -/
def occupiedBeforeEntry (u x r : String) : Formula :=
  .since (occ u x) (.and (occ u r) (.not (occ u x)))

/-- st.lane_enters: carrier `c` is an approach whose entrance end is intersection `x`. -/
def laneEnters (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []

/-- dev.governs. -/
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []

/-- ex1: a device of `kind` governs intersection `x` itself, or a carrier (st.travel_region) that
    enters `x`. -/
def controlledBy (kind x : String) : Formula :=
  .existsDevice (.lit kind) "d"
    (.or (governs "d" x)
         (.existsRegion (.lit "travel_region") "g" (.and (laneEnters "g" x) (governs "d" "g"))))

/-- ex1, negated: no traffic signal head, stop sign or yield sign controls intersection `x`. -/
def uncontrolled (x : String) : Formula :=
  .not (.or (.or (controlledBy "traffic_signal" x) (controlledBy "stop_sign" x))
            (controlledBy "yield_sign" x))

/-- t: the subject enters intersection `x` here through carrier `c` it occupied at the observation
    before, `c` an approach to `x`. -/
def approachThrough (x c : String) : Formula :=
  .and (occupiedBeforeEntry "s" x c) (laneEnters c x)

/-- Component `k` of a carrier's designated direction (st.lane_direction). -/
def dir (r k : String) : Term := .measure "st_lane_direction" [.var r, .lit k]

/-- ex2: the designated directions of carriers `c` and `e` are opposed. -/
def opposed (c e : String) : Formula :=
  .cmp (.add (.mul (dir c "x") (dir e "x")) (.mul (dir c "y") (dir e "y"))) .lt
       (.neg pOncomingHeadingTolerance)

/-- ex3/ex4: the subject declares the intention to turn left at `x`, or `v` shows a left signal,
    or `v` has turned left within `x` by the turn bound since its entry. -/
def leftTurn (v x : String) : Formula :=
  .or (.intent "int.left_turn" vS (.var x))
    (.or (.atom "sig_turn_indicator" [.var v, .lit "left"] [])
      (.or (.atom "sig_hand_signal" [.var v, .lit "left"] [])
        (.cmp (.quantity "drv_motion_heading_change_since_entry" [.var v, .var x]
                 [pHeadingSinceStepCarlaSceneGraph]) .ge pTurnHeadingMin)))

/-- c: `v` entered `x` from carrier `e`: `e` enters `x`, and at `v`'s latest entry into `x` it
    occupied `e` at the observation before; `e` lies on no highway on which `c` lies; and the pair
    is not excepted (ex2-ex4). -/
def enteredFrom (v x c e : String) : Formula :=
  .and (laneEnters e x)
    (.and (occupiedBeforeEntry v x e)
      (.and (.not (.existsRegion (.lit "highway") "h"
                     (.and (.atom "st_on_way" [.var c, .var "h"] [])
                           (.atom "st_on_way" [.var e, .var "h"] []))))
            (.not (.and (opposed c e) (leftTurn v x)))))

/-- std: the danger of a crash — the centres approach within the conflict horizon to a closest
    centre distance below the conflict clearance. -/
def crashDanger (v : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var v] [pConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, .var v] [pConflictHorizon]) .lt
             pConflictClearance)

/-- c + std: a vehicle `v` other than the subject has entered `x` (it occupies `x` here and did not
    enter it here) from a different highway, and the two are in conflict. -/
def owedPrecedence (v x c : String) : Formula :=
  .and (isVehicle v)
    (.and (.not (.same (.var v) vS))
      (.and (occ v x)
        (.and (.not (entersRegion v x))
          (.and (.existsRegion (.lit "travel_region") "e" (enteredFrom v x c "e"))
                (crashDanger v)))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := isVehicle "s"

/-- Applicability: t (trigger): the subject enters an intersection x through a carrier c it
    occupied at the observation before, c entering x; ex1 (lifts_duty, negated): no traffic signal
    head, stop sign or yield sign governs x or a carrier entering x. The condition c and the
    exceptions ex2-ex4 speak of the other vehicle, which the obligation binds: they are written
    there, as the record's obligation states. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and (entersRegion "s" "x")
      (.and (.existsRegion (.lit "travel_region") "c" (approachThrough "x" "c"))
            (uncontrolled "x")))

/-- Obligation: ob (obligation): shall yield; std (standard): the right-of-way. At every entry the
    applicability selects (the whole selection restated, ex1 included), no vehicle owed precedence
    is in conflict with the subject. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.implies
        (.and (entersRegion "s" "x") (.and (approachThrough "x" "c") (uncontrolled "x")))
        (.not (.existsUser "v" (owedPrecedence "v" "x" "c")))))

def rule : Rule :=
  { id := "NRS_484B_250_1"
    laws := ["NRS-484B-250-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations :=
      [ { standard := "the right-of-way: precedence owed where vehicles approach 'under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other' (DEF-NRS-484A-210)"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance"]
          convention := "traffic-conflict technique: the danger of a crash is a closest approach of the two centres, under constant velocities, within p.conflict_horizon (prim.closest_approach_within) to a centre distance below p.conflict_clearance (prim.closest_approach_distance); the direction, speed and proximity the definition names enter through the velocities and positions the closest approach is computed from."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_250_1
