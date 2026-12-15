/-
  NRS_484B_270_3_o1 — NRS-484B-270-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (boilerplate): 3.
    a2 (subject): The driver of a motor vehicle
    a3 (obligation): shall yield
    a4 (standard): the right-of-way
    a5 (trigger): to any person riding a bicycle, an electric bicycle or an electric scooter
    a6 (trigger): or a pedestrian
    a7 (reference): as provided in subsection 6 of NRS 484B.297 [NRS-484B-297-6]
    a8 (trigger): on the pathway or lane
    a9 (sibling): The driver of a motor vehicle shall not enter, stop, stand, park or drive within a pathway or lane provided for bicycles, electric bicycles or electric scooters except: (a) When entering or exiting an alley or driveway; (b) When operating or parking a disabled vehicle; (c) To avoid conflict with other traffic; (d) In the performance of official duties; (e) In compliance with the directions of a police officer; or (f) In an emergency

  Elements (span → atoms, derived):
    a2: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    a3: atoms [], derived ['drv.motion.at_rest']
    a5: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    a6: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    a8: atoms ['rel.occupies', 'st.bicycle_lane_or_path'], derived []

  Compositions (span → node, as, map):
    a7: NRS_484B_297_6_o1 as condition map {'s': 'u'}

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    a7: NRS_484B_297_6_o2 cumulative map {} — witnesses no_effect_1_complied, no_effect_1_broken

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_270_3_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    a2: the subject binder `s` carries `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`; 'the
        driver of' is the plan's agency reading (the vehicle's motion), not restated here.
    a5: the protected road user `u` (a quantified road user other than `s`) carries one of the
        three aggregates bicycle / electric bicycle / electric scooter, each its own `ru_aggregate`
        leaf, joined by `or`.
    a6 + a7: or `u` carries the pedestrian aggregate and the case `travel_in_bicycle_lane` of
        NRS_484B_297_6_o1 holds with its `s` mapped to `u` (`ruleCase`, the node's `condition`
        composition naming a case).
    a8: `u`'s footprint overlaps some region of kind `bicycle_lane_or_path` (`rel_occupies`).
    a4: the conflict of the operationalization: `prim_closest_approach_within s u` over
        p.conflict_horizon and the closest-approach centre distance below p.conflict_clearance.
    a3: `s` at rest (`drv_motion_at_rest` with p.halt_speed_tolerance) wherever it is in such a
        conflict with a selected `u`.
  The obligation re-binds `u` with its whole selection (a5/a6/a7/a8), as the record states.
  No reading of my own: `narrowings` is empty.
-/

def vU : Arg := .var "u"
def vR : Arg := .var "r"

/-- Membership of road user `x` in the admitted aggregate `id`. -/
def agg (x : Arg) (id : String) : Formula := .atom "ru_aggregate" [x, .lit id] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := agg vS "DEF-NRS-484A-130::motor_vehicle"

/-- a8: `u`'s footprint overlaps a bicycle lane or path. -/
def inBicycleLane : Formula :=
  .existsRegion (.lit "bicycle_lane_or_path") "r" (.atom "rel_occupies" [vU, vR] [])

/-- a5: a person riding a bicycle, an electric bicycle or an electric scooter (the ridden device). -/
def ridesProtectedDevice : Formula :=
  .or (agg vU "DEF-NRS-484A-025::bicycle")
    (.or (agg vU "DEF-NRS-484B-017::electric_bicycle")
      (agg vU "DEF-NRS-484B-018::electric_scooter"))

/-- a6 + a7: a pedestrian as provided in NRS 484B.297(6): the case travel_in_bicycle_lane. -/
def pedestrianAsProvided : Formula :=
  .and (agg vU "DEF-NRS-484A-165::pedestrian")
    (.ruleCase "NRS_484B_297_6_o1" "travel_in_bicycle_lane" [("s", "u")])

/-- The whole selection of the protected road user `u`. -/
def protectedUser : Formula :=
  .and (.not (.same vS vU))
    (.and inBicycleLane (.or ridesProtectedDevice pedestrianAsProvided))

/-- Applicability: a5 (trigger): to any person riding a bicycle, an electric bicycle or an electric scooter; a6 (trigger): or a pedestrian; a8 (trigger): on the pathway or lane -/
def applicability : Formula := .existsUser "u" protectedUser

/-- a4: the serious conflict of `s` and `u` (traffic-conflict technique). -/
def inConflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vU] [pConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pConflictHorizon]) .lt
      pConflictClearance)

/-- a3: `s` at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Obligation: a3 (obligation): shall yield; a4 (standard): the right-of-way -/
def obligation : Formula :=
  .forallUser "u" (.implies (.and protectedUser inConflict) atRest)

def rule : Rule :=
  { id := "NRS_484B_270_3_o1"
    laws := ["NRS-484B-270-3"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "the right-of-way: the right to proceed in preference to another approaching 'under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other' (DEF-NRS-484A-210)"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance"]
          convention := "traffic-conflict technique: two road users whose centres, under constant velocities, approach within p.conflict_horizon to a closest distance below p.conflict_clearance are in a serious conflict, the danger of a crash unless one grants precedence"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_270_3_o1
