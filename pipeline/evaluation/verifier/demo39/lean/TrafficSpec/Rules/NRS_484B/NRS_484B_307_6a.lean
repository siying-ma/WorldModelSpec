/-
  NRS_484B_307_6a — NRS-484B-307-6a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 6. Where
    s2 (trigger): the signal is a steady yellow signal alone
    s3 (boilerplate): (a)
    s4 (subject): Vehicular traffic
    s5 (condition): facing the signal
    s6 (definitional): is thereby warned that the related green movement is being terminated or that a steady red indication will be exhibited immediately thereafter
    s7 (subject): and such vehicular traffic
    s8 (obligation): must not enter the intersection
    s9 (condition): when the red signal is exhibited

  Elements (span → atoms, derived):
    s2: atoms ['dev.traffic_signal'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.pedestrian'], derived []
    s5: atoms ['dev.governs', 'st.lane_enters', 'rel.occupies', 'st.travel_region', 'st.intersection'], derived []
    s7: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.pedestrian'], derived []
    s8: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived []
    s9: atoms ['dev.traffic_signal'], derived []

  How each span is written:
    s4/s7  The class of `ego` is membership of the aggregate DEF-NRS-484A-285::traffic
           (`ru_aggregate`); "vehicular" leaves out its pedestrians: the applicability requires
           `ego` to carry no `ru_pedestrian` class.
    s5     "Facing the signal": a signal head h (`existsDevice "traffic_signal"`) governs a carrier
           c (`existsRegion "travel_region"`, `dev_governs h c`) that enters an intersection x
           (`existsRegion "intersection"`, `st_lane_enters c x`), and the ego is on that approach:
           it occupies c (`rel_occupies ego c`), or at the judged observation it enters x
           (`rises (rel_occupies ego x)`) having left c since the observation before
           (`rises (not (rel_occupies ego c))`).
    s2     "A steady yellow signal alone": h shows circular_yellow and no other state of the
           enumeration (every other spelling, arrows of every direction, flashing states, dark and
           unknown, each negated). It is read "since the ego began occupying c": `since onApproach
           (yellowAlone ∧ rel_occupies ego c)` — the yellow was shown alone at an observation at
           which the ego occupied c, and the ego has been on that approach at every observation
           since. This formula implies the ego is on the approach at the judged observation.
    s9/s8  The obligation re-selects x, c and h with the same relations (rule 3c) — the carrier
           entering x, governed by h, with the yellow seen on the approach — and for each such
           selection forbids an entry into x from c (`rises (rel_occupies ego x)` while the ego
           occupies c or has left it since the observation before) at an observation at which h
           shows circular_red.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_6a

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

def zeroMetres : Term := .lit Q.zero .metre

def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vH : Arg := .var "h"

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-285::traffic -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-285::traffic"] []

/-- s4/s7: "vehicular" traffic — the ego carries no pedestrian class. -/
def notPedestrian : Formula := .not (.atom "ru_pedestrian" [vEgo] [])

/-- The ego's footprint overlaps carrier c. -/
def occC : Formula := .atom "rel_occupies" [vEgo, vC] []

/-- The ego's footprint overlaps intersection x. -/
def occX : Formula := .atom "rel_occupies" [vEgo, vX] []

/-- Head h shows a state. -/
def shows (state : String) : Formula := .atom "dev_traffic_signal_shows" [vH, .lit state] []

/-- Every state of a signal head other than circular_yellow. -/
def otherStates : List String :=
  ["circular_green", "circular_red", "flashing_red", "flashing_yellow", "dark", "unknown"] ++
  (["left", "right", "straight", "u_turn"].flatMap fun d =>
    [s!"green_arrow({d})", s!"yellow_arrow({d})", s!"red_arrow({d})", s!"flashing_yellow_arrow({d})"])

/-- s2: h shows a steady yellow signal alone. -/
def yellowAlone : Formula :=
  otherStates.foldl (fun acc st => .and acc (.not (shows st))) (shows "circular_yellow")

/-- s5: the ego is on the approach c: it occupies c, or here enters x having left c since the
    observation before. -/
def onApproach : Formula :=
  .or occC (.and (.rises occX) (.rises (.not occC)))

/-- s2 with s5: h showed circular_yellow alone at an observation at which the ego occupied c, and
    the ego has been on the approach at every observation since. -/
def yellowSeen : Formula := .since onApproach (.and yellowAlone occC)

/-- The selection of x, c and h: c enters x, h governs c, and the yellow was seen on c. -/
def selection : Formula :=
  .and (.atom "st_lane_enters" [vC, vX] [])
    (.and (.atom "dev_governs" [vH, vC] []) yellowSeen)

/-- s8: the ego enters x from c here: its footprint overlaps x and did not at the observation
    before, while it occupies c or has left c since the observation before. -/
def entryFromC : Formula :=
  .and (.rises occX) (.or occC (.rises (.not occC)))

/-- Applicability: s2 (trigger): the signal is a steady yellow signal alone; s5 (condition): facing the signal; s9 (condition): when the red signal is exhibited -/
def applicability : Formula :=
  .and notPedestrian
    (.existsRegion (.lit "intersection") "x"
      (.existsRegion (.lit "travel_region") "c"
        (.existsDevice (.lit "traffic_signal") "h" selection)))

/-- Obligation: s8 (obligation): must not enter the intersection -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.forallDevice (.lit "traffic_signal") "h"
        (.implies selection (.not (.and entryFromC (shows "circular_red"))))))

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
    residues := ["The warning states what the steady yellow indication means; it requires no conduct and sets no condition of the duty, which is stated in s8 and s9."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_6a
