/-
  NRS_484B_307_4a_o1 — NRS-484B-307-4a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c0 (condition): 4. Where the signal is a green turn arrow alone:
    s1 (subject): (a) Vehicular traffic
    c1 (condition): facing the signal
    o1 (obligation): may proceed only in the direction indicated by the arrow signal
    c2 (condition): so long as the arrow is illuminated,
    x1 (sibling): but the traffic
    x2 (sibling): must yield
    x3 (sibling): the right-of-way
    x4 (sibling): to pedestrians
    x5 (sibling): lawfully
    x6 (sibling): within the adjacent crosswalk
    x7 (sibling): and to other traffic
    x8 (sibling): lawfully using
    x9 (sibling): the intersection.

  Elements (span → atoms, derived):
    c0: atoms ['dev.traffic_signal'], derived []
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c1: atoms ['dev.governs', 'rel.occupies', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived []
    o1: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.heading_change_since_entry', 'drv.position.enters_region', 'drv.position.leaves_region']
    c2: atoms ['dev.traffic_signal'], derived []

  How each span is written:
    s1: `ru_aggregate` of `s` with both admitted aggregate ids, conjoined (`clsS`).
    c0: a traffic-signal head `g` (device quantifier of kind `traffic_signal`) that shows a
        `green_arrow` of direction left, right or u_turn (`turnArrow`) and none of
        circular_green, circular_yellow, circular_red (`alone`).
    c1: the head governs (`dev_governs`) a carrier `c` (region quantifier of kind `travel_region`)
        whose entrance end is the intersection `x` (`st_lane_enters c x`, `x` quantified over kind
        `intersection`), and `s`'s footprint overlaps `c` (`rel_occupies`) — `facing`.
    c2: c0 and c1 are read at the observation of `s`'s latest entry into `x`
        (`atEntry φ := since (not enters) (and enters φ)`, enters = drv.position.enters_region).
    o1: judged where `s` leaves `x` (drv.position.leaves_region). For every x, c, g selected as
        in the applicability (the whole selection repeated in the obligation's antecedent), the
        heading change since the latest entry (drv.motion.heading_change_since_entry, step the
        reviewed carla_scene_graph step parameter) lies in the band of some green arrow g showed at
        that entry: left ≥ p.turn_heading_min; right ≤ −p.turn_heading_min; u_turn ≥
        p.u_turn_heading_min; straight |·| < p.turn_heading_min.
  Quantifiers are bound at the judged (leaving) observation and the display, governance,
  occupancy and entry topology are read back through `since` at the entry observation.
  No choice beyond the record's: no narrowing of this file's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_4a_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables: the intersection, the approach carrier, the signal head. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vG : Arg := .var "g"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- `s` enters / leaves the intersection `x`. -/
def enters : Formula := .derived "drv_position_enters_region" [vS, vX] []
def leaves : Formula := .derived "drv_position_leaves_region" [vS, vX] []

/-- φ at the observation of `s`'s latest entry into `x` (c2). -/
def atEntry (φ : Formula) : Formula := .since (.not enters) (.and enters φ)

/-- The head `g` displays the indication spelled `i`. -/
def shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [vG, .lit i] []

/-- c0: a green turn arrow … -/
def turnArrow : Formula :=
  .or (shows "green_arrow(left)") (.or (shows "green_arrow(right)") (shows "green_arrow(u_turn)"))

/-- c0: … alone (no circular indication). -/
def alone : Formula :=
  .and turnArrow
    (.not (.or (shows "circular_green") (.or (shows "circular_yellow") (shows "circular_red"))))

/-- c1: `g` governs carrier `c`, which enters `x`, and `s`'s footprint overlaps `c`. -/
def facing : Formula :=
  .and (.atom "dev_governs" [vG, vC] [])
    (.and (.atom "st_lane_enters" [vC, vX] []) (.atom "rel_occupies" [vS, vC] []))

/-- The whole selection of x, c and g: `s` leaves `x` here, and at its latest entry into `x` it
    faced `g` through `c` while `g` showed a green turn arrow alone. -/
def selected : Formula := .and leaves (atEntry (.and facing alone))

/-- Heading change of `s` since its latest entry into `x`. -/
def headingChange : Term :=
  .quantity "drv_motion_heading_change_since_entry" [vS, vX] [pHeadingSinceStepCarlaSceneGraph]

/-- o1: the heading change lies in the band of a direction of some green arrow `g` showed at the entry. -/
def band : Formula :=
  .or (.and (atEntry (shows "green_arrow(left)")) (.cmp headingChange .ge pTurnHeadingMin))
    (.or (.and (atEntry (shows "green_arrow(right)")) (.cmp headingChange .le (.neg pTurnHeadingMin)))
      (.or (.and (atEntry (shows "green_arrow(u_turn)")) (.cmp headingChange .ge pUTurnHeadingMin))
        (.and (atEntry (shows "green_arrow(straight)")) (.cmp (.abs headingChange) .lt pTurnHeadingMin))))

/-- Applicability: c0 (condition): 4. Where the signal is a green turn arrow alone:; c1 (condition): facing the signal; c2 (condition): so long as the arrow is illuminated, -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (.existsDevice (.lit "traffic_signal") "g" selected))

/-- Obligation: o1 (obligation): may proceed only in the direction indicated by the arrow signal -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.forallDevice (.lit "traffic_signal") "g" (.implies selected band)))

def rule : Rule :=
  { id := "NRS_484B_307_4a_o1"
    laws := ["NRS-484B-307-4a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_4a_o1
