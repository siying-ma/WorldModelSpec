/-
  NRS_484B_253_o1 — NRS-484B-253

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    subj1 (subject): The driver of a vehicle
    c1 (condition): within an intersection
    i1 (trigger): intending to turn to the left
    ob1 (obligation): shall yield
    std1 (standard): the right-of-way
    c2 (condition): to any vehicle approaching from the opposite direction which is within the intersection or
    std2 (standard): so close thereto as to constitute an immediate hazard
    sd (subject): but such driver
    y (exception): having so yielded
    sg (exception): and having given a signal
    ref (reference): when and as required
    mm (exception): may make such left turn
    subj2 (sibling): and the drivers of all other vehicles
    t2 (sibling): approaching the intersection from the opposite direction
    ob2 (sibling): shall yield
    std3 (sibling): the right-of-way
    c3 (sibling): to the vehicle making the left turn

  Elements (span → atoms, derived):
    subj1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c1: atoms ['rel.occupies', 'st.intersection'], derived []
    ob1: atoms ['rel.occupies'], derived ['drv.motion.at_rest']
    c2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.lane_direction', 'st.travel_region'], derived ['drv.position.enters_region']
    sd: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    y: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.lane_direction', 'st.region_geometry', 'kin.speed'], derived []
    sg: atoms ['sig.turn_indicator', 'sig.hand_signal'], derived []
    mm: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.at_rest']

  Compositions (span → node, as, map):
    ref: NRS_484B_413_2 as compliance map {'s': 's'}

  How they are written:
    subj1/sd: ru_aggregate(s, DEF-NRS-484A-320::vehicle) as the class of s.
    c1 + i1: the selected intersection x — rel_occupies(s, x) and intent int.left_turn(s, x);
      applicability adds s moving (not drv.motion.at_rest at p.halt_speed_tolerance).
    c2: v a vehicle other than s; v's approach carrier c2 (st_lane_enters c2 x, quantified over
      travel_region) is the one it occupies now outside x, or the one it occupied at the
      observation before its latest entry (since(occ v x, enters_region(v, x) ∧ prev-occupancy of
      c2), the previous occupancy read as since(occ v x, occ v c2 ∧ ¬occ v x) at the entry); s's
      carrier c the same, through its latest entry; opposite = dot of the two st_lane_direction
      vectors below −p.oncoming_heading_tolerance; within x = rel_occupies(v, x).
    std2: st_region_geometry_distance(v, x) ≤ kin_speed(v) · p.yield_critical_gap.
    std1/ob1: prim_closest_approach_within(s, v, horizon) ∧ distance < p.conflict_clearance;
      the duty is that no such v exists.
    y/sg/ref (meets_duty, beside the duty): no opposing vehicle within x or an immediate hazard;
      a left signal (indicator or arm) since s's latest rise onto its approach carrier; .rule
      NRS_484B_413_2. mm: the permits case `left_turn_after_yielding` (shown: within an
      intersection, moving; when: the selection, y, sg and ref).
    The obligation re-states the selection of x (rule 3c): ∀ intersection x, selected → duty ∨ exc.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_253_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"
def pYieldCriticalGap : Term := .param "p.yield_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-! ### Leaves -/

/-- subj1 / sd / c2: membership of the admitted aggregate `vehicle`. -/
def vehicle (u : String) : Formula :=
  .atom "ru_aggregate" [.var u, .lit "DEF-NRS-484A-320::vehicle"] []

/-- rel.occupies. -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []

/-- drv.position.enters_region: the rise of `u`'s occupancy of `r`. -/
def entersR (u r : String) : Formula := .derived "drv_position_enters_region" [.var u, .var r] []

/-- drv.motion.at_rest at the halt tolerance. -/
def atRest (u : String) : Formula := .derived "drv_motion_at_rest" [.var u] [pHaltSpeedTolerance]

/-- Read at `u`'s entry into `x`: `u` occupied `c` at the observation before it — the latest
    observation at which `u` was outside `x` it was on `c`, and it has occupied `x` since. -/
def prevOcc (u c x : String) : Formula :=
  .since (occ u x) (.and (occ u c) (.not (occ u x)))

/-- st.lane_enters: carrier `c` is an approach to intersection `x`. -/
def entersX (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []

/-- c2: `u`'s carrier through its latest entry into `x`: one entering `x` that `u` occupied at the
    observation before its latest entry, `u` having occupied `x` at every observation since. -/
def approachedVia (u c x : String) : Formula :=
  .and (entersX c x) (.since (occ u x) (.and (entersR u x) (prevOcc u c x)))

/-- c2: `v`'s approach carrier: the carrier entering `x` it occupies now outside `x`, or the one it
    occupied at the observation before its latest entry into `x`. -/
def approachCarrier (v c x : String) : Formula :=
  .or (.and (entersX c x) (.and (occ v c) (.not (occ v x)))) (approachedVia v c x)

/-- st.lane_direction component of carrier `c`. -/
def dir (c k : String) : Term := .measure "st_lane_direction" [.var c, .lit k]

/-- c2 'from the opposite direction': the dot product of the two carriers' designated directions
    below minus the oncoming tolerance. -/
def opposed (c c2 : String) : Formula :=
  .cmp (.add (.mul (dir c "x") (dir c2 "x")) (.mul (dir c "y") (dir c2 "y")))
    .lt (.neg pOncomingHeadingTolerance)

/-- std2 (gap acceptance): the body's ground distance to `x` at most its speed times the
    critical headway. -/
def immediateHazard (v x : String) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [.var v, .var x]) .le
    (.mul (.measure "kin_speed" [.var v]) pYieldCriticalGap)

/-- c2 + std2: `v` approaches `x` from the direction opposed to the carrier `s` came in by, and is
    within `x` or so close thereto as to constitute an immediate hazard. `c`, `c2` name the
    carrier variables (distinct per formula). -/
def approachingOpposite (v x c c2 : String) : Formula :=
  .and
    (.existsRegion (.lit "travel_region") c
      (.existsRegion (.lit "travel_region") c2
        (.and (approachedVia "s" c x) (.and (approachCarrier v c2 x) (opposed c c2)))))
    (.or (occ v x) (immediateHazard v x))

/-- std1: the danger of a crash, by the traffic-conflict technique. -/
def conflict (v : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var v] [pConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, .var v] [pConflictHorizon]) .lt
      pConflictClearance)

/-- ob1/std1/std2/c2: no other vehicle approaching from the opposite direction, within `x` or an
    immediate hazard, with which `s` is in conflict. -/
def yields (x : String) : Formula :=
  .not (.existsUser "v"
    (.and (vehicle "v") (.and (.not (.same (.var "v") vS))
      (.and (approachingOpposite "v" x "c" "c2") (conflict "v")))))

/-- y: 'having so yielded': no other vehicle approaching from the opposite direction is within `x`
    or so close thereto as to constitute an immediate hazard. -/
def yielded (x : String) : Formula :=
  .not (.existsUser "u"
    (.and (vehicle "u") (.and (.not (.same (.var "u") vS)) (approachingOpposite "u" x "e" "e2"))))

/-- sg: a left signal (turn indicator or arm) at some observation since `s` came onto the carrier
    through which it entered `x`. -/
def signalLeft : Formula :=
  .or (.atom "sig_turn_indicator" [vS, .lit "left"] []) (.atom "sig_hand_signal" [vS, .lit "left"] [])

def signalled (x : String) : Formula :=
  .existsRegion (.lit "travel_region") "e3"
    (.and (approachedVia "s" "e3" x) (.since (.not (entersR "s" "e3")) signalLeft))

/-- ref: 'when and as required' — compliance with NRS_484B_413_2. -/
def signalRule : Formula := .rule "NRS_484B_413_2" [("s", "s")]

/-- c1 + i1: the intersection `x` selected — `s` within it, the left turn declared there. -/
def selected (x : String) : Formula :=
  .and (occ "s" x) (.intent "int.left_turn" vS (.var x))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := vehicle "s"

/-- Applicability: c1 (condition): within an intersection; i1 (trigger): intending to turn to the
    left; s moving (not at rest), the turn under way. -/
def applicability : Formula :=
  .and (.existsRegion (.lit "intersection") "x" (selected "x")) (.not (atRest "s"))

/-- Obligation: at every selected intersection, the yield (ob1, std1, std2, c2), or beside it the
    meets_duty exceptions y + sg + ref (mm: may make such left turn). -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies (selected "x")
      (.or (yields "x") (.and (yielded "x") (.and (signalled "x") signalRule))))

/-- mm: the permitted left turn: within the intersection, moving. -/
def leftTurnShown : Formula :=
  .and (.existsRegion (.lit "intersection") "x" (occ "s" "x")) (.not (atRest "s"))

def leftTurnWhen : Formula :=
  .and (.existsRegion (.lit "intersection") "x"
      (.and (selected "x") (.and (yielded "x") (signalled "x"))))
    signalRule

def rule : Rule :=
  { id := "NRS_484B_253_o1"
    laws := ["NRS-484B-253"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "left_turn_after_yielding"
          kind := .permits
          shown := leftTurnShown
          when := leftTurnWhen } ]
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations :=
      [ { standard := "the right-of-way: precedence owed where vehicles approach 'under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other' (DEF-NRS-484A-210)"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance"]
          convention := "traffic-conflict technique: the danger of a crash is a closest approach of the two centres, under constant velocities, within p.conflict_horizon (prim.closest_approach_within) to a centre distance below p.conflict_clearance (prim.closest_approach_distance)."
          surrogate := false }
      , { standard := "so close thereto as to constitute an immediate hazard"
          concepts := ["kin.speed", "rel.occupies", "st.lane_enters", "st.region_geometry"]
          params := ["p.yield_critical_gap"]
          convention := "gap acceptance: a vehicle outside the intersection on a carrier entering it (rel.occupies, st.lane_enters) is an immediate hazard where its body's ground distance to the intersection (st.region_geometry) is at most its speed (kin.speed) times the critical headway p.yield_critical_gap, its time to arrival below the gap a turning driver accepts."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_253_o1
