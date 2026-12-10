/-
  NRS_484B_307_8e — NRS-484B-307-8e

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    h1 (trigger): 8. Where the signal is a steady red signal alone
    h2 (subject): (e) Vehicular traffic
    h3 (condition): facing the signal
    h4 (obligation): may not proceed on or through any private or public property to enter the intersecting
    h5 (condition): street
    h6 (condition): where traffic is not facing a red signal
    h7 (condition): to avoid the red signal

  Elements (span → atoms, derived):
    h1: atoms ['dev.traffic_signal'], derived []
    h2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    h3: atoms ['dev.governs', 'rel.occupies', 'st.lane', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    h4: atoms ['rel.occupies', 'st.highway', 'st.driveway_or_alley_entrance', 'st.intersection', 'st.on_way', 'st.travel_region'], derived ['drv.position.enters_region']
    h6: atoms ['dev.governs', 'dev.traffic_signal', 'st.lane_enters'], derived []
    h7: atoms ['rel.occupies', 'st.intersection', 'dev.traffic_signal'], derived []

  How each span is written.
    h2: `ru_aggregate s` of both admitted aggregates, conjoined (vehicular traffic).
    h1 + h3 (`faced c x`): at one observation s occupies a travel region `c` that enters the
      intersection `x` (`st_lane_enters c x`), its footprint not overlapping `x`, and steady red
      alone governs `c`: some traffic signal head governing `c` shows `circular_red` and no head
      governing `c` shows any other state (every other spelling of the enumeration but `unknown`,
      tested as one disjunction). The carrier guard of `st.lane_enters` is written as its contract
      states: `c` is a lane s occupies, or no lane s occupies enters `x`.
    h7: the approach under red lies in the past and s's footprint has overlapped `x` at no
      observation since: `since (¬ occupies s x) (faced c x)`.
    h5: `asm.within_city_limits`.
    h4 + h6 (obligation): not the event at which, for the same selection of `x` and `c` (written
      again whole, rule 3c), s enters (`drv_position_enters_region`) a travel region `r` lying on a
      highway `h` that `x` lies on and `c` does not, while at the observation before s's footprint
      overlapped a driveway or alley entrance or no highway region, and no traffic signal head
      governing `r`, or a travel region lying on `h` that enters `x`, shows `circular_red`.
      "At the observation before" is written `since (occupies s r) (P ∧ ¬ occupies s r)`: with the
      entry at the judged observation, the only observation the `since` can anchor on is the one
      immediately before it.

  Choices the text did not dictate: none beyond the record. A head whose indications include
  `unknown` beside `circular_red` alone is read as showing red alone (the `unknown` spelling is not
  among the other states); recorded in the session report.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_8e

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-- s's footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

/-- Carrier `c` enters intersection `x`. -/
def entersInt (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []

/-- Region `r` lies on highway `h`. -/
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []

/-- Device `d` governs region `r`. -/
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []

/-- Signal head `d` displays indication `i`. -/
def shows (d i : String) : Formula := .atom "dev_traffic_signal_shows" [.var d, .lit i] []

/-- Every displayed state other than a steady circular red. -/
def otherStates : List String :=
  [ "circular_green", "circular_yellow", "flashing_red", "flashing_yellow", "dark"
  , "green_arrow(left)", "green_arrow(right)", "green_arrow(straight)", "green_arrow(u_turn)"
  , "yellow_arrow(left)", "yellow_arrow(right)", "yellow_arrow(straight)", "yellow_arrow(u_turn)"
  , "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)"
  , "flashing_yellow_arrow(left)", "flashing_yellow_arrow(right)"
  , "flashing_yellow_arrow(straight)", "flashing_yellow_arrow(u_turn)" ]

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: ψs => .or φ (anyOf ψs)

/-- Head `d` displays some state other than circular red. -/
def showsOther (d : String) : Formula := anyOf (otherStates.map (shows d))

/-- h1: steady red alone governs carrier `c`. -/
def steadyRedAlone (c : String) : Formula :=
  .and
    (.existsDevice (.lit "traffic_signal") "dRed"
      (.and (governs "dRed" c) (shows "dRed" "circular_red")))
    (.forallDevice (.lit "traffic_signal") "dAll"
      (.implies (governs "dAll" c) (.not (showsOther "dAll"))))

/-- The carrier guard of `st.lane_enters`: `c` is a lane s occupies, or no lane s occupies enters `x`. -/
def approachGuard (c x : String) : Formula :=
  .or
    (.existsRegion (.lit "lane") "lSame" (.and (occ "lSame") (.same (.var "lSame") (.var c))))
    (.not (.existsRegion (.lit "lane") "lAny" (.and (occ "lAny") (entersInt "lAny" x))))

/-- h1 + h3: s on approach carrier `c` of `x`, outside `x`, under steady red alone. -/
def faced (c x : String) : Formula :=
  .and (occ c)
    (.and (entersInt c x)
      (.and (.not (occ x))
        (.and (approachGuard c x) (steadyRedAlone c))))

/-- The selection of `x` and `c` (h1, h3, h7), with `body` read of the selected pair. -/
def selection (body : String → String → Formula) : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (.and (.since (.not (occ "x")) (faced "c" "x")) (body "c" "x")))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: h1 (trigger): 8. Where the signal is a steady red signal alone; h3 (condition): facing the signal; h5 (condition): street; h6 (condition): where traffic is not facing a red signal; h7 (condition): to avoid the red signal -/
def applicability : Formula :=
  .and (.asm "asm.within_city_limits") (selection fun _ _ => .tt)

/-- h4: at the observation before, s on a driveway or alley entrance, or on no highway region. -/
def offProperty : Formula :=
  .or (.existsRegion (.lit "driveway_or_alley_entrance") "e" (occ "e"))
      (.not (.existsRegion (.lit "highway") "hh" (occ "hh")))

/-- h4: the observation before the entry into `r` found s on property. -/
def throughProperty (r : String) : Formula :=
  .since (occ r) (.and offProperty (.not (occ r)))

/-- h6: no head governing `r`, or a travel region on `h` that enters `x`, displays circular red. -/
def noRedFacing (r h x : String) : Formula :=
  .not (.existsDevice (.lit "traffic_signal") "d"
    (.and
      (.or (governs "d" r)
           (.existsRegion (.lit "travel_region") "c2"
             (.and (onWay "c2" h) (.and (entersInt "c2" x) (governs "d" "c2")))))
      (shows "d" "circular_red")))

/-- h4 + h6: s enters, from property, a travel region of the intersecting street. -/
def event (c x : String) : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (onWay x "h")
      (.and (.not (onWay c "h"))
        (.existsRegion (.lit "travel_region") "r"
          (.and (onWay "r" "h")
            (.and (.derived "drv_position_enters_region" [vS, .var "r"] [])
              (.and (throughProperty "r") (noRedFacing "r" "h" x)))))))

/-- Obligation: h4 (obligation): may not proceed on or through any private or public property to enter the intersecting -/
def obligation : Formula := .not (selection event)

def rule : Rule :=
  { id := "NRS_484B_307_8e"
    laws := ["NRS-484B-307-8e"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_8e
