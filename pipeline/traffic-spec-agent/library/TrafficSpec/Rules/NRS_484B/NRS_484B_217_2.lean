/-
  NRS_484B_217_2 — NRS-484B-217-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (boilerplate): 2. Except as otherwise provided in subsections 3 and 4
    a2 (subject): a driver
    a3 (obligation): shall not drive on the left side of the highway
    a4 (condition): within such zone
    a5 (condition): or drive across or on the left side of any pavement striping designed to mark such zone throughout its length.
    b1 (exception): 3. A driver may drive across a pavement striping marking such zone
    b2 (exception): to an adjoining highway
    b3 (exception): if the driver has first given the appropriate turn signal
    b4 (standard): and there will be no impediment to
    b5 (exception): oncoming or following traffic.
    c1 (condition): 4. Except where otherwise provided
    c2 (exception): a driver may drive across a pavement striping marking such a zone
    c3 (exception): to make a left-hand turn
    c4 (exception): if the driver has first given the appropriate turn signal
    c5 (reference): in compliance with NRS 484B.413 [NRS-484B-413-2]
    c6 (standard): if it is safe
    c7 (standard): and if it would not be an impediment to
    c8 (exception): oncoming or following traffic.

  Elements (span → atoms, derived):
    a2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a3: atoms ['rel.occupies', 'st.lane'], derived ['drv.motion.moves_against_carrier']
    a4: atoms ['dev.zone_sign', 'dev.governs', 'st.lane', 'st.highway', 'st.on_way', 'rel.occupies', 'prim.region_gap_along'], derived ['drv.motion.moves_along_carrier', 'drv.motion.moves_against_carrier']
    a5: atoms ['st.lane_marking', 'st.lane'], derived []
    b1: atoms ['st.lane_marking', 'rel.occupies', 'st.lane'], derived []
    b2: atoms ['rel.occupies', 'st.intersection'], derived []
    b3: atoms ['sig.turn_indicator', 'sig.hand_signal'], derived ['drv.position.enters_region']
    c2: atoms ['st.lane_marking', 'rel.occupies', 'st.lane'], derived []
    c3: atoms [], derived ['drv.motion.heading_change_since_entry']
    c4: atoms ['sig.turn_indicator', 'sig.hand_signal'], derived ['drv.position.enters_region']
    b5: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.oncoming', 'rel.same_direction', 'rel.bearing'], derived []
    c8: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.oncoming', 'rel.same_direction', 'rel.bearing'], derived []

  Compositions (span → node, as, map):
    c5: NRS_484B_413_2 as compliance map {'s': 's'}

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_217_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pLeftTurnCompletionTime : Term := .param "p.left_turn_completion_time"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"
def pYieldCriticalGap : Term := .param "p.yield_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.

  a2 — the class of `s`: `ru_aggregate(s, DEF-NRS-484A-320::vehicle)`.
  a3 — the duty: for every lane `l` (st.lane) the subject occupies (rel.occupies) and whose
       designated direction it moves against (drv.motion.moves_against_carrier, speed tolerance
       p.halt_speed_tolerance, alignment tolerance p.following_heading_tolerance), an exception
       must hold; violated otherwise.
  a4/a5 — the zone (`selection m` and the applicability): some lane `m` and highway `h` with
       st.on_way(m, h), some lane `l0` the subject occupies with st.on_way(l0, h), the subject
       moving along `m` (drv.motion.moves_along_carrier) and not against it, its body abreast of
       `m` along `m` (prim.region_gap_along(s, m, m) = 0), and `m` either governed (dev.governs)
       by a dev.zone_sign of kind no_passing that is not an end sign, or carrying on its left a
       st.lane_marking yellow, of type solid, double_solid or solid_broken (`striping m`).
  b1/c2 — the striping both exceptions need (`strip`): some lane `m` selected again with the whole
       selection of the applicability (`selection m`), carrying `striping m`. The applicability's
       disjunction "zone sign or striping" is not repeated inside it: conjoined with the striping
       it is the striping itself, so the formula is the record's selection, rebound.
  b3/c4 — `signalAtEntry l`: since(rel.occupies(s, l), drv.position.enters_region(s, l) ∧
       (sig.turn_indicator left ∨ sig.hand_signal left)): the left signal shown at the latest
       entry into `l`, the subject in `l` at every observation since.
  b2 — within p.left_turn_completion_time ahead (.within .time) the subject occupies some
       st.intersection.
  c3 — within p.left_turn_completion_time ahead drv.motion.heading_change_since_entry(s, l)
       (step p.heading_since_step_carla_scene_graph) is at least p.turn_heading_min.
  c5 — `.rule "NRS_484B_413_2" [("s", "s")]` (composition as compliance).
  b4/b5/c7/c8 — `noImpediment`: no road user `u` of DEF-NRS-484A-285::traffic that is oncoming
       (rel.oncoming, p.oncoming_heading_tolerance) or following (rel.same_direction,
       p.following_heading_tolerance, and rel.bearing(s, u) behind: its longitudinal component
       negative) approaches the subject within p.yield_critical_gap
       (prim.closest_approach_within) to a closest approach distance
       (prim.closest_approach_distance) below p.conflict_clearance.
  c6 — `safe`: no road user of the scene approaches the subject within p.conflict_horizon to a
       closest approach distance below p.conflict_clearance. The subject itself never counts: its
       relative velocity to itself is zero, so prim.closest_approach_within is false for it.

  The two exceptions are written factored, an equivalent form: both need the striping, the left
  signal at the entry and the absence of impediment to oncoming or following traffic (b4 and c7
  are the same bound), so the obligation reads
    strip ∧ signalAtEntry l ∧ noImpediment ∧ (b2 ∨ (c3 ∧ c5 ∧ c6)),
  which is (subsection 3) ∨ (subsection 4) with the shared conjuncts taken out.
  c1 is the record's residue. No narrowing is chosen beyond the record's.
-/

/-- The subject occupies region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

/-- The subject moves along lane `r` against its designated direction. -/
def against (r : String) : Formula :=
  .derived "drv_motion_moves_against_carrier" [vS, .var r] [pHaltSpeedTolerance, pFollowingHeadingTolerance]

/-- The subject moves along the axis of lane `r`. -/
def along (r : String) : Formula :=
  .derived "drv_motion_moves_along_carrier" [vS, .var r] [pHaltSpeedTolerance, pFollowingHeadingTolerance]

/-- Region `r` lies on way `w`. -/
def onWay (r w : String) : Formula := .atom "st_on_way" [.var r, .var w] []

/-- The subject's body is abreast of lane `m` along `m`. -/
def abreast (m : String) : Formula :=
  .cmp (.quantity "prim_region_gap_along" [vS, .var m, .var m] []) .eq zeroMetres

/-- a4: lane `m` is the lane abreast of the subject, travelled in its own direction, on the
    highway of a lane the subject occupies. -/
def selection (m : String) : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (onWay m "h")
      (.and (.existsRegion (.lit "lane") "l0" (.and (occ "l0") (onWay "l0" "h")))
        (.and (along m) (.and (.not (against m)) (abreast m)))))

/-- a4: a no-passing zone sign, not an end sign, governs lane `m`. -/
def zoneSign (m : String) : Formula :=
  .existsDevice (.lit "zone_sign") "d"
    (.and (.atom "dev_governs" [.var "d", .var m] [])
      (.and (.atom "dev_zone_sign_kind" [.var "d", .lit "no_passing"] [])
        (.not (.atom "dev_zone_sign_end" [.var "d"] []))))

/-- a5: the no-passing striping (yellow; solid, double solid or solid-broken) on the left of `m`. -/
def marking (m t : String) : Formula := .atom "st_lane_marking" [.var m, .lit "left", .lit t, .lit "yellow"] []
def striping (m : String) : Formula :=
  .or (marking m "solid") (.or (marking m "double_solid") (marking m "solid_broken"))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: a4 (condition): within such zone; a5 (condition): or drive across or on the left side of any pavement striping designed to mark such zone throughout its length.; c1 (condition): 4. Except where otherwise provided -/
def applicability : Formula :=
  .existsRegion (.lit "lane") "m" (.and (selection "m") (.or (zoneSign "m") (striping "m")))

/-- b1/c2: a lane selected as in the applicability carries the no-passing striping. -/
def strip : Formula := .existsRegion (.lit "lane") "m" (.and (selection "m") (striping "m"))

/-- b3/c4: the left signal. -/
def signalLeft : Formula :=
  .or (.atom "sig_turn_indicator" [vS, .lit "left"] []) (.atom "sig_hand_signal" [vS, .lit "left"] [])

/-- b3/c4: the left signal shown at the subject's latest entry into lane `l`. -/
def signalAtEntry (l : String) : Formula :=
  .since (occ l) (.and (.derived "drv_position_enters_region" [vS, .var l] []) signalLeft)

/-- Road user `u` approaches the subject within `horizon` to below the conflict clearance. -/
def conflict (u : String) (horizon : Term) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var u] [horizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, .var u] [horizon]) .lt pConflictClearance)

/-- b4/b5, c7/c8: no oncoming or following traffic is impeded. -/
def noImpediment : Formula :=
  .not (.existsUser "u"
    (.and (.atom "ru_aggregate" [.var "u", .lit "DEF-NRS-484A-285::traffic"] [])
      (.and (.or (.atom "rel_oncoming" [vS, .var "u"] [pOncomingHeadingTolerance])
                 (.and (.atom "rel_same_direction" [vS, .var "u"] [pFollowingHeadingTolerance])
                       (.atom "rel_bearing" [vS, .var "u", .lit "behind"] [])))
        (conflict "u" pYieldCriticalGap))))

/-- c6: it is safe. -/
def safe : Formula := .not (.existsUser "w" (conflict "w" pConflictHorizon))

/-- b2: the subject reaches an intersection within the left-turn completion time. -/
def toAdjoiningHighway : Formula :=
  .within .time pLeftTurnCompletionTime "s" (.existsRegion (.lit "intersection") "x" (occ "x"))

/-- c3: the left turn since entering lane `l`, within the left-turn completion time. -/
def leftTurn (l : String) : Formula :=
  .within .time pLeftTurnCompletionTime "s"
    (.cmp (.quantity "drv_motion_heading_change_since_entry" [vS, .var l] [pHeadingSinceStepCarlaSceneGraph])
      .ge pTurnHeadingMin)

/-- c5: compliance with NRS 484B.413. -/
def compliance413 : Formula := .rule "NRS_484B_413_2" [("s", "s")]

/-- Subsections 3 and 4, with their shared conditions taken out. -/
def exception (l : String) : Formula :=
  .and strip
    (.and (signalAtEntry l)
      (.and noImpediment
        (.or toAdjoiningHighway (.and (leftTurn l) (.and compliance413 safe)))))

/-- Obligation: a3 (obligation): shall not drive on the left side of the highway; b1 (exception, meets_duty: beside the duty): 3. A driver may drive across a pavement striping marking such zone; b2 (exception, meets_duty: beside the duty): to an adjoining highway; b3 (exception, meets_duty: beside the duty): if the driver has first given the appropriate turn signal; b4 (standard): and there will be no impediment to; b5 (exception, meets_duty: beside the duty): oncoming or following traffic.; c2 (exception, meets_duty: beside the duty): a driver may drive across a pavement striping marking such a zone; c3 (exception, meets_duty: beside the duty): to make a left-hand turn; c4 (exception, meets_duty: beside the duty): if the driver has first given the appropriate turn signal; c6 (standard): if it is safe; c7 (standard): and if it would not be an impediment to; c8 (exception, meets_duty: beside the duty): oncoming or following traffic. -/
def obligation : Formula :=
  .forallRegion (.lit "lane") "l" (.implies (.and (occ "l") (against "l")) (exception "l"))

def rule : Rule :=
  { id := "NRS_484B_217_2"
    laws := ["NRS-484B-217-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "there will be no impediment to oncoming or following traffic"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.yield_critical_gap", "p.conflict_clearance", "p.oncoming_heading_tolerance", "p.following_heading_tolerance"]
          convention := "Gap acceptance: no road user of the traffic aggregate (DEF-NRS-484A-285 'pedestrians, ridden or herded animals, vehicles and other conveyances ... using any highway for purposes of travel') that is oncoming (rel.oncoming, tolerance p.oncoming_heading_tolerance) or following (rel.same_direction, tolerance p.following_heading_tolerance, and to the subject's rear by rel.bearing) approaches the subject within the critical gap p.yield_critical_gap (prim.closest_approach_within) to a closest approach distance (prim.closest_approach_distance) below p.conflict_clearance: such a road user would have to slow for the subject, an impediment. Read at each observation the subject occupies the opposing lane."
          surrogate := false }
      , { standard := "it is safe"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance"]
          convention := "Traffic-conflict technique: no road user of the scene approaches the subject within the time-to-collision threshold p.conflict_horizon (prim.closest_approach_within) to a closest approach distance (prim.closest_approach_distance) below p.conflict_clearance. Read at each observation the subject occupies the opposing lane."
          surrogate := false }
      , { standard := "it would not be an impediment to oncoming or following traffic"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.yield_critical_gap", "p.conflict_clearance", "p.oncoming_heading_tolerance", "p.following_heading_tolerance"]
          convention := "As b4: no oncoming or following road user of the traffic aggregate approaches the subject within p.yield_critical_gap to below p.conflict_clearance."
          surrogate := false } ]
    residues := ["'Except where otherwise provided' names no provision and imposes no observable condition on the permission of subsection 4: the permission's own conditions are all carried, and a rule elsewhere that forbids the left turn judges it under its own words; the duty of subsection 2 is the same whether or not these words hold."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_217_2
