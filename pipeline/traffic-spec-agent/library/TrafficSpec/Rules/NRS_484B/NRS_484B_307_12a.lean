/-
  NRS_484B_307_12a — NRS-484B-307-12a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): 12. Whenever signals are placed over the individual lanes of a highway
    b1 (boilerplate): the signals indicate
    s1 (subject): and apply to drivers of vehicles
    b2 (boilerplate): as follows:
    c1 (condition): (a) A downward-pointing green arrow
    b3 (boilerplate): means that
    s2 (subject): a driver
    c2 (condition): facing the signal
    p1 (permission): may drive in
    c3 (condition): any lane over which the green signal is shown.

  Elements (span → atoms, derived):
    t1: atoms ['dev.lane_control_signal', 'dev.governs', 'st.lane', 'st.on_way', 'st.highway', 'rel.occupies'], derived []
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c1: atoms ['dev.lane_control_signal'], derived []
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c2: atoms ['dev.governs', 'dev.position', 'kin.position', 'kin.heading'], derived []
    p1: atoms ['rel.occupies', 'st.lane'], derived []
    c3: atoms ['dev.governs', 'dev.lane_control_signal', 'st.lane'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_12a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    s1, s2: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the binder class); the driver is read
      through the vehicle (the record's observable reading, agency).
    t1: a highway `h` (quantifier kind `highway`), a lane `L` (kind `lane`) lying on it
      (`st_on_way L h`) that the vehicle's footprint overlaps (`rel_occupies s L`), and a device of
      kind `lane_control_signal` that governs `L` (`dev_governs g L`).
    c1: that head's state is `green_down_arrow` (`dev_lane_control_signal_state g green_down_arrow`).
    c2: `g` governs the lane `s` occupies and lies ahead of `s` along its heading: the dot product
      of (dev_position g − kin_position s) with kin_heading s is strictly positive.
    c3: the lane is one that such a green head governs.
    p1: the permitted act is the vehicle's footprint overlapping such a lane; the case
      `drive_in_green_arrow_lane` (permits) shows it with the whole selection written again
      (rule 3c), so `shown` denotes the same lane; `when` is `.tt` (the case's situation is the
      applicability). A permission: obligation `tt`.
  No choice beyond the record's mapping was needed: no narrowing declared.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

def vL : Arg := .var "L"
def vH : Arg := .var "h"
def vG : Arg := .var "g"

/-- c2: head `g` lies ahead of `s` along its heading (positive component of s→g on the heading). -/
def headAhead : Formula :=
  .cmp
    (.add
      (.mul (.sub (.measure "dev_position" [vG, .lit "x"]) (.measure "kin_position" [vS, .lit "x"]))
            (.measure "kin_heading" [vS, .lit "x"]))
      (.mul (.sub (.measure "dev_position" [vG, .lit "y"]) (.measure "kin_position" [vS, .lit "y"]))
            (.measure "kin_heading" [vS, .lit "y"])))
    .gt zeroMetres

/-- t1, c1, c2, c3: `s` overlaps a lane `L` lying on a highway `h`, and a lane control signal head
    `g` showing green_down_arrow governs `L` and lies ahead of `s` along its heading. -/
def inGreenArrowLane : Formula :=
  .existsRegion (.lit "highway") "h"
    (.existsRegion (.lit "lane") "L"
      (.and (.atom "rel_occupies" [vS, vL] [])
        (.and (.atom "st_on_way" [vL, vH] [])
          (.existsDevice (.lit "lane_control_signal") "g"
            (.and (.atom "dev_lane_control_signal_state" [vG, .lit "green_down_arrow"] [])
              (.and (.atom "dev_governs" [vG, vL] []) headAhead))))))

/-- Applicability: t1 (trigger): 12. Whenever signals are placed over the individual lanes of a highway; c1 (condition): (a) A downward-pointing green arrow; c2 (condition): facing the signal; c3 (condition): any lane over which the green signal is shown. -/
def applicability : Formula := inGreenArrowLane

/-- Obligation: (no obligation span) — a permission. -/
def obligation : Formula := .tt

/-- p1: may drive in any lane over which the green signal is shown. -/
def caseDriveInGreenArrowLane : RuleCase :=
  { name := "drive_in_green_arrow_lane"
    kind := .permits
    shown := inGreenArrowLane
    when := .tt }

def rule : Rule :=
  { id := "NRS_484B_307_12a"
    laws := ["NRS-484B-307-12a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases := [caseDriveInGreenArrowLane]
    permission := true
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_307_12a
