/-
  LVMC_11_22_090_o1 — LVMC-11-22-090

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): No person
    s2 (obligation): shall open the door
    s3 (subject): of a motor vehicle
    s4 (condition): on the side available to moving traffic
    s5 (standard): unless and until it is reasonably safe to do so
    s6 (sibling): nor shall any person
    s7 (sibling): leave a door open
    s8 (sibling): upon the side
    s9 (sibling): of a vehicle
    s10 (sibling): available to moving traffic
    s11 (sibling): for a period of time longer than necessary to load or unload passengers

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms ['sig.door_open'], derived []
    s3: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    s4: atoms ['sig.door_open', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.motion.at_rest']

  How each is written:
    s3: the class of `s` is `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
    s1: `ru_subject s` in the applicability: the vehicle judged is the scene's ego (the record's
        observable reading of the person who opens the door).
    s2 + s4 (door side): the applicability is the rise of `sig_door_open s "traffic"`: a door on the
        traffic side open here and not at the previous observation.
    s4 (moving traffic) + s5: the obligation quantifies over every road user `u` of the scene that is
        traffic (`ru_aggregate u "DEF-NRS-484A-285::traffic"`) and not at rest
        (`drv_motion_at_rest u p.halt_speed_tolerance`), and forbids that `u` approaches `s` within
        `p.door_opening_horizon` (`prim_closest_approach_within s u`) to a closest-approach centre
        distance (`prim_closest_approach_distance s u`) below `p.door_opening_clearance`.
        `u` is tied to `s` by the two primitives.
    "other than s": the subject is not excluded by a `same` leaf: the closest approach of a track
        with itself never exists (zero relative velocity, `closestApproach` returns none), so the
        subject never conflicts with itself and a `same` leaf would decide nothing on any trace.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_22_090_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The quantified road user: a member of the moving traffic. -/
def vU : Arg := .var "u"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDoorOpeningClearance : Term := .param "p.door_opening_clearance"
def pDoorOpeningHorizon : Term := .param "p.door_opening_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- s2 + s4: a door on the traffic side of `s` is open here and was not at the previous observation. -/
def doorOpensTrafficSide : Formula :=
  .rises (.atom "sig_door_open" [vS, .lit "traffic"] [])

/-- Applicability: s1 (the ego), s2 + s4 (a traffic-side door opens). -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] []) doorOpensTrafficSide

/-- s4: `u` is moving traffic: a member of the traffic aggregate, not at rest. -/
def movingTraffic : Formula :=
  .and (.atom "ru_aggregate" [vU, .lit "DEF-NRS-484A-285::traffic"] [])
       (.not (.derived "drv_motion_at_rest" [vU] [pHaltSpeedTolerance]))

/-- s5: `u` approaches `s` within the horizon to a closest-approach centre distance below the
    clearance (the door-zone conflict of the operationalization). -/
def doorZoneConflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vU] [pDoorOpeningHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pDoorOpeningHorizon])
             .lt pDoorOpeningClearance)

/-- Obligation: s2 (obligation): shall open the door; s5 (standard): unless and until it is
    reasonably safe to do so — no moving road user of the traffic is in door-zone conflict. -/
def obligation : Formula :=
  .forallUser "u" (.implies movingTraffic (.not doorZoneConflict))

def rule : Rule :=
  { id := "LVMC_11_22_090_o1"
    laws := ["LVMC-11-22-090"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "reasonably safe (to open the door on the traffic side)"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.door_opening_horizon", "p.door_opening_clearance"]
          convention := "door-zone conflict: at the moment the door opens, no moving road user of the traffic approaches the vehicle, under constant velocities, within the door-opening horizon to a closest-approach centre distance below the door-opening clearance (the swept door plus the passing road user's half-width and a margin); the closest-approach distance and time enter the bound, so a nearer or faster approach is judged by its own magnitude"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_22_090_o1
