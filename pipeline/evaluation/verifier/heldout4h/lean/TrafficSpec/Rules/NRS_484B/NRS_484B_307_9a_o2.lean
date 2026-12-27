/-
  NRS_484B_307_9a_o2 — NRS-484B-307-9a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    j1 (trigger): 9. Where the signal is a steady red with a green turn arrow
    j2 (sibling): (a) Except as otherwise provided in paragraph (b) [NRS-484B-307-9b]
    j3 (subject): vehicular traffic
    j4 (condition): facing the signal
    j5 (trigger): may enter the intersection
    j6 (sibling): only to make the movement indicated by the green turn arrow
    j7 (obligation): but must yield the right-of-way
    j8 (condition): to pedestrians
    j9 (condition): lawfully within an adjacent crosswalk
    j10 (condition): and to other traffic
    j11 (condition): lawfully using the intersection
    j12 (definitional): Drivers turning in the direction of the arrow are thereby advised that so long as the turn arrow is illuminated, oncoming or opposing traffic simultaneously faces a steady red signal

  Elements (span → atoms, derived):
    j1: atoms ['dev.traffic_signal'], derived []
    j3: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    j4: atoms ['dev.governs', 'rel.occupies', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    j5: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    j7: atoms ['drv.motion.at_rest', 'kin.accel_longitudinal', 'prim.closest_approach_distance', 'prim.closest_approach_within'], derived []
    j8: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    j9: atoms ['rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.travel_region'], derived []
    j10: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    j11: atoms ['rel.occupies', 'st.intersection'], derived []

  How each span is written:
    j3  `clsS`: s is of both admitted aggregates (traffic, vehicle).
    j1  `redWithGreenArrow c`: some traffic-signal head (quantifier kind `traffic_signal`) governing
        carrier c (dev_governs) shows circular_red together with a green_arrow; the record says "a
        green_arrow", so every direction the enumeration has is a disjunct (one leaf).
    j4  `approachUnderArrow`: a travel region c that s occupies and that enters x (st_lane_enters),
        whose heads show the indication, and which is a lane (a lane quantifier naming c itself) or,
        where it is not, no lane s occupies enters x (the st.lane_enters guard of the record).
    j5  `selected x`: either s approaches through such a carrier with its footprint not on x, or
        (`since`) s has occupied x at every observation since an observation at which it entered x
        (drv_position_enters_region) while approaching through such a carrier — the record's two
        limbs. `since` includes the present observation, so the entry observation itself counts.
        Applicability: some intersection x is so selected.
    j7  obligation: for every intersection x selected again by the same `selected` (rule 3c), every
        road user o other than s that is a target (j8–j11) does not approach s within the horizon
        to a closest-approach centre distance below the clearance while s neither is at rest
        (drv_motion_at_rest, p.halt_speed_tolerance) nor decelerates by at least
        p.conflict_response_deceleration (kin_accel_longitudinal ≤ −that). The horizon and the
        clearance are the pedestrian-crossing ones where o is of the pedestrian aggregate and the
        general conflict ones otherwise, as the record states.
    j8/j9  o of the pedestrian aggregate occupying a crosswalk w that st_entrance_of records as
        marking the entrance of a travel region a entering x (st_lane_enters a x).
    j10/j11  o of the traffic aggregate occupying x.
  No choice beyond the record's was made: no narrowing is declared.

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

def aggTraffic : String := "DEF-NRS-484A-285::traffic"
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggPedestrian : String := "DEF-NRS-484A-165::pedestrian"

/-- Road user `who` is of the admitted aggregate `agg`. -/
def member (who agg : String) : Formula := .atom "ru_aggregate" [.var who, .lit agg] []

/-- Road user `who`'s footprint overlaps region `r`. -/
def occ (who r : String) : Formula := .atom "rel_occupies" [.var who, .var r] []

/-- Carrier `c` enters intersection `x`. -/
def entersX (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []

/-- Device `d` shows indication `i`. -/
def shows (d i : String) : Formula := .atom "dev_traffic_signal_shows" [.var d, .lit i] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .and (member "s" aggTraffic) (member "s" aggVehicle)

/-- j1: a traffic-signal head governing carrier `c` displays circular_red together with a green arrow. -/
def redWithGreenArrow (c : String) : Formula :=
  .existsDevice (.lit "traffic_signal") "d"
    (.and (.atom "dev_governs" [.var "d", .var c] [])
      (.and (shows "d" "circular_red")
        (.or (shows "d" "green_arrow(left)")
          (.or (shows "d" "green_arrow(right)")
            (.or (shows "d" "green_arrow(straight)") (shows "d" "green_arrow(u_turn)"))))))

/-- j1/j4: s occupies a carrier `c` entering intersection `x` (a lane, or another carrier only where no
    lane s occupies enters `x`) whose heads display circular_red with a green arrow. -/
def approachUnderArrow : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occ "s" "c")
      (.and (entersX "c" "x")
        (.and (redWithGreenArrow "c")
          (.or (.existsRegion (.lit "lane") "k" (.same (.var "k") (.var "c")))
            (.not (.existsRegion (.lit "lane") "l" (.and (occ "s" "l") (entersX "l" "x"))))))))

/-- j4/j5: the intersection `x` is selected: s approaches it under the arrow with its footprint off
    `x`, or s has occupied `x` at every observation since it entered `x` while approaching under the
    arrow. -/
def selected : Formula :=
  .or (.and (.not (occ "s" "x")) approachUnderArrow)
    (.since (occ "s" "x")
      (.and (.derived "drv_position_enters_region" [vS, .var "x"] []) approachUnderArrow))

/-- Applicability: j1 (trigger): 9. Where the signal is a steady red with a green turn arrow; j4 (condition): facing the signal; j5 (trigger): may enter the intersection; j8 (condition): to pedestrians; j9 (condition): lawfully within an adjacent crosswalk; j10 (condition): and to other traffic; j11 (condition): lawfully using the intersection -/
def applicability : Formula := .existsRegion (.lit "intersection") "x" selected

/-- j8/j9: o is of the pedestrian aggregate and overlaps a crosswalk marking the entrance of a
    carrier entering x. -/
def pedestrianInAdjacentCrosswalk : Formula :=
  .and (member "o" aggPedestrian)
    (.existsRegion (.lit "crosswalk") "w"
      (.and (occ "o" "w")
        (.existsRegion (.lit "travel_region") "a"
          (.and (.atom "st_entrance_of" [.var "w", .var "a"] []) (entersX "a" "x")))))

/-- j10/j11: o is of the traffic aggregate and overlaps x. -/
def trafficInIntersection : Formula := .and (member "o" aggTraffic) (occ "o" "x")

/-- j7: s and o approach within the horizon to a closest-approach centre distance below the clearance:
    the pedestrian-crossing bounds for a pedestrian, the general conflict bounds otherwise. -/
def conflict : Formula :=
  .or
    (.and (member "o" aggPedestrian)
      (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pPedestrianCrossingConflictHorizon])
        (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pPedestrianCrossingConflictHorizon])
          .lt pPedestrianCrossingConflictClearance)))
    (.and (.not (member "o" aggPedestrian))
      (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
        (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
          .lt pConflictClearance)))

/-- j7: s grants precedence: at rest, or slowing at least at the response deceleration. -/
def grantsPrecedence : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Obligation: j7 (obligation): but must yield the right-of-way -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies selected
      (.forallUser "o"
        (.implies
          (.and (.not (.same (.var "o") vS))
            (.or pedestrianInAdjacentCrosswalk trafficInIntersection))
          (.not (.and conflict (.not grantsPrecedence))))))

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
    operationalizations := []
    residues := ["An advisory to drivers about what oncoming or opposing traffic faces; it imposes no duty and the rule captures nothing of it."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_9a_o2
