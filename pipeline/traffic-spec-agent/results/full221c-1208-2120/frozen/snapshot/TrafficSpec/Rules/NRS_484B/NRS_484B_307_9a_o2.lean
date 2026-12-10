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

  Compositions (span → node, as, map):
    r1: NRS_484B_307_9b as exception map {'s': 's'}

  How each span is written:
    s1: the binder class is membership of both admitted aggregates, traffic and vehicle
        ("vehicular traffic"), as the applicability states ("of the traffic and vehicle aggregates").
    t1 + c1: `facing` (an intersection x selected by `selection`): a traffic signal head h
        (`existsDevice traffic_signal`) governing a travel region c (`dev_governs`) displays
        circular_red together with a green_arrow of direction left, right or u_turn
        (`dev_traffic_signal_shows`), and s's footprint overlaps c (`rel_occupies`), c entering x
        (`st_lane_enters`). An intersection region is never recorded as entering an intersection,
        and a head governing only a carrier does not govern x, so c is a carrier other than x.
        Both limbs of the applicability are one `since`:
          since (rel_occupies s x) (facing(x) ∧ (enters_region s x ∨ ¬ rel_occupies s x)).
        Where s does not overlap x now, `since` can only be satisfied now, and reduces to
        facing(x) with s outside x: the approach limb. Where s overlaps x now, the right side held
        at an observation j with s in x at every observation after it: either j is an entry into x
        (drv.position.enters_region) at which s overlapped such a carrier c, or s was outside x at
        j, overlapping c, and the entry is j+1 — the observation before the latest entry. As s has
        stayed in x since, that entry is the latest one: the within limb.
    r1: the composition is `exception` with the case `proceed_on_unchanging_red_arrow` of
        NRS_484B_307_9b; the record's obligation states it meets the duty ("The duty is also met at
        an observation at which the case ... holds"), so it is written as
        `.or <yield duty> (.ruleCase ...)` in the obligation: its holding can only remove a
        violation.
    o1 + c2..c5 + l1, l2: the obligation selects x again with the whole selection of the
        applicability (`selection`: x, c and h rebound), and for every road user u other than s:
        (pedestrian aggregate ∧ footprint within a crosswalk k marking the entrance
        (`st_entrance_of`) of a travel region a entering x (`st_lane_enters`) ∧
        asm.lawful_presence_in_adjacent_crosswalk) or (traffic aggregate ∧ footprint within x ∧
        asm.lawful_use_of_intersection), and approaching s in conflict — the pedestrian horizon and
        clearance where u is of the pedestrian aggregate, the general ones otherwise — requires s
        at rest (drv.motion.at_rest, p.halt_speed_tolerance) or its longitudinal acceleration at
        most minus p.conflict_response_deceleration. The horizon of a primitive is a constant term,
        so the two threshold pairs are two limbs selected by the pedestrian aggregate.
    x1: sibling, not this node. d1: residue.

  No choice beyond the record's words was made: no narrowing is declared.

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

def aggTraffic : String := "DEF-NRS-484A-285::traffic"
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggPedestrian : String := "DEF-NRS-484A-165::pedestrian"

def member (who : Arg) (agg : String) : Formula := .atom "ru_aggregate" [who, .lit agg] []

def occupies (who : Arg) (r : String) : Formula := .atom "rel_occupies" [who, .var r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .and (member vS aggTraffic) (member vS aggVehicle)

/-- t1: the head `h` displays a steady red with a green turn arrow. -/
def redWithGreenTurnArrow : Formula :=
  .and (.atom "dev_traffic_signal_shows" [.var "h", .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [.var "h", .lit "green_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var "h", .lit "green_arrow(right)"] [])
        (.atom "dev_traffic_signal_shows" [.var "h", .lit "green_arrow(u_turn)"] [])))

/-- c1 at one observation: s overlaps a travel region c entering x, governed by a head h
    displaying the combination. -/
def facing : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occupies vS "c")
      (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
        (.existsDevice (.lit "traffic_signal") "h"
          (.and (.atom "dev_governs" [.var "h", .var "c"] []) redWithGreenTurnArrow))))

/-- The whole selection of x (t1, c1): approaching x through such a carrier, or within x having,
    at the latest entry or the observation before it, overlapped such a carrier. -/
def selection : Formula :=
  .since (occupies vS "x")
    (.and facing
      (.or (.derived "drv_position_enters_region" [vS, .var "x"] [])
        (.not (occupies vS "x"))))

/-- Applicability: t1, s1 (through the class), c1. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" selection

/-- c2, l1, c3: a pedestrian lawfully within a crosswalk marking the entrance of a travel region
    entering x. -/
def pedestrianInAdjacentCrosswalk : Formula :=
  .and (member (.var "u") aggPedestrian)
    (.and (.existsRegion (.lit "crosswalk") "k"
        (.and (occupies (.var "u") "k")
          (.existsRegion (.lit "travel_region") "a"
            (.and (.atom "st_entrance_of" [.var "k", .var "a"] [])
              (.atom "st_lane_enters" [.var "a", .var "x"] [])))))
      (.asm "asm.lawful_presence_in_adjacent_crosswalk"))

/-- c4, l2, c5: other traffic lawfully using the intersection. -/
def trafficUsingIntersection : Formula :=
  .and (member (.var "u") aggTraffic)
    (.and (occupies (.var "u") "x") (.asm "asm.lawful_use_of_intersection"))

/-- o1 (danger): u approaches s within the conflict horizon below the conflict clearance; the
    pedestrian figures where u is of the pedestrian aggregate. -/
def conflict : Formula :=
  .or
    (.and (member (.var "u") aggPedestrian)
      (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pPedestrianCrossingConflictHorizon])
        (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pPedestrianCrossingConflictHorizon])
          .lt pPedestrianCrossingConflictClearance)))
    (.and (.not (member (.var "u") aggPedestrian))
      (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
        (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
          .lt pConflictClearance)))

/-- o1 (precedence): at rest, or decelerating at least the response deceleration. -/
def yields : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- The yield duty at every intersection the applicability selects. -/
def yieldDuty : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies selection
      (.forallUser "u"
        (.implies
          (.and (.not (.same (.var "u") vS))
            (.and (.or pedestrianInAdjacentCrosswalk trafficUsingIntersection) conflict))
          yields)))

/-- Obligation: o1, with r1's case of NRS_484B_307_9b meeting the duty. -/
def obligation : Formula :=
  .or yieldDuty
    (.ruleCase "NRS_484B_307_9b" "proceed_on_unchanging_red_arrow" [("s", "s")])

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
