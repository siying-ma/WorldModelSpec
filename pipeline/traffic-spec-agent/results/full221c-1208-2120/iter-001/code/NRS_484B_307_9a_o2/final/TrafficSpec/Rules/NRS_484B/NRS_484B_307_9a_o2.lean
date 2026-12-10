/-
  NRS_484B_307_9a_o2 — NRS-484B-307-9a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): 9. Where the signal is a steady red with a green turn arrow:
    r1 (reference): (a) Except as otherwise provided in paragraph (b) [NRS-484B-307-9b],
    s1 (subject): vehicular traffic
    c1 (condition): facing the signal
    x1 (sibling): may enter the intersection only to make the movement indicated by the green turn arrow,
    o1 (obligation): but must yield the right-of-way
    c2 (condition): to pedestrians
    l1 (condition): lawfully
    c3 (condition): within an adjacent crosswalk
    c4 (condition): and to other traffic
    l2 (condition): lawfully
    c5 (condition): using the intersection.
    d1 (definitional): Drivers turning in the direction of the arrow are thereby advised that so long as the turn arrow is illuminated, oncoming or opposing traffic simultaneously faces a steady red signal.

  Elements (span → atoms, derived):
    t1: atoms ['dev.traffic_signal'], derived []
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c1: atoms ['dev.governs', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']
    o1: atoms ['kin.accel_longitudinal', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    c2: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    c3: atoms ['rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    c4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    c5: atoms ['rel.occupies', 'st.intersection'], derived []

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    r1: NRS_484B_307_9b cumulative map {'s': 's'} — witnesses no_effect_1_complied, no_effect_1_broken

  How each span is written:
    s1  `clsS`: s is of both admitted aggregates, traffic and vehicle ("vehicular traffic").
    t1  `steadyRedWithGreenTurnArrow h`: a head of kind traffic_signal (existsDevice) showing
        circular_red together with a green_arrow of direction left, right or u_turn
        (dev_traffic_signal_shows; the three directions are one enumeration in one disjunction).
    c1  `facing x`: some travel region c entering x (st_lane_enters c x) such that, since an
        observation j at which s overlapped c (rel_occupies) while a head h governing c (dev_governs)
        showed the combination, and at which s either did not overlap x (the approach; when j is
        the judged observation, s is on c outside x) or entered x (drv_position_enters_region),
        s has overlapped x at every later observation up to the judged one. This one `since` is
        exactly the record's two limbs: j = now with s outside x is the approach limb; j = now with
        an entry, or j earlier with continuous occupancy of x after it, is the within limb ("at its
        latest entry into x, or the observation before it": j is the entry, or the observation
        before the entry at which s was outside x). "Other than an intersection" is carried by
        st_lane_enters (only a carrier enters an intersection) and, for c = x, by s on c outside x
        being contradictory; no separate leaf is written for it.
    o1  `yields`: s at rest (drv_motion_at_rest, p.halt_speed_tolerance) or its longitudinal
        acceleration at most minus p.conflict_response_deceleration.
        `danger u`: the closest approach of s and u within the horizon to a centre distance below
        the clearance (prim_closest_approach_within/_distance), with the pedestrian-crossing
        parameters where u is of the pedestrian aggregate and the conflict parameters otherwise.
    c2,c3,l1  `owedAtCrosswalk u x`: u of the pedestrian aggregate overlapping a crosswalk k that
        marks the entrance (st_entrance_of) of a travel region c' entering x (st_lane_enters),
        with asm.lawful_presence_in_adjacent_crosswalk.
    c4,c5,l2  `owedInIntersection u x`: u of the traffic aggregate overlapping x, with
        asm.lawful_use_of_intersection.
    Obligation: for every road user u other than s (`.same`), if for some intersection x that s
    faces as in the applicability (the whole selection rewritten, rule 3c) u is owed a yield there
    and u is in danger with s, then s yields.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_9a_o2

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

def aggTraffic : Arg := .lit "DEF-NRS-484A-285::traffic"
def aggVehicle : Arg := .lit "DEF-NRS-484A-320::vehicle"
def aggPedestrian : Arg := .lit "DEF-NRS-484A-165::pedestrian"

def occupies (who r : String) : Formula := .atom "rel_occupies" [.var who, .var r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, aggTraffic] []) (.atom "ru_aggregate" [vS, aggVehicle] [])

/-- t1: head `h` shows a steady red with a green turn arrow (left, right or u_turn). -/
def steadyRedWithGreenTurnArrow (h : String) : Formula :=
  .and (.atom "dev_traffic_signal_shows" [.var h, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [.var h, .lit "green_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var h, .lit "green_arrow(right)"] [])
        (.atom "dev_traffic_signal_shows" [.var h, .lit "green_arrow(u_turn)"] [])))

/-- s overlaps carrier `c`, which a head showing the combination governs. -/
def onSignalledCarrier (c : String) : Formula :=
  .and (occupies "s" c)
    (.existsDevice (.lit "traffic_signal") "h"
      (.and (.atom "dev_governs" [.var "h", .var c] []) (steadyRedWithGreenTurnArrow "h")))

/-- c1 with t1: s faces the combination at intersection `x` — on an approach carrier outside `x`,
    or within `x` having been on such a carrier at its latest entry or the observation before it. -/
def facing (x : String) : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "st_lane_enters" [.var "c", .var x] [])
      (.since (occupies "s" x)
        (.and (.or (.derived "drv_position_enters_region" [vS, .var x] []) (.not (occupies "s" x)))
          (onSignalledCarrier "c"))))

/-- c2, c3, l1: `u` a pedestrian within a crosswalk marking the entrance of a carrier entering `x`. -/
def owedAtCrosswalk (u x : String) : Formula :=
  .and (.atom "ru_aggregate" [.var u, aggPedestrian] [])
    (.and
      (.existsRegion (.lit "crosswalk") "k"
        (.and (occupies u "k")
          (.existsRegion (.lit "travel_region") "e"
            (.and (.atom "st_entrance_of" [.var "k", .var "e"] [])
              (.atom "st_lane_enters" [.var "e", .var x] [])))))
      (.asm "asm.lawful_presence_in_adjacent_crosswalk"))

/-- c4, c5, l2: `u` of the traffic aggregate within `x`. -/
def owedInIntersection (u x : String) : Formula :=
  .and (.atom "ru_aggregate" [.var u, aggTraffic] [])
    (.and (occupies u x) (.asm "asm.lawful_use_of_intersection"))

/-- The closest approach of s and `u` within `horizon`, to a centre distance below `clearance`. -/
def closesBelow (u : String) (horizon clearance : Term) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var u] [horizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, .var u] [horizon]) .lt clearance)

/-- o1: the danger of a crash, by the pedestrian-crossing parameters where `u` is a pedestrian
    and by the conflict parameters otherwise. -/
def danger (u : String) : Formula :=
  .or
    (.and (.atom "ru_aggregate" [.var u, aggPedestrian] [])
      (closesBelow u pPedestrianCrossingConflictHorizon pPedestrianCrossingConflictClearance))
    (.and (.not (.atom "ru_aggregate" [.var u, aggPedestrian] []))
      (closesBelow u pConflictHorizon pConflictClearance))

/-- o1: precedence granted — at rest, or decelerating at least at the response deceleration. -/
def yields : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Applicability: t1 (trigger): 9. Where the signal is a steady red with a green turn arrow:; c1 (condition): facing the signal; c2 (condition): to pedestrians; l1 (condition): lawfully; c3 (condition): within an adjacent crosswalk; c4 (condition): and to other traffic; l2 (condition): lawfully; c5 (condition): using the intersection. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" (facing "x")

/-- Obligation: o1 (obligation): but must yield the right-of-way -/
def obligation : Formula :=
  .forallUser "u"
    (.implies
      (.and (.not (.same (.var "u") vS))
        (.and
          (.existsRegion (.lit "intersection") "x"
            (.and (facing "x") (.or (owedAtCrosswalk "u" "x") (owedInIntersection "u" "x"))))
          (danger "u")))
      yields)

def rule : Rule :=
  { id := "NRS_484B_307_9a_o2"
    laws := ["NRS-484B-307-9a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.lawful_presence_in_adjacent_crosswalk", "asm.lawful_use_of_intersection"]
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The sentence advises drivers of what opposing traffic faces; it permits, requires and forbids nothing and states no condition of the duty."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_9a_o2
