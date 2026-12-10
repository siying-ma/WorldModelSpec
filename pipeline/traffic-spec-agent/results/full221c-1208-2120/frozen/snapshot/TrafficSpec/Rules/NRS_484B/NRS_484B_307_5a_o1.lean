/-
  NRS_484B_307_5a_o1 — NRS-484B-307-5a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): 5. Where the signal is a green straight-through arrow alone:
    s1 (subject): (a) Vehicular traffic
    c1 (condition): facing the signal
    p1 (permission): may proceed straight through,
    o1 (obligation): but must not turn right or left.
    x1 (sibling): Such vehicular traffic must yield the right-of-way to other vehicles and to pedestrians lawfully within the intersection or an adjacent crosswalk at the time the signal is exhibited.

  Elements (span → atoms, derived):
    t1: atoms ['dev.traffic_signal'], derived []
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c1: atoms ['dev.governs', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']
    p1: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    o1: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.heading_change_since_entry', 'drv.position.leaves_region']

  How each span is written:
    s1: "vehicular traffic" is traffic that is a vehicle: both admitted aggregates, conjoined
        (`ru_aggregate` with each id).
    t1: a head `h` quantified over the kind `traffic_signal`, showing `green_arrow(straight)` and
        none of the other spellings of the signal-indication enumeration ("alone": no other state).
    c1: at an entry into `x` the footprint of `s` overlaps (`rel_occupies`) a travel region `c`
        (quantifier kind `travel_region`) that is not an intersection (`st_intersection` negated), that
        enters `x` (`st_lane_enters c x`) and is governed by `h` (`dev_governs h c`), `h` showing the
        arrow alone. "At its latest entry" is `since (¬ enters) (enters ∧ …)`: the entry is the last one
        before the judged observation. "Or the observation before it" is `C ∨ rises (¬ C)` at the
        entry: C holds there, or C fails there and held at the observation before.
    p1/o1: judged at the observation at which `s` leaves `x` (`drv_position_leaves_region`); the
        obligation repeats the whole selection of `x`, `c` and `h` for every intersection `x`
        (`forallRegion … implies`) and requires the magnitude of the heading change since that entry
        (`drv_motion_heading_change_since_entry s x`, step the reviewed sampling parameter) to be
        below `p.turn_heading_min`.
    x1: a sibling, not carried here.

  No choice beyond the record's own reading was needed; `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_5a_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vH : Arg := .var "h"

/-- Every state of a signal head other than the green straight-through arrow. -/
def otherStates : List String :=
  [ "circular_green", "circular_yellow", "circular_red", "flashing_red", "flashing_yellow", "dark", "unknown"
  , "green_arrow(left)", "green_arrow(right)", "green_arrow(u_turn)"
  , "yellow_arrow(left)", "yellow_arrow(right)", "yellow_arrow(straight)", "yellow_arrow(u_turn)"
  , "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)"
  , "flashing_yellow_arrow(left)", "flashing_yellow_arrow(right)", "flashing_yellow_arrow(straight)"
  , "flashing_yellow_arrow(u_turn)" ]

/-- t1: head `h` displays a green straight-through arrow and no other state. -/
def greenStraightAlone : Formula :=
  otherStates.foldl
    (fun acc st => .and acc (.not (.atom "dev_traffic_signal_shows" [vH, .lit st] [])))
    (.atom "dev_traffic_signal_shows" [vH, .lit "green_arrow(straight)"] [])

/-- c1 at one observation: `s`'s footprint overlaps a travel region `c`, no intersection, that enters
    `x` and is governed by a traffic signal head showing the green straight-through arrow alone. -/
def facing : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, vC] [])
      (.and (.not (.atom "st_intersection" [vC] []))
        (.and (.atom "st_lane_enters" [vC, vX] [])
          (.existsDevice (.lit "traffic_signal") "h"
            (.and (.atom "dev_governs" [vH, vC] []) greenStraightAlone)))))

def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []

/-- At the latest entry of `s` into `x` (or the observation before it), `s` faced the signal. -/
def facedAtLatestEntry : Formula :=
  .since (.not entersX) (.and entersX (.or facing (.rises (.not facing))))

/-- The selection of `x`: `s` leaves it here, having entered it facing the arrow alone. -/
def selection : Formula :=
  .and (.derived "drv_position_leaves_region" [vS, vX] []) facedAtLatestEntry

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
    (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: t1 (trigger): 5. Where the signal is a green straight-through arrow alone:; c1 (condition): facing the signal -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" selection

/-- The magnitude of `s`'s heading change since its latest entry into `x`. -/
def headingChange : Term :=
  .abs (.quantity "drv_motion_heading_change_since_entry" [vS, vX] [pHeadingSinceStepCarlaSceneGraph])

/-- Obligation: o1 (obligation): but must not turn right or left. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies selection (.cmp headingChange .lt pTurnHeadingMin))

def rule : Rule :=
  { id := "NRS_484B_307_5a_o1"
    laws := ["NRS-484B-307-5a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_5a_o1
