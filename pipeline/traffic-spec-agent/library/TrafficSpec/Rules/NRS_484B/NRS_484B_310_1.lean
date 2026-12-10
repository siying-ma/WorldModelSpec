/-
  NRS_484B_310_1 — NRS-484B-310-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (trigger): Whenever an illuminated flashing red or yellow signal is used in conjunction with an official traffic-control device,
    f2 (subject): it shall require obedience by vehicular traffic as follows:
    f3 (trigger): 1. When a red lens is illuminated with rapid intermittent flashes,
    f4 (subject): drivers of vehicles
    f5 (obligation): shall stop before entering the nearest crosswalk in an intersection or at a limit line when marked, or, if none, then before entering the intersection,
    f6 (condition): and the right to proceed shall be subject to the rules applicable after making a required stop.

  Elements (span → atoms, derived):
    f1: atoms ['dev.traffic_signal'], derived []
    f2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f3: atoms ['dev.traffic_signal', 'dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region'], derived []
    f4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f5: atoms ['prim.region_offset_along', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived ['drv.motion.at_rest', 'drv.position.enters_region', 'drv.position.halted_short_of_entrance_mark']

  How each span is written.
    f2, f4: the class of `s` is membership of both admitted aggregates (`ru_aggregate`), traffic
      (DEF-NRS-484A-285) and vehicle (DEF-NRS-484A-320).
    f1, f3: a traffic signal head `d` (quantifier kind `traffic_signal`) governing the carrier `c`
      (`dev_governs d c`) displays `flashing_red` (`dev_traffic_signal_shows`). The carrier `c` is a
      travel region (quantifier kind `travel_region`) entering the intersection `x` (quantifier kind
      `intersection`; `st_lane_enters c x`).
    The entry (applicability): `drv_position_enters_region s x` at the judged observation, from a
      carrier `c` `s` occupied at the observation before. "Occupied c at the observation before" is
      written `rises (occupies s x ∨ ¬ occupies s c)`: beside the entry (s on x here, not at the
      observation before), that rise holds exactly where s occupied c at the observation before
      (the language has no `previous` operator; this is the same proposition, not a new reading).
    f5 (obligation): for every carrier `c` and intersection `x` selected as in the applicability (the
      whole selection repeated, rule 3c: the duty is owed through each such carrier), the search
      `S := since (¬ Start ∧ ¬ EntryC) H`, read at the observation before the entry:
        H      = `drv_motion_at_rest s` (p.halt_speed_tolerance: the stop, DEF-NRS-484A-255) and
                 `drv_position_halted_short_of_entrance_mark s c x` (p.halt_speed_tolerance,
                 p.stop_point_tolerance: the stop made at the stopping place). The second implies
                 the first by its contract; the record claims both, so both are written;
        Start  = the approach start: s on c (`rel_occupies s c`) and outside the stopping zone of
                 every stop line and every crosswalk `m` recorded as marking c's entrance
                 (`st_entrance_of m c` → off m, `prim_region_offset_along s m c > 0`, and
                 `st_region_geometry_distance s m > p.stop_point_tolerance`), and, where no stop line
                 and no crosswalk is recorded as marking c, outside the zone at x's edge (off x,
                 offset to x along c > 0, distance to x > p.stop_point_tolerance);
        EntryC = an entry of s into x through c (the entry and the same rise as above).
      At the entry `S` is false (H fails on x and EntryC holds there), so `rises (¬ S)` at the entry
      is exactly `S` at the observation before: a halt at some observation no earlier than the
      later of the approach start and the previous entry through c. Where neither bound lies in
      the recording, `since` reads from the first observation and finds no halt: violated.
  No choice beyond the record's was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_310_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables: the intersection entered, the approach carrier, the signal head, a mark. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vD : Arg := .var "d"
def vM : Arg := .var "m"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

def occupiesC : Formula := .atom "rel_occupies" [vS, vC] []
def occupiesX : Formula := .atom "rel_occupies" [vS, vX] []

/-- s enters x at the observation (drv.position.enters_region). -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []

/-- Beside the entry into x: s occupied c at the observation before. -/
def fromC : Formula := .rises (.or occupiesX (.not occupiesC))

/-- An entry of s into x through c. -/
def entryThroughC : Formula := .and entersX fromC

/-- f1, f3: a traffic signal head governing c displays flashing_red. -/
def flashingRedOnC : Formula :=
  .existsDevice (.lit "traffic_signal") "d"
    (.and (.atom "dev_governs" [vD, vC] [])
          (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] []))

/-- The duty's occasion for one carrier c and intersection x. -/
def occasion : Formula :=
  .and entryThroughC
    (.and (.atom "st_lane_enters" [vC, vX] []) flashingRedOnC)

/-- s lies outside the stopping zone of mark `r` of c: off it, short of it along c's direction, and
    farther from it than the stop-point tolerance. -/
def outsideZone (r : Arg) : Formula :=
  .and (.not (.atom "rel_occupies" [vS, r] []))
    (.and (.cmp (.quantity "prim_region_offset_along" [vS, r, vC] []) .gt zeroMetres)
          (.cmp (.measure "st_region_geometry_distance" [vS, r]) .gt pStopPointTolerance))

/-- Some mark of kind `k` is recorded as marking c's entrance. -/
def someMark (k : String) : Formula :=
  .existsRegion (.lit k) "m" (.atom "st_entrance_of" [vM, vC] [])

/-- Every mark of kind `k` recorded as marking c's entrance has s outside its zone. -/
def outsideEveryMark (k : String) : Formula :=
  .forallRegion (.lit k) "m" (.implies (.atom "st_entrance_of" [vM, vC] []) (outsideZone vM))

/-- The approach start: s on c, outside the zone of every mark of c's entrance, and outside the
    zone at x's edge where no mark is recorded for c. -/
def approachStart : Formula :=
  .and occupiesC
    (.and (outsideEveryMark "stop_line")
      (.and (outsideEveryMark "crosswalk")
        (.implies (.and (.not (someMark "stop_line")) (.not (someMark "crosswalk")))
                  (outsideZone vX))))

/-- s at rest at the stopping place of its approach through c into x: the stop (drv.motion.at_rest,
    DEF-NRS-484A-255 "complete cessation from movement") made at that place. -/
def halted : Formula :=
  .and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.derived "drv_position_halted_short_of_entrance_mark" [vS, vC, vX]
      [pHaltSpeedTolerance, pStopPointTolerance])

/-- The search back from the entry: a halt since which neither the approach start nor an entry
    through c has occurred. -/
def search : Formula :=
  .since (.and (.not approachStart) (.not entryThroughC)) halted

/-- Applicability: f1 (trigger): Whenever an illuminated flashing red or yellow signal is used in conjunction with an official traffic-control device,; f3 (trigger): 1. When a red lens is illuminated with rapid intermittent flashes,; f6 (condition): and the right to proceed shall be subject to the rules applicable after making a required stop. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c" occasion)

/-- Obligation: f5 (obligation): shall stop before entering the nearest crosswalk in an intersection or at a limit line when marked, or, if none, then before entering the intersection, -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.implies occasion (.rises (.not search))))

def rule : Rule :=
  { id := "NRS_484B_310_1"
    laws := ["NRS-484B-310-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The words subject the right to proceed after the stop to the rules applicable after a required stop, which apply by their own force (the library's yield rules for a carrier controlled by a flashing red); they place no condition on the stop this node judges."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_310_1
