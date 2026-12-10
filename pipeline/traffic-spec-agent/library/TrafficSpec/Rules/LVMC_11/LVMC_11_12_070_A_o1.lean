/-
  LVMC_11_12_070_A_o1 — LVMC-11-12-070-A

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (subject): (A) The driver of any vehicle
    a2 (obligation): shall stop
    a3 (condition): as required by this Code
    a4 (condition): at the entrance to a through highway
    a5 (boilerplate): and
    a6 (sibling): shall yield the right-of-way
    a7 (sibling): to other vehicles
    a8 (sibling): which have entered the intersection from the through highway
    a9 (boilerplate): or
    a10 (sibling): which are approaching so closely on the through highway as to constitute an immediate hazard

  Elements (span → atoms, derived):
    a1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a2: atoms [], derived ['drv.motion.at_rest']
    a4: atoms ['rel.occupies', 'st.travel_region', 'st.lane', 'st.lane_enters', 'st.intersection', 'st.highway', 'st.on_way'], derived ['drv.road.priority_way_at']

  How each is written:
    a1: the class of s is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`; the driver is read through
        the vehicle's controlled motion (the record's observable reading).
    a4: some intersection x (quantifier kind `intersection`) and highway h (kind `highway`) with
        h the priority way at x (`drv_road_priority_way_at x h`), and an approach carrier c that s
        occupies (`rel_occupies`), that enters x (`st_lane_enters c x`) and that does not lie on h
        (`not st_on_way c h`). The carriers are taken lane first, as the record and the contract
        of st.lane_enters state: c a `lane` (kind refining lanes included), or a carrier of kind
        `travel_region` while no lane s occupies enters x. That x lies on h is part of
        drv.road.priority_way_at and is not restated.
    a3: rule-set operator `requiredBy .halt "s"`, in the obligation as the antecedent of the stop:
        where no rule of the library requires s to halt, the duty is complied with.
    a2: `drv_motion_at_rest s` with p.halt_speed_tolerance.
  No choice beyond the record was made: no narrowing.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_12_070_A_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vX : Arg := .var "x"
def vH : Arg := .var "h"
def vC : Arg := .var "c"
def vL : Arg := .var "l"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- c is a carrier s occupies that enters x and does not lie on h. -/
def approachOffWay : Formula :=
  .and (.atom "rel_occupies" [vS, vC] [])
    (.and (.atom "st_lane_enters" [vC, vX] [])
      (.not (.atom "st_on_way" [vC, vH] [])))

/-- Some lane s occupies enters x. -/
def occupiedLaneEnters : Formula :=
  .existsRegion (.lit "lane") "l"
    (.and (.atom "rel_occupies" [vS, vL] []) (.atom "st_lane_enters" [vL, vX] []))

/-- s is at the entrance to x from a way other than h: lanes first, another carrier only where no
    lane s occupies enters x. -/
def atEntranceOffWay : Formula :=
  .or (.existsRegion (.lit "lane") "c" approachOffWay)
    (.and (.not occupiedLaneEnters)
      (.existsRegion (.lit "travel_region") "c" approachOffWay))

/-- Applicability: a4 (condition): at the entrance to a through highway -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "highway") "h"
      (.and (.derived "drv_road_priority_way_at" [vX, vH] [])
        atEntranceOffWay))

/-- Obligation: a3 (as required by this Code) and a2 (shall stop). -/
def obligation : Formula :=
  .implies (.requiredBy .halt "s")
    (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

def rule : Rule :=
  { id := "LVMC_11_12_070_A_o1"
    laws := ["LVMC-11-12-070-A"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_12_070_A_o1
