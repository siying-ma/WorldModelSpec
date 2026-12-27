/-
  NRS_484B_253_o2 — NRS-484B-253

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    j1 (condition): The driver of a vehicle
    j2 (condition): within an intersection
    j3 (condition): intending to turn to the left
    j4 (sibling): shall yield the right-of-way to any vehicle
    j5 (condition): approaching from the opposite direction
    j6 (condition): which is within the intersection
    j7 (standard): or so close thereto as to constitute an immediate hazard,
    k1 (condition): but such driver, having so yielded
    k2 (condition): and having given a signal
    k3 (reference): when and as required,
    k4 (condition): may make such left turn
    k5 (subject): and the drivers of all other vehicles
    k6 (trigger): approaching the intersection from the opposite direction
    k7 (obligation): shall yield the right-of-way to the vehicle making the left turn.

  Elements (span → atoms, derived):
    j1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    j2: atoms ['rel.occupies', 'st.intersection'], derived []
    j3: atoms ['sig.turn_indicator', 'sig.hand_signal'], derived ['drv.motion.heading_change_since_entry']
    j5: atoms ['rel.occupies', 'st.lane', 'st.lane_enters', 'st.lane_direction', 'st.travel_region', 'st.intersection'], derived ['drv.position.enters_region']
    j6: atoms ['rel.occupies', 'st.intersection'], derived []
    k1: atoms ['rel.occupies', 'st.intersection', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest', 'drv.position.enters_region']
    k2: atoms ['sig.turn_indicator', 'sig.hand_signal', 'rel.occupies', 'st.lane_enters', 'st.travel_region'], derived []
    k4: atoms ['rel.occupies', 'st.intersection', 'kin.yaw_rate'], derived ['drv.motion.heading_change_since_entry', 'drv.motion.at_rest']
    k5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    k6: atoms ['rel.occupies', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.lane_direction', 'st.travel_region'], derived []
    k7: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.position.enters_region']

  Compositions (span → node, as, map):
    k3: NRS_484B_413_2 as compliance map {'s': 't'}

  How each is written:
    k5 / class: s is a member of DEF-NRS-484A-320::vehicle (`vehicle "s"`).
    k6: s occupies an approach carrier cs into an intersection x (`carrier s cs x`): cs ranges over
      st.travel_region, enters x (st.lane_enters), and is a lane (`isLane`: a structure of kind
      st.lane) or s occupies no lane entering x — the lanes-first guard st.lane_enters' contract
      prescribes. The obligation quantifies over every such cs ("owed through each").
    j1, k4: t is a vehicle other than s (`.same` negated), occupies x, is not at rest
      (drv.motion.at_rest at p.halt_speed_tolerance), and its yaw rate exceeds
      p.yaw_rate_resolution or its heading change since entering x
      (drv.motion.heading_change_since_entry, step p.heading_since_step_carla_scene_graph) is at
      least p.turn_heading_min. j3 (the intention read through the turn under way) is carried by
      this conjunct; its signal atoms are those of k2.
    j5 (t's side): t's approach carrier ct is the one it occupied at its latest entry into x:
      `since (occ t x) (enters t x ∧ carrier t ct x)`. Opposition of two carriers: the dot product
      of their st.lane_direction vectors below minus p.oncoming_heading_tolerance (`opposed`), cs
      against ct for s (k6), cw against ct for an oncoming vehicle w (j5).
    j5/j6/j7 (k1's oncoming vehicle w): another vehicle w approaching x through a carrier cw
      (occupied now, or occupied at its latest entry into x, the same `since` form) opposed to ct;
      within x (j6), or its body's ground distance to x (st_region_geometry_distance) below its
      speed (kin_speed) times p.yield_critical_gap (j7, the operationalization); while approaching
      t within p.conflict_horizon to a closest-approach centre distance below p.conflict_clearance.
    k1: read at the observation at which t's present movement in x began: the latest observation
      at which t was at rest in x, followed only by observations in x not at rest
      (`since moving (rest ∧ clear)`), or t's entry into x followed only by such observations
      (`since moving (enters ∧ clear)`); at it no such w existed (`clearOfOncoming`).
    k2: a left indicator (sig.turn_indicator left) or left arm signal (sig.hand_signal left) at
      some observation from the latest observation at which t occupied ct onwards
      (`since (¬ occ t ct) (signal ∧ once (occ t ct))`).
    k3: NRS_484B_413_2 with its s mapped to t, complied with at that latest observation on ct and
      at every observation after it (`since rule (occ t ct ∧ rule)`).
    k7: at the observation at which s enters x (drv.position.enters_region), no such t approaches
      s within p.conflict_horizon to below p.conflict_clearance. The obligation restates the whole
      selection of x, cs and t.
  Choices the record left open: "since t last occupied" is read from the latest observation at
  which t occupied ct (the literal "last"), for k2 and k3 alike; an oncoming w is required to be a
  member of the same vehicle aggregate ("any vehicle").

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_253_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"
def pYieldCriticalGap : Term := .param "p.yield_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-- A variable as an argument. -/
def v (n : String) : Arg := .var n

/-- j1, k5, k7: membership of the admitted vehicle aggregate. -/
def vehicle (u : String) : Formula := .atom "ru_aggregate" [v u, .lit "DEF-NRS-484A-320::vehicle"] []

/-- rel.occupies: the road user's footprint overlaps the region. -/
def occ (u r : String) : Formula := .atom "rel_occupies" [v u, v r] []

/-- st.lane_enters: carrier `c` is an approach to intersection `x`. -/
def laneEnters (c x : String) : Formula := .atom "st_lane_enters" [v c, v x] []

/-- drv.position.enters_region: the road user's footprint enters the region here. -/
def entersR (u x : String) : Formula := .derived "drv_position_enters_region" [v u, v x] []

/-- drv.motion.at_rest at the halt tolerance. -/
def atRest (u : String) : Formula := .derived "drv_motion_at_rest" [v u] [pHaltSpeedTolerance]

/-- drv.motion.heading_change_since_entry of `u` and region `x`, at the reviewed step. -/
def headingSinceEntry (u x : String) : Term :=
  .quantity "drv_motion_heading_change_since_entry" [v u, v x] [pHeadingSinceStepCarlaSceneGraph]

/-- A component of a carrier's designated direction (st.lane_direction). -/
def dirC (c sel : String) : Term := .measure "st_lane_direction" [v c, .lit sel]

/-- The designated directions of carriers `a` and `b` are opposed: dot product below minus
    p.oncoming_heading_tolerance. -/
def opposed (a b : String) : Formula :=
  .cmp (.add (.mul (dirC a "x") (dirC b "x")) (.mul (dirC a "y") (dirC b "y"))) .lt (.neg pOncomingHeadingTolerance)

/-- `a` and `b` approach each other within p.conflict_horizon to a closest-approach centre
    distance below p.conflict_clearance. -/
def conflict (a b : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [v a, v b] [pConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [v a, v b] [pConflictHorizon]) .lt pConflictClearance)

/-- Region `c` is a lane (a structure of kind lane or one refining it). -/
def isLane (c : String) : Formula := .existsRegion (.lit "lane") s!"{c}_lane" (.same (v s!"{c}_lane") (v c))

/-- `c` is an approach carrier of road user `u` into intersection `x`, lanes first: `u` occupies
    `c`, `c` enters `x`, and `c` is a lane or `u` occupies no lane that enters `x`. -/
def carrier (u c x : String) : Formula :=
  .and (occ u c)
    (.and (laneEnters c x)
      (.or (isLane c)
        (.not (.existsRegion (.lit "lane") s!"{u}_{c}_l" (.and (occ u s!"{u}_{c}_l") (laneEnters s!"{u}_{c}_l" x))))))

/-- j5: road user `w` approaches `x` from the direction opposite carrier `ct`: an approach
    carrier of `w` into `x`, occupied now or at `w`'s latest entry into `x`, whose designated
    direction is opposed to `ct`'s. -/
def approachesOpposite (w x ct : String) : Formula :=
  let cw := s!"{w}_carrier"
  .existsRegion (.lit "travel_region") cw
    (.and (opposed cw ct)
      (.or (carrier w cw x)
           (.since (occ w x) (.and (entersR w x) (carrier w cw x)))))

/-- j6 / j7: `w` is within `x`, or its body's ground distance to `x` (st.region_geometry) is
    below its speed (kin.speed) times p.yield_critical_gap. -/
def withinOrHazard (w x : String) : Formula :=
  .or (occ w x)
    (.cmp (.measure "st_region_geometry_distance" [v w, v x]) .lt
          (.mul (.measure "kin_speed" [v w]) pYieldCriticalGap))

/-- k1 at one observation: no vehicle other than `t` approaching `x` from the direction opposite
    `ct` is within `x` or an immediate hazard while approaching `t` in conflict. -/
def clearOfOncoming (t x ct : String) : Formula :=
  let w := s!"{t}_other"
  .not (.existsUser w
    (.and (.not (.same (v w) (v t)))
      (.and (vehicle w)
        (.and (approachesOpposite w x ct)
          (.and (withinOrHazard w x) (conflict w t))))))

/-- k1: `t` has so yielded: at the observation at which its present movement in `x` began — its
    last observation at rest in `x`, or its entry into `x` where it has not halted since — it was
    clear of oncoming vehicles. -/
def soYielded (t x ct : String) : Formula :=
  let moving : Formula := .and (occ t x) (.not (atRest t))
  .or (.since moving (.and (.and (occ t x) (atRest t)) (clearOfOncoming t x ct)))
      (.since moving (.and (entersR t x) (clearOfOncoming t x ct)))

/-- k2: a left turn indicator or left hand signal at some observation since `t` last occupied
    carrier `ct` (from the latest observation at which it occupied it). -/
def signalled (t ct : String) : Formula :=
  .since (.not (occ t ct))
    (.and (.or (.atom "sig_turn_indicator" [v t, .lit "left"] [])
               (.atom "sig_hand_signal" [v t, .lit "left"] []))
          (.since .tt (occ t ct)))

/-- k3: NRS_484B_413_2, its subject mapped to `t`, complied with at every observation since `t`
    last occupied carrier `ct`. -/
def signalCompliance (t ct : String) : Formula :=
  let r : Formula := .rule "NRS_484B_413_2" [("s", t)]
  .since r (.and (occ t ct) r)

/-- k4: `t` makes the left turn in `x`: it occupies `x`, is not at rest, and its yaw rate exceeds
    p.yaw_rate_resolution or its heading change since entering `x` is at least p.turn_heading_min
    to the left. -/
def makingLeftTurn (t x : String) : Formula :=
  .and (occ t x)
    (.and (.not (atRest t))
      (.or (.cmp (.measure "kin_yaw_rate" [v t]) .gt pYawRateResolution)
           (.cmp (headingSinceEntry t x) .ge pTurnHeadingMin)))

/-- j1–j6, k1–k4 and k6's opposition: `t`, a vehicle other than `s`, makes a left turn in `x`
    from the approach carrier `ct` it occupied at its latest entry into `x`, `ct` opposed to the
    subject's carrier `cs`; it has so yielded, signalled, and complied with NRS_484B_413_2. -/
def leftTurner (t x cs : String) : Formula :=
  let ct := s!"{t}_carrier"
  .and (.not (.same (v t) vS))
    (.and (vehicle t)
      (.and (makingLeftTurn t x)
        (.existsRegion (.lit "travel_region") ct
          (.and (.since (occ t x) (.and (entersR t x) (carrier t ct x)))
            (.and (opposed cs ct)
              (.and (soYielded t x ct)
                (.and (signalled t ct) (signalCompliance t ct))))))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := vehicle "s"

/-- Applicability: s occupies an approach carrier cs into an intersection x (k6), and some
    vehicle t other than s is making a left turn in x from the opposite direction, having so
    yielded, signalled, and complied with NRS_484B_413_2 (j1–j6, k1–k4). -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "cs"
      (.and (carrier "s" "cs" "x")
        (.existsUser "t" (leftTurner "t" "x" "cs"))))

/-- Obligation (k7): through every approach carrier cs of s into every intersection x, at the
    observation at which s enters x, no such t approaches s within p.conflict_horizon to a
    closest-approach centre distance below p.conflict_clearance. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "cs"
      (.implies (carrier "s" "cs" "x")
        (.forallUser "t"
          (.implies (leftTurner "t" "x" "cs")
            (.not (.and (entersR "s" "x") (conflict "t" "s")))))))

def rule : Rule :=
  { id := "NRS_484B_253_o2"
    laws := ["NRS-484B-253"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "so close thereto as to constitute an immediate hazard"
          concepts := ["kin.speed", "st.region_geometry"]
          params := ["p.yield_critical_gap"]
          convention := "Gap acceptance: an approaching vehicle whose body's ground distance to x (st.region_geometry) is below its speed (kin.speed) times the critical headway p.yield_critical_gap is an immediate hazard."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_253_o2
