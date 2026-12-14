/-
  NRS_484B_307_6a — NRS-484B-307-6a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    S1 (boilerplate): 6.
    S2 (condition): Where the signal is a steady yellow signal alone
    S3 (boilerplate): (a)
    S4 (subject): Vehicular traffic
    S5 (condition): facing the signal
    S6 (definitional): is thereby warned that the related green movement is being terminated or that a steady red indication will be exhibited immediately thereafter
    S7 (subject): and such vehicular traffic
    S8 (obligation): must not enter the intersection
    S9 (condition): when the red signal is exhibited

  Elements (span → atoms, derived):
    S2: atoms ['dev.traffic_signal'], derived []
    S4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    S5: atoms ['dev.governs', 'st.lane_enters', 'rel.occupies', 'st.lane', 'st.travel_region'], derived []
    S7: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    S8: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    S9: atoms ['dev.traffic_signal'], derived []

  How each is written:
    S4/S7: `ru_aggregate s "<id>"` for both admitted aggregates, conjoined (membership only).
    S2: `yellowAlone g` — head g (a device of kind `traffic_signal`) shows `circular_yellow` and
        none of the other states of `dev.traffic_signal` (the other ten literal states and the
        sixteen arrow states, one disjunction of the one atom `dev_traffic_signal_shows`).
    S5: for an intersection x (`st.intersection` as the quantifier kind), an approach carrier c of x
        taken as the `st.lane_enters` contract orders it: a lane (`st.lane` kind) that enters x, or a
        travel region (`st.travel_region` kind) that enters x while no lane s occupies enters x;
        g governs c (`dev_governs`); s overlaps c now (`rel_occupies`), and has overlapped c at every
        observation since one at which it overlapped c and g showed yellow alone (`since`).
    S9: g shows `circular_red` at the judged observation.
    S8: the duty is broken where s enters x (`drv_position_enters_region s x`) while g shows red.
        The obligation re-binds x, c and g with the whole selection of the applicability and owes
        the duty through every selected triple (`forall … implies`).
    S6: residue (the node's).
  No choice left open by the record was narrowed.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_6a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vG : Arg := .var "g"
def vL : Arg := .var "l"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Head `g` displays state `i`. -/
def shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [vG, .lit i] []

/-- Every state of `dev.traffic_signal` other than `circular_yellow`. -/
def otherStates : List String :=
  ["circular_green", "circular_red", "flashing_red", "flashing_yellow", "dark", "unknown"] ++
  (["left", "right", "straight", "u_turn"].flatMap fun d =>
    ["green_arrow(" ++ d ++ ")", "yellow_arrow(" ++ d ++ ")", "red_arrow(" ++ d ++ ")",
     "flashing_yellow_arrow(" ++ d ++ ")"])

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- S2: a steady yellow signal alone: g shows circular_yellow and no other state. -/
def yellowAlone : Formula :=
  .and (shows "circular_yellow") (.not (anyOf (otherStates.map shows)))

/-- S9: the red signal is exhibited. -/
def redShown : Formula := shows "circular_red"

/-- s's footprint overlaps carrier c. -/
def occC : Formula := .atom "rel_occupies" [vS, vC] []

/-- S5 for one carrier c: c enters x, g governs c, s overlaps c now and has since an observation at
    which it overlapped c while g showed yellow alone. -/
def facing : Formula :=
  .and (.atom "st_lane_enters" [vC, vX] [])
    (.and (.atom "dev_governs" [vG, vC] [])
      (.and occC (.since occC (.and occC yellowAlone))))

/-- No lane s occupies enters x (the guard for a carrier of another travel-region kind). -/
def noLaneApproach : Formula :=
  .not (.existsRegion (.lit "lane") "l"
    (.and (.atom "rel_occupies" [vS, vL] []) (.atom "st_lane_enters" [vL, vX] [])))

/-- S8 with S9: s enters x while g shows red. -/
def entersOnRed : Formula :=
  .and (.derived "drv_position_enters_region" [vS, vX] []) redShown

/-- Applicability: S2 (condition): Where the signal is a steady yellow signal alone; S5 (condition): facing the signal; S9 (condition): when the red signal is exhibited -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsDevice (.lit "traffic_signal") "g"
      (.or (.existsRegion (.lit "lane") "c" facing)
           (.existsRegion (.lit "travel_region") "c" (.and facing noLaneApproach))))

/-- Obligation: S8 (obligation): must not enter the intersection -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallDevice (.lit "traffic_signal") "g"
      (.and (.forallRegion (.lit "lane") "c" (.implies facing (.not entersOnRed)))
            (.forallRegion (.lit "travel_region") "c"
              (.implies (.and facing noLaneApproach) (.not entersOnRed)))))

def rule : Rule :=
  { id := "NRS_484B_307_6a"
    laws := ["NRS-484B-307-6a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["the warning states what the yellow announces to the driver; it requires, permits or conditions nothing of the subject beyond the entry duty that follows"]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_6a
