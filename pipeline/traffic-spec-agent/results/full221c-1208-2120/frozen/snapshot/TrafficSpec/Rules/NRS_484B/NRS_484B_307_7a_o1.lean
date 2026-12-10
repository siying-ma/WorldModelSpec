/-
  NRS_484B_307_7a_o1 — NRS-484B-307-7a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): 7. Where the signal is a flashing yellow turn arrow, displayed alone or in combination with another signal:
    s1 (subject): (a) Vehicular traffic
    c1 (condition): facing the signal
    p1 (condition): is permitted to
    st1 (standard): cautiously
    c4 (condition): enter the intersection
    o1 (obligation): only to make the movement indicated by the arrow signal,
    e1 (exception): or other such movement
    c2 (condition): as is permitted by other signal indications displayed at the same time.
    x1 (sibling): Such vehicular traffic must yield the right-of-way to pedestrians lawfully within the intersection or an adjacent crosswalk and yield the right-of-way to other traffic lawfully within the intersection.

  Elements (span → atoms, derived):
    t1: atoms ['dev.traffic_signal'], derived []
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c1: atoms ['dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    c4: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    o1: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.heading_change_since_entry', 'drv.position.leaves_region']
    e1: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.heading_change_since_entry', 'drv.position.leaves_region']
    c2: atoms ['dev.traffic_signal', 'dev.governs'], derived []

  How each is written:
    s1: both ru_aggregate atoms, conjoined (traffic that is vehicular).
    t1, c1: some traffic_signal head h governs (dev_governs) a travel region c, no intersection
      (no intersection region is c), that s occupies (rel_occupies) and whose entrance end is the
      intersection x (st_lane_enters), and h shows flashing_yellow_arrow of left, right or u_turn.
      Read at the observation of s's latest entry into x: `since (not enters) (enters and …)`,
      which is the current observation where s enters.
    c4: drv_position_enters_region of s and x.
    o1, e1, c2: where s leaves x (drv_position_leaves_region), the heading change since its entry
      (drv_motion_heading_change_since_entry, step p.heading_since_step_carla_scene_graph) makes a
      movement that a head governing c permitted at the entry: circular_green, circular_yellow or
      flashing_yellow (every movement), or a green, yellow or flashing yellow arrow of d2 with the
      movement of d2 (left >= turn min, right <= -turn min, u_turn >= u-turn min, straight
      |change| < turn min). The arrow d of the selection is such a head displaying
      flashing_yellow_arrow(d), so o1's movement of d is the disjunct of d (meets_duty exception
      e1 beside it, `.or`); h and d are not rebound separately, since the duty for every selected
      (c, h, d) is the same formula of c.
    st1: the operationalization: at the entry, every road user u other than s with
      prim_closest_approach_within and a closest-approach distance below p.conflict_clearance
      (horizon p.conflict_horizon) finds s at rest (drv_motion_at_rest, p.halt_speed_tolerance) or
      with kin_accel_longitudinal at most minus p.conflict_response_deceleration.
    The duty is owed for every selected intersection and carrier (forallRegion).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_7a_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"

def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vH : Arg := .var "h"
def vH2 : Arg := .var "h2"
def vU : Arg := .var "u"

/-- s1: the subject is of both admitted aggregates ("vehicular traffic"). -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- c4: s enters the intersection x at this observation. -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []

/-- o1/e1: s leaves the intersection x at this observation. -/
def leavesX : Formula := .derived "drv_position_leaves_region" [vS, vX] []

/-- A head shows the indication spelled `ind`. -/
def shows (h : Arg) (ind : String) : Formula := .atom "dev_traffic_signal_shows" [h, .lit ind] []

/-- t1: head `h` displays a flashing yellow turn arrow (left, right or u_turn). -/
def fyaTurn (h : Arg) : Formula :=
  .or (shows h "flashing_yellow_arrow(left)")
    (.or (shows h "flashing_yellow_arrow(right)") (shows h "flashing_yellow_arrow(u_turn)"))

/-- c1: region c is no intersection. -/
def notIntersection : Formula :=
  .not (.existsRegion (.lit "intersection") "y" (.same vC (.var "y")))

/-- c1 + t1, at one observation: s's footprint overlaps the travel region c whose entrance end is x,
    and a traffic signal head h governing c displays a flashing yellow turn arrow. -/
def facingFya : Formula :=
  .and (.atom "rel_occupies" [vS, vC] [])
    (.and (.atom "st_lane_enters" [vC, vX] [])
      (.existsDevice (.lit "traffic_signal") "h"
        (.and (.atom "dev_governs" [vH, vC] []) (fyaTurn vH))))

/-- Read at the observation of s's latest entry into x (this one where it enters). -/
def atEntry (φ : Formula) : Formula := .since (.not entersX) (.and entersX φ)

/-- The selection of the applicability for one carrier c (x bound outside). -/
def selected : Formula := .and notIntersection (atEntry facingFya)

/-- Applicability: s enters or leaves an intersection x, and at its latest entry into x it faced
    (through a carrier c, no intersection, entering x) a head displaying a flashing yellow turn arrow. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and (.or entersX leavesX)
      (.existsRegion (.lit "travel_region") "c" selected))

/-- st1: cautiously — at the entry, every other road user approaching s within the horizon to below
    the clearance finds s at rest or decelerating at least the conflict-response deceleration. -/
def cautious : Formula :=
  .forallUser "u"
    (.implies
      (.and (.not (.same vU vS))
        (.and (.derived "prim_closest_approach_within" [vS, vU] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pConflictHorizon]) .lt
            pConflictClearance)))
      (.or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
        (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))))

/-- The heading change of s since its latest entry into x. -/
def headingChange : Term :=
  .quantity "drv_motion_heading_change_since_entry" [vS, vX] [pHeadingSinceStepCarlaSceneGraph]

/-- The movement of a direction, read on the heading change. -/
def moveLeft : Formula := .cmp headingChange .ge pTurnHeadingMin
def moveRight : Formula := .cmp headingChange .le (.neg pTurnHeadingMin)
def moveUTurn : Formula := .cmp headingChange .ge pUTurnHeadingMin
def moveStraight : Formula := .cmp (.abs headingChange) .lt pTurnHeadingMin

/-- c2: a head governing c displayed, at the entry, an arrow (green, yellow or flashing yellow) of `dir`. -/
def arrowAtEntry (dir : String) : Formula :=
  atEntry (.existsDevice (.lit "traffic_signal") "h2"
    (.and (.atom "dev_governs" [vH2, vC] [])
      (.or (shows vH2 s!"green_arrow({dir})")
        (.or (shows vH2 s!"yellow_arrow({dir})") (shows vH2 s!"flashing_yellow_arrow({dir})")))))

/-- c2: a head governing c displayed, at the entry, an indication permitting every movement. -/
def everyMovementAtEntry : Formula :=
  atEntry (.existsDevice (.lit "traffic_signal") "h2"
    (.and (.atom "dev_governs" [vH2, vC] [])
      (.or (shows vH2 "circular_green")
        (.or (shows vH2 "circular_yellow") (shows vH2 "flashing_yellow")))))

/-- o1 + e1 + c2: the movement made through x is one the indications displayed at the entry
    permit. The flashing yellow turn arrow of the selection is itself a head governing c displaying
    a flashing_yellow_arrow of d, so the movement of d (o1) is the disjunct of d. -/
def permittedMovement : Formula :=
  .or everyMovementAtEntry
    (.or (.and (arrowAtEntry "left") moveLeft)
      (.or (.and (arrowAtEntry "right") moveRight)
        (.or (.and (arrowAtEntry "u_turn") moveUTurn)
          (.and (arrowAtEntry "straight") moveStraight))))

/-- Obligation: for every intersection x and carrier c selected as in the applicability, caution at
    the entry, and a permitted movement where s leaves x. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.implies (.and (.or entersX leavesX) selected)
        (.and (.implies entersX cautious)
          (.implies leavesX permittedMovement))))

def rule : Rule :=
  { id := "NRS_484B_307_7a_o1"
    laws := ["NRS-484B-307-7a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "cautiously"
          concepts := ["drv.motion.at_rest", "kin.accel_longitudinal", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance", "p.conflict_response_deceleration", "p.halt_speed_tolerance"]
          convention := "traffic-conflict technique: an entry is cautious where, at the observation of entry into the intersection, no road user other than the subject approaches it within the time-to-collision horizon to below the clearance at which bodies nearly touch, or, where one does, the subject is at rest or decelerating at least the conflict-response deceleration, above coasting and engine-braking levels."
          surrogate := false } ]
    residues := ["'is permitted to' grants the entry; the duty is the confinement 'only' places on it, which spans o1, e1 and c2 carry. The permission itself adds no condition: the duty is the same whether or not the words are read."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_307_7a_o1
