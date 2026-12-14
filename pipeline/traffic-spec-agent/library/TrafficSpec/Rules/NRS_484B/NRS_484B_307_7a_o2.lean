/-
  NRS_484B_307_7a_o2 — NRS-484B-307-7a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (trigger): 7. Where the signal is a flashing yellow turn arrow
    b2 (condition): displayed alone or in combination with another signal
    b3 (subject): (a) Vehicular traffic
    b4 (condition): facing the signal
    b5 (sibling): is permitted to cautiously
    b6 (trigger): enter the intersection
    b7 (sibling): only to make the movement indicated by the arrow signal, or other such movement as is permitted by other signal indications displayed at the same time
    b8 (subject): Such vehicular traffic
    b9 (obligation): must yield the right-of-way
    b10 (condition): to pedestrians
    b11 (condition): lawfully within the intersection or an adjacent crosswalk
    b12 (sibling): and yield the right-of-way to other traffic lawfully within the intersection

  Elements (span → atoms, derived):
    b1: atoms ['dev.traffic_signal'], derived []
    b3: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b4: atoms ['dev.governs', 'rel.occupies', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    b6: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    b8: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b9: atoms ['drv.motion.at_rest', 'kin.accel_longitudinal', 'prim.closest_approach_distance', 'prim.closest_approach_within'], derived []
    b10: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    b11: atoms ['rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived []

  How each span is written.
    b3/b8: the class of `s` is both admitted aggregates (traffic, vehicle), each as `ru_aggregate`.
    b1/b4: a device of kind `traffic_signal` that governs (`dev_governs`) a carrier `c` that `s`
      occupies (`rel_occupies`) and that enters the intersection `x` (`st_lane_enters`), and that
      shows `flashing_yellow_arrow(dir)` for some direction (`dev_traffic_signal_shows`, the four
      directions in one disjunction). The carrier is taken as `st.lane_enters` instructs: a lane
      (quantifier kind `lane`, which covers the kinds refining it), or a carrier of any travel-region
      kind only where no lane `s` occupies enters `x` (`approachUnderArrow`).
    b6: the record's applicability, two limbs, written as one `since`:
      ψ = (approach under the arrow) ∧ (¬ occupies(s, x) ∨ enters_region(s, x)),
      φ = occupies(s, x) ∧ ¬ enters_region(s, x),
      `since φ ψ`. At the current observation ψ is the first limb (on the carrier, footprint not
      overlapping x) or the entry observation itself; otherwise ψ held at an entry observation (the
      entry being read where the footprint first overlaps x while still on the carrier under the
      arrow) and s occupied x at every observation since without a new entry. φ excludes anchoring
      the `since` at an approach observation followed by an entry at which the arrow no longer
      showed: the record requires the arrow at the observation of entry.
    b10/b11: in the obligation, every road user `p` of the pedestrian aggregate other than `s`
      (`same` negated) whose footprint overlaps `x`, or overlaps a crosswalk `w` that
      `st_entrance_of` records as marking the entrance of a travel-region carrier `a` entering `x`
      (`st_lane_enters a x`). Lawfulness is read through that place (the record's observable reading).
    b9: no conflict while not granting precedence: not (closest approach within the horizon ∧ the
      distance then below the clearance ∧ s not at rest (drv.motion.at_rest at the halt tolerance) ∧
      s not decelerating at least the conflict response deceleration (accel ≤ −decel)).
    3c: the obligation restates the whole selection of `x` (the same `since` formula) and requires
      the duty at every intersection so selected.
  No choice beyond the record's words was made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_7a_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables. -/
def vX : Arg := .var "x"   -- the intersection
def vC : Arg := .var "c"   -- the approach carrier
def vL : Arg := .var "l"   -- a lane s occupies (the lane guard)
def vD : Arg := .var "d"   -- the signal head
def vP : Arg := .var "p"   -- a pedestrian
def vW : Arg := .var "w"   -- an adjacent crosswalk
def vA : Arg := .var "a"   -- the carrier whose entrance the crosswalk marks

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

def occupies (who r : Arg) : Formula := .atom "rel_occupies" [who, r] []
def entersX (c : Arg) : Formula := .atom "st_lane_enters" [c, vX] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- b1: the head shows a flashing yellow arrow, of any direction. -/
def flashingYellowArrow : Formula :=
  .or (.or (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_yellow_arrow(left)"] [])
           (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_yellow_arrow(right)"] []))
      (.or (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_yellow_arrow(straight)"] [])
           (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_yellow_arrow(u_turn)"] []))

/-- b4: `s` occupies carrier `c`, which enters `x`, and a head governing `c` shows the arrow. -/
def onCarrierUnderArrow : Formula :=
  .and (occupies vS vC)
    (.and (entersX vC)
      (.existsDevice (.lit "traffic_signal") "d"
        (.and (.atom "dev_governs" [vD, vC] []) flashingYellowArrow)))

/-- b4: the approach carriers as `st.lane_enters` takes them: a lane, or another travel-region
    carrier only where no lane `s` occupies enters `x`. -/
def approachUnderArrow : Formula :=
  .or (.existsRegion (.lit "lane") "c" onCarrierUnderArrow)
      (.and (.not (.existsRegion (.lit "lane") "l" (.and (occupies vS vL) (entersX vL))))
            (.existsRegion (.lit "travel_region") "c" onCarrierUnderArrow))

/-- b6: `s` enters `x` at this observation. -/
def entersIntersection : Formula := .derived "drv_position_enters_region" [vS, vX] []

/-- The selection of intersection `x` (free in `x`): on an approach carrier under the arrow with
    the footprint not overlapping `x`, or in `x` since an entry from such a carrier under the arrow. -/
def selection : Formula :=
  .since (.and (occupies vS vX) (.not entersIntersection))
         (.and approachUnderArrow (.or (.not (occupies vS vX)) entersIntersection))

/-- Applicability: b1 (trigger): 7. Where the signal is a flashing yellow turn arrow; b2 (condition): displayed alone or in combination with another signal; b4 (condition): facing the signal; b6 (trigger): enter the intersection; b10 (condition): to pedestrians; b11 (condition): lawfully within the intersection or an adjacent crosswalk -/
def applicability : Formula := .existsRegion (.lit "intersection") "x" selection

/-- b10/b11: `p` is a pedestrian other than `s` within `x` or an adjacent crosswalk of `x`. -/
def pedestrianWithin : Formula :=
  .and (.atom "ru_aggregate" [vP, .lit "DEF-NRS-484A-165::pedestrian"] [])
    (.and (.not (.same vP vS))
      (.or (occupies vP vX)
           (.existsRegion (.lit "crosswalk") "w"
             (.and (occupies vP vW)
               (.existsRegion (.lit "travel_region") "a"
                 (.and (.atom "st_entrance_of" [vW, vA] []) (.atom "st_lane_enters" [vA, vX] [])))))))

/-- b9: the circumstances of a danger of a crash, read by the closest approach of the centres. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vP] [pPedestrianCrossingConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vP] [pPedestrianCrossingConflictHorizon])
             .lt pPedestrianCrossingConflictClearance)

/-- b9: granting precedence: at rest, or slowing at least the conflict response deceleration. -/
def grantsPrecedence : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Obligation: b9 (obligation): must yield the right-of-way -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies selection
      (.forallUser "p"
        (.implies pedestrianWithin (.not (.and conflict (.not grantsPrecedence))))))

def rule : Rule :=
  { id := "NRS_484B_307_7a_o2"
    laws := ["NRS-484B-307-7a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The duty is the same whether the arrow is displayed alone or with another signal."]  -- the node's, verbatim; not yours to change
    narrowings := []
    purposes := [.deviceInstruction]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_307_7a_o2
