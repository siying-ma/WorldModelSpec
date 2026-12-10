/-
  NRS_484B_307_8e — NRS-484B-307-8e

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (trigger): 8. Where the signal is a steady red signal alone:
    e2 (subject): (e) Vehicular traffic
    e3 (condition): facing the signal
    e4 (obligation): may not proceed on or through any private or public property
    e5 (condition): to enter the intersecting
    e6 (condition): street
    e7 (condition): where traffic is not facing a red signal
    e8 (condition): to avoid the red signal.

  Elements (span → atoms, derived):
    e1: atoms ['dev.traffic_signal'], derived []
    e2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e3: atoms ['dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    e4: atoms ['rel.occupies', 'st.highway'], derived []
    e5: atoms ['rel.occupies', 'st.highway', 'st.on_way', 'st.intersection', 'st.travel_region'], derived ['drv.position.enters_region']
    e7: atoms ['dev.governs', 'dev.traffic_signal', 'st.travel_region', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    e8: atoms ['rel.occupies', 'st.intersection', 'dev.governs', 'dev.traffic_signal'], derived []

  How each span is written:
    e2  — the class of `s`: `ru_aggregate s "DEF-NRS-484A-285::traffic"` and
          `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (vehicular traffic: a member of both).
    e1  — a steady red signal alone (`redAlone h`): the head shows `circular_red` and none of the other
          displayed states of `dev.traffic_signal` (circular green/yellow, flashing red/yellow, and
          every green, yellow, red and flashing-yellow arrow). `dark` and `unknown` are not counted
          as a second displayed state (`dark` is no display, `unknown` an unread one).
    e3  — facing the signal: an intersection `x` (quantifier over `intersection`), a carrier `c`
          (quantifier over `travel_region`) with `st_lane_enters c x`, a head `h` (quantifier over
          `traffic_signal`) with `dev_governs h c`, and `s` occupying `c`.
    e8  — read as the record states: from an observation at which `s` occupied `c` under `redAlone h`,
          `redAlone h` and `¬ rel_occupies s x` at every later observation up to the judged one
          (`since`). In the obligation the off-way observation is placed after the LAST occupancy of
          `c` under that red: `¬ rel_occupies s c` is carried from that occupancy onwards.
    e4  — on property: `s` overlaps no `highway` region (`forallRegion highway hw, ¬ rel_occupies s hw`),
          at some observation since it last occupied `c` under that red.
    e5/e6 — entering the intersecting street: `drv_position_enters_region s r` for a travel region `r`
          with `st_on_way r h2`, where `h2` is a highway with `st_on_way x h2` and `¬ st_on_way c h2`.
    e7  — where traffic is not facing a red signal: no traffic signal head `g` with `dev_governs g r`
          shows `circular_red`.
  Applicability: the assumption, and some (x, c, h) selected as e1/e3/e8 state. The obligation
  repeats the whole selection for every (x, c, h) and forbids, for each, the entry of e5–e7 after
  the off-way observation of e4.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_8e

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

def occ (who r : String) : Formula := .atom "rel_occupies" [.var who, .var r] []

def shows (h ind : String) : Formula := .atom "dev_traffic_signal_shows" [.var h, .lit ind] []

/-- The displayed states of a head other than a circular red. -/
def otherStates : List String :=
  let dirs := ["left", "right", "straight", "u_turn"]
  ["circular_green", "circular_yellow", "flashing_red", "flashing_yellow"]
    ++ dirs.map (fun d => s!"green_arrow({d})")
    ++ dirs.map (fun d => s!"yellow_arrow({d})")
    ++ dirs.map (fun d => s!"red_arrow({d})")
    ++ dirs.map (fun d => s!"flashing_yellow_arrow({d})")

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- e1: head `h` displays a steady circular red and no other state. -/
def redAlone (h : String) : Formula :=
  .and (shows h "circular_red") (.not (anyOf (otherStates.map (shows h))))

/-- e8 (applicability selection): since `s` occupied `c` under the red alone of `h`, `h` has shown
    the red alone and `s` has not occupied `x`. -/
def underRed : Formula :=
  .since (.and (redAlone "h") (.not (occ "s" "x")))
         (.and (occ "s" "c") (redAlone "h"))

/-- e3 + e8: the selection of (x, c, h). -/
def selection : Formula :=
  .and (.atom "st_lane_enters" [.var "c", .var "x"] [])
    (.and (.atom "dev_governs" [.var "h", .var "c"] []) underRed)

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: e1 (trigger), e3 (facing the signal), e8 (within the same red, x not entered). -/
def applicability : Formula :=
  .and (.asm "asm.within_city_limits")
    (.existsRegion (.lit "intersection") "x"
      (.existsRegion (.lit "travel_region") "c"
        (.existsDevice (.lit "traffic_signal") "h" selection)))

/-- e4: the footprint overlaps no highway region (off the public way, on property). -/
def offWay : Formula :=
  .forallRegion (.lit "highway") "hw" (.not (occ "s" "hw"))

/-- e8 in the obligation: the red alone of `h` held, `s` stayed out of `x` and off `c`. -/
def stillRed : Formula :=
  .and (redAlone "h") (.and (.not (occ "s" "x")) (.not (occ "s" "c")))

/-- e4 + e8: at some observation since `s` last occupied `c` under the red alone of `h`, `s` was
    off the public way, and the red alone has held since, `s` out of `x`. -/
def viaProperty : Formula :=
  .since stillRed
    (.and offWay (.since stillRed (.and (occ "s" "c") (redAlone "h"))))

/-- e7: no traffic signal head governing `r` displays a circular red. -/
def noRedFacing : Formula :=
  .not (.existsDevice (.lit "traffic_signal") "g"
    (.and (.atom "dev_governs" [.var "g", .var "r"] []) (shows "g" "circular_red")))

/-- e5/e6/e7: `s` enters a travel region `r` of a highway `h2` on which `x` lies and `c` does not,
    whose traffic faces no red, having gone through property (e4) within the red (e8). -/
def entersAround : Formula :=
  .existsRegion (.lit "highway") "h2"
    (.and (.atom "st_on_way" [.var "x", .var "h2"] [])
      (.and (.not (.atom "st_on_way" [.var "c", .var "h2"] []))
        (.and viaProperty
          (.existsRegion (.lit "travel_region") "r"
            (.and (.atom "st_on_way" [.var "r", .var "h2"] [])
              (.and (.derived "drv_position_enters_region" [vS, .var "r"] [])
                noRedFacing))))))

/-- Obligation: e4 (obligation): may not proceed on or through any private or public property —
    for every selection (x, c, h), no entry of the intersecting street around the red. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.forallDevice (.lit "traffic_signal") "h"
        (.implies selection (.not entersAround))))

def rule : Rule :=
  { id := "NRS_484B_307_8e"
    laws := ["NRS-484B-307-8e"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_8e
