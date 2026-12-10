/-
  NRS_484B_257_1_o2 — NRS-484B-257-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (exception): Except when traffic is being controlled by a police officer or a traffic-control signal:
    e2 (trigger): 1. When proper signs have been erected,
    e3 (subject): the driver of a vehicle
    e4 (sibling): shall stop or yield at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, then at the point nearest the intersection where the driver has a view of approaching traffic on the through highway.
    g1 (condition): After having stopped or, in the event of a yield sign, slowed or stopped,
    g2 (obligation): the driver shall yield the right-of-way
    g3 (condition): to other vehicles which have entered the intersection from such through highway
    g4 (condition): or which are approaching so closely on such through highway
    g5 (standard): as to constitute an immediate hazard
    g6 (condition): during the time such driver is moving across or within the intersection.

  Elements (span → atoms, derived):
    e1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.intersection', 'st.lane_enters'], derived ['drv.control.stop_go_signal_operating']
    e2: atoms ['dev.governs', 'dev.stop_sign', 'dev.yield_sign', 'rel.occupies', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    e3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    g1: atoms ['kin.accel_longitudinal', 'rel.occupies', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.travel_region', 'dev.yield_sign', 'dev.governs'], derived ['drv.motion.at_rest', 'drv.position.enters_region']
    g2: atoms ['kin.accel_longitudinal', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    g3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region', 'st.on_way', 'st.highway'], derived ['drv.position.enters_region', 'drv.road.priority_way_at']
    g4: atoms ['rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.on_way', 'st.highway'], derived ['drv.road.priority_way_at']
    g6: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.at_rest']

  How each span is written.
    The selection (`selection x c h`, written once and used by both formulas, rule 3c): an
    intersection x, an approach carrier c (a travel region) and a highway h.
    e2: a stop sign or a yield sign governs c (dev.governs, quantified over devices of kind
        stop_sign / yield_sign).
    g6: s occupies x since its latest entry into x (`since (rel.occupies s x) (enters_region s x ∧ …)`):
        the time it is moving across or within x; an observation at rest meets the duty (obligation).
    The approach carrier at that entry: s occupies c, c enters x (st.lane_enters), and c is taken as
        st.lane_enters's contract directs for a carrier ranged over st.travel_region: c is a lane
        (`same` with a lane), or no lane s occupies enters x.
    g1: before the entry, at some observation at which s occupied c and not x, s was at rest
        (drv.motion.at_rest, p.halt_speed_tolerance) or, a yield sign governing c, its longitudinal
        acceleration was at most −p.deceleration_resolution ("decelerating at least", as the record
        words it); from then until the entry it stayed on c (`since (rel.occupies s c) …`).
    g3/g4 "such through highway": h with drv.road.priority_way_at x h, c not on h (¬ st.on_way c h).
    e1 (lifts_duty): it speaks of x and c (a police officer's direction governing c or x, a
        stop-and-go signal for x), so it is part of the selection, negated, in both formulas; the
        traffic aggregate is read of s.
    Applicability: some x, h, c satisfy the selection.
    Obligation: for every x, h with some c satisfying the selection, every road user o other than s
    that is a vehicle and is protected — g3: occupies x since its latest entry, at which it occupied a
    travel region c2 entering x and lying on h; or g4/g5: occupies such a c2 and its body's ground
    distance to x (st.region_geometry) is below its speed (kin.speed) times p.yield_critical_gap —
    and that approaches s within p.conflict_horizon to a closest-approach centre distance below
    p.conflict_clearance (g2) has s at rest or with longitudinal acceleration at most
    −p.conflict_response_deceleration.
  Choices the text left open: "decelerating at least" is written `≤` (inclusive) both for g1 and g2.
  No narrowing beyond the record's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantified variables. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vH : Arg := .var "h"
def vL : Arg := .var "l"
def vO : Arg := .var "o"
def vC2 : Arg := .var "c2"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pDecelerationResolution : Term := .param "p.deceleration_resolution"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pYieldCriticalGap : Term := .param "p.yield_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

def occ (a r : Arg) : Formula := .atom "rel_occupies" [a, r] []
def entersX (c : Arg) : Formula := .atom "st_lane_enters" [c, vX] []
def onWay (r h : Arg) : Formula := .atom "st_on_way" [r, h] []
def governs (d r : Arg) : Formula := .atom "dev_governs" [d, r] []
def isVehicle (a : Arg) : Formula := .atom "ru_aggregate" [a, .lit "DEF-NRS-484A-320::vehicle"] []

/-- drv.motion.at_rest of s. -/
def sAtRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
def sAccel : Term := .measure "kin_accel_longitudinal" [vS]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := isVehicle vS

/-- e2: a stop sign or a yield sign governs c. -/
def signGovernsC : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" (governs (.var "d") vC))
      (.existsDevice (.lit "yield_sign") "d" (governs (.var "d") vC))

/-- g1: at rest, or, a yield sign governing c, decelerating at least p.deceleration_resolution. -/
def stoppedOrSlowed : Formula :=
  .or sAtRest
    (.and (.existsDevice (.lit "yield_sign") "dy" (governs (.var "dy") vC))
          (.cmp sAccel .le (.neg pDecelerationResolution)))

/-- The approach carrier at the entry: s occupies c, c enters x, and c is a lane or no lane s
    occupies enters x (st.lane_enters's guard for a carrier ranged over st.travel_region). -/
def approachCarrier : Formula :=
  .and (occ vS vC)
    (.and (entersX vC)
      (.or (.existsRegion (.lit "lane") "l" (.same vL vC))
           (.not (.existsRegion (.lit "lane") "l" (.and (occ vS vL) (entersX vL))))))

/-- g6 with g1: s occupies x since its latest entry, made from c after having stopped (or slowed)
    on c outside x and stayed on c until the entry. -/
def withinAfterStop : Formula :=
  .since (occ vS vX)
    (.and (.derived "drv_position_enters_region" [vS, vX] [])
      (.and approachCarrier
        (.since (occ vS vC) (.and (occ vS vC) (.and (.not (occ vS vX)) stoppedOrSlowed)))))

/-- e1: traffic controlled by a police officer (governing c or x) or by a stop-and-go signal for x. -/
def controlled : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
    (.or (.existsDevice (.lit "human_direction") "dp"
            (.and (.atom "dev_human_direction_role" [.var "dp", .lit "police_officer"] [])
                  (.or (governs (.var "dp") vC) (governs (.var "dp") vX))))
         (.derived "drv_control_stop_go_signal_operating" [vX] []))

/-- The selection of x, c, h: the rule's whole situation. -/
def selection : Formula :=
  .and withinAfterStop
    (.and signGovernsC
      (.and (.derived "drv_road_priority_way_at" [vX, vH] [])
        (.and (.not (onWay vC vH))
          (.not controlled))))

/-- Some approach carrier c makes x, h selected. -/
def selected : Formula := .existsRegion (.lit "travel_region") "c" selection

/-- Applicability: e1 (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer or a traffic-control signal:; e2 (trigger): 1. When proper signs have been erected,; g1 (condition): After having stopped or, in the event of a yield sign, slowed or stopped,; g3 (condition): to other vehicles which have entered the intersection from such through highway; g4 (condition): or which are approaching so closely on such through highway; g6 (condition): during the time such driver is moving across or within the intersection. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" (.existsRegion (.lit "highway") "h" selected)

/-- o occupies a travel region c2 that enters x and lies on h. -/
def oOnHCarrier : Formula :=
  .existsRegion (.lit "travel_region") "c2"
    (.and (occ vO vC2) (.and (entersX vC2) (onWay vC2 vH)))

/-- g3: o has entered x from such through highway (occupying x since its latest entry). -/
def oEnteredFromH : Formula :=
  .since (occ vO vX) (.and (.derived "drv_position_enters_region" [vO, vX] []) oOnHCarrier)

/-- g4/g5: o approaching so closely on h as to be an immediate hazard. -/
def oImmediateHazard : Formula :=
  .and oOnHCarrier
    (.cmp (.measure "st_region_geometry_distance" [vO, vX]) .lt
          (.mul (.measure "kin_speed" [vO]) pYieldCriticalGap))

/-- o is a vehicle other than s, protected at x by h. -/
def oProtected : Formula :=
  .and (isVehicle vO) (.and (.not (.same vO vS)) (.or oEnteredFromH oImmediateHazard))

/-- g2: o approaches s within the conflict horizon to below the conflict clearance. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon]) .lt pConflictClearance)

/-- g2: yielding — at rest or decelerating at least p.conflict_response_deceleration. -/
def yields : Formula :=
  .or sAtRest (.cmp sAccel .le (.neg pConflictResponseDeceleration))

/-- Obligation: g2 (obligation): the driver shall yield the right-of-way; g5 (standard): as to constitute an immediate hazard -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "highway") "h"
      (.implies selected
        (.forallUser "o" (.implies (.and oProtected conflict) yields))))

def rule : Rule :=
  { id := "NRS_484B_257_1_o2"
    laws := ["NRS-484B-257-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "approaching so closely ... as to constitute an immediate hazard"
          concepts := ["kin.speed", "st.region_geometry"]
          params := ["p.yield_critical_gap"]
          convention := "Gap acceptance at a two-way stop-controlled intersection: a major-street vehicle whose body's ground distance to x (st.region_geometry) is below its speed (kin.speed) times the critical headway p.yield_critical_gap is an immediate hazard."
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_257_1_o2
