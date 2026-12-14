/-
  NRS_484B_307_12b — NRS-484B-307-12b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): 12. Whenever signals are placed over the individual lanes of a highway
    b1 (boilerplate): the signals indicate
    s1 (subject): and apply to drivers of vehicles
    b2 (boilerplate): as follows:
    c1 (condition): (b) A red “X” symbol
    b3 (boilerplate): means
    s2 (subject): a driver
    c2 (condition): facing the signal
    o1 (obligation): must not enter or drive in
    c3 (condition): any lane over which the red signal is shown.

  Elements (span → atoms, derived):
    t1: atoms ['dev.lane_control_signal', 'dev.governs', 'st.lane', 'st.on_way', 'st.highway', 'rel.occupies'], derived []
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c1: atoms ['dev.lane_control_signal'], derived []
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c2: atoms ['dev.governs', 'dev.position', 'kin.position', 'kin.heading'], derived []
    o1: atoms ['rel.occupies'], derived ['drv.motion.at_rest']
    c3: atoms ['dev.governs', 'dev.lane_control_signal', 'st.lane', 'rel.occupies'], derived []

  How each is written:
    s1, s2: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    t1 (applicability, as the record states it): some highway region h (`existsRegion "highway"`)
      that s's footprint overlaps (`rel_occupies s h`), some lane L (`existsRegion "lane"`) lying
      on h (`st_on_way L h`), and some lane control signal head g (`existsDevice
      "lane_control_signal"`) governing L (`dev_governs g L`).
    c1: g displays red_x (`dev_lane_control_signal_state g "red_x"`).
    c2: g governs L (as in c3) and lies ahead of s along its heading: the component along
      kin.heading of dev.position(g) − kin.position(s) is positive, written as
      (gx − sx)·hx + (gy − sy)·hy > 0.
    c3: every lane L on h whose region s's footprint overlaps (`rel_occupies s L`), every head g
      governing L that shows red_x; the obligation repeats the whole selection of h and L
      (highway overlapped by s, lane on it) so it denotes the same regions.
    o1: wherever c1–c3 select such an L and g, s is at rest (`drv_motion_at_rest s` with
      p.halt_speed_tolerance).
    Case `in_red_x_lane` (requires halt): its `when` is the same selection (highway h overlapped,
      lane L on h overlapped, a red_x head g governing L ahead of s); `shown` is at_rest.
    Purpose: deviceInstruction.

  No choice beyond the record's own readings was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_12b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def vH : Arg := .var "h"
def vL : Arg := .var "L"
def vG : Arg := .var "g"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- c2: head `g` lies ahead of `s` along its heading — the component along kin.heading of
    dev.position(g) − kin.position(s) is positive. -/
def facing : Formula :=
  .cmp
    (.add
      (.mul (.sub (.measure "dev_position" [vG, .lit "x"]) (.measure "kin_position" [vS, .lit "x"]))
            (.measure "kin_heading" [vS, .lit "x"]))
      (.mul (.sub (.measure "dev_position" [vG, .lit "y"]) (.measure "kin_position" [vS, .lit "y"]))
            (.measure "kin_heading" [vS, .lit "y"])))
    .gt zeroMetres

/-- c1 + c3 + c2: head `g` shows red_x, governs lane `L`, and lies ahead of `s`. -/
def redXAhead : Formula :=
  .and (.atom "dev_governs" [vG, vL] [])
    (.and (.atom "dev_lane_control_signal_state" [vG, .lit "red_x"] []) facing)

/-- o1: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Applicability: t1 (trigger): 12. Whenever signals are placed over the individual lanes of a
    highway — s's footprint overlaps a highway h, and some lane lying on h is governed by a lane
    control signal head. -/
def applicability : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "rel_occupies" [vS, vH] [])
      (.existsRegion (.lit "lane") "L"
        (.and (.atom "st_on_way" [vL, vH] [])
          (.existsDevice (.lit "lane_control_signal") "g"
            (.atom "dev_governs" [vG, vL] [])))))

/-- Obligation: o1 (obligation): must not enter or drive in; c1, c2, c3 — for every lane L on the
    highway h s overlaps, whose region s's footprint overlaps, and every red_x head governing L
    ahead of s: s is at rest. -/
def obligation : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (.atom "rel_occupies" [vS, vH] [])
      (.forallRegion (.lit "lane") "L"
        (.implies (.and (.atom "st_on_way" [vL, vH] []) (.atom "rel_occupies" [vS, vL] []))
          (.forallDevice (.lit "lane_control_signal") "g"
            (.implies redXAhead atRest)))))

/-- Case `in_red_x_lane`: s's footprint overlaps a lane of the highway governed by a red_x head
    ahead of it. -/
def inRedXLane : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "rel_occupies" [vS, vH] [])
      (.existsRegion (.lit "lane") "L"
        (.and (.and (.atom "st_on_way" [vL, vH] []) (.atom "rel_occupies" [vS, vL] []))
          (.existsDevice (.lit "lane_control_signal") "g" redXAhead))))

def rule : Rule :=
  { id := "NRS_484B_307_12b"
    laws := ["NRS-484B-307-12b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "in_red_x_lane", kind := .requires .halt, shown := atRest, when := inRedXLane } ]
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_12b
