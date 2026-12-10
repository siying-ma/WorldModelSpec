/-
  NRS_484B_307_3a — NRS-484B-307-3a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): 3. Where the signal is circular green with a green turn arrow:
    s1 (subject): (a) Vehicular traffic
    c1 (condition): facing the signal
    p1 (permission): may proceed to make the movement indicated by the green turn arrow or such other movement as is permitted by the circular green signal,
    s2 (subject): but the traffic
    o1 (obligation): must yield the right-of-way
    c2 (condition): to pedestrians
    l1 (condition): lawfully
    c3 (condition): within an adjacent crosswalk
    c4 (condition): and to other traffic
    l2 (condition): lawfully
    c5 (condition): using the intersection
    c6 (condition): at the time the signal is exhibited.
    d1 (definitional): Drivers turning in the direction of the arrow when displayed with the circular green are thereby advised that so long as a turn arrow is illuminated, oncoming or opposing traffic simultaneously faces a steady red signal.

  Elements (span → atoms, derived):
    t1: atoms ['dev.traffic_signal'], derived []
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c1: atoms ['dev.governs', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']
    p1: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    s2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    o1: atoms ['kin.accel_longitudinal', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    c2: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    c3: atoms ['rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    c4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    c5: atoms ['rel.occupies', 'st.intersection'], derived []
    c6: atoms ['dev.traffic_signal', 'dev.governs'], derived []

  How each span is written:
    s1/s2: clsS = traffic ∧ vehicle aggregates of s.
    t1:    `display` — head h shows circular_green and a green_arrow of direction left, right or
           u_turn (one atom, three spellings).
    c1/p1: `selection` — x an intersection, c a travel region with st_lane_enters(c, x) and
           dev_governs(h, c); `facing` is one strict `since`: the approach (s on c, not on x, h
           displaying) or, s on x, its latest entry (drv.position.enters_region on x while on c) or
           the observation before it (s on c, outside x) under that display. "c other than an
           intersection" is carried by st_lane_enters, which only a carrier records.
    o1:    `conflict` (prim.closest_approach_within / _distance) and `yields` (drv.motion.at_rest or
           kin.accel_longitudinal ≤ −p.conflict_response_deceleration).
    c2/l1/c3: u of the pedestrian aggregate, the assumption, u's footprint on a crosswalk k marking
           (st_entrance_of) the entrance of a travel region c2 entering x.
    c4/l2/c5: u of the traffic aggregate, the assumption, u's footprint on x.
    c6:    `protectedAtOnset` — c2–c5 held at the latest rise of `display` (strict `since` over
           "no later rise").
    The obligation rebinds x, c, h with the whole selection and requires the yield for every other
    road user so protected that is in conflict with s; the pedestrian-crossing bounds are selected
    where u is of the pedestrian aggregate. No narrowing was chosen.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_3a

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

/-- Quantified variables: the intersection, the carrier entering it, the head governing the
    carrier, another road user, a crosswalk and the carrier whose entrance it marks. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vH : Arg := .var "h"
def vU : Arg := .var "u"
def vK : Arg := .var "k"
def vC2 : Arg := .var "c2"

/-- s1/s2/c2/c4: the admitted aggregates. -/
def traffic (a : Arg) : Formula := .atom "ru_aggregate" [a, .lit "DEF-NRS-484A-285::traffic"] []
def vehicle (a : Arg) : Formula := .atom "ru_aggregate" [a, .lit "DEF-NRS-484A-320::vehicle"] []
def pedestrian (a : Arg) : Formula := .atom "ru_aggregate" [a, .lit "DEF-NRS-484A-165::pedestrian"] []

def occ (a r : Arg) : Formula := .atom "rel_occupies" [a, r] []

/-- t1: head h displays circular green together with a green turn arrow (left, right or u-turn). -/
def shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [vH, .lit i] []
def display : Formula :=
  .and (shows "circular_green")
    (.or (shows "green_arrow(left)") (.or (shows "green_arrow(right)") (shows "green_arrow(u_turn)")))

/-- c1: c is a carrier entering x, governed by h. -/
def carrier : Formula :=
  .and (.atom "st_lane_enters" [vC, vX] []) (.atom "dev_governs" [vH, vC] [])

/-- c1/p1: s faces h. `since` is strict (ψ at some observation j, φ at every one after j up to now):
    - ψ now with s outside x: the approach (s on c, not on x, h displaying the combination);
    - ψ now through the entry: s enters x now while on c under that display;
    - otherwise s has stayed on x since the latest entry, at which (or at the observation before
      which, s then outside x) it was on c under that display. -/
def facing : Formula :=
  .since (occ vS vX)
    (.and (occ vS vC)
      (.and display (.or (.derived "drv_position_enters_region" [vS, vX] []) (.not (occ vS vX)))))

/-- The whole selection of x, c and h. -/
def selection : Formula := .and carrier facing

/-- c2/l1/c3 and c4/l2/c5: u is a pedestrian within a crosswalk marking the entrance of a carrier
    entering x, or traffic within x. -/
def protectedHere : Formula :=
  .or
    (.and (pedestrian vU)
      (.and (.asm "asm.lawful_presence_in_adjacent_crosswalk")
        (.existsRegion (.lit "crosswalk") "k"
          (.and (occ vU vK)
            (.existsRegion (.lit "travel_region") "c2"
              (.and (.atom "st_entrance_of" [vK, vC2] []) (.atom "st_lane_enters" [vC2, vX] [])))))))
    (.and (traffic vU) (.and (.asm "asm.lawful_use_of_intersection") (occ vU vX)))

/-- c6: at the latest onset of the display by h (a rise, no later rise up to now), u was there. -/
def protectedAtOnset : Formula :=
  .since (.not (.rises display)) (.and (.rises display) protectedHere)

/-- o1 (danger): u approaches s within the conflict horizon to below the conflict clearance; the
    pedestrian-crossing pair of bounds where u is of the pedestrian aggregate. -/
def approachBelow (horizon clearance : Term) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vU] [horizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [horizon]) .lt clearance)
def conflict : Formula :=
  .or (.and (pedestrian vU) (approachBelow pPedestrianCrossingConflictHorizon pPedestrianCrossingConflictClearance))
      (.and (.not (pedestrian vU)) (approachBelow pConflictHorizon pConflictClearance))

/-- o1 (precedence): s at rest, or decelerating at least at the response deceleration. -/
def yields : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .and (traffic vS) (vehicle vS)

/-- Applicability: t1, c1, p1 — s faces a head displaying circular green with a green turn arrow. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (.existsDevice (.lit "traffic_signal") "h" selection))

/-- Obligation: o1 with c2–c6, over the same selection of x, c and h. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.forallDevice (.lit "traffic_signal") "h"
        (.implies selection
          (.forallUser "u"
            (.implies (.and (.not (.same vU vS)) (.and protectedAtOnset conflict)) yields)))))

def rule : Rule :=
  { id := "NRS_484B_307_3a"
    laws := ["NRS-484B-307-3a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.lawful_presence_in_adjacent_crosswalk", "asm.lawful_use_of_intersection"]
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The sentence advises drivers of what opposing traffic faces; it permits, requires and forbids nothing and states no condition of the duty."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_307_3a
