/-
  NRS_484B_113_3 — NRS-484B-113-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): The driver of a vehicle
    s2 (boilerplate): 3.
    s3 (obligation): Shall in every case yield
    s4 (standard): the right-of-way
    s5 (condition): to moving traffic and pedestrians

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms [], derived ['drv.motion.reversing']
    s5: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-165::pedestrian', 'rel.occupies', 'st.highway'], derived ['drv.motion.at_rest']

  How each is written:
    s1: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the agency reading of
        'the driver' is the plan's observable reading, not restated).
    s3: the applicability is `drv_motion_reversing s` with p.halt_speed_tolerance: the duty is judged
        at each observation at which the vehicle backs.
    s4/s5: the obligation quantifies over every road user `t` of the scene other than `s`:
      (a) moving traffic: `ru_aggregate t traffic`, some region of kind highway `t` occupies
          (`rel_occupies t h`), `drv_motion_at_rest t` false, `ru_aggregate t pedestrian` false →
          no conflict: not (closest approach within p.conflict_horizon and its distance below
          p.conflict_clearance);
      (b) a pedestrian (`ru_aggregate t pedestrian`), moving or not → no conflict under
          p.pedestrian_yield_horizon / p.pedestrian_yield_clearance.
      The distance is undefined where the centres do not approach within the horizon; the
      conjunction with `prim_closest_approach_within` false decides it false there.
    `t` is anchored to `s` by the primitives, which read both; `h` by `rel_occupies t h`.
  No choice beyond the record: no narrowing of this session's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_113_3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
/-- The road user the obligation quantifies over. -/
def vT : Arg := .var "t"
/-- The highway region the road user uses. -/
def vH : Arg := .var "h"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianYieldClearance : Term := .param "p.pedestrian_yield_clearance"
def pPedestrianYieldHorizon : Term := .param "p.pedestrian_yield_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s3 — the vehicle is backing at the observation. -/
def applicability : Formula := .derived "drv_motion_reversing" [vS] [pHaltSpeedTolerance]

/-- s5: `t` is traffic. -/
def isTraffic : Formula := .atom "ru_aggregate" [vT, .lit "DEF-NRS-484A-285::traffic"] []

/-- s5: `t` is a pedestrian. -/
def isPedestrian : Formula := .atom "ru_aggregate" [vT, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- s5: 'using any highway': `t`'s footprint overlaps a region of kind highway. -/
def onHighway : Formula := .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vT, vH] [])

/-- s5: 'moving': `t` is not at rest. -/
def moving : Formula := .not (.derived "drv_motion_at_rest" [vT] [pHaltSpeedTolerance])

/-- s5 (a): `t` is moving traffic using a highway, and not a pedestrian. -/
def movingTraffic : Formula :=
  .and isTraffic (.and onHighway (.and moving (.not isPedestrian)))

/-- s4: a danger of a crash between `s` and `t` under a horizon and a clearance. -/
def conflict (horizon clearance : Term) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vT] [horizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vT] [horizon]) .lt clearance)

/-- Obligation: s3/s4/s5 — no conflict with moving traffic or with a pedestrian. -/
def obligation : Formula :=
  .forallUser "t"
    (.implies (.not (.same vS vT))
      (.and
        (.implies movingTraffic (.not (conflict pConflictHorizon pConflictClearance)))
        (.implies isPedestrian (.not (conflict pPedestrianYieldHorizon pPedestrianYieldClearance)))))

def rule : Rule :=
  { id := "NRS_484B_113_3"
    laws := ["NRS-484B-113-3"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "right-of-way (DEF-NRS-484A-210): another vehicle or pedestrian 'approaching under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other'"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance", "p.pedestrian_yield_horizon", "p.pedestrian_yield_clearance"]
          convention := "traffic-conflict technique: a danger of a crash exists where, under constant velocities, the two centres approach within the conflict horizon (time-to-collision threshold) to a centre distance below the conflict clearance; vehicle-vehicle and vehicle-pedestrian conflicts take their own horizon and clearance. Direction, speed and proximity, the definition's three factors, all enter the constant-velocity closest approach by degree."
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_113_3
