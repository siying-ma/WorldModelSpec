/-
  NRS_484B_307_8d — NRS-484B-307-8d

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (trigger): 8. Where the signal is a steady red signal alone
    g2 (condition): (d) After complying with the requirement to stop
    g3 (subject): a person driving a motorcycle, moped or trimobile or riding a bicycle, an electric bicycle or an electric scooter
    g4 (permission): may proceed straight through or turn right or left if
    g5 (condition): (1) The person waits for two complete cycles of the lights or lighted arrows of the applicable official traffic-control device
    g6 (condition): and the signal does not change because of a malfunction or because the signal failed to detect the presence of the motorcycle, moped, trimobile, bicycle, electric bicycle or electric scooter
    g7 (condition): (2) No other device at the place prohibits either or both such turns, if applicable; and
    g8 (condition): (3) The person yields the right-of-way
    g9 (condition): to pedestrians and other traffic
    g10 (condition): proceeding as directed by the signal at the intersection

  Elements (span → atoms, derived):
    g1: atoms ['dev.traffic_signal'], derived []
    g3: atoms ['ru.aggregate=DEF-NRS-484A-135::motorcycle', 'ru.aggregate=DEF-NRS-484A-125::moped', 'ru.trimobile', 'ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    g4: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.at_rest', 'drv.position.enters_region', 'drv.motion.heading_change_since_entry']
    g5: atoms ['drv.motion.at_rest', 'dev.traffic_signal', 'dev.governs', 'rel.occupies', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    g6: atoms ['dev.traffic_signal', 'dev.governs', 'ru.aggregate=DEF-NRS-484A-135::motorcycle', 'ru.aggregate=DEF-NRS-484A-125::moped', 'ru.trimobile', 'ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    g7: atoms ['dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.lane'], derived ['drv.motion.heading_change_since_entry']
    g8: atoms ['drv.motion.at_rest', 'kin.accel_longitudinal', 'prim.closest_approach_distance', 'prim.closest_approach_within'], derived []
    g9: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    g10: atoms ['dev.governs', 'dev.governs_crossing', 'dev.pedestrian_signal', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']

  Compositions (span → node, as, map):
    g2: NRS_484B_307_8a_o1 as compliance map {'s': 's'}

  Literals the text states (each written through its Units constructor):
    g5: 2 count — two

  How each span is written (x: an intersection, c: a travel region entering it, both quantified
  existentially at the judged observation; the map does not change between observations):
    g3/g6 (class): the disjunction of the five admitted aggregates and ru_trimobile, on `s`.
    g5 (carrier): `st_lane_enters c x`; the carrier guard of st.lane_enters, evaluated while s waits:
      c is a lane s occupies (`existsRegion lane` with `same`), or no lane s occupies enters x.
    g1/g6 (steady red alone, not changing): `steadyRedAlone c`: some traffic signal head governing c
      displays circular_red, and no head governing c displays any other state (every other spelling
      of SignalIndication, one disjunction). It is part of the wait state, so it holds at every
      observation of the wait.
    g2 (compliance): `.rule NRS_484B_307_8a_o1 {s ↦ s}` at every observation since the halt: it is a
      conjunct of the wait state and of the proceeding state.
    g5 (the wait): `waiting` = s at rest (drv.motion.at_rest, p.halt_speed_tolerance) on c, its
      footprint not overlapping x, under steady red alone, the carrier guard and g2 holding. The halt
      is the start of the latest run of `waiting`; two complete cycles are `.count greenElsewhere
      waiting .gt 2` read at the last observation of that run: rises, since the run began, of "a
      traffic signal head governing a travel region entering x that s does not occupy displays
      circular_green or a green arrow".
    g4 (proceeding): `.since (proceeding ∧ g2) (waiting ∧ count)`: from the last observation of a
      completed wait to the judged one, s is not at rest on c, or occupies x having entered it from c
      (`.since (occupies s x) (enters_region s x ∧ occupies s c)`). The conjunct `moved` (s not at
      rest, or s occupies x) excludes the wait's own observations, at which the since would hold by
      its right operand; at a judged observation where the since holds and `moved` holds, the left
      operand holds there.
    g7 (no other device prohibits the turn): where s occupies x, its heading change since entry
      (drv.motion.heading_change_since_entry, step p.heading_since_step_carla_scene_graph) is not at
      least p.turn_heading_min while a no_left_turn regulatory sign governing c has its conditions
      holding for s, nor at most minus p.turn_heading_min while a no_right_turn one does.
    g8/g9/g10 (yields): s at rest or slowing at least p.conflict_response_deceleration, or no other
      road user u is (a) a pedestrian on a crosswalk at x (st.entrance_of a travel region entering x)
      directed by a pedestrian head showing walk or dont_walk_flashing, or by a traffic signal head
      showing circular_green (dev.governs_crossing), approaching s within
      p.pedestrian_crossing_conflict_horizon to a closest-approach distance below
      p.pedestrian_crossing_conflict_clearance; or (b) a member of traffic on a travel region c4
      entering x, or in x having entered it from c4, a head governing c4 showing circular_green or a
      green arrow, approaching s within p.conflict_horizon to below p.conflict_clearance.

  No choice beyond the record's applicability was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_8d

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

-- ---------------------------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------------------------

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

def allOf : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (allOf rest)

def occ (who r : String) : Formula := .atom "rel_occupies" [.var who, .var r] []
def laneEnters (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
def shows (d i : String) : Formula := .atom "dev_traffic_signal_shows" [.var d, .lit i] []
def pedState (p st : String) : Formula := .atom "dev_pedestrian_signal_state" [.var p, .lit st] []
def aggregate (who id : String) : Formula := .atom "ru_aggregate" [.var who, .lit id] []

/-- drv.motion.at_rest of s. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
/-- drv.position.enters_region. -/
def entersRegion (who r : String) : Formula := .derived "drv_position_enters_region" [.var who, .var r] []

/-- A head displays circular_green or a green arrow. -/
def greenShown (d : String) : Formula :=
  anyOf ([ "circular_green", "green_arrow(left)", "green_arrow(right)", "green_arrow(straight)",
           "green_arrow(u_turn)" ].map (shows d))

/-- A head displays a state other than circular_red. -/
def otherThanRed (d : String) : Formula :=
  anyOf ([ "circular_green", "circular_yellow", "flashing_red", "flashing_yellow", "dark", "unknown",
           "green_arrow(left)", "green_arrow(right)", "green_arrow(straight)", "green_arrow(u_turn)",
           "yellow_arrow(left)", "yellow_arrow(right)", "yellow_arrow(straight)", "yellow_arrow(u_turn)",
           "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)",
           "flashing_yellow_arrow(left)", "flashing_yellow_arrow(right)",
           "flashing_yellow_arrow(straight)", "flashing_yellow_arrow(u_turn)" ].map (shows d))

-- ---------------------------------------------------------------------------------------------
-- Spans
-- ---------------------------------------------------------------------------------------------

/-- g2: NRS_484B_307_8a_o1 complied with, its `s` being this rule's `s`. -/
def compliance8a : Formula := .rule "NRS_484B_307_8a_o1" [("s", "s")]

/-- g1/g6: steady red alone governs carrier `c`. -/
def steadyRedAlone (c : String) : Formula :=
  .and (.existsDevice (.lit "traffic_signal") "d1" (.and (governs "d1" c) (shows "d1" "circular_red")))
       (.forallDevice (.lit "traffic_signal") "d0" (.implies (governs "d0" c) (.not (otherThanRed "d0"))))

/-- g5: the approach-carrier guard of st.lane_enters: `c` is a lane s occupies, or no lane s
    occupies enters `x`. -/
def carrierGuard : Formula :=
  .or (.existsRegion (.lit "lane") "l1" (.and (occ "s" "l1") (.same (.var "l1") (.var "c"))))
      (.not (.existsRegion (.lit "lane") "l2" (.and (occ "s" "l2") (laneEnters "l2" "x"))))

/-- g5/g6/g2: the wait: s at rest on `c`, short of `x`, under steady red alone, NRS_484B_307_8a_o1
    complied with. -/
def waiting : Formula :=
  allOf [atRest, occ "s" "c", .not (occ "s" "x"), steadyRedAlone "c", carrierGuard, compliance8a]

/-- g5: a traffic signal head governing a travel region entering `x` that s does not occupy displays
    circular_green or a green arrow. -/
def greenElsewhere : Formula :=
  .existsRegion (.lit "travel_region") "c2"
    (allOf [ laneEnters "c2" "x", .not (occ "s" "c2"),
             .existsDevice (.lit "traffic_signal") "d2" (.and (governs "d2" "c2") (greenShown "d2")) ])

/-- g5: two complete cycles waited: at an observation of the wait, more rises of `greenElsewhere`
    since the wait began than the literal two. -/
def waitedTwoCycles : Formula := .and waiting (.count greenElsewhere waiting .gt 2)

/-- g4: proceeding: not at rest on `c`, or in `x` having entered it from `c`. -/
def proceeding : Formula :=
  .or (.and (.not atRest) (occ "s" "c"))
      (.since (occ "s" "x") (.and (entersRegion "s" "x") (occ "s" "c")))

/-- g4: the judged observation is no observation of the wait itself. -/
def moved : Formula := .or (.not atRest) (occ "s" "x")

/-- g7: a regulatory sign of `code` governing `c` whose conditions hold for s. -/
def signForbids (g code : String) : Formula :=
  .existsDevice (.lit "regulatory_sign") g
    (allOf [ governs g "c", .atom "dev_regulatory_sign_code" [.var g, .lit code] [],
             .derived "prim_conditions_hold" [.var g, vS] [] ])

/-- g7: the heading change of s since it entered `x`. -/
def headingSinceEntry : Term :=
  .quantity "drv_motion_heading_change_since_entry" [vS, .var "x"] [pHeadingSinceStepCarlaSceneGraph]

/-- g7: no turn to a side another device prohibits. -/
def turnAllowed : Formula :=
  .implies (occ "s" "x")
    (.and (.implies (signForbids "g1" "no_left_turn") (.not (.cmp headingSinceEntry .ge pTurnHeadingMin)))
          (.implies (signForbids "g2" "no_right_turn") (.not (.cmp headingSinceEntry .le (.neg pTurnHeadingMin)))))

/-- g8: u approaches s within the horizon to a closest-approach distance below the clearance. -/
def approaches (h cl : Term) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var "u"] [h])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [h]) .lt cl)

/-- g9/g10: u a pedestrian on a crosswalk at `x` directed by a head showing walk,
    dont_walk_flashing or circular_green. -/
def pedestrianDirected : Formula :=
  .and (aggregate "u" "DEF-NRS-484A-165::pedestrian")
    (.existsRegion (.lit "crosswalk") "w"
      (allOf [ occ "u" "w",
               .existsRegion (.lit "travel_region") "c3"
                 (.and (.atom "st_entrance_of" [.var "w", .var "c3"] []) (laneEnters "c3" "x")),
               .or (.existsDevice (.lit "pedestrian_signal") "p"
                      (.and (.atom "dev_governs_crossing" [.var "p", .var "w"] [])
                            (.or (pedState "p" "walk") (pedState "p" "dont_walk_flashing"))))
                   (.existsDevice (.lit "traffic_signal") "q"
                      (.and (.atom "dev_governs_crossing" [.var "q", .var "w"] [])
                            (shows "q" "circular_green"))) ]))

/-- g9/g10: u a member of traffic on a travel region entering `x`, or in `x` having entered it from
    one, a head governing that region showing circular_green or a green arrow. -/
def trafficDirected : Formula :=
  .and (aggregate "u" "DEF-NRS-484A-285::traffic")
    (.existsRegion (.lit "travel_region") "c4"
      (allOf [ laneEnters "c4" "x",
               .or (occ "u" "c4") (.since (occ "u" "x") (.and (entersRegion "u" "x") (occ "u" "c4"))),
               .existsDevice (.lit "traffic_signal") "d4" (.and (governs "d4" "c4") (greenShown "d4")) ]))

/-- g8: precedence granted: s at rest or slowing. -/
def responds : Formula :=
  .or atRest (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- g8/g9/g10: s yields the right-of-way. -/
def yields : Formula :=
  .or responds
    (.forallUser "u"
      (.implies (.not (.same (.var "u") vS))
        (.not (.or (.and pedestrianDirected
                         (approaches pPedestrianCrossingConflictHorizon pPedestrianCrossingConflictClearance))
                   (.and trafficDirected (approaches pConflictHorizon pConflictClearance))))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-135::motorcycle, ru.aggregate=DEF-NRS-484A-125::moped, ru.trimobile, ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-NRS-484B-017::electric_bicycle, ru.aggregate=DEF-NRS-484B-018::electric_scooter -/
def clsS : Formula :=
  anyOf [ aggregate "s" "DEF-NRS-484A-135::motorcycle",
          aggregate "s" "DEF-NRS-484A-125::moped",
          .atom "ru_trimobile" [vS] [],
          aggregate "s" "DEF-NRS-484A-025::bicycle",
          aggregate "s" "DEF-NRS-484B-017::electric_bicycle",
          aggregate "s" "DEF-NRS-484B-018::electric_scooter" ]

/-- Applicability: g1 (trigger): 8. Where the signal is a steady red signal alone; g2 (condition): (d) After complying with the requirement to stop; g5 (condition): (1) The person waits for two complete cycles of the lights or lighted arrows of the applicable official traffic-control device; g6 (condition): and the signal does not change because of a malfunction or because the signal failed to detect the presence of the motorcycle, moped, trimobile, bicycle, electric bicycle or electric scooter; g7 (condition): (2) No other device at the place prohibits either or both such turns, if applicable; and; g8 (condition): (3) The person yields the right-of-way; g9 (condition): to pedestrians and other traffic; g10 (condition): proceeding as directed by the signal at the intersection -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (allOf [ laneEnters "c" "x",
               .since (.and proceeding compliance8a) waitedTwoCycles,
               moved,
               turnAllowed,
               yields ]))

/-- Obligation: (no obligation span) — a permission. -/
def obligation : Formula := .tt

def rule : Rule :=
  { id := "NRS_484B_307_8d"
    laws := ["NRS-484B-307-8d"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "proceed_after_two_cycles"
          kind := .permits
          shown := .not atRest
          when := .tt } ]
    permission := true
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_8d
