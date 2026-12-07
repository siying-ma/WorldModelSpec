/-
  NRS_484B_307_3a — NRS-484B-307-3a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c0 (condition): 3. Where the signal is circular green with a green turn arrow:
    s1 (subject): (a) Vehicular traffic
    c1 (condition): facing the signal
    c2 (condition): may proceed to make the movement indicated by the green turn arrow or such other movement as is permitted by the circular green signal,
    s2 (subject): but the traffic
    o1 (obligation): must yield
    st1 (standard): the right-of-way
    c3 (condition): to pedestrians
    c4 (condition): lawfully
    c5 (condition): within an adjacent crosswalk
    c6 (condition): and to other traffic
    c7 (condition): lawfully using
    c8 (condition): the intersection
    c9 (condition): at the time the signal is exhibited.
    c10 (condition): Drivers turning in the direction of the arrow when displayed with the circular green are thereby advised that so long as a turn arrow is illuminated, oncoming or opposing traffic simultaneously faces a steady red signal.

  Elements (span → atoms, derived):
    c0: atoms ['dev.traffic_signal'], derived []
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c1: atoms ['dev.governs', 'rel.occupies', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived []
    s2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    o1: atoms ['kin.accel_longitudinal'], derived ['drv.motion.at_rest']
    c3: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    c5: atoms ['rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived []
    c6: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    c8: atoms ['rel.occupies', 'st.intersection'], derived []
    c9: atoms ['dev.traffic_signal'], derived []

  How each is written.
    s1/s2: the class of `s` is both aggregates (`ru_aggregate`, traffic and vehicle).
    c0/c9: a traffic signal head `g` (device quantifier of kind traffic_signal) that shows
      circular_green and a green_arrow of direction left, right or u_turn
      (`dev_traffic_signal_shows`), at the judged observation.
    c1: an intersection `x` (region quantifier, kind intersection), a carrier `c` (kind
      travel_region) entering `x` (`st_lane_enters c x`), `g` governing `c` (`dev_governs g c`);
      `s` occupies `c`, or occupies `x` and has occupied `x` at every observation since one at
      which it occupied `c` (`since`).
    o1: `s` at rest (`drv_motion_at_rest`, p.halt_speed_tolerance) or its longitudinal
      acceleration at most minus p.conflict_response_deceleration.
    st1: conflict = `prim_closest_approach_within` within the horizon and
      `prim_closest_approach_distance` below the clearance: the pedestrian pair of parameters for
      a pedestrian in an adjacent crosswalk, the general pair for other traffic in the intersection.
    c3/c4/c5: every pedestrian `p` other than `s` occupying a crosswalk `k` that marks the
      entrance (`st_entrance_of k a`) of some carrier `a` entering `x` (`st_lane_enters a x`),
      lawful in the scope of the device-instruction rules (`lawful (purpose deviceInstruction)`).
    c6/c7/c8: every road user `o` of the traffic aggregate other than `s` occupying `x`, lawful in
      the same scope.
    The obligation re-binds the applicability's whole selection (x, c, g with every relation that
    fixed them) and requires the yield for each selection.
    c2, c10: residues (the node's).
  No choice beyond the record's was needed; no narrowing is declared.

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

def aggTraffic : String := "DEF-NRS-484A-285::traffic"
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggPedestrian : String := "DEF-NRS-484A-165::pedestrian"

def member (u agg : String) : Formula := .atom "ru_aggregate" [.var u, .lit agg] []
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []
def enters (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
def governs (g c : String) : Formula := .atom "dev_governs" [.var g, .var c] []
def shows (g ind : String) : Formula := .atom "dev_traffic_signal_shows" [.var g, .lit ind] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .and (member "s" aggTraffic) (member "s" aggVehicle)

/-- c0/c9: the head shows circular green together with a green turn arrow. -/
def greenWithTurnArrow (g : String) : Formula :=
  .and (shows g "circular_green")
    (.or (shows g "green_arrow(left)") (.or (shows g "green_arrow(right)") (shows g "green_arrow(u_turn)")))

/-- c1: `s` faces the head through carrier `c` of intersection `x`. -/
def faces (c x : String) : Formula :=
  .or (occ "s" c) (.and (occ "s" x) (.since (occ "s" x) (occ "s" c)))

/-- The applicability's whole selection of x, c and g. -/
def selection : Formula :=
  .and (enters "c" "x") (.and (governs "g" "c") (.and (greenWithTurnArrow "g") (faces "c" "x")))

/-- Applicability: c0, c1, c9 (c2, c10 residues). -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (.existsDevice (.lit "traffic_signal") "g" selection))

/-- st1: `s` and road user `u` in conflict under the horizon and clearance given. -/
def conflict (u : String) (horizon clearance : Term) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var u] [horizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, .var u] [horizon]) .lt clearance)

/-- o1: `s` grants precedence: at rest, or slowing at least at the conflict-response deceleration. -/
def yields : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- c3/c4/c5: a lawful pedestrian within an adjacent crosswalk of `x`, in conflict with `s`. -/
def pedestrianInConflict : Formula :=
  .and (.not (.same (.var "p") vS))
    (.and (member "p" aggPedestrian)
      (.and (.existsRegion (.lit "crosswalk") "k"
              (.and (occ "p" "k")
                (.existsRegion (.lit "travel_region") "a"
                  (.and (.atom "st_entrance_of" [.var "k", .var "a"] []) (enters "a" "x")))))
        (.and (.lawful (.purpose .deviceInstruction) "p")
          (conflict "p" pPedestrianCrossingConflictHorizon pPedestrianCrossingConflictClearance))))

/-- c6/c7/c8: other lawful traffic using `x`, in conflict with `s`. -/
def otherTrafficInConflict : Formula :=
  .and (.not (.same (.var "o") vS))
    (.and (member "o" aggTraffic)
      (.and (occ "o" "x")
        (.and (.lawful (.purpose .deviceInstruction) "o")
          (conflict "o" pConflictHorizon pConflictClearance))))

/-- Obligation: o1 (obligation): must yield; st1 (standard): the right-of-way -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.forallDevice (.lit "traffic_signal") "g"
        (.implies selection
          (.and (.forallUser "p" (.implies pedestrianInConflict yields))
                (.forallUser "o" (.implies otherTrafficInConflict yields))))))

def rule : Rule :=
  { id := "NRS_484B_307_3a"
    laws := ["NRS-484B-307-3a"]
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
          params := ["p.conflict_horizon", "p.conflict_clearance", "p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance"]
          convention := "traffic-conflict technique: the subject and the other road user are under circumstances of direction, speed and proximity that give rise to the danger of a crash where, under constant velocities, their centres approach within the time-to-collision horizon (prim.closest_approach_within) to a closest-approach centre distance below the conflict clearance (prim.closest_approach_distance): p.pedestrian_crossing_conflict_horizon and p.pedestrian_crossing_conflict_clearance for a pedestrian in the adjacent crosswalk, p.conflict_horizon and p.conflict_clearance for other traffic using the intersection"
          surrogate := false } ]
    residues := ["the leave to make the arrow's movement or the circular green's movements grants passage; the yield duty binds the traffic whichever of them it makes, so the duty is the same whether or not the words hold", "the sentence advises turning drivers of the indication opposing traffic faces; it states no condition on the yield duty, which is the same whether or not the words hold"]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_3a
