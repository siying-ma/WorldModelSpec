/-
  NRS_484B_253_o1 — NRS-484B-253

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    j1 (subject): The driver of a vehicle
    j2 (trigger): within an intersection
    j3 (trigger): intending to turn to the left
    j4 (obligation): shall yield the right-of-way to any vehicle
    j5 (condition): approaching from the opposite direction
    j6 (condition): which is within the intersection
    j7 (standard): or so close thereto as to constitute an immediate hazard,
    j8 (exception): but such driver, having so yielded and having given a signal when and as required, may make such left turn
    j9 (sibling): and the drivers of all other vehicles approaching the intersection from the opposite direction shall yield the right-of-way to the vehicle making the left turn.

  Elements (span → atoms, derived):
    j1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    j2: atoms ['rel.occupies', 'st.intersection'], derived []
    j4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'kin.accel_longitudinal', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    j5: atoms ['rel.occupies', 'st.lane', 'st.lane_enters', 'st.lane_direction', 'st.travel_region', 'st.intersection'], derived ['drv.position.enters_region']
    j6: atoms ['rel.occupies', 'st.intersection'], derived []

  How each span is written:
    j1  class of s: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    j2+j3  applicability: some intersection x that s occupies and at which s's declared intention
        int.left_turn holds at the judged observation. The obligation re-selects x by the same
        whole selection (occupies ∧ intention), for every such x (rule 3c).
    j5  approach carriers, as st.lane_enters directs: a carrier of road user u into x is a lane u
        occupies that enters x, or a travel region u occupies that enters x while no lane u occupies
        enters x (the contract's guard). For s, the carrier it occupied at its latest entry into x
        (`since (¬ enters s x) (enters s x ∧ carrier)`, drv.position.enters_region). For o, the
        carrier it occupies entering x while not within x, or, once within x, the one it occupied
        at its latest entry into x. Opposite: the dot product of the two carriers' designated
        directions (st.lane_direction, components "x","y") is below − p.oncoming_heading_tolerance.
        Several carriers: the duty arises through any opposed pair (existential), never picking
        the carrier that favours s.
    j6  o occupies x.
    j7  operationalization: o's body ground distance to x (st_region_geometry_distance, an accessor
        of st.region_geometry) below o's speed (kin.speed) times p.yield_critical_gap; joined to j6
        by `or`.
    j4  conflict: o other than s, a vehicle (aggregate), prim_closest_approach_within s o
        p.conflict_horizon and prim_closest_approach_distance s o p.conflict_horizon below
        p.conflict_clearance; conduct: drv.motion.at_rest s p.halt_speed_tolerance, or
        kin.accel_longitudinal s at most − p.conflict_response_deceleration.
    j8  meets_duty: a turn made while no such o exists already complies (the implication is
        vacuous); nothing further is written (residue, scope none).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_253_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"
def pYieldCriticalGap : Term := .param "p.yield_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleAggregate : String := "DEF-NRS-484A-320::vehicle"

def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []

def entersRegion (u r : String) : Formula :=
  .derived "drv_position_enters_region" [.var u, .var r] []

/-- u occupies carrier c and c enters intersection x. -/
def approachVia (u c x : String) : Formula :=
  .and (occ u c) (.atom "st_lane_enters" [.var c, .var x] [])

/-- No lane u occupies enters x (the guard for a non-lane carrier). -/
def noLaneApproach (u l x : String) : Formula :=
  .not (.existsRegion (.lit "lane") l (approachVia u l x))

/-- u's approach carriers into x, as st.lane_enters takes them: a lane that enters x, or a travel
    region that enters x while no lane u occupies enters x. `sel` places the carrier test at the
    observation it is read (now, or at the latest entry); `body` speaks of the carrier `c`. -/
def withCarrier (u c l x : String) (sel : Formula → Formula) (body : Formula) : Formula :=
  .or (.existsRegion (.lit "lane") c (.and (sel (approachVia u c x)) body))
      (.existsRegion (.lit "travel_region") c
        (.and (sel (.and (approachVia u c x) (noLaneApproach u l x))) body))

/-- At u's latest entry into x. -/
def atLatestEntry (u x : String) (φ : Formula) : Formula :=
  .since (.not (entersRegion u x)) (.and (entersRegion u x) φ)

/-- s: the carrier it occupied at its latest entry into x. -/
def selS (φ : Formula) : Formula := atLatestEntry "s" "x" φ

/-- o: the carrier entering x it occupies while outside x, or, once within x, the one it occupied
    at its latest entry into x. -/
def selO (φ : Formula) : Formula :=
  .or (.and (.not (occ "o" "x")) φ)
      (.and (occ "o" "x") (atLatestEntry "o" "x" φ))

def dirComp (c k : String) : Term := .measure "st_lane_direction" [.var c, .lit k]

/-- The two carriers' designated directions are opposed. -/
def opposed (c1 c2 : String) : Formula :=
  .cmp (.add (.mul (dirComp c1 "x") (dirComp c2 "x")) (.mul (dirComp c1 "y") (dirComp c2 "y")))
    .lt (.neg pOncomingHeadingTolerance)

/-- j5: o approaches x from the direction opposite to s's approach. -/
def oppositeDirection : Formula :=
  withCarrier "s" "c1" "l1" "x" selS
    (withCarrier "o" "c2" "l2" "x" selO (opposed "c1" "c2"))

/-- j6 or j7: o within x, or so close as to be an immediate hazard. -/
def withinOrHazard : Formula :=
  .or (occ "o" "x")
      (.cmp (.measure "st_region_geometry_distance" [.var "o", .var "x"]) .lt
        (.mul (.measure "kin_speed" [.var "o"]) pYieldCriticalGap))

/-- j4: o approaches s within the conflict horizon to below the conflict clearance. -/
def conflicting : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
          .lt pConflictClearance)

def protectedVehicle : Formula :=
  .and (.not (.same (.var "o") vS))
    (.and (.atom "ru_aggregate" [.var "o", .lit vehicleAggregate] [])
      (.and oppositeDirection (.and withinOrHazard conflicting)))

/-- j4: s holds (at rest) or slows (deceleration at least p.conflict_response_deceleration). -/
def yields : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- j2 + j3: s occupies intersection x and intends a left turn at x. -/
def selectsX : Formula :=
  .and (occ "s" "x") (.intent "int.left_turn" vS (.var "x"))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit vehicleAggregate] []

/-- Applicability: j2 (trigger): within an intersection; j3 (trigger): intending to turn to the left -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" selectsX

/-- Obligation: j4 with j5, j6, j7; j8 (meets_duty) needs nothing beyond the duty. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies selectsX (.forallUser "o" (.implies protectedVehicle yields)))

def rule : Rule :=
  { id := "NRS_484B_253_o1"
    laws := ["NRS-484B-253"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations :=
      [ { standard := "so close thereto as to constitute an immediate hazard"
          concepts := ["kin.speed", "st.region_geometry"]
          params := ["p.yield_critical_gap"]
          convention := "Gap acceptance at an intersection: an approaching vehicle whose time to reach the intersection (ground distance from its body to x, st.region_geometry, against its speed, kin.speed) is below the critical headway p.yield_critical_gap is an immediate hazard; written as distance below speed times p.yield_critical_gap."
          surrogate := false } ]
    residues := ["Once the driver has yielded, a left turn made while no protected vehicle is within the intersection or an immediate hazard already meets the yield duty; the permission adds no restriction to it (the signal it mentions is governed by the signalling statute, not by this duty)."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_253_o1
