/-
  LVMC_11_12_050_o2 — LVMC-11-12-050

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): The driver of any vehicle
    s2 (sibling): shall not turn such vehicle so as to proceed in the opposite direction
    s3a (sibling): upon any
    s3b (sibling): street
    s4 (sibling): in a business district
    s5 (boilerplate): and
    s6a (condition): shall not upon any
    s6b (condition): other
    s6c (condition): street
    s6d (obligation): so turn a vehicle
    s7 (exception): unless such movement can be made
    s8 (standard): in safety
    s9a (standard): and without interfering with
    s9b (condition): other traffic.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s6a: atoms ['st.highway', 'rel.occupies'], derived []
    s6d: atoms [], derived ['drv.motion.turns_to_opposite_direction']
    s9b: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    s7: atoms [], derived ['drv.motion.turns_to_opposite_direction']

  How each is written:
    s1  — the class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s6c, s6b — the assumptions: `asm.within_city_limits` declared, `asm.in_business_district`
          declared false (`.not (.asm …)`), in the applicability.
    s6a — `onHighway`: some region of kind `highway` (st.highway, the quantifier's kind) that `s`
          occupies (rel.occupies). Read `some_moment` of the occasion: the applicability holds where
          `s` is on a highway at the observation, or, at the rise of the turn, at some observation of
          the window `p.u_turn_window` behind at which the turn was under way
          (`.onceWithin .time W s (.and U onHighway)`).
    occasion under way — `U`: |kin.yaw_rate s| > p.yaw_rate_resolution.
    s6d — the duty: the turn `drv_motion_turns_to_opposite_direction(s; p.u_turn_window,
          p.u_turn_heading_min)` does not rise at the observation (`.not (.rises turn)`).
    s7  — meets_duty exception, beside the duty (`.or duty exception`), read `throughout` the
          occasion: no observation of the window behind at which the turn was under way and the
          movement was not made in safety and without interference
          (`.not (.onceWithin .time W s (.and U (.not madeSafely)))`).
    s8  — `madeSafely`, part (a): no other road user `o` of the traffic aggregate with
          prim_closest_approach_within(s, o; p.conflict_horizon) and
          prim_closest_approach_distance(s, o; p.conflict_horizon) < p.conflict_clearance.
    s9a — part (b): no other road user `o` of the traffic aggregate with
          drv_interaction_in_path_ahead(o, s) and kin_accel_longitudinal(o) ≤ −p.conflict_response_deceleration.
    s9b — "other traffic": `o` ranges over every road user of the scene with
          `ru_aggregate o "DEF-NRS-484A-285::traffic"`, `o` not `s` (`.not (.same o s)`); read
          `throughout` together with s7 (one counterexample search).

  No choice beyond the record's was needed: no narrowing of this session's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_12_050_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The quantified other road user of the traffic aggregate. -/
def vO : Arg := .var "o"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"
def pUTurnWindow : Term := .param "p.u_turn_window"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s6d, s7: the turn so as to proceed in the opposite direction. -/
def turn : Formula :=
  .derived "drv_motion_turns_to_opposite_direction" [vS] [pUTurnWindow, pUTurnHeadingMin]

/-- The occasion's `under_way`: the vehicle is turning (|kin.yaw_rate| above the resolution). -/
def underWay : Formula :=
  .cmp (.abs (.measure "kin_yaw_rate" [vS])) .gt pYawRateResolution

/-- s6a: `s` is upon a street — its footprint overlaps a highway region. -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "r" (.atom "rel_occupies" [vS, .var "r"] [])

/-- s9b: `o` is other traffic. -/
def otherTraffic : Formula :=
  .and (.not (.same vO vS)) (.atom "ru_aggregate" [vO, .lit "DEF-NRS-484A-285::traffic"] [])

/-- s8: a traffic conflict between `s` and `o` (closest approach within the horizon, below the clearance). -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon]) .lt pConflictClearance)

/-- s9a: `o`, finding `s` in its path ahead, decelerates at or beyond the conflict-response deceleration. -/
def interference : Formula :=
  .and (.derived "drv_interaction_in_path_ahead" [vO, vS] [])
       (.cmp (.measure "kin_accel_longitudinal" [vO]) .le (.neg pConflictResponseDeceleration))

/-- s7–s9: the movement made in safety and without interfering with other traffic, at one observation. -/
def madeSafely : Formula :=
  .forallUser "o" (.implies otherTraffic (.and (.not conflict) (.not interference)))

/-- Applicability: s6a (condition): shall not upon any; s6b (condition): other; s6c (condition): street; s9b (condition): other traffic. -/
def applicability : Formula :=
  .and (.asm "asm.within_city_limits")
    (.and (.not (.asm "asm.in_business_district"))
      (.or onHighway
        (.and (.rises turn) (.onceWithin .time pUTurnWindow "s" (.and underWay onHighway)))))

/-- Obligation: s6d (obligation): so turn a vehicle; s7 (exception, meets_duty: beside the duty): unless such movement can be made; s8 (standard): in safety; s9a (standard): and without interfering with -/
def obligation : Formula :=
  .or (.not (.rises turn))
      (.not (.onceWithin .time pUTurnWindow "s" (.and underWay (.not madeSafely))))

def rule : Rule :=
  { id := "LVMC_11_12_050_o2"
    laws := ["LVMC-11-12-050"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.within_city_limits", "asm.in_business_district"]
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "in safety"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance"]
          convention := "traffic-conflict technique: the turn is made in safety where, at every observation while it is under way, no other road user of the traffic aggregate approaches the vehicle within the conflict horizon to a closest-approach centre distance below the conflict clearance"
          surrogate := false }
      , { standard := "without interfering with"
          concepts := ["drv.interaction.in_path_ahead", "kin.accel_longitudinal"]
          params := ["p.conflict_response_deceleration"]
          convention := "a manoeuvre interferes with traffic where another road user, finding the turning vehicle in its path ahead, decelerates at or beyond the conflict-response deceleration, a braking level above coasting and engine braking"
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_12_050_o2
