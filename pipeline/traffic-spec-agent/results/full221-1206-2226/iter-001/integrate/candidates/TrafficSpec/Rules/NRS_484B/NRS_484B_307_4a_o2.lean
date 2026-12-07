/-
  NRS_484B_307_4a_o2 — NRS-484B-307-4a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c0 (condition): 4. Where the signal is a green turn arrow alone:
    s1 (subject): (a) Vehicular traffic
    c1 (condition): facing the signal
    x1 (sibling): may proceed only in the direction indicated by the arrow signal
    x2 (sibling): so long as the arrow is illuminated,
    s2 (subject): but the traffic
    o1 (obligation): must yield
    st1 (standard): the right-of-way
    c3 (condition): to pedestrians
    c4 (condition): lawfully
    c5 (condition): within the adjacent crosswalk
    c6 (condition): and to other traffic
    c7 (condition): lawfully using
    c8 (condition): the intersection.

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

  How each is written:
    s1/s2: the class of `s` is the conjunction of the two aggregates, each `ru_aggregate` with its id.
    c0: a device quantified over kind `traffic_signal` (dev.traffic_signal) that shows
        `green_arrow(left)`, `green_arrow(right)` or `green_arrow(u_turn)` and none of
        `circular_green`, `circular_yellow`, `circular_red` (`dev_traffic_signal_shows`).
    c1: an intersection `x` (kind `intersection`), a carrier `c` (kind `travel_region`) with
        `st_lane_enters c x`, the head `g` with `dev_governs g c`, and `s` facing it:
        `.since (rel_occupies s x) (rel_occupies s c)`. Core's `since` is ψ ∨ (φ ∧ since'), true
        where `s` overlaps `c` now, or overlaps `x` now and at every observation back to one at which
        it overlapped `c`: both limbs of the record's "overlaps c, or overlaps x and has overlapped x
        since one at which it overlapped c" in one operator, with no disjunct of its own.
    obligation: x, c and g re-bound with the applicability's whole selection (rule 3c), the duty
        stated for every selection; then two universal limbs:
    c3/c4/c5: every road user `p` of DEF-NRS-484A-165::pedestrian, not `s`, overlapping a crosswalk
        `k` (kind `crosswalk`) that marks the entrance (`st_entrance_of k c'`) of some carrier `c'`
        (kind `travel_region`) entering `x` (`st_lane_enters c' x`), lawful under
        `.lawful (.purpose .deviceInstruction) "p"`, in conflict with `s` by the pedestrian pair of
        parameters.
    c6/c7/c8: every road user `o` of DEF-NRS-484A-285::traffic, not `s`, overlapping `x`, lawful
        under `.lawful (.purpose .deviceInstruction) "o"`, in conflict with `s` by the general pair.
    st1: conflict = `prim_closest_approach_within` within the horizon and
        `prim_closest_approach_distance` (same horizon) below the clearance.
    o1: `drv_motion_at_rest s` (p.halt_speed_tolerance) or `kin_accel_longitudinal s` at most minus
        p.conflict_response_deceleration.
    purposes: device_instruction (c0), as the node declares.

  No choice beyond the record's own narrowings was made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_307_4a_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantified variables. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vG : Arg := .var "g"
def vP : Arg := .var "p"
def vK : Arg := .var "k"
def vC2 : Arg := .var "c2"
def vO : Arg := .var "o"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

def occ (who r : Arg) : Formula := .atom "rel_occupies" [who, r] []

def shows (g : Arg) (ind : String) : Formula := .atom "dev_traffic_signal_shows" [g, .lit ind] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- c0: the head displays a green turn arrow and no circular indication. -/
def greenTurnArrowAlone (g : Arg) : Formula :=
  .and (.or (shows g "green_arrow(left)") (.or (shows g "green_arrow(right)") (shows g "green_arrow(u_turn)")))
    (.and (.not (shows g "circular_green"))
      (.and (.not (shows g "circular_yellow")) (.not (shows g "circular_red"))))

/-- c1: `s` faces the head through carrier `c` entering intersection `x`. -/
def faces : Formula := .since (occ vS vX) (occ vS vC)

/-- The applicability's selection of x, c and g (c0, c1). -/
def selection : Formula :=
  .and (.atom "st_lane_enters" [vC, vX] [])
    (.and (.atom "dev_governs" [vG, vC] [])
      (.and (greenTurnArrowAlone vG) faces))

/-- Applicability: c0 (condition): 4. Where the signal is a green turn arrow alone:; c1 (condition): facing the signal -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (.existsDevice (.lit "traffic_signal") "g" selection))

/-- o1: the subject grants precedence: at rest, or slowing at least at the conflict-response deceleration. -/
def yields : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- st1: conflict of `s` with road user `u` under a horizon and a clearance. -/
def conflict (u : Arg) (h clearance : Term) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, u] [h])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, u] [h]) .lt clearance)

/-- c3, c4, c5: a lawful pedestrian within a crosswalk marking the entrance of a carrier entering x. -/
def pedestrianOwed : Formula :=
  .and (.atom "ru_aggregate" [vP, .lit "DEF-NRS-484A-165::pedestrian"] [])
    (.and (.not (.same vP vS))
      (.and (.existsRegion (.lit "crosswalk") "k"
              (.and (occ vP vK)
                (.existsRegion (.lit "travel_region") "c2"
                  (.and (.atom "st_entrance_of" [vK, vC2] []) (.atom "st_lane_enters" [vC2, vX] [])))))
        (.and (.lawful (.purpose .deviceInstruction) "p")
          (conflict vP pPedestrianCrossingConflictHorizon pPedestrianCrossingConflictClearance))))

/-- c6, c7, c8: other lawful traffic using the intersection. -/
def trafficOwed : Formula :=
  .and (.atom "ru_aggregate" [vO, .lit "DEF-NRS-484A-285::traffic"] [])
    (.and (.not (.same vO vS))
      (.and (occ vO vX)
        (.and (.lawful (.purpose .deviceInstruction) "o")
          (conflict vO pConflictHorizon pConflictClearance))))

/-- Obligation: o1 (obligation): must yield; st1 (standard): the right-of-way -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.forallDevice (.lit "traffic_signal") "g"
        (.implies selection
          (.and (.forallUser "p" (.implies pedestrianOwed yields))
                (.forallUser "o" (.implies trafficOwed yields))))))

def rule : Rule :=
  { id := "NRS_484B_307_4a_o2"
    laws := ["NRS-484B-307-4a"]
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
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_307_4a_o2
