/-
  NRS_484B_257_2_o2 — NRS-484B-257-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a (exception): Except when traffic is being controlled by a police officer or a traffic-control signal
    b (subject): 2. The driver of a vehicle
    c (sibling): shall stop in obedience to a stop sign or yield in compliance with a yield sign
    d (sibling): in compliance with the manner prescribed in subsection 1 [NRS-484B-257-1]
    e (condition): prior to entering an intersection
    f (condition): if a stop sign or a yield sign is erected at one or more entrances thereto
    g (condition): although not a part of a through highway
    h (obligation): and shall proceed
    i (standard): cautiously
    j (condition): yielding to vehicles not so obligated to stop or yield
    k (condition): and which are within the intersection
    l (condition): or approaching
    m (standard): so closely as to constitute an immediate hazard
    n (condition): during the time such driver is moving across or within the intersection

  Elements (span → atoms, derived):
    a: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.control.stop_go_signal_operating']
    b: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']
    f: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters', 'st.travel_region', 'rel.occupies', 'st.intersection'], derived []
    g: atoms ['st.highway', 'st.on_way', 'st.intersection'], derived ['drv.road.priority_way_at']
    h: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.at_rest']
    j: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived ['drv.road.yield_controlled_carrier', 'drv.position.enters_region']
    k: atoms ['rel.occupies', 'st.intersection'], derived []
    l: atoms ['rel.occupies', 'st.lane_enters', 'st.travel_region'], derived []
    n: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.at_rest']

  How each span is written:
    b: class of s, `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    e, h, n, f: the selection `sel x` of an intersection x (`existsRegion intersection`): s is not at
       rest (drv.motion.at_rest false: moving across or within x), and s has occupied x since its
       latest entry into x (`since (rel_occupies s x) (enters_region s x ∧ …)`: the `since` keeps
       the footprint on x from the entry to now, so it states "within x"), the entry being through
       a carrier c (travel region, `st_lane_enters c x`) that s occupied at the observation before
       the entry and that a stop sign or a yield sign governs (dev.governs). "Occupied at the
       observation before the entry" has no `previous` operator in the language; it is written at
       the entry instant as `since (occ s x) (¬ occ s x ∧ occ s c)`: at the entry instant s
       occupies x and did not at the observation before, so this is exactly occ s c there. Any
       such carrier makes the duty apply (an existential over c), as the record states.
    g: `∀ h highway, st_on_way x h → ¬ priority_way_at x h`.
    a (lifts_duty, negated in the selection of x, rule 3c): a police officer (dev.human_direction,
       role police_officer) governing x, or a carrier entering x, while a road user of the traffic
       aggregate occupies a travel region it governs; or stop_go_signal_operating of x, or of the
       carrier c of the entry (the latter conjoined, negated, to the choice of c, where c is bound).
    obligation: for every intersection x the selection picks (the selection written again, whole),
       (i) no vehicle v ≠ s not obligated to stop or yield is in immediate hazard of s, and (ii) no
       road user o ≠ s is in conflict with s.
    j, k, l: v is not obligated where it is within x having entered it through a carrier, occupied
       at the observation before its latest entry, that is no yield-controlled carrier (same
       `since` construction as for s), or v occupies a carrier entering x that is no
       yield-controlled carrier.
    m: prim.closest_approach_within s v p.yield_critical_gap and
       prim.closest_approach_distance s v p.yield_critical_gap ≤ p.conflict_clearance.
    i: prim.closest_approach_within s o p.conflict_horizon and
       prim.closest_approach_distance s o p.conflict_horizon ≤ p.conflict_clearance, o any road
       user of the scene other than s; drv.motion.at_rest is read in the selection ("proceed").

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_2_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pYieldCriticalGap : Term := .param "p.yield_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggTraffic : String := "DEF-NRS-484A-285::traffic"

/-- Small builders over variable names. -/
def occ (a r : String) : Formula := .atom "rel_occupies" [.var a, .var r] []
def entersR (a r : String) : Formula := .derived "drv_position_enters_region" [.var a, .var r] []
def laneEnters (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
def atRest (a : String) : Formula := .derived "drv_motion_at_rest" [.var a] [pHaltSpeedTolerance]
def stopGo (r : String) : Formula := .derived "drv_control_stop_go_signal_operating" [.var r] []
def ycc (c : String) : Formula := .derived "drv_road_yield_controlled_carrier" [.var c] []
def prio (x h : String) : Formula := .derived "drv_road_priority_way_at" [.var x, .var h] []
def member (a agg : String) : Formula := .atom "ru_aggregate" [.var a, .lit agg] []

/-- Read at the entry instant of `who` into `x`: `who` occupied `c` at the observation before
    (at the entry `who` occupies `x` and did not at the observation before). -/
def occupiedBeforeEntry (who c x : String) : Formula :=
  .since (occ who x) (.and (.not (occ who x)) (occ who c))

/-- `who` has occupied `x` since its latest entry into `x`, made through a carrier `c` entering `x`
    that it occupied at the observation before the entry and of which `carrierOk` holds. -/
def enteredThrough (who x c : String) (carrierOk : Formula) : Formula :=
  .since (occ who x)
    (.and (entersR who x)
      (.existsRegion (.lit "travel_region") c
        (.and (laneEnters c x) (.and (occupiedBeforeEntry who c x) carrierOk))))

/-- f: a stop sign or a yield sign governs the carrier `c`. -/
def signed (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "ds" (governs "ds" c))
      (.existsDevice (.lit "yield_sign") "dy" (governs "dy" c))

/-- a: traffic at `x` controlled by a police officer: one governing `x` or a carrier entering `x`
    while a road user of the traffic aggregate occupies a region it governs. -/
def policeControl (x : String) : Formula :=
  .existsDevice (.lit "human_direction") "p"
    (.and (.atom "dev_human_direction_role" [.var "p", .lit "police_officer"] [])
      (.and (.or (governs "p" x)
                 (.existsRegion (.lit "travel_region") "cp" (.and (laneEnters "cp" x) (governs "p" "cp"))))
            (.existsUser "w" (.and (member "w" aggTraffic)
              (.existsRegion (.lit "travel_region") "r" (.and (governs "p" "r") (occ "w" "r")))))))

/-- g: `x` is no part of a through highway. -/
def notThroughHighway (x : String) : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (.atom "st_on_way" [.var x, .var "h"] []) (.not (prio x "h")))

/-- The selection of the intersection `x` (spans e, f, g, h, n, with the exception a negated). -/
def sel (x : String) : Formula :=
  .and (.not (atRest "s"))
    (.and (enteredThrough "s" x "c" (.and (signed "c") (.not (stopGo "c"))))
      (.and (notThroughHighway x)
        (.and (.not (policeControl x)) (.not (stopGo x)))))

/-- j, k, l: vehicle `v` not obligated to stop or yield at `x`, within `x` or approaching it. -/
def notObligated (v x : String) : Formula :=
  .or (enteredThrough v x "cv" (.not (ycc "cv")))
      (.existsRegion (.lit "travel_region") "ca"
        (.and (occ v "ca") (.and (laneEnters "ca" x) (.not (ycc "ca")))))

/-- m: some vehicle not so obligated is in immediate hazard of s. -/
def immediateHazard (x : String) : Formula :=
  .existsUser "v"
    (.and (.not (.same (.var "v") vS))
      (.and (member "v" aggVehicle)
        (.and (notObligated "v" x)
          (.and (.derived "prim_closest_approach_within" [vS, .var "v"] [pYieldCriticalGap])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "v"] [pYieldCriticalGap])
                      .le pConflictClearance)))))

/-- i: some road user of the scene is in conflict with s (not proceeding cautiously). -/
def conflict : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
                  .le pConflictClearance)))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := member "s" aggVehicle

/-- Applicability: a (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer or a traffic-control signal; e (condition): prior to entering an intersection; f (condition): if a stop sign or a yield sign is erected at one or more entrances thereto; g (condition): although not a part of a through highway; j (condition): yielding to vehicles not so obligated to stop or yield; k (condition): and which are within the intersection; l (condition): or approaching; n (condition): during the time such driver is moving across or within the intersection -/
def applicability : Formula := .existsRegion (.lit "intersection") "x" (sel "x")

/-- Obligation: h (obligation): and shall proceed; i (standard): cautiously; m (standard): so closely as to constitute an immediate hazard -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies (sel "x") (.and (.not (immediateHazard "x")) (.not conflict)))

def rule : Rule :=
  { id := "NRS_484B_257_2_o2"
    laws := ["NRS-484B-257-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "cautiously"
          concepts := ["drv.motion.at_rest", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance", "p.halt_speed_tolerance"]
          convention := "traffic-conflict technique: proceeding cautiously is read as proceeding within the intersection only while no road user of the scene, of any class, approaches the subject within the time-to-collision threshold p.conflict_horizon to a closest centre distance at most p.conflict_clearance"
          surrogate := false }
      , { standard := "so closely as to constitute an immediate hazard"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.yield_critical_gap", "p.conflict_clearance"]
          convention := "gap acceptance at a stop-controlled intersection: a vehicle constitutes an immediate hazard where, under constant velocities, it approaches the subject within the critical gap p.yield_critical_gap to a closest centre distance at most p.conflict_clearance"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_257_2_o2
