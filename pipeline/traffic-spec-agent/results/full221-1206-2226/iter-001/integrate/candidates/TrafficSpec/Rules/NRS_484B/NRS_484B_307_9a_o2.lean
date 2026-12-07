/-
  NRS_484B_307_9a_o2 — NRS-484B-307-9a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): 9. Where the signal is a steady red with a green turn arrow:
    t2 (sibling): (a) Except as otherwise provided in paragraph (b) [NRS-484B-307-9b],
    t3 (subject): vehicular traffic
    t4 (condition): facing the signal
    t5 (sibling): may enter the intersection only to make the movement indicated by the green turn arrow,
    t6 (obligation): but must yield
    t7 (standard): the right-of-way
    t8 (condition): to pedestrians
    t9 (condition): lawfully
    t10 (condition): within an adjacent crosswalk
    t11 (condition): and to other traffic
    t12 (condition): lawfully
    t13 (condition): using the intersection.
    t14 (condition): Drivers turning in the direction of the arrow are thereby advised that so long as the turn arrow is illuminated, oncoming or opposing traffic simultaneously faces a steady red signal.

  Elements (span → atoms, derived):
    t1: atoms ['dev.traffic_signal'], derived []
    t3: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t4: atoms ['dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    t6: atoms ['kin.accel_longitudinal'], derived ['drv.motion.at_rest']
    t8: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    t10: atoms ['rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived []
    t11: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    t13: atoms ['rel.occupies', 'st.intersection'], derived []

  How each span is written:
    t3: the subject class is both admitted aggregates (traffic and vehicle), `ru_aggregate`.
    t1 + t4: `facing x` — some travel region c (quantifier kind `travel_region`) entering
        intersection x (`st_lane_enters c x`, x bound by an `intersection` quantifier), governed
        (`dev_governs d c`) by a traffic signal head d (`traffic_signal` device quantifier), with
        s occupying x at every observation since one at which s occupied c while d displayed
        circular_red together with a green turn arrow:
        `.since (rel_occupies s x) (rel_occupies s c ∧ steadyRedWithArrow d)`. Core's `since` is
        `ψ ∨ (φ ∧ since')`, so this is both limbs of the record's applicability: s occupying c now
        while the head so displays (ψ now), or occupying x having entered it from c while the head
        so displayed. "Green turn arrow" is the green_arrow indication in a turning direction:
        green_arrow(left), green_arrow(right), green_arrow(u_turn) (a straight-through arrow is
        no turn arrow); the three spellings are one leaf.
    Applicability: some intersection x such that `facing x`.
    Obligation (t6, t7, t8–t13): for every intersection x with `facing x` (the applicability's whole
        selection, written again, rule 3c; every such x owes the duty):
        - every road user p of the pedestrian aggregate (t8) occupying a crosswalk w (t10) that is
          recorded as marking the entrance of a travel region a entering x
          (`st_entrance_of w a ∧ st_lane_enters a x`), that complies with the rules that bind it
          (t9, `.lawful .every "p"`), and whose centre approaches s's within
          p.pedestrian_crossing_conflict_horizon to a closest-approach distance below
          p.pedestrian_crossing_conflict_clearance (t7), and
        - every road user o of the traffic aggregate (t11) other than s (`not same`), occupying x
          (t13), complying with the rules that bind it (t12, `.lawful .every "o"`), whose centre
          approaches s's within p.conflict_horizon to below p.conflict_clearance (t7),
        requires s at rest (`drv_motion_at_rest`, p.halt_speed_tolerance) or its longitudinal
        acceleration at most minus p.conflict_response_deceleration (t6).
    t14: residue (the node's).
    Purpose: device_instruction.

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

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit aggTraffic] [])
       (.atom "ru_aggregate" [vS, .lit aggVehicle] [])

/-- t1: head `d` displays a steady red together with a green turn arrow. -/
def steadyRedWithArrow (d : String) : Formula :=
  .and (.atom "dev_traffic_signal_shows" [.var d, .lit "circular_red"] [])
       (.or (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "green_arrow(left)"] [])
                 (.atom "dev_traffic_signal_shows" [.var d, .lit "green_arrow(right)"] []))
            (.atom "dev_traffic_signal_shows" [.var d, .lit "green_arrow(u_turn)"] []))

/-- t1 + t4: s faces the signal at intersection `x` — it occupies an approach carrier `c` of `x`
    governed by a head showing a steady red with a green turn arrow, or occupies `x` having
    entered it from such a carrier while its head so displayed. -/
def facing (x : String) : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "st_lane_enters" [.var "c", .var x] [])
      (.existsDevice (.lit "traffic_signal") "d"
        (.and (.atom "dev_governs" [.var "d", .var "c"] [])
          (.since (.atom "rel_occupies" [vS, .var x] [])
            (.and (.atom "rel_occupies" [vS, .var "c"] []) (steadyRedWithArrow "d"))))))

/-- Applicability: t1 (trigger), t3 (subject), t4 (condition). -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" (facing "x")

/-- t6: the subject grants precedence — at rest, or decelerating at least the response deceleration. -/
def yields : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- t10: `p` is within a crosswalk adjacent to `x` (one marking the entrance of a carrier entering `x`). -/
def inAdjacentCrosswalk (p x : String) : Formula :=
  .existsRegion (.lit "crosswalk") "w"
    (.and (.atom "rel_occupies" [.var p, .var "w"] [])
      (.existsRegion (.lit "travel_region") "a"
        (.and (.atom "st_entrance_of" [.var "w", .var "a"] [])
              (.atom "st_lane_enters" [.var "a", .var x] []))))

/-- t7: danger of a crash between s and road user `u`, under the horizon and the clearance given. -/
def conflict (u : String) (horizon clearance : Term) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var u] [horizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, .var u] [horizon]) .lt clearance)

/-- t8–t10 with t7: pedestrians lawfully within an adjacent crosswalk. -/
def towardPedestrians (x : String) : Formula :=
  .forallUser "p"
    (.implies
      (.and (.and (.and (.atom "ru_aggregate" [.var "p", .lit aggPedestrian] [])
                        (inAdjacentCrosswalk "p" x))
                  (.lawful .every "p"))
            (conflict "p" pPedestrianCrossingConflictHorizon pPedestrianCrossingConflictClearance))
      yields)

/-- t11–t13 with t7: other traffic lawfully using the intersection. -/
def towardOtherTraffic (x : String) : Formula :=
  .forallUser "o"
    (.implies
      (.and (.and (.and (.and (.atom "ru_aggregate" [.var "o", .lit aggTraffic] [])
                              (.not (.same vS (.var "o"))))
                        (.atom "rel_occupies" [.var "o", .var x] []))
                  (.lawful .every "o"))
            (conflict "o" pConflictHorizon pConflictClearance))
      yields)

/-- Obligation: t6 (obligation): but must yield; t7 (standard): the right-of-way -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies (facing "x")
      (.and (towardPedestrians "x") (towardOtherTraffic "x")))

def rule : Rule :=
  { id := "NRS_484B_307_9a_o2"
    laws := ["NRS-484B-307-9a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "the right-of-way: DEF-NRS-484A-210 'the right of one vehicle or pedestrian to proceed in a lawful manner in preference to another vehicle or pedestrian approaching under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other'"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.pedestrian_crossing_conflict_clearance", "p.pedestrian_crossing_conflict_horizon", "p.conflict_clearance", "p.conflict_horizon", "p.conflict_response_deceleration", "p.halt_speed_tolerance"]
          convention := "traffic-conflict technique: a danger of a crash exists where, under constant velocities, the two centres approach within the time-to-collision horizon to below the conflict clearance (pedestrian clearance and horizon for a pedestrian, vehicle ones for other traffic); precedence is granted by being at rest or decelerating at least the conflict response deceleration"
          surrogate := false } ]
    residues := ["An advisory statement to drivers about what opposing traffic faces; it imposes no duty and no condition, so the rule is the same with or without it."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_9a_o2
