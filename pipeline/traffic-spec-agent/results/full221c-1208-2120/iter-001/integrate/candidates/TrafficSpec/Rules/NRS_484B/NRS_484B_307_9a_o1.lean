/-
  NRS_484B_307_9a_o1 — NRS-484B-307-9a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): 9. Where the signal is a steady red with a green turn arrow:
    r1 (reference): (a) Except as otherwise provided in paragraph (b) [NRS-484B-307-9b],
    s1 (subject): vehicular traffic
    c1 (condition): facing the signal
    o1 (obligation): may enter the intersection only to make the movement indicated by the green turn arrow,
    x1 (sibling): but must yield the right-of-way to pedestrians lawfully within an adjacent crosswalk and to other traffic lawfully using the intersection.
    d1 (definitional): Drivers turning in the direction of the arrow are thereby advised that so long as the turn arrow is illuminated, oncoming or opposing traffic simultaneously faces a steady red signal.

  Elements (span → atoms, derived):
    t1: atoms ['dev.traffic_signal'], derived []
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c1: atoms ['dev.governs', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']
    o1: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.heading_change_since_entry', 'drv.position.leaves_region', 'drv.position.enters_region']

  Compositions (span → node, as, map):
    r1: NRS_484B_307_9b as exception map {'s': 's'}

  How each span is written.
    s1: `ru_aggregate s "DEF-NRS-484A-285::traffic"` or `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    t1 + c1: an intersection x (quantifier kind `intersection`) that s leaves here
      (`drv_position_leaves_region s x`); at its latest entry into x — `since (¬ enters s x)
      (enters s x ∧ …)`, the strict past `since` pinning the latest entry — a travel region c
      (quantifier kind `travel_region`) entering x (`st_lane_enters c x`) whose footprint s overlapped
      at that entry or at the observation before it, governed (`dev_governs h c`) by a traffic signal
      head h (quantifier kind `traffic_signal`) that displayed there `circular_red` together with
      `green_arrow(left|right|u_turn)`. "At the entry or the observation before it" is written
      `rel_occupies s c ∨ drv_position_leaves_region s c`: where s does not overlap c at the entry,
      its leaving c there (the rise of the absence of that overlap) is exactly its overlap at the
      observation before.
      "Other than an intersection" needs no conjunct of its own: a region entering x
      (`st_lane_enters`) is a carrier, never an intersection.
    r1: `¬ ruleCase NRS_484B_307_9b proceed_on_unchanging_red_arrow {s ↦ s}`, read at that entry
      observation (inside the `since`'s entry conjunct), as the applicability states.
    o1: the obligation rebinds x, c and h with the whole selection of the applicability (every
      relation above, the arrow display as a disjunction of the three directions); for each, the
      direction d is read at the same latest entry (`since (¬ enters s x) (enters s x ∧ shows h
      green_arrow(d))`), and the heading change since that entry
      (`drv_motion_heading_change_since_entry s x`, step `p.heading_since_step_carla_scene_graph`) is
      at least `p.turn_heading_min` for left, at most minus `p.turn_heading_min` for right, at least
      `p.u_turn_heading_min` for u_turn. Writing the direction apart from the selection states the same
      condition as repeating the selection per direction (both `since`s are anchored at the same,
      latest, entry).
    x1, d1: not carried here (x1 is the sibling node; d1 is the record's residue).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_9a_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vH : Arg := .var "h"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
      (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- s enters x here (an event). -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []

/-- s leaves x here (an event). -/
def leavesX : Formula := .derived "drv_position_leaves_region" [vS, vX] []

/-- At the latest entry of s into x: φ held there. -/
def atLatestEntry (φ : Formula) : Formula := .since (.not entersX) (.and entersX φ)

/-- s's footprint overlaps c at this observation or at the observation before it: it overlaps c
    here, or it leaves c here (it overlapped c at the observation before and does not here). -/
def occupiedNowOrBefore : Formula :=
  .or (.atom "rel_occupies" [vS, vC] [])
      (.derived "drv_position_leaves_region" [vS, vC] [])

def shows (ind : String) : Formula := .atom "dev_traffic_signal_shows" [vH, .lit ind] []

/-- Head h displays circular red together with a green turn arrow. -/
def redWithGreenArrow : Formula :=
  .and (shows "circular_red")
    (.or (shows "green_arrow(left)") (.or (shows "green_arrow(right)") (shows "green_arrow(u_turn)")))

/-- At the entry: c, entering x, overlapped by s there or the observation before, governed by h
    displaying circular red with a green turn arrow. -/
def facingAtEntry : Formula :=
  .and occupiedNowOrBefore
    (.and (.atom "st_lane_enters" [vC, vX] [])
      (.and (.atom "dev_governs" [vH, vC] []) redWithGreenArrow))

/-- The case of 9(b) that excepts this duty. -/
def exception9b : Formula :=
  .ruleCase "NRS_484B_307_9b" "proceed_on_unchanging_red_arrow" [("s", "s")]

/-- Applicability: t1 (trigger): 9. Where the signal is a steady red with a green turn arrow:; c1 (condition): facing the signal -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and leavesX
      (atLatestEntry
        (.and
          (.existsRegion (.lit "travel_region") "c"
            (.existsDevice (.lit "traffic_signal") "h" facingAtEntry))
          (.not exception9b))))

/-- The heading change of s since its latest entry into x. -/
def headingSinceEntry : Term :=
  .quantity "drv_motion_heading_change_since_entry" [vS, vX] [pHeadingSinceStepCarlaSceneGraph]

/-- The applicability's selection of x, c and h, rebound. -/
def selection : Formula := .and leavesX (atLatestEntry facingAtEntry)

/-- The arrow of direction `d` displayed by h at the latest entry into x. -/
def arrowAtEntry (d : String) : Formula := atLatestEntry (shows s!"green_arrow({d})")

/-- Obligation: o1 (obligation): may enter the intersection only to make the movement indicated by the green turn arrow, -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.forallDevice (.lit "traffic_signal") "h"
        (.implies selection
          (.and (.implies (arrowAtEntry "left") (.cmp headingSinceEntry .ge pTurnHeadingMin))
            (.and (.implies (arrowAtEntry "right") (.cmp headingSinceEntry .le (.neg pTurnHeadingMin)))
              (.implies (arrowAtEntry "u_turn") (.cmp headingSinceEntry .ge pUTurnHeadingMin)))))))

def rule : Rule :=
  { id := "NRS_484B_307_9a_o1"
    laws := ["NRS-484B-307-9a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The sentence advises drivers of what opposing traffic faces; it permits, requires and forbids nothing and states no condition of the duty."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_9a_o1
