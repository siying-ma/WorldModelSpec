/-
  NRS_484B_307_7a_o2 — NRS-484B-307-7a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (trigger): 7. Where the signal is a flashing yellow turn arrow, displayed alone or in combination with another signal:
    e2 (subject): (a) Vehicular traffic
    e3 (condition): facing the signal
    e4 (sibling): is permitted to cautiously enter the intersection only to make the movement indicated by the arrow signal, or other such movement as is permitted by other signal indications displayed at the same time.
    e5 (subject): Such vehicular traffic
    e6 (obligation): must yield the right-of-way
    e7 (condition): to pedestrians
    e8 (condition): lawfully
    e9 (condition): within the intersection or an adjacent crosswalk
    e10 (sibling): and yield the right-of-way to other traffic lawfully within the intersection.

  Elements (span → atoms, derived):
    e1: atoms ['dev.traffic_signal'], derived []
    e2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e3: atoms ['dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    e5: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e6: atoms ['kin.accel_longitudinal', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    e7: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    e9: atoms ['rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived []

  How each is written:
    e2/e5: the subject's class is both admitted aggregates, `ru_aggregate` with each id.
    e1: a device h of kind traffic_signal (`existsDevice`) displaying, among whatever else it shows,
        `flashing_yellow_arrow(dir)` for dir left, right or u_turn (`dev_traffic_signal_shows`).
    e3: an intersection x and a travel region c with `st_lane_enters c x` and `dev_governs h c`; the
        subject's footprint overlaps c (`rel_occupies s c`), or overlaps x and has overlapped x at
        every observation since it last overlapped c (`since (occ s x) (occ s c)`): "having last
        entered it from such a carrier".
    e7: the other road user o (`not (same o s)`) is of DEF-NRS-484A-165::pedestrian.
    e8: `lawful (purpose deviceInstruction) o`, as the record's rule set states.
    e9: o's footprint overlaps x, or a crosswalk k that the source records as marking the entrance
        (`st_entrance_of k c2`) of a travel region c2 whose entrance end is x (`st_lane_enters c2 x`).
    e6: o approaches s within p.pedestrian_crossing_conflict_horizon
        (`prim_closest_approach_within`) to a closest-approach centre distance below
        p.pedestrian_crossing_conflict_clearance (`prim_closest_approach_distance`); then s is at rest
        (`drv_motion_at_rest`, p.halt_speed_tolerance) or its longitudinal acceleration is at most
        minus p.conflict_response_deceleration.
    The obligation restates the applicability's whole selection of h, x and c (rule 3c) and binds
    the duty to every such selection, so x in e9 is the intersection the subject faces through c.
  No choice beyond the record's mapping was made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_7a_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- rel.occupies: road user `u`'s footprint overlaps region `r`. -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []

/-- st.lane_enters: carrier `c`'s entrance end is intersection `x`. -/
def entersX (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []

/-- dev.governs: device `h` governs travel region `c`. -/
def governs (h c : String) : Formula := .atom "dev_governs" [.var h, .var c] []

/-- dev.traffic_signal: head `h` displays a flashing yellow turn arrow (alone or with other states). -/
def showsFya (h : String) : Formula :=
  .or (.or (.atom "dev_traffic_signal_shows" [.var h, .lit "flashing_yellow_arrow(left)"] [])
           (.atom "dev_traffic_signal_shows" [.var h, .lit "flashing_yellow_arrow(right)"] []))
      (.atom "dev_traffic_signal_shows" [.var h, .lit "flashing_yellow_arrow(u_turn)"] [])

/-- e3: the subject faces the head through carrier c: on c, or in x having last entered it from c. -/
def facing : Formula :=
  .or (occ "s" "c") (.and (occ "s" "x") (.since (occ "s" "x") (occ "s" "c")))

/-- The selection of head h, intersection x and carrier c (e1, e3). -/
def selection : Formula :=
  .and (.and (entersX "c" "x") (governs "h" "c")) (.and facing (showsFya "h"))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: e1 (trigger) and e3 (condition): a traffic signal head showing a flashing yellow
    turn arrow governs a carrier entering an intersection that the subject faces. -/
def applicability : Formula :=
  .existsDevice (.lit "traffic_signal") "h"
    (.existsRegion (.lit "intersection") "x"
      (.existsRegion (.lit "travel_region") "c" selection))

/-- e9: road user o within x, or within a crosswalk recorded as marking the entrance of a carrier
    whose entrance end is x. -/
def withinXOrCrosswalk : Formula :=
  .or (occ "o" "x")
      (.existsRegion (.lit "crosswalk") "k"
        (.existsRegion (.lit "travel_region") "c2"
          (.and (.and (.atom "st_entrance_of" [.var "k", .var "c2"] []) (entersX "c2" "x"))
                (occ "o" "k"))))

/-- e7, e8, e9 and the approach of e6: a lawful pedestrian within x or an adjacent crosswalk on a
    closest approach to the subject within the horizon, below the clearance. -/
def conflict : Formula :=
  .and (.and (.atom "ru_aggregate" [.var "o", .lit "DEF-NRS-484A-165::pedestrian"] [])
             (.not (.same (.var "o") vS)))
    (.and (.and withinXOrCrosswalk (.lawful (.purpose .deviceInstruction) "o"))
      (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pPedestrianCrossingConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pPedestrianCrossingConflictHorizon])
              .lt pPedestrianCrossingConflictClearance)))

/-- e6: precedence granted: at rest, or decelerating. -/
def yields : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Obligation: e6 (obligation): must yield the right-of-way — for every selection of h, x, c, to
    every pedestrian in conflict. -/
def obligation : Formula :=
  .forallDevice (.lit "traffic_signal") "h"
    (.forallRegion (.lit "intersection") "x"
      (.forallRegion (.lit "travel_region") "c"
        (.implies selection
          (.forallUser "o" (.implies conflict yields)))))

def rule : Rule :=
  { id := "NRS_484B_307_7a_o2"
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
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_7a_o2
