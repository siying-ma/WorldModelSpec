/-
  NRS_484B_307_6a — NRS-484B-307-6a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    h1 (trigger): Where the signal is a steady yellow signal alone:
    h2 (subject): Vehicular traffic facing the signal
    h3 (definitional): is thereby warned that the related green movement is being terminated or that a steady red indication will be exhibited immediately thereafter,
    h4 (subject): and such vehicular traffic
    h5 (obligation): must not enter the intersection
    h6 (condition): when the red signal is exhibited.

  Elements (span → atoms, derived):
    h1: atoms ['dev.traffic_signal'], derived []
    h2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.pedestrian', 'ru.pedestrian_with_white_cane_or_guide_animal', 'ru.child', 'dev.governs', 'dev.traffic_signal', 'rel.occupies', 'st.lane_enters', 'st.lane', 'st.roadway', 'st.intersection'], derived []
    h4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    h5: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters'], derived ['drv.position.enters_region']
    h6: atoms ['dev.traffic_signal'], derived []

  How each span is written:
    h2/h4 (subject): the binder's class is the admitted aggregate `ru_aggregate ego
      "DEF-NRS-484A-285::traffic"`; "Vehicular" is the applicability's conjunct that the subject
      carries none of ru_pedestrian, ru_pedestrian_with_white_cane_or_guide_animal, ru_child.
      "facing the signal": a carrier `c` (a region of kind lane, or of kind roadway, each its own
      quantifier with the same body) that enters an intersection `i` (`st_lane_enters c i`), and a
      head `s` of kind traffic_signal governing `c` (`dev_governs s c`); the subject approaches
      through `c` by occupying it (`rel_occupies ego c`).
    h1 (trigger): "a steady yellow signal alone" is `s` showing circular_yellow and none of the
      other spellings of the state enumeration (one disjunction over the one atom's values,
      flashing_yellow and the arrows included). It must have been displayed at the observation or
      at an earlier one of the subject's current run of occupancy of `c`:
      `since (occupies c) (occupies c ∧ yellowAlone)` — the search into the past ends where the
      subject last began to occupy `c`, as the record bounds it.
      The entry from `c` at the observation after the subject last occupied it is
      `since (enters_region ego i) seen`: since(φ, ψ) here is ψ now or φ now and since(φ, ψ) at the
      observation before, and an entry cannot hold at two consecutive observations, so this is
      `seen` now, or an entry into `i` now with `seen` at the observation before — the record's
      "or enters I at the observation from a carrier c it occupied at the observation before".
    h5/h6 (obligation): for every carrier, intersection and head the applicability's whole
      selection picks (written again in the obligation), the subject does not
      `drv_position_enters_region ego i` at an observation at which `s` shows circular_red and
      `since (shows circular_red) yellowAlone` holds: red at every observation since the latest one
      at which the yellow alone was displayed. A carrier quantified over every selected carrier,
      so the duty is violated through any of them.
    h3 (definitional): residue, the node's.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_6a

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The carrier, the intersection and the signal head the selection binds. -/
def vC : Arg := .var "c"
def vI : Arg := .var "i"
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-- The subject's footprint overlaps region `r`. -/
def occ (r : Arg) : Formula := .atom "rel_occupies" [vEgo, r] []

/-- Head `s` displays the state spelled `k`. -/
def shows (k : String) : Formula := .atom "dev_traffic_signal_shows" [vS, .lit k] []

/-- Every state of the head's enumeration but circular_yellow. -/
def otherStates : List String :=
  [ "circular_green", "circular_red", "flashing_red", "flashing_yellow", "dark", "unknown"
  , "green_arrow(left)", "green_arrow(right)", "green_arrow(straight)", "green_arrow(u_turn)"
  , "yellow_arrow(left)", "yellow_arrow(right)", "yellow_arrow(straight)", "yellow_arrow(u_turn)"
  , "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)"
  , "flashing_yellow_arrow(left)", "flashing_yellow_arrow(right)", "flashing_yellow_arrow(straight)"
  , "flashing_yellow_arrow(u_turn)" ]

/-- A disjunction of a non-empty list. -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- h1: the head displays a steady circular yellow alone. -/
def yellowAlone : Formula :=
  .and (shows "circular_yellow") (.not (anyOf (otherStates.map shows)))

/-- h6: the head displays the steady circular red. -/
def redShown : Formula := shows "circular_red"

/-- h5: the subject enters intersection `i` at the observation. -/
def entersI : Formula := .derived "drv_position_enters_region" [vEgo, vI] []

/-- h1/h2: the yellow alone displayed at this or an earlier observation of the subject's current
    run of occupancy of carrier `c` (the subject occupies `c` now). -/
def seenYellow : Formula := .since (occ vC) (.and (occ vC) yellowAlone)

/-- h2: approaching through `c` with the yellow seen, or entering `i` now from `c` approached so at
    the observation before. -/
def approach : Formula := .since entersI seenYellow

/-- h2: the whole selection of carrier `c`, intersection `i` and head `s`. -/
def selection : Formula :=
  .and (.atom "st_lane_enters" [vC, vI] [])
    (.and (.atom "dev_governs" [vS, vC] []) approach)

/-- h5/h6: an entry into `i` while `s` displays the red that has followed the yellow alone. -/
def enterOnRed : Formula :=
  .and entersI (.and redShown (.since redShown yellowAlone))

/-- h2: "Vehicular" — the subject carries none of the pedestrian classes. -/
def vehicular : Formula :=
  .not (.or (.atom "ru_pedestrian" [vEgo] [])
    (.or (.atom "ru_pedestrian_with_white_cane_or_guide_animal" [vEgo] [])
      (.atom "ru_child" [vEgo] [])))

def someSelection (kind : String) : Formula :=
  .existsRegion (.lit kind) "c"
    (.existsRegion (.lit "intersection") "i"
      (.existsDevice (.lit "traffic_signal") "s" selection))

def everySelection (kind : String) : Formula :=
  .forallRegion (.lit kind) "c"
    (.forallRegion (.lit "intersection") "i"
      (.forallDevice (.lit "traffic_signal") "s" (.implies selection (.not enterOnRed))))

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-285::traffic -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-285::traffic"] []

/-- Applicability: h1 (trigger): Where the signal is a steady yellow signal alone:; h6 (condition): when the red signal is exhibited. -/
def applicability : Formula :=
  .and vehicular (.or (someSelection "lane") (someSelection "roadway"))

/-- Obligation: h5 (obligation): must not enter the intersection -/
def obligation : Formula :=
  .and (everySelection "lane") (everySelection "roadway")

def rule : Rule :=
  { id := "NRS_484B_307_6a"
    laws := ["NRS-484B-307-6a"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The warning states what the yellow indication means to the traffic facing it; it requires no conduct of its own beyond the prohibition the same sentence states (h5)."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_6a
