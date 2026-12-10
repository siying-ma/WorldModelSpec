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
    y: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.lane_direction', 'st.travel_region', 'st.region_geometry', 'kin.speed'], derived ['drv.motion.at_rest', 'drv.position.enters_region']
    sg: atoms ['sig.turn_indicator', 'sig.hand_signal', 'rel.occupies', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']
    mm: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.at_rest']

  Compositions (span → node, as, map):
    ref: NRS_484B_413_2 as compliance map {'s': 's'}

  How each span is written:
    subj1/sd: the binder class, ru_aggregate(s, DEF-NRS-484A-320::vehicle).
    c1 + i1: the selection of x, an intersection (quantifier kind) with rel_occupies(s, x) and
      intent int.left_turn(s, x) at the judged observation; the applicability adds that s is moving
      (not drv_motion_at_rest(s, p.halt_speed_tolerance)). The obligation quantifies over every
      intersection x again with the same selection (occupies and intent) and reads
      `duty or exception` there.
    c2: an opposing hazard u at x for the subject's carrier c: u is not s, is a vehicle, and has an
      approach carrier c2 (travel region, st_lane_enters(c2, x)) that it occupies now outside x or
      occupied outside x at the observation before its latest entry into x, having occupied x since
      (one `since`: since(occ(u, x), occ(u, c2) and not occ(u, x))), with the dot product of the
      designated directions (st_lane_direction, x and y components) of c2 and c below minus
      p.oncoming_heading_tolerance; and u is within x or (std2) its ground distance to x
      (st_region_geometry_distance) is at most kin_speed(u) times p.yield_critical_gap.
      The subject's carrier c is a travel region entering x that s occupied outside x at the
      observation before its latest entry into x, s within x since (the same `since` form).
    ob1 + std1: no carrier c of s and no opposing hazard u for it whose centre and s's approach within
      p.conflict_horizon (prim_closest_approach_within) to a closest centre distance below
      p.conflict_clearance (prim_closest_approach_distance). Every carrier of s is read (a hazard
      through any of them violates).
    y + sg (one past moment): since(within x and moving, within x and moving and no opposing hazard and
      signalled), where signalled is: for a carrier c through which s entered x, s showed a left
      signal (sig_turn_indicator left or sig_hand_signal left) at some observation since it came
      onto c (once(signal and once(drv_position_enters_region(s, c))), once φ = since(tt, φ)).
    ref (compliance): since(occ(s, x) and rule NRS_484B_413_2, drv_position_enters_region(s, x) and
      rule NRS_484B_413_2): complied with at every observation since the latest entry into x.
    mm: the permits case `left_turn_after_yielding`: shown = s within an intersection and moving;
      when = the selection of x with the exception (y, sg, ref) holding there.
  Choices the record left open: the carrier in `signalled` is read existentially (the carrier
  through which s entered x; in the witnesses there is one). No narrowing is declared.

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

/-- Variables: `x` the intersection, `c` the subject's approach carrier, `u` another road user,
    `c2` that road user's approach carrier. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vU : Arg := .var "u"
def vC2 : Arg := .var "c2"

def vehicleAggregate : String := "DEF-NRS-484A-320::vehicle"

/-- ru.aggregate=DEF-NRS-484A-320::vehicle of a road user. -/
def isVehicle (who : String) : Formula := .atom "ru_aggregate" [.var who, .lit vehicleAggregate] []

/-- rel.occupies of a road user and a region. -/
def occ (who r : String) : Formula := .atom "rel_occupies" [.var who, .var r] []

/-- st.lane_enters: carrier `r` is an approach to the intersection `x`. -/
def entersX (r : String) : Formula := .atom "st_lane_enters" [.var r, vX] []

/-- drv.position.enters_region of a road user and a region. -/
def entersRegion (who r : String) : Formula := .derived "drv_position_enters_region" [.var who, .var r] []

/-- The subject is moving: drv.motion.at_rest does not hold. -/
def moving : Formula := .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- φ here or at some earlier observation. -/
def once (φ : Formula) : Formula := .since .tt φ

/-- Road user `who` approached `x` through carrier `r`: it occupies `r` now outside `x`, or it
    occupied `r` outside `x` at the observation before its latest entry into `x` and has occupied
    `x` at every observation since that entry. -/
def approachedThrough (who r : String) : Formula :=
  .since (occ who "x") (.and (occ who r) (.not (occ who "x")))

/-- c (c1/c2): `c` is a carrier entering `x` through which the subject came into `x`. -/
def subjectCarrier : Formula := .and (entersX "c") (approachedThrough "s" "c")

/-- One component of a carrier's designated direction (st.lane_direction). -/
def dirComp (r k : String) : Term := .measure "st_lane_direction" [.var r, .lit k]

/-- c2: the carriers' designated directions are opposed: their dot product is below minus the
    oncoming heading tolerance. -/
def opposed : Formula :=
  .cmp (.add (.mul (dirComp "c2" "x") (dirComp "c" "x")) (.mul (dirComp "c2" "y") (dirComp "c" "y")))
    .lt (.neg pOncomingHeadingTolerance)

/-- c2 / std2: `u` is within `x`, or its body's ground distance to `x` (st.region_geometry) is at most
    its speed (kin.speed) times the critical headway. -/
def withinOrImmediate : Formula :=
  .or (occ "u" "x")
    (.cmp (.measure "st_region_geometry_distance" [vU, vX]) .le (.mul (.measure "kin_speed" [vU]) pYieldCriticalGap))

/-- c2: `u`, a vehicle other than the subject, approaching `x` from the direction opposite to the
    subject's carrier `c`, within `x` or so close to it as to constitute an immediate hazard. -/
def opposingHazard : Formula :=
  .and (.not (.same vU vS))
    (.and (isVehicle "u")
      (.and (.existsRegion (.lit "travel_region") "c2"
              (.and (entersX "c2") (.and (approachedThrough "u" "c2") opposed)))
        withinOrImmediate))

/-- std1: the danger of a crash: the centres approach within the horizon to below the clearance. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vU] [pConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pConflictHorizon]) .lt pConflictClearance)

/-- ob1 + std1: no opposing hazard at `x` is in conflict with the subject. -/
def duty : Formula :=
  .not (.existsRegion (.lit "travel_region") "c"
    (.and subjectCarrier (.existsUser "u" (.and opposingHazard conflict))))

/-- y: there is no opposing hazard at `x`. -/
def noOpposingHazard : Formula :=
  .not (.existsRegion (.lit "travel_region") "c" (.and subjectCarrier (.existsUser "u" opposingHazard)))

/-- sg: a left signal (sig.turn_indicator left or sig.hand_signal left). -/
def signalLeft : Formula :=
  .or (.atom "sig_turn_indicator" [vS, .lit "left"] []) (.atom "sig_hand_signal" [vS, .lit "left"] [])

/-- sg: the subject showed a left signal at some observation since it came onto the carrier through
    which it entered `x`. -/
def signalled : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and subjectCarrier (once (.and signalLeft (once (entersRegion "s" "c")))))

/-- mm: the subject within `x` and moving. -/
def withinMoving : Formula := .and (occ "s" "x") moving

/-- y + sg, read at one past moment: since a moment at which, within `x` and moving, it had no
    opposing hazard and had signalled left, the subject has stayed within `x` and moving. -/
def yieldedAndSignalled : Formula :=
  .since withinMoving (.and withinMoving (.and noOpposingHazard signalled))

/-- ref: NRS_484B_413_2 complied with at every observation since the latest entry into `x`. -/
def compliedSinceEntry : Formula :=
  let r : Formula := .rule "NRS_484B_413_2" [("s", "s")]
  .since (.and (occ "s" "x") r) (.and (entersRegion "s" "x") r)

/-- y + sg + ref + mm (meets_duty): having so yielded and signalled when and as required, the
    subject may make the left turn. -/
def exception : Formula := .and yieldedAndSignalled compliedSinceEntry

/-- c1 + i1: the intersection the subject is within and at which it is declared to intend a left turn. -/
def selection : Formula := .and (occ "s" "x") (.intent "int.left_turn" vS vX)

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := isVehicle "s"

/-- Applicability: c1 (condition): within an intersection; i1 (trigger): intending to turn to the left; s moving. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" (.and selection moving)

/-- Obligation: ob1 (obligation): shall yield; std1 (standard): the right-of-way; std2 (standard): so close thereto as to constitute an immediate hazard; y (exception, meets_duty: beside the duty): having so yielded; sg (exception, meets_duty: beside the duty): and having given a signal; mm (exception, meets_duty: beside the duty): may make such left turn -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x" (.implies selection (.or duty exception))

/-- mm (permits): the left turn after yielding and signalling. -/
def leftTurnAfterYielding : RuleCase :=
  { name := "left_turn_after_yielding"
    kind := .permits
    shown := .existsRegion (.lit "intersection") "x" withinMoving
    when := .existsRegion (.lit "intersection") "x" (.and selection exception) }

def rule : Rule :=
  { id := "NRS_484B_253_o1"
    laws := ["NRS-484B-253"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases := [leftTurnAfterYielding]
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
