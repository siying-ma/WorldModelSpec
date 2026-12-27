/-
  NRS_484B_307_9a_o1 — NRS-484B-307-9a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    i1 (trigger): 9. Where the signal is a steady red with a green turn arrow
    i2 (reference): (a) Except as otherwise provided in paragraph (b) [NRS-484B-307-9b]
    i3 (subject): vehicular traffic
    i4 (condition): facing the signal
    i5 (trigger): may enter the intersection
    i6 (obligation): only to make the movement indicated by the green turn arrow
    i7 (sibling): but must yield the right-of-way to pedestrians lawfully within an adjacent crosswalk and to other traffic lawfully using the intersection
    i8 (definitional): Drivers turning in the direction of the arrow are thereby advised that so long as the turn arrow is illuminated, oncoming or opposing traffic simultaneously faces a steady red signal

  Elements (span → atoms, derived):
    i1: atoms ['dev.traffic_signal'], derived []
    i3: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    i4: atoms ['dev.governs', 'rel.occupies', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    i5: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    i6: atoms ['dev.traffic_signal', 'rel.occupies', 'st.intersection'], derived ['drv.motion.heading_change_since_entry', 'drv.position.leaves_region']

  Compositions (span → node, as, map):
    i2: NRS_484B_307_9b as exception map {'s': 's'}

  How each is written.
    i3: `ru_aggregate s traffic` and `ru_aggregate s vehicle` (vehicular traffic: both).
    i1: a traffic signal head h (`existsDevice traffic_signal`) displaying `circular_red` and
        `green_arrow(d)` for some d of left, right, straight, u_turn (`dev_traffic_signal_shows`):
        the one head displays both, as `dev.traffic_signal` admits several states at once.
    i4: facing the signal is h governing (`dev_governs h c`) a carrier c (`existsRegion
        travel_region c`) that s occupies (`rel_occupies s c`) and that enters x
        (`st_lane_enters c x`), with the guard of the `st.lane_enters` contract: c is a lane
        (`existsRegion lane l`, `same l c`), or no lane s occupies enters x.
    i5: s enters the intersection x (`existsRegion intersection x`, `drv_position_enters_region`)
        while it occupies such a carrier: that is the entry observation.
    Applicability, at the observation s leaves x (`drv_position_leaves_region`): `since` with the
        stay formula (s does not enter x again and occupies x, or leaves it here) back to an entry
        under the display above; so x was occupied from that entry to the observation before.
        Not where `ruleCase NRS_484B_307_9b proceed_after_two_cycles` holds (i2, exception).
    i6: the obligation selects x again (the whole selection of the applicability) and requires,
        for some d, that the head displayed red with green_arrow(d) at that entry and that the
        heading change since the entry (`drv_motion_heading_change_since_entry`, step
        `p.heading_since_step_carla_scene_graph`), read at the observation before s leaves x
        (`since (leaves s x) (occupies s x ∧ …)`, which at a leaving observation is exactly the
        previous one), is d's movement: left [turn_min, u_turn_min), right (−u_turn_min,
        −turn_min], u_turn |·| ≥ u_turn_min, straight |·| < turn_min.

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

/-- The arrow directions a green turn arrow may indicate. -/
def directions : List String := ["left", "right", "straight", "u_turn"]

def orAll : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (orAll rest)

/-- s's footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []
/-- s enters region `x` here. -/
def enters (x : String) : Formula := .derived "drv_position_enters_region" [vS, .var x] []
/-- s leaves region `x` here. -/
def leaves (x : String) : Formula := .derived "drv_position_leaves_region" [vS, .var x] []

/-- Head `h` displays circular_red together with green_arrow(d) for some d of `ds`. -/
def redWithArrow (h : String) (ds : List String) : Formula :=
  .and (.atom "dev_traffic_signal_shows" [.var h, .lit "circular_red"] [])
       (orAll (ds.map fun d => .atom "dev_traffic_signal_shows" [.var h, .lit s!"green_arrow({d})"] []))

/-- Carrier `c` is governed by a traffic signal head displaying red with an arrow of `ds`. -/
def governedUnder (c : String) (ds : List String) : Formula :=
  .existsDevice (.lit "traffic_signal") "h"
    (.and (.atom "dev_governs" [.var "h", .var c] []) (redWithArrow "h" ds))

/-- `c` is an approach carrier of s into `x`: it enters `x`, and it is a lane, or no lane s
    occupies enters `x` (the guard of `st.lane_enters`). -/
def carrierInto (c x : String) : Formula :=
  .and (.atom "st_lane_enters" [.var c, .var x] [])
       (.or (.existsRegion (.lit "lane") "l" (.same (.var "l") (.var c)))
            (.not (.existsRegion (.lit "lane") "l"
              (.and (occ "l") (.atom "st_lane_enters" [.var "l", .var x] [])))))

/-- s occupies a carrier entering `x` governed by a head displaying red with an arrow of `ds`. -/
def approachUnder (x : String) (ds : List String) : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occ "c") (.and (carrierInto "c" x) (governedUnder "c" ds)))

/-- Between the entry and here: s does not enter `x` again, and occupies it or leaves it here. -/
def stay (x : String) : Formula := .and (.not (enters x)) (.or (occ x) (leaves x))

/-- s entered `x`, under the display of an arrow of `ds`, and stayed in it since. -/
def enteredUnder (x : String) (ds : List String) : Formula :=
  .since (stay x) (.and (enters x) (approachUnder x ds))

/-- The selection of the intersection: s leaves `x` here, having entered it under the display. -/
def selection (x : String) : Formula := .and (leaves x) (enteredUnder x directions)

/-- The heading change of s since it entered `x`. -/
def headingSinceEntry (x : String) : Term :=
  .quantity "drv_motion_heading_change_since_entry" [vS, .var x] [pHeadingSinceStepCarlaSceneGraph]

/-- The movement green_arrow(d) indicates, on the heading change `hd`. -/
def movement (d : String) (hd : Term) : Formula :=
  match d with
  | "left" => .and (.cmp hd .ge pTurnHeadingMin) (.cmp hd .lt pUTurnHeadingMin)
  | "right" => .and (.cmp hd .le (.neg pTurnHeadingMin)) (.cmp hd .gt (.neg pUTurnHeadingMin))
  | "u_turn" => .cmp (.abs hd) .ge pUTurnHeadingMin
  | _ => .cmp (.abs hd) .lt pTurnHeadingMin

/-- Read at the observation before s leaves `x` (where s leaves `x` here). -/
def beforeLeaving (x : String) (φ : Formula) : Formula := .since (leaves x) (.and (occ x) φ)

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: i1 (trigger): 9. Where the signal is a steady red with a green turn arrow; i4 (condition): facing the signal; i5 (trigger): may enter the intersection -/
def applicability : Formula :=
  .and (.existsRegion (.lit "intersection") "x" (selection "x"))
       (.not (.ruleCase "NRS_484B_307_9b" "proceed_after_two_cycles" [("s", "s")]))

/-- Obligation: i6 (obligation): only to make the movement indicated by the green turn arrow -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies (selection "x")
      (orAll (directions.map fun d =>
        .and (enteredUnder "x" [d]) (beforeLeaving "x" (movement d (headingSinceEntry "x"))))))

def rule : Rule :=
  { id := "NRS_484B_307_9a_o1"
    laws := ["NRS-484B-307-9a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["An advisory to drivers about what oncoming or opposing traffic faces; it imposes no duty and the rule captures nothing of it."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_9a_o1
