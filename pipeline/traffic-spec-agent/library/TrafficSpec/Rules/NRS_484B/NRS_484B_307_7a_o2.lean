/-
  NRS_484B_307_7a_o2 — NRS-484B-307-7a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): 7. Where the signal is a flashing yellow turn arrow, displayed alone or in combination with another signal:
    s1 (subject): (a) Vehicular traffic
    c1 (condition): facing the signal
    x1 (sibling): is permitted to cautiously enter the intersection only to make the movement indicated by the arrow signal, or other such movement as is permitted by other signal indications displayed at the same time.
    s2 (subject): Such vehicular traffic
    o1 (obligation): must yield the right-of-way
    c2 (condition): to pedestrians
    l1 (condition): lawfully
    c3 (condition): within the intersection or an adjacent crosswalk
    c4 (condition): and yield the right-of-way to other traffic
    l2 (condition): lawfully
    c6 (condition): within the intersection.

  Elements (span → atoms, derived):
    t1: atoms ['dev.traffic_signal'], derived []
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c1: atoms ['dev.governs', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']
    s2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    o1: atoms ['kin.accel_longitudinal', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    c2: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    c3: atoms ['rel.occupies', 'st.intersection', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.travel_region'], derived []
    c4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    c6: atoms ['rel.occupies', 'st.intersection'], derived []

  How each span is written:
    s1/s2: the class of `s` is the conjunction of the two admitted aggregates ("vehicular
      traffic": traffic that is a vehicle).
    t1: `dev_traffic_signal_shows h flashing_yellow_arrow(left|right|u_turn)` on a head `h`
      bound by `existsDevice traffic_signal` (other states may be shown beside it).
    c1: some `x` (`existsRegion intersection`) faced either on approach — `s` overlaps a
      travel region `c` (`existsRegion travel_region`), not an intersection (`st_intersection`),
      that enters `x` (`st_lane_enters`), governed by `h` (`dev_governs`), and does not overlap
      `x` — or within — `s` has overlapped `x` continuously since its latest entry
      (`drv_position_enters_region`), at which or at the observation before which that carrier
      condition held: `since (occupies s x) (enters s x ∧ since (enters s x) Q)`; the inner
      `since` over the entry event reaches exactly the entry and the observation before it.
    o1: yielding is `drv_motion_at_rest s (p.halt_speed_tolerance)` or
      `kin_accel_longitudinal s ≤ -p.conflict_response_deceleration`; the danger of a crash is
      `prim_closest_approach_within s u` with the closest-approach centre distance below the
      clearance.
    c2/l1/c3: `u` of the pedestrian aggregate, `.asm` of lawful presence, within `x` or within a
      crosswalk `k` (`existsRegion crosswalk`) marking the entrance (`st_entrance_of k a`) of a
      travel region `a` entering `x` (`st_lane_enters a x`); pedestrian-crossing horizon and
      clearance.
    c4/l2/c6: `u` of the traffic aggregate and, as the record's "otherwise" puts it, not of the
      pedestrian aggregate (a pedestrian is traffic too, and is held to the pedestrian bounds),
      `.asm` of lawful use, within `x`; the conflict horizon and clearance.
    Obligation: the applicability's whole selection of `x` is written again (`facingAt`), and
      every road user `u` other than `s` in either conflict is yielded to (`forallUser`).
    x1 is a sibling span, not carried here. No narrowing was chosen.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_7a_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vH : Arg := .var "h"
def vU : Arg := .var "u"
def vK : Arg := .var "k"
def vA : Arg := .var "a"

def aggTraffic : Arg := .lit "DEF-NRS-484A-285::traffic"
def aggVehicle : Arg := .lit "DEF-NRS-484A-320::vehicle"
def aggPedestrian : Arg := .lit "DEF-NRS-484A-165::pedestrian"

def occupies (who r : Arg) : Formula := .atom "rel_occupies" [who, r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle
    ("vehicular traffic": traffic that is a vehicle). -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, aggTraffic] []) (.atom "ru_aggregate" [vS, aggVehicle] [])

/-- t1: head `h` displays a flashing yellow turn arrow (left, right or u_turn), with or without
    other states. -/
def flashingYellowTurnArrow : Formula :=
  .or (.atom "dev_traffic_signal_shows" [vH, .lit "flashing_yellow_arrow(left)"] [])
    (.or (.atom "dev_traffic_signal_shows" [vH, .lit "flashing_yellow_arrow(right)"] [])
         (.atom "dev_traffic_signal_shows" [vH, .lit "flashing_yellow_arrow(u_turn)"] []))

/-- c1 (carrier part): `s` overlaps a travel region `c`, other than an intersection, that enters
    `x`, governed by a traffic signal head `h` displaying the arrow (t1). -/
def facesArrowOnCarrier : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occupies vS vC)
      (.and (.not (.atom "st_intersection" [vC] []))
        (.and (.atom "st_lane_enters" [vC, vX] [])
          (.existsDevice (.lit "traffic_signal") "h"
            (.and (.atom "dev_governs" [vH, vC] []) flashingYellowTurnArrow)))))

/-- c1, approach: on such a carrier and not overlapping `x`. -/
def facingApproach : Formula :=
  .and facesArrowOnCarrier (.not (occupies vS vX))

/-- c1, within: `s` overlaps `x` continuously since its latest entry into `x`
    (drv.position.enters_region), at which, or at the observation before which, it faced the
    arrow on such a carrier. `since (enters s x) Q` at the entry is Q at the entry or at the
    observation just before it (the entry is an event, false at the observation before). -/
def facingWithin : Formula :=
  .since (occupies vS vX)
    (.and (.derived "drv_position_enters_region" [vS, vX] [])
      (.since (.derived "drv_position_enters_region" [vS, vX] []) facesArrowOnCarrier))

/-- The whole selection of the intersection `x` the subject faces the arrow at. -/
def facingAt : Formula := .or facingApproach facingWithin

/-- Applicability: t1, s1, c1 — `s` faces a head displaying a flashing yellow turn arrow at some
    intersection `x`. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" facingAt

/-- c2, l1, c3: `u` of the pedestrian aggregate, within `x` or within a crosswalk `k` marking the
    entrance of a travel region `a` entering `x` (lawfulness assumed), approaching `s` within the
    pedestrian crossing conflict horizon to below the pedestrian crossing conflict clearance. -/
def pedestrianConflict : Formula :=
  .and (.atom "ru_aggregate" [vU, aggPedestrian] [])
    (.and (.asm "asm.lawful_presence_in_intersection_or_adjacent_crosswalk")
      (.and
        (.or (occupies vU vX)
          (.existsRegion (.lit "crosswalk") "k"
            (.and (occupies vU vK)
              (.existsRegion (.lit "travel_region") "a"
                (.and (.atom "st_entrance_of" [vK, vA] []) (.atom "st_lane_enters" [vA, vX] []))))))
        (.and (.derived "prim_closest_approach_within" [vS, vU] [pPedestrianCrossingConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pPedestrianCrossingConflictHorizon])
            .lt pPedestrianCrossingConflictClearance))))

/-- c4, l2, c6: `u` of the traffic aggregate (and not of the pedestrian aggregate: "otherwise"),
    within `x` (lawful use assumed), approaching `s` within the conflict horizon to below the
    conflict clearance. -/
def trafficConflict : Formula :=
  .and (.atom "ru_aggregate" [vU, aggTraffic] [])
    (.and (.not (.atom "ru_aggregate" [vU, aggPedestrian] []))
      (.and (.asm "asm.lawful_use_of_intersection")
        (.and (occupies vU vX)
          (.and (.derived "prim_closest_approach_within" [vS, vU] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pConflictHorizon])
              .lt pConflictClearance)))))

/-- o1: yielding — at rest or decelerating at least at the conflict response deceleration. -/
def yields : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Obligation: o1 — at every intersection `x` of the applicability's whole selection, every
    other road user in conflict as c2/c3 or c4/c6 state is yielded to. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies facingAt
      (.forallUser "u"
        (.implies (.and (.not (.same vU vS)) (.or pedestrianConflict trafficConflict)) yields)))

def rule : Rule :=
  { id := "NRS_484B_307_7a_o2"
    laws := ["NRS-484B-307-7a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.lawful_presence_in_intersection_or_adjacent_crosswalk", "asm.lawful_use_of_intersection"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_307_7a_o2
