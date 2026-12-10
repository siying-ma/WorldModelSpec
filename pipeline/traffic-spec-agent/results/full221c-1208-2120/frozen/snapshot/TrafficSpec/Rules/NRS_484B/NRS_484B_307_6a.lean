/-
  NRS_484B_307_6a — NRS-484B-307-6a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (trigger): 6. Where the signal is a steady yellow signal alone:
    c2 (subject): (a) Vehicular traffic
    c3 (condition): facing the signal
    c4 (condition): is thereby warned that the related green movement is being terminated or that a steady red indication will be exhibited immediately thereafter,
    c5 (subject): and such vehicular traffic
    c6 (obligation): must not enter the intersection
    c7 (condition): when the red signal is exhibited.

  Elements (span → atoms, derived):
    c1: atoms ['dev.traffic_signal'], derived []
    c2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c3: atoms ['dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived ['drv.position.leaves_region']
    c4: atoms ['dev.traffic_signal'], derived []
    c5: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c6: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    c7: atoms ['dev.traffic_signal', 'dev.governs'], derived []

  How each span is written:
    c2, c5: the class of `s` is membership of both admitted aggregates (`ru_aggregate` with the
      aggregate id), conjoined: vehicular traffic.
    c1: "a steady yellow signal alone" is `yellowAlone h`: the head shows `circular_yellow` and
      none of the other states of `dev.traffic_signal`'s enumeration (every other spelling,
      negated, the arrows in each of their four directions).
    c3: a carrier `c` (`existsRegion travel_region`) whose entrance end is the intersection `x`
      (`existsRegion intersection`, `st_lane_enters c x`), governed by the head `h`
      (`existsDevice traffic_signal`, `dev_governs h c`); the subject overlaps `c` here or leaves
      it here (`drv_position_leaves_region s c`); and the subject overlapped `c` at an observation
      of the yellow-alone run that the current red followed, at which `h` showed yellow alone.
    c4, c7: `h` shows `circular_red` here, and `since red (since yellowAlone (yellowAlone ∧ s on c))`:
      there is an earlier observation j at which yellow alone was shown (hence no red), red at
      every observation after j up to here — j is the observation before the onset of the
      current red — and within the run of yellow alone ending at j the subject overlapped `c`
      while yellow alone was shown.
    c6: in the obligation, for every c, x, h meeting the whole selection again (rule 3c), the
      subject does not enter x here: `not (drv_position_enters_region s x)`.
  No choice beyond the record's words was taken; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_6a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

def vC : Arg := .var "c"
def vX : Arg := .var "x"
def vH : Arg := .var "h"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- The head `h` shows the indication spelled `i` (dev.traffic_signal, state). -/
def shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [vH, .lit i] []

/-- Every state of dev.traffic_signal other than circular_yellow. -/
def otherStates : List String :=
  [ "circular_green", "circular_red", "flashing_red", "flashing_yellow", "dark", "unknown" ] ++
  (["green_arrow", "yellow_arrow", "red_arrow", "flashing_yellow_arrow"].flatMap fun k =>
    ["left", "right", "straight", "u_turn"].map fun d => k ++ "(" ++ d ++ ")")

/-- c1: a steady yellow signal alone — circular_yellow and no other state. -/
def yellowAlone : Formula :=
  otherStates.foldl (fun acc i => .and acc (.not (shows i))) (shows "circular_yellow")

/-- c7: the red signal exhibited. -/
def red : Formula := shows "circular_red"

/-- The subject's footprint overlaps carrier `c`. -/
def onC : Formula := .atom "rel_occupies" [vS, vC] []

/-- The whole selection of carrier `c`, intersection `x` and head `h` (c3, c4, c7). -/
def selection : Formula :=
  .and (.atom "st_lane_enters" [vC, vX] [])
    (.and (.atom "dev_governs" [vH, vC] [])
      (.and (.or onC (.derived "drv_position_leaves_region" [vS, vC] []))
        (.and red
          (.since red (.since yellowAlone (.and yellowAlone onC))))))

/-- Applicability: c1 (trigger): 6. Where the signal is a steady yellow signal alone:; c3 (condition): facing the signal; c4 (condition): is thereby warned that the related green movement is being terminated or that a steady red indication will be exhibited immediately thereafter,; c7 (condition): when the red signal is exhibited. -/
def applicability : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.existsRegion (.lit "intersection") "x"
      (.existsDevice (.lit "traffic_signal") "h" selection))

/-- Obligation: c6 (obligation): must not enter the intersection -/
def obligation : Formula :=
  .forallRegion (.lit "travel_region") "c"
    (.forallRegion (.lit "intersection") "x"
      (.forallDevice (.lit "traffic_signal") "h"
        (.implies selection (.not (.derived "drv_position_enters_region" [vS, vX] [])))))

def rule : Rule :=
  { id := "NRS_484B_307_6a"
    laws := ["NRS-484B-307-6a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_6a
