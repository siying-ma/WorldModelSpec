/-
  NRS_484B_253_o1 — NRS-484B-253

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): The driver of a vehicle
    s2 (trigger): within an intersection
    s3 (condition): intending to turn to the left
    s4 (obligation): shall yield
    s5 (standard): the right-of-way
    s6 (condition): to any vehicle approaching from the opposite direction
    s7 (condition): which is within the intersection
    s8 (standard): or so close thereto as to constitute an immediate hazard
    s9 (exception): but such driver, having so yielded and having given a signal when and as required, may make such left turn
    s10 (sibling): and the drivers of all other vehicles
    s11 (sibling): approaching the intersection from the opposite direction
    s12 (sibling): shall yield
    s13 (sibling): the right-of-way
    s14 (sibling): to the vehicle making the left turn

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms ['rel.occupies', 'st.intersection'], derived []
    s4: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.halted']
    s6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived ['drv.road.opposed_directions']
    s7: atoms ['rel.occupies', 'st.intersection'], derived []

  How each is written:
    s1  the class of `ego`: `ru_aggregate ego DEF-NRS-484A-320::vehicle`.
    s2  a region x of kind `intersection` (st.intersection, the quantifier's kind) that the ego
        occupies (`rel_occupies ego x`).
    s3  `intent int.left_turn ego x`, read at the judged observation, at the same x.
        Applicability = some intersection x with s2 and s3.
    s4  the obligation re-selects x by the applicability's whole selection (occupies and the
        intention), for every such x: the ego at rest (`drv_motion_halted ego` with
        p.speed_resolution), or no vehicle o in conflict with it (below).
    s6  o: `existsUser "o"`, not the ego (`same`), `ru_aggregate o DEF-NRS-484A-320::vehicle`.
        The ego's carrier c: a `travel_region` the ego occupied at the last observation before it
        entered x, written `since (occupies ego x) (occupies ego c ∧ ¬ occupies ego x)`: a past
        observation at which the ego was on c and not in x, with the ego in x at every observation
        since. o's carrier c2: a `travel_region` with `st_lane_enters c2 x`, opposite to c
        (`drv_road_opposed_directions c2 c` with p.opposed_direction_tolerance), that o occupies or
        entered x from: `since (occupies o x) (occupies o c2)` (o on c2 now, or on c2 at an earlier
        observation and in x at every observation since).
    s7  `rel_occupies o x`.
    s8  or: o occupies c2 and not x, and its ground distance to x (`st_region_geometry_distance`)
        is at most its speed (`kin_speed`) times p.immediate_hazard_gap (a product, no ratio).
    s5  the conflict: `prim_closest_approach_within ego o` with p.yield_conflict_horizon and the
        closest-approach centre distance (`prim_closest_approach_distance`, same horizon) below
        p.yield_conflict_clearance.
    s9  meets_duty and carried as a residue: the duty is the same whether or not it is read, so it
        adds no disjunct (the node's residue says so).

  Choices the text did not dictate: where the ego occupied several carriers at the last
  observation before entering x, or o several carriers entering x, the carrier is existentially
  quantified inside the conflict, so the duty is owed through each of them (violated where it is
  violated through any), never the carrier favouring the ego.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_253_o1

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- Quantifier variables. -/
def vX : Arg := .var "x"
def vO : Arg := .var "o"
def vC : Arg := .var "c"
def vC2 : Arg := .var "c2"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pImmediateHazardGap : Term := .param "p.immediate_hazard_gap"
def pOpposedDirectionTolerance : Term := .param "p.opposed_direction_tolerance"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pYieldConflictClearance : Term := .param "p.yield_conflict_clearance"
def pYieldConflictHorizon : Term := .param "p.yield_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleAggregate : Arg := .lit "DEF-NRS-484A-320::vehicle"

def occ (u r : Arg) : Formula := .atom "rel_occupies" [u, r] []

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, vehicleAggregate] []

/-- s2 + s3: the ego occupies intersection x and its declared intention int.left_turn at x is true. -/
def selectsX : Formula :=
  .and (occ vEgo vX) (.intent "int.left_turn" vEgo vX)

/-- Applicability: s2 (trigger): within an intersection; s3 (condition): intending to turn to the left; s6 (condition): to any vehicle approaching from the opposite direction; s7 (condition): which is within the intersection -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" selectsX

/-- s7 or s8: o within x, or on c2 (and not in x) so close to x as to constitute an immediate hazard. -/
def withinOrHazard : Formula :=
  .or (occ vO vX)
    (.and (occ vO vC2)
      (.and (.not (occ vO vX))
        (.cmp (.measure "st_region_geometry_distance" [vO, vX]) .le
              (.mul (.measure "kin_speed" [vO]) pImmediateHazardGap))))

/-- s6: o approaches x from the opposite direction: on, or entered x from, a carrier c2 entering x
    whose designated direction is opposite to that of the ego's carrier c before it entered x. -/
def opposingApproach : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.since (occ vEgo vX) (.and (occ vEgo vC) (.not (occ vEgo vX))))
      (.existsRegion (.lit "travel_region") "c2"
        (.and (.atom "st_lane_enters" [vC2, vX] [])
          (.and (.derived "drv_road_opposed_directions" [vC2, vC] [pOpposedDirectionTolerance])
            (.and (.since (occ vO vX) (occ vO vC2))
              withinOrHazard)))))

/-- s5: the predicted closest approach of the centres within the horizon, below the clearance. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vEgo, vO] [pYieldConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vEgo, vO] [pYieldConflictHorizon]) .lt
          pYieldConflictClearance)

/-- A vehicle owed precedence in conflict with the ego. -/
def owedVehicle : Formula :=
  .existsUser "o"
    (.and (.not (.same vO vEgo))
      (.and (.atom "ru_aggregate" [vO, vehicleAggregate] [])
        (.and opposingApproach conflict)))

/-- Obligation: s4 (obligation): shall yield; s5 (standard): the right-of-way; s8 (standard): or so close thereto as to constitute an immediate hazard; s9 (exception, meets_duty: beside the duty): but such driver, having so yielded and having given a signal when and as required, may make such left turn -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies selectsX
      (.or (.derived "drv_motion_halted" [vEgo] [pSpeedResolution])
        (.not owedVehicle)))

def rule : Rule :=
  { id := "NRS_484B_253_o1"
    laws := ["NRS-484B-253"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations :=
      [ { standard := "the right-of-way"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.yield_conflict_horizon", "p.yield_conflict_clearance"]
          convention := "traffic-conflict technique: the right-of-way (DEF-NRS-484A-210) is owed where the vehicles approach 'under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other', read as a predicted closest approach of the two centres under constant velocities within the time-to-collision horizon at a centre distance below the near-contact clearance of passenger-car design vehicles"
          surrogate := false }
      , { standard := "or so close thereto as to constitute an immediate hazard"
          concepts := ["kin.speed", "rel.occupies", "st.lane_enters", "st.region_geometry"]
          params := ["p.immediate_hazard_gap"]
          convention := "critical headway (gap acceptance): an approaching vehicle on its carrier entering x (st.lane_enters, rel.occupies) is so close as to constitute an immediate hazard where its ground distance to x (st.region_geometry 'the ground distance from a road user's body outline to it') is at most its speed (kin.speed) times the critical headway, so that it reaches x within that time; the bound moves with the vehicle's speed and distance"
          surrogate := false } ]
    residues := ["The permission to make the left turn once the driver has yielded restates the boundary of this node's own duty: a turn made with no vehicle owed precedence in conflict already meets it, and the signal named there is required by a law outside the corpus and is no condition of this duty; the duty is the same whether or not these words are read. Node NRS_484B_253_o2 carries these words as its condition."]
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_253_o1
