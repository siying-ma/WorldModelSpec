/-
  NRS_484B_307_6a — NRS-484B-307-6a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 6.
    s2 (trigger): Where the signal is a steady yellow signal alone:
    s3 (boilerplate): (a)
    s4 (subject): Vehicular traffic
    s5 (trigger): facing the signal
    s6 (definitional): is thereby warned that the related green movement is being terminated or that a steady red indication will be exhibited immediately thereafter,
    s7 (subject): and such vehicular traffic
    s8 (obligation): must not enter the intersection
    s9 (condition): when the red signal is exhibited.

  Elements (span → atoms, derived):
    s2: atoms ['dev.traffic_signal'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.on_way', 'st.highway'], derived []
    s5: atoms ['dev.traffic_signal', 'dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.intersection', 'st.lane'], derived []
    s7: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s8: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters'], derived []
    s9: atoms ['dev.traffic_signal'], derived []

  How each span is written:
    s4/s7  The class of x: `ru_aggregate x DEF-NRS-484A-285::traffic` and
           `ru_aggregate x DEF-NRS-484A-320::vehicle`. 'using any highway' is the approach
           carrier's `st_on_way` to some `highway` region (`onHighway`), read at every
           observation of the approach (inside `onApproach`), never at the entry.
    s8     The entry into j: `rises (rel_occupies x j)` over every `intersection` j (`entry`). No
           carrier, governance or highway relation is read at the entry observation.
    s5     'facing the signal', x on approach to j under h at one observation (`onApproach`): x
           does not occupy j, and either (A) h controls j (`controls`): h governs some
           `travel_region` c that is no `intersection` (`notIntersection`, a kind test through
           `same`) and that enters j (`dev_governs h c`, `st_lane_enters c j`), or h governs j
           itself (`dev_governs h j`); and x occupies some `travel_region` a that is no
           `intersection` (`notIntersection`), that h governs and that lies on a highway
           (`carrierUnder`: `rel_occupies x a`, `dev_governs h a`, `onHighway a`), whether or not
           a itself enters j. No kind of carrier is preferred: a lane, roadway, shoulder or
           bicycle lane or path x occupies that h governs is such a carrier whatever else x
           occupies, so x faces every head governing a carrier it occupies. Or (B) h governs j
           itself and x occupies a lane-first approach carrier of j that no head governs
           (`junctionCarrier`): some `travel_region` a3, no `intersection`, with
           `rel_occupies x a3`, `onHighway a3`, `st_lane_enters a3 j`, a3 a `lane` (kind test
           through `same`) or x occupying no `lane` that enters j, and no `traffic_signal` g with
           `dev_governs g a3`.
    s2     'a steady yellow signal alone': `dev_traffic_signal_shows h circular_yellow` and h shows
           none of the other states of the dev.traffic_signal contract (circular green and red,
           flashing red and yellow, dark, unknown, and every arrow of every direction): `yellowAlone`.
    s2/s5/s7 history: 'such vehicular traffic' faced the yellow alone on its current approach:
           χ = `since (onApproach h j) (onApproach h j ∧ yellowAlone h)`, and the record's
           faced(h,j) is "χ at the observation before the entry". The language has no
           previous-observation operator; at the entry χ is false (x occupies j there, so
           `onApproach` fails), hence it is exactly `rises (not χ)` there (`facedYellowAlone`), as
           the record's formula shape writes it. The history is searched only within the recording.
    s9     'when the red signal is exhibited': `dev_traffic_signal_shows h circular_red` at the
           entry observation; the duty is its negation, for every intersection j x enters and every
           traffic signal head h x faced (the obligation repeats the whole selection: the entry and
           faced(h,j)), so it is violated through any head so faced.
    s6     residue (the node's).

  Choices the record left open: none beyond the encoding note above (the previous-observation
  reading through `rises (not χ)`, as the record's shape states).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_6a

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

def zeroMetres : Term := .lit Q.zero .metre

/-- x's footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vX, .var r] []

/-- Carrier `c` is an approach to intersection `j`. -/
def enters (c j : String) : Formula := .atom "st_lane_enters" [.var c, .var j] []

/-- Head `h` governs region `c`. -/
def governs (h c : String) : Formula := .atom "dev_governs" [.var h, .var c] []

/-- Head `h` displays state `i`. -/
def shows (h i : String) : Formula := .atom "dev_traffic_signal_shows" [.var h, .lit i] []

/-- Carrier `c` lies on a highway region. -/
def onHighway (c : String) : Formula :=
  .existsRegion (.lit "highway") "w" (.atom "st_on_way" [.var c, .var "w"] [])

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- Every state of the dev.traffic_signal contract other than circular_yellow. -/
def otherStates : List String :=
  ["circular_green", "circular_red", "flashing_red", "flashing_yellow", "dark", "unknown"] ++
  (["left", "right", "straight", "u_turn"].flatMap fun d =>
    [s!"green_arrow({d})", s!"yellow_arrow({d})", s!"red_arrow({d})", s!"flashing_yellow_arrow({d})"])

/-- s2: h displays a steady yellow signal alone. -/
def yellowAlone (h : String) : Formula :=
  .and (shows h "circular_yellow") (.not (anyOf (otherStates.map (shows h))))

/-- Region `a` is no intersection (bound by `i`). -/
def notIntersection (i a : String) : Formula :=
  .not (.existsRegion (.lit "intersection") i (.same (.var i) (.var a)))

/-- h controls j: h governs a travel region c, no intersection, that enters j, or h governs j
    itself. -/
def controls (h j : String) : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "c"
      (.and (notIntersection "i" "c") (.and (governs h "c") (enters "c" j))))
    (governs h j)

/-- x occupies carrier `a`, which h governs and which lies on a highway. -/
def carrierUnder (h a : String) : Formula :=
  .and (occ a) (.and (governs h a) (onHighway a))

/-- (B) h governs j itself, and x occupies an approach carrier a3 of j (no intersection, on a
    highway, entering j; a lane, or x occupying no lane that enters j) that no traffic signal head
    governs. -/
def junctionCarrier (h j : String) : Formula :=
  .and (governs h j)
    (.existsRegion (.lit "travel_region") "a3"
      (.and (notIntersection "i3" "a3")
        (.and (occ "a3")
          (.and (onHighway "a3")
            (.and (enters "a3" j)
              (.and
                (.or (.existsRegion (.lit "lane") "l3" (.same (.var "l3") (.var "a3")))
                     (.not (.existsRegion (.lit "lane") "l4" (.and (occ "l4") (enters "l4" j)))))
                (.not (.existsDevice (.lit "traffic_signal") "g" (governs "g" "a3")))))))))

/-- x is on approach to j under h: x does not occupy j, and either (A) h controls j and x occupies
    some travel region, no intersection, of whatever kind, lying on a highway, that h governs, or
    (B) `junctionCarrier`. -/
def onApproach (h j : String) : Formula :=
  .and (.not (occ j))
    (.or
      (.and (controls h j)
        (.existsRegion (.lit "travel_region") "a"
          (.and (notIntersection "i2" "a") (carrierUnder h "a"))))
      (junctionCarrier h j))

/-- Since some observation at which h showed yellow alone, x has been on approach to j under h. -/
def yellowPhase (h j : String) : Formula :=
  .since (onApproach h j) (.and (onApproach h j) (yellowAlone h))

/-- At the entry: `yellowPhase` held at the observation before (it fails at the entry itself). -/
def facedYellowAlone (h j : String) : Formula := .rises (.not (yellowPhase h j))

/-- s8: x enters j here. -/
def entry (j : String) : Formula := .rises (occ j)

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula :=
  .and (.atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: s2 (trigger): Where the signal is a steady yellow signal alone:; s5 (trigger): facing the signal; s9 (condition): when the red signal is exhibited. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "j"
    (.and (entry "j")
      (.existsDevice (.lit "traffic_signal") "h" (facedYellowAlone "h" "j")))

/-- Obligation: s8 (obligation): must not enter the intersection -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "j"
    (.implies (entry "j")
      (.forallDevice (.lit "traffic_signal") "h"
        (.implies (facedYellowAlone "h" "j") (.not (shows "h" "circular_red")))))

def rule : Rule :=
  { id := "NRS_484B_307_6a"
    laws := ["NRS-484B-307-6a"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The words state what the steady yellow conveys to the traffic facing it (a warning that the green movement ends and red follows). A warning imposes no conduct; the conduct the law requires of that traffic is stated in s8 and s9, and the head's indications the rule reads are carried by s2 and s9."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_6a
