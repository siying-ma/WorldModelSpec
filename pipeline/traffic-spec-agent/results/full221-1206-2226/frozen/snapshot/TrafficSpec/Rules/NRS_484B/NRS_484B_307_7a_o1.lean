/-
  NRS_484B_307_7a_o1 — NRS-484B-307-7a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (trigger): 7. Where the signal is a flashing yellow turn arrow, displayed alone or in combination with another signal:
    d2 (subject): (a) Vehicular traffic
    d3 (condition): facing the signal
    d4 (standard): is permitted to cautiously
    d5 (obligation): enter the intersection only to make the movement indicated by the arrow signal,
    d6 (exception): or other such movement as is permitted by other signal indications displayed at the same time.
    d7 (sibling): Such vehicular traffic must yield the right-of-way to pedestrians lawfully within the intersection or an adjacent crosswalk and yield the right-of-way to other traffic lawfully within the intersection.

  Elements (span → atoms, derived):
    d1: atoms ['dev.traffic_signal'], derived []
    d2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    d3: atoms ['dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    d5: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region', 'drv.position.leaves_region', 'drv.motion.heading_change_since_entry']
    d6: atoms ['dev.traffic_signal', 'dev.governs'], derived []

  How each span is written:
    d2: the subject's class is both aggregates, `ru_aggregate s "DEF-NRS-484A-285::traffic"` and
        `ru_aggregate s "DEF-NRS-484A-320::vehicle"` ('vehicular' traffic).
    d1/d3 (`facing`): at one observation, s occupies a travel region c (`rel_occupies`, the
        quantifier over kind `travel_region`) whose entrance end is the intersection x
        (`st_lane_enters c x`), and some traffic-signal head h (`existsDevice traffic_signal`)
        governs c (`dev_governs h c`) and shows flashing_yellow_arrow(dir) for dir among left,
        right and u_turn, whatever else it shows (`dev_traffic_signal_shows`, one literal per dir).
        The carrier is a region other than x (`not (same c x)`): the relation `st_lane_enters c x`
        already excludes it (a carrier is no intersection it enters), but Core reads the relation
        on an intersection, which has no lane record, as unknown rather than false, and the
        intersection itself is a travel region the subject occupies at the entry; the guard keeps
        that unknown from standing where the record's relation is false. It adds no exclusion
        the relation does not state.
    The entry: `atEntry φ` = `since (not enters) (enters ∧ φ)` with `drv_position_enters_region s x`:
        φ held at the latest observation at which s entered x, with no entry since.
    Applicability: some intersection x (kind `intersection`) that s leaves now
        (`drv_position_leaves_region s x`) and at whose latest entry some carrier c was `facing`.
    Obligation: for every intersection x s leaves now, at its latest entry, every carrier c that
        was `facing` there (the st.lane_enters contract: a duty owed through each carrier entering
        the same intersection) satisfies (ii) and (i):
      (ii) d4 'cautiously' (operationalization): no other road user u of the scene
        (`forallUser u`, `not (same u s)`) approached s within p.conflict_horizon
        (`prim_closest_approach_within s u`) to a closest-approach centre distance below
        p.conflict_clearance (`prim_closest_approach_distance s u`), at the entry observation.
      (i) d5 with d6 (meets_duty, beside the duty): a head governing c shows circular_green (any
        movement), or, for some dir among left, right, straight, u_turn, a head governing c shows
        flashing_yellow_arrow(dir) (d5: the arrow's movement) or green_arrow(dir) (d6: another
        indication displayed at the same time), and the movement made is that dir. The movement is
        read where s leaves x after that entry: `until (not leaves) (leaves ∧ M(dir))` from the
        entry observation, the first leave after the entry being the one judged (no entry lies
        between them). M(dir) compares `drv_motion_heading_change_since_entry s x` (step
        p.heading_since_step_carla_scene_graph) with the record's bounds: left ≥ p.turn_heading_min,
        right ≤ −p.turn_heading_min, straight strictly between −p.turn_heading_min and
        p.turn_heading_min, u_turn ≥ p.u_turn_heading_min. Per dir the duty's limb (the arrow's
        own flashing yellow arrow) and the exception's limb (a green arrow, or a flashing yellow
        arrow of another dir, on any head governing c) are joined in one disjunction over the
        head's indications of that dir; circular_green is the exception's limb for every movement.
        circular_red and red_arrow permit nothing and appear nowhere.
    d7 is a sibling, not this rule.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_7a_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables: the intersection, the carrier, the signal head, another road user. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vH : Arg := .var "h"
def vU : Arg := .var "u"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Head `h` displays indication `i` (among whatever else it displays). -/
def shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [vH, .lit i] []

/-- Some traffic-signal head governing carrier `c` satisfies `φ`. -/
def someHeadOnC (φ : Formula) : Formula :=
  .existsDevice (.lit "traffic_signal") "h" (.and (.atom "dev_governs" [vH, vC] []) φ)

/-- d1: a flashing yellow turn arrow (left, right or u_turn), alone or with other states. -/
def turnArrow : Formula :=
  .or (shows "flashing_yellow_arrow(left)")
    (.or (shows "flashing_yellow_arrow(right)") (shows "flashing_yellow_arrow(u_turn)"))

/-- d1/d3: `s` occupies carrier `c`, whose entrance end is intersection `x`, and a head governing
    `c` displays a flashing yellow turn arrow. -/
def facing : Formula :=
  .and (.not (.same vC vX))
    (.and (.atom "rel_occupies" [vS, vC] [])
      (.and (.atom "st_lane_enters" [vC, vX] []) (someHeadOnC turnArrow)))

/-- `s` enters `x` here. -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []
/-- `s` leaves `x` here. -/
def leavesX : Formula := .derived "drv_position_leaves_region" [vS, vX] []

/-- `φ` held at the latest observation at which `s` entered `x`. -/
def atEntry (φ : Formula) : Formula := .since (.not entersX) (.and entersX φ)

/-- Applicability: d1 (trigger): 7. Where the signal is a flashing yellow turn arrow, displayed alone or in combination with another signal:; d3 (condition): facing the signal -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and leavesX (atEntry (.existsRegion (.lit "travel_region") "c" facing)))

/-- The signed heading change of `s` since it last entered `x`. -/
def headingChange : Term :=
  .quantity "drv_motion_heading_change_since_entry" [vS, vX] [pHeadingSinceStepCarlaSceneGraph]

/-- The movement of direction `dir`, by the heading change since the entry. -/
def movementIs (dir : String) : Formula :=
  match dir with
  | "left" => .cmp headingChange .ge pTurnHeadingMin
  | "right" => .cmp headingChange .le (.neg pTurnHeadingMin)
  | "straight" =>
    .and (.cmp headingChange .gt (.neg pTurnHeadingMin)) (.cmp headingChange .lt pTurnHeadingMin)
  | _ => .cmp headingChange .ge pUTurnHeadingMin

/-- Read from the entry: the movement made, where `s` next leaves `x`, is that of `dir`. -/
def madeOnLeaving (dir : String) : Formula :=
  .until (.not leavesX) (.and leavesX (movementIs dir))

/-- d5 and d6 for one direction: a head governing `c` displays the flashing yellow arrow (d5) or a
    green arrow (d6) of `dir`, and the movement made is that of `dir`. -/
def dirPermitted (dir : String) : Formula :=
  .and (someHeadOnC (.or (shows s!"flashing_yellow_arrow({dir})") (shows s!"green_arrow({dir})")))
    (madeOnLeaving dir)

/-- d5 beside d6: the movement made is one the indications on `c` permit. -/
def movementPermitted : Formula :=
  .or (someHeadOnC (shows "circular_green"))
    (.or (dirPermitted "left")
      (.or (dirPermitted "right") (.or (dirPermitted "straight") (dirPermitted "u_turn"))))

/-- d4 'cautiously': no other road user on a closest approach to `s` within the horizon to below
    the clearance. -/
def noConflict : Formula :=
  .forallUser "u"
    (.implies (.not (.same vU vS))
      (.not (.and (.derived "prim_closest_approach_within" [vS, vU] [pConflictHorizon])
        (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pConflictHorizon]) .lt
          pConflictClearance))))

/-- Obligation: d4 (standard): is permitted to cautiously; d5 (obligation): enter the intersection only to make the movement indicated by the arrow signal,; d6 (exception, meets_duty: beside the duty): or other such movement as is permitted by other signal indications displayed at the same time. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies leavesX
      (atEntry (.forallRegion (.lit "travel_region") "c"
        (.implies facing (.and noConflict movementPermitted)))))

def rule : Rule :=
  { id := "NRS_484B_307_7a_o1"
    laws := ["NRS-484B-307-7a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "cautiously"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance"]
          convention := "traffic-conflict technique: an entry into the intersection at an observation at which another road user is on a closest approach to the subject within the time-to-collision horizon to below the near-contact clearance is no cautious entry"
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_7a_o1
