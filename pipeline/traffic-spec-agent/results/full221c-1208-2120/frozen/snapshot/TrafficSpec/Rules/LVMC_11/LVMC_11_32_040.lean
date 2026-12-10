/-
  LVMC_11_32_040 — LVMC-11-32-040

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (trigger): When lane-directional-control signals are placed on the individual lanes of a street or highway
    e2 (subject): vehicular traffic
    e3 (permission): may travel in any lane over which a green signal is shown
    e4 (obligation): but shall not enter or travel in
    e5 (condition): any lane over which a red signal is shown

  Elements (span → atoms, derived):
    e1: atoms ['dev.lane_control_signal', 'dev.governs', 'st.lane', 'st.on_way', 'st.highway'], derived []
    e2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e3: atoms ['dev.lane_control_signal', 'dev.governs', 'rel.occupies', 'st.lane'], derived []
    e4: atoms ['rel.occupies'], derived ['drv.position.enters_region', 'drv.motion.at_rest']
    e5: atoms ['dev.lane_control_signal', 'dev.governs', 'st.lane'], derived []

  How each span is written:
    e2 — the class of `s`: both aggregates, `ru_aggregate s "DEF-NRS-484A-285::traffic"` and
         `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (vehicular traffic: a vehicle that is traffic).
    e1 — the applicability: some device of kind `lane_control_signal` governs (`dev_governs`) a region
         of kind `lane` that lies on (`st_on_way`) a region of kind `highway`. The highway is the one
         the subject is on (`rel_occupies s h`): the street or highway whose lanes carry the signals
         is the one the traffic uses. This tie is the only anchoring relation the node claims; it
         decides no instant at which the duty could be broken, since a vehicle entering or in a lane
         of the highway overlaps the highway.
    e5 — inside the obligation: the lanes `l` lying on some highway and governed by a
         `lane_control_signal` head `d` whose state is `red_x`. Every such lane is quantified (the
         record: "for every lane l").
    e4 — the duty at each such lane: `s` does not enter it (`drv_position_enters_region s l`), and
         its footprint does not overlap it (`rel_occupies s l`) while it is not at rest
         (`drv_motion_at_rest s` with `p.halt_speed_tolerance`) — the record's own narrowing.
    e3 — a permission without "only": the case `travel_green_lane` (permits), never a prohibition
         elsewhere. Its situation: `s` overlaps a lane governed by a head showing
         `green_down_arrow`, and overlaps no lane governed by a head showing `red_x`; the act shown is
         the overlap of such a green lane.
  Purpose: device_instruction.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_32_040

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def kLane : Arg := .lit "lane"
def kHighway : Arg := .lit "highway"
def kLcs : Arg := .lit "lane_control_signal"

/-- Head `d` shows the lane-control state `st`. -/
def shows (d st : String) : Formula :=
  .atom "dev_lane_control_signal_state" [.var d, .lit st] []

def governs (d l : String) : Formula := .atom "dev_governs" [.var d, .var l] []

def occupies (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: e1 (trigger): some lane control signal head governs a lane that lies on a
    highway — the highway the subject is on. -/
def applicability : Formula :=
  .existsDevice kLcs "d"
    (.existsRegion kLane "l"
      (.existsRegion kHighway "h"
        (.and (governs "d" "l")
          (.and (.atom "st_on_way" [.var "l", .var "h"] [])
                (occupies "h")))))

/-- Obligation: e5 (condition) selects every lane lying on a highway that a head showing red_x
    governs; e4 (obligation): `s` neither enters it nor overlaps it while not at rest. -/
def obligation : Formula :=
  .forallRegion kLane "l"
    (.forallDevice kLcs "d"
      (.implies
        (.and (.existsRegion kHighway "h" (.atom "st_on_way" [.var "l", .var "h"] []))
          (.and (shows "d" "red_x") (governs "d" "l")))
        (.and (.not (.derived "drv_position_enters_region" [vS, .var "l"] []))
              (.not (.and (occupies "l")
                          (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])))))))

/-- e3: `s` overlaps a lane governed by a head showing green_down_arrow. -/
def inGreenLane : Formula :=
  .existsRegion kLane "l"
    (.existsDevice kLcs "d"
      (.and (shows "d" "green_down_arrow") (.and (governs "d" "l") (occupies "l"))))

/-- e3: `s` overlaps no lane governed by a head showing red_x. -/
def inNoRedLane : Formula :=
  .forallRegion kLane "l"
    (.forallDevice kLcs "d"
      (.implies (.and (shows "d" "red_x") (governs "d" "l")) (.not (occupies "l"))))

def rule : Rule :=
  { id := "LVMC_11_32_040"
    laws := ["LVMC-11-32-040"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "travel_green_lane"
          kind := .permits
          shown := inGreenLane
          when := .and inGreenLane inNoRedLane } ]
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_32_040
