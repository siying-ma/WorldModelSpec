/-
  LVMC_11_12_070_B — LVMC-11-12-070-B

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (condition): (B) Said driver having so yielded
    b2 (condition): may proceed
    b3 (boilerplate): and
    b4 (subject): the drivers of all other vehicles
    b5 (trigger): approaching the intersection on the through highway
    b6 (obligation): shall yield right-of-way
    b7 (condition): to the vehicle about to enter or cross the through highway

  Elements (span → atoms, derived):
    b2: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    b4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b5: atoms ['rel.occupies', 'st.travel_region', 'st.lane', 'st.lane_enters', 'st.intersection', 'st.highway', 'st.on_way'], derived ['drv.road.priority_way_at']
    b6: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    b7: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.on_way', 'st.travel_region'], derived []

  Compositions (span → node, as, map):
    b1: LVMC_11_12_070_A_o2 as compliance map {'s': 'w'}

  How each is written:
    b4: the class of s, and of the other vehicle w, is `ru_aggregate _ "DEF-NRS-484A-320::vehicle"`;
        "all other" is `not (same w s)`.
    b5: applicability = some intersection x and highway h with x on h (st_on_way),
        drv_road_priority_way_at x h, and s occupying an approach carrier c of h into x
        (rel_occupies, st_lane_enters, st_on_way), lanes first: a lane, or a travel region of
        another kind while no lane s occupies enters x (the st.lane_enters contract's guard).
    b6: obligation = for every x, h so selected (the whole selection re-bound), where s enters x
        (drv_position_enters_region s x), no w as below exists.
    b7, b2: w occupies x and has at every observation since (Formula.since) an observation at which
        it entered x (drv_position_enters_region w x) while occupying a travel region cw that enters
        x and does not lie on h. cw is written as the record maps it (st.travel_region, no lane
        guard: b7 claims no st.lane).
    b1: at that same entry observation, `.rule "LVMC_11_12_070_A_o2" [("s","w")]` (compliance).
  No choice beyond the record's was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_12_070_B

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

def vX : Arg := .var "x"
def vH : Arg := .var "h"
def vW : Arg := .var "w"

def vehicle : String := "DEF-NRS-484A-320::vehicle"

/-- b4: the vehicles, the admitted aggregate DEF-NRS-484A-320::vehicle. -/
def isVehicle (who : Arg) : Formula := .atom "ru_aggregate" [who, .lit vehicle] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := isVehicle vS

/-- b5: carrier `c` occupied by `s`, entering `x` and lying on `h`. -/
def carrierOnH (c : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var c] [])
    (.and (.atom "st_lane_enters" [.var c, vX] [])
      (.atom "st_on_way" [.var c, vH] []))

/-- b5: the approach of `s` into `x` on `h`, lanes first (st.lane_enters contract): a lane `s`
    occupies that enters `x` and lies on `h`, or a carrier of another travel-region kind that does
    so while no lane `s` occupies enters `x`. -/
def approachOnH : Formula :=
  .or (.existsRegion (.lit "lane") "c" (carrierOnH "c"))
    (.existsRegion (.lit "travel_region") "c"
      (.and (carrierOnH "c")
        (.not (.existsRegion (.lit "lane") "l"
          (.and (.atom "rel_occupies" [vS, .var "l"] [])
            (.atom "st_lane_enters" [.var "l", vX] []))))))

/-- b5: `s` approaches intersection `x` on the through highway `h`: `x` lies on `h`, `h` is the
    way with priority at `x` (drv.road.priority_way_at), and `s` occupies an approach of `h` into `x`. -/
def selection : Formula :=
  .and (.atom "st_on_way" [vX, vH] [])
    (.and (.derived "drv_road_priority_way_at" [vX, vH] []) approachOnH)

/-- Applicability: b5 (trigger): approaching the intersection on the through highway. The other
    spans (b1, b2, b7) qualify the vehicle the duty concerns and are read in the obligation. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" (.existsRegion (.lit "highway") "h" selection)

/-- b7, b2, b1: at observation j, `w` entered `x` (drv.position.enters_region w x) while its
    footprint overlapped a carrier `cw` that enters `x` and does not lie on `h` (from an
    intersecting way), and `w` complied with LVMC_11_12_070_A_o2 there (having so yielded). -/
def wEntered : Formula :=
  .and (.derived "drv_position_enters_region" [vW, vX] [])
    (.and (.existsRegion (.lit "travel_region") "cw"
            (.and (.atom "rel_occupies" [vW, .var "cw"] [])
              (.and (.atom "st_lane_enters" [.var "cw", vX] [])
                (.not (.atom "st_on_way" [.var "cw", vH] [])))))
      (.rule "LVMC_11_12_070_A_o2" [("s", "w")]))

/-- b4, b7: a vehicle `w` other than `s` that occupies `x` and has occupied it at every
    observation since it so entered (Formula.since). -/
def yieldedVehicleInX : Formula :=
  .existsUser "w"
    (.and (.not (.same vW vS))
      (.and (isVehicle vW)
        (.since (.atom "rel_occupies" [vW, vX] []) wEntered)))

/-- Obligation: b6 (obligation): shall yield right-of-way. At each observation at which `s`
    enters `x` (drv.position.enters_region s x) from an approach of the through highway `h` (the
    applicability's whole selection re-bound), no such `w` is in `x`. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x" (.forallRegion (.lit "highway") "h"
    (.implies (.and selection (.derived "drv_position_enters_region" [vS, vX] []))
      (.not yieldedVehicleInX)))

def rule : Rule :=
  { id := "LVMC_11_12_070_B"
    laws := ["LVMC-11-12-070-B"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_12_070_B
