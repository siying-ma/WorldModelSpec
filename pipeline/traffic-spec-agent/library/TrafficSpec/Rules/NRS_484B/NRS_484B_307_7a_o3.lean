/-
  NRS_484B_307_7a_o3 — NRS-484B-307-7a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (trigger): 7. Where the signal is a flashing yellow turn arrow
    c2 (condition): displayed alone or in combination with another signal
    c3 (subject): (a) Vehicular traffic
    c4 (condition): facing the signal
    c5 (sibling): is permitted to cautiously
    c6 (trigger): enter the intersection
    c7 (sibling): only to make the movement indicated by the arrow signal, or other such movement as is permitted by other signal indications displayed at the same time
    c8 (subject): Such vehicular traffic
    c9 (sibling): must yield the right-of-way to pedestrians lawfully within the intersection or an adjacent crosswalk
    c10 (obligation): and yield the right-of-way
    c11 (condition): to other traffic lawfully within the intersection

  Elements (span → atoms, derived):
    c1: atoms ['dev.traffic_signal'], derived []
    c3: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c4: atoms ['dev.governs', 'rel.occupies', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    c6: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    c8: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c10: atoms ['drv.motion.at_rest', 'kin.accel_longitudinal', 'prim.closest_approach_distance', 'prim.closest_approach_within'], derived []
    c11: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.occupies', 'st.intersection'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_7a_o3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    c3/c8: `ru_aggregate s "DEF-NRS-484A-285::traffic"` and `ru_aggregate s "DEF-NRS-484A-320::vehicle"`,
      conjoined: vehicular traffic is traffic narrowed to vehicles.
    c1 (+c2 residue): a device `d` of kind `traffic_signal` showing `flashing_yellow_arrow(<dir>)` for any
      of the four directions (one disjunct per direction, one enumeration leaf); whether other
      indications are shown at the same time is not read (c2 is a residue).
    c4: "facing the signal" is the approach carrier `c` of kind `travel_region` that `s` occupies
      (`rel_occupies`), that enters the intersection `x` (`st_lane_enters c x`), with the guard of the
      `st.lane_enters` contract (c is a lane — `st_lane` — or no lane `l` that `s` occupies enters `x`),
      and that the head governs (`dev_governs d c`).
    c6: the subject on that carrier with its footprint not overlapping `x`, or within `x`
      (`rel_occupies s x`) having entered it (`drv_position_enters_region s x`) at an observation at
      which it occupied such a carrier under a head displaying the arrow, and having occupied `x` at
      every observation since (`since`). "Entered it from such a carrier" is read at the observation of
      entry: the footprint then overlaps both the carrier and the intersection.
    c11: the other road user `o` (`not same o s`) of the traffic aggregate whose footprint overlaps
      `x` (`rel_occupies o x`); lawfulness through that presence (the record's observable reading).
    c10: for each such `o`, not (closest approach of the centres within `p.conflict_horizon`, at a
      centre distance below `p.conflict_clearance`, while `s` is neither at rest
      (`drv_motion_at_rest`, `p.halt_speed_tolerance`) nor slowing at a deceleration of at least
      `p.conflict_response_deceleration`, i.e. `kin_accel_longitudinal s ≤ -p`).
    The obligation re-selects `x` by the applicability's whole selection (rule 3c), for every
    intersection so selected.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- c1: head `d` displays a flashing yellow turn arrow, of any direction. -/
def showsFya (d : String) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [.var d, .lit "flashing_yellow_arrow(left)"] [])
    (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "flashing_yellow_arrow(right)"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "flashing_yellow_arrow(straight)"] [])
           (.atom "dev_traffic_signal_shows" [.var d, .lit "flashing_yellow_arrow(u_turn)"] [])))

/-- c4: `c` is an approach carrier of `s` into `x` (the `st.lane_enters` guard). -/
def approachCarrier (c x : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var c] [])
    (.and (.atom "st_lane_enters" [.var c, .var x] [])
      (.or (.atom "st_lane" [.var c] [])
           (.not (.existsRegion (.lit "lane") "l"
             (.and (.atom "rel_occupies" [vS, .var "l"] [])
                   (.atom "st_lane_enters" [.var "l", .var x] []))))))

/-- c1 + c4: `s` occupies an approach carrier into `x` governed by a head displaying the arrow. -/
def facingFya (x : String) : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (approachCarrier "c" x)
      (.existsDevice (.lit "traffic_signal") "d"
        (.and (.atom "dev_governs" [.var "d", .var "c"] []) (showsFya "d"))))

/-- c6: on the approach, outside `x`; or within `x`, entered from such an approach, and in `x` since.
    Written as one `since`: the anchor is an observation at which `s` faces the arrow on an approach
    into `x` and either is outside `x` (that observation is the judged one: `since` holds on its
    anchor) or enters `x` there; every later observation up to the judged one has `s` in `x` without a
    new entry. So within `x`, the anchor is the entry itself, at which the arrow was displayed. -/
def selects (x : String) : Formula :=
  .since (.and (.atom "rel_occupies" [vS, .var x] [])
               (.not (.derived "drv_position_enters_region" [vS, .var x] [])))
         (.and (facingFya x)
               (.or (.not (.atom "rel_occupies" [vS, .var x] []))
                    (.derived "drv_position_enters_region" [vS, .var x] [])))

/-- Applicability: c1 (trigger): 7. Where the signal is a flashing yellow turn arrow; c2 (condition): displayed alone or in combination with another signal; c4 (condition): facing the signal; c6 (trigger): enter the intersection; c11 (condition): to other traffic lawfully within the intersection -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" (selects "x")

/-- c10: `s` and `o` come to a close approach while `s` neither halts nor slows. -/
def failsToYield (o : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var o] [pConflictHorizon])
    (.and (.cmp (.quantity "prim_closest_approach_distance" [vS, .var o] [pConflictHorizon]) .lt pConflictClearance)
      (.and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
            (.not (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration)))))

/-- Obligation: c10 (obligation): and yield the right-of-way -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies (selects "x")
      (.forallUser "o"
        (.implies (.and (.not (.same (.var "o") vS))
                    (.and (.atom "ru_aggregate" [.var "o", .lit "DEF-NRS-484A-285::traffic"] [])
                          (.atom "rel_occupies" [.var "o", .var "x"] [])))
          (.not (failsToYield "o")))))

def rule : Rule :=
  { id := "NRS_484B_307_7a_o3"
    laws := ["NRS-484B-307-7a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The duty is the same whether the arrow is displayed alone or with another signal."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_307_7a_o3
