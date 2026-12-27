/-
  NRS_484B_113_1 — NRS-484B-113-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): The driver of a vehicle:
    s2 (boilerplate): 1.
    s3 (obligation): Shall not back the vehicle
    s4 (exception): unless such movement can be made
    s5 (standard): with reasonable safety
    s6 (standard): and without interfering with
    s7 (condition): other traffic;

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms [], derived ['drv.motion.reversing']
    s4: atoms [], derived ['drv.motion.reversing']
    s7: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []

  How each is written:
    s1  the class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`; "driver" is the record's
        observable reading (agency), carried by the vehicle's own motion.
    s3  the duty "shall not back": `.not backs`, with `backs` = `drv_motion_reversing s` at
        p.halt_speed_tolerance. The node's applicability is that same backing, so the rule is
        engaged exactly where s backs.
    s4  meets_duty exception, written beside the duty: `.or (.not backs) (.and backs (s5 ∧ s6))`
        — "such movement" is the same backing, made under both standards.
    s5  reasonable safety, the traffic-conflict operationalization: for every road user `u` of the
        scene other than s (whatever its class), not (prim_closest_approach_within s u horizon and
        prim_closest_approach_distance s u horizon < p.conflict_clearance). The `within` conjunct
        decides the conjunction wherever the distance is undefined.
    s6+s7  without interfering with other traffic: for every road user `v` that is a member of
        DEF-NRS-484A-285::traffic, is not s, and has s in its path ahead
        (drv_interaction_in_path_ahead v s), its longitudinal acceleration is not at or below
        −p.conflict_response_deceleration (it does not decelerate at that rate or more).

  No choice beyond the record's was needed: no narrowing of this session's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_113_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables: `u` any other road user (s5), `v` a member of other traffic (s6/s7). -/
def vU : Arg := .var "u"
def vV : Arg := .var "v"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s3/s4: s backs the vehicle (moves backwards at the observation). -/
def backs : Formula := .derived "drv_motion_reversing" [vS] [pHaltSpeedTolerance]

/-- s5: a serious conflict between s and road user `u`: their centres approach within the horizon
    to a closest-approach distance below the clearance. -/
def seriousConflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vU] [pConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pConflictHorizon]) .lt
             pConflictClearance)

/-- s5: with reasonable safety — no road user of the scene other than s in serious conflict with s. -/
def reasonableSafety : Formula :=
  .forallUser "u" (.implies (.not (.same vU vS)) (.not seriousConflict))

/-- s6/s7: `v` is a member of other traffic with s in its path ahead. -/
def otherTrafficFacingS : Formula :=
  .and (.atom "ru_aggregate" [vV, .lit "DEF-NRS-484A-285::traffic"] [])
       (.and (.not (.same vV vS))
             (.derived "drv_interaction_in_path_ahead" [vV, vS] []))

/-- s6: `v` decelerates at the response deceleration or more. -/
def responds : Formula :=
  .cmp (.measure "kin_accel_longitudinal" [vV]) .le (.neg pConflictResponseDeceleration)

/-- s6/s7: without interfering with other traffic. -/
def withoutInterfering : Formula :=
  .forallUser "v" (.implies otherTrafficFacingS (.not responds))

/-- Applicability: s backs (the node's applicability). -/
def applicability : Formula := backs

/-- Obligation: s3 (shall not back) or, s4 meets_duty beside it, the backing made with reasonable
    safety (s5) and without interfering with other traffic (s6, s7). -/
def obligation : Formula :=
  .or (.not backs) (.and backs (.and reasonableSafety withoutInterfering))

def rule : Rule :=
  { id := "NRS_484B_113_1"
    laws := ["NRS-484B-113-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "with reasonable safety"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance"]
          convention := "traffic-conflict technique: a backing movement is not made with reasonable safety where some other road user of the scene, whatever its class, approaches the backing vehicle within the time-to-collision horizon p.conflict_horizon to a closest-approach centre distance below p.conflict_clearance (a serious conflict); the closest approach is computed under constant velocities, so the bound reads the degree of the conflict through the approach time and distance"
          surrogate := false }
      , { standard := "without interfering with"
          concepts := ["drv.interaction.in_path_ahead", "kin.accel_longitudinal"]
          params := ["p.conflict_response_deceleration"]
          convention := "evasive-action indicator of the traffic-conflict technique: a member of traffic (DEF-NRS-484A-285 \"pedestrians, ridden or herded animals, vehicles and other conveyances either singly or together using any highway for purposes of travel\") other than the backing vehicle is interfered with where, with the backing vehicle in its path ahead (drv.interaction.in_path_ahead of it and the backing vehicle), it decelerates at p.conflict_response_deceleration or more, a deceleration above coasting and engine braking that shows a response to the backing vehicle"
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_113_1
