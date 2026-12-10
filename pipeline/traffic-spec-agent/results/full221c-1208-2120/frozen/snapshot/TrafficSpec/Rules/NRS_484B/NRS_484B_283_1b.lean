/-
  NRS_484B_283_1b — NRS-484B-283-1b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (reference): Except as otherwise provided in NRS 484B.287 [NRS-484B-287-1a, NRS-484B-287-1b, NRS-484B-287-1c, NRS-484B-287-1d, NRS-484B-287-1e], 484B.290 [NRS-484B-290] and 484B.350 [NRS-484B-350-1a, NRS-484B-350-1b]:
    s3 (boilerplate): (b)
    s4 (subject): A pedestrian
    s5 (obligation): shall not suddenly leave a curb or other place of safety and walk or run into the path of a vehicle
    s6 (standard): which is so close that it is impossible for the driver to yield.

  Elements (span → atoms, derived):
    s4: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    s5: atoms ['rel.occupies', 'st.roadway', 'st.safety_zone', 'ru.aggregate=DEF-NRS-484A-320::vehicle', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.position.enters_region', 'drv.position.leaves_region', 'drv.motion.at_rest']

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    s2: NRS_484B_287_1a cumulative map {'s': 's'} — witnesses no_effect_1_complied, no_effect_1_broken
    s2: NRS_484B_287_1b cumulative map {'s': 's'} — witnesses no_effect_2_complied, no_effect_2_broken
    s2: NRS_484B_287_1c cumulative map {'s': 's'} — witnesses no_effect_3_complied, no_effect_3_broken
    s2: NRS_484B_287_1d cumulative map {'s': 's'} — witnesses no_effect_4_complied, no_effect_4_broken
    s2: NRS_484B_287_1e cumulative map {'s': 's'} — witnesses no_effect_5_complied, no_effect_5_broken
    s2: NRS_484B_290_o1 cumulative map {'p': 's'} — witnesses no_effect_6_complied, no_effect_6_broken
    s2: NRS_484B_290_o2 cumulative map {'p': 's'} — witnesses no_effect_7_complied, no_effect_7_broken
    s2: NRS_484B_290_o3 cumulative map {'p': 's'} — witnesses no_effect_8_complied, no_effect_8_broken
    s2: NRS_484B_350_1a cumulative map {} — witnesses no_effect_9_complied, no_effect_9_broken
    s2: NRS_484B_350_1b cumulative map {} — witnesses no_effect_10_complied, no_effect_10_broken

  How each span is written:
    s4: the class of s is ru_aggregate(s, DEF-NRS-484A-165::pedestrian).
    s5 (applicability, the departure): some roadway r that s occupies and enters at the observation
        (rel_occupies with drv_position_enters_region: stepping off the curb), or some safety zone z
        that s leaves at the observation (drv_position_leaves_region) with s's footprint then on some
        roadway (rel_occupies). The rel_occupies beside the entry adds nothing the entry does not
        imply; it ties r to s by the anchoring atom.
    s5 (obligation), "suddenly": no observation of the window p.pedestrian_sudden_departure_window
        behind at which s is at rest (drv_motion_at_rest with p.halt_speed_tolerance).
    s5, "into the path of a vehicle": some road user v of DEF-NRS-484A-320::vehicle whose centre
        approaches s's within p.pedestrian_crossing_conflict_horizon
        (prim_closest_approach_within) to a centre distance below
        p.pedestrian_crossing_conflict_clearance (prim_closest_approach_distance).
    s6, the record's stopping-distance operationalization, multiplied through by 2a so that no
        division appears: speed² + 2a·t_pr·speed > 2a·gap, with speed = kin_speed(v),
        gap = rel_surface_gap(v, s), a = p.emergency_braking_deceleration (2a written a + a),
        t_pr = p.perception_reaction_time.
    Violated where the departure is sudden and such a vehicle exists; compliant otherwise.
  No choice beyond the record's own readings was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_283_1b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pEmergencyBrakingDeceleration : Term := .param "p.emergency_braking_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"
def pPedestrianSuddenDepartureWindow : Term := .param "p.pedestrian_sudden_departure_window"
def pPerceptionReactionTime : Term := .param "p.perception_reaction_time"

def zeroMetres : Term := .lit Q.zero .metre

def vV : Arg := .var "v"
def vR : Arg := .var "r"
def vZ : Arg := .var "z"

/-- Class of `s` (s4): ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- s5, "leave a curb": s enters a roadway at the observation (it steps off the curb onto it). -/
def leavesCurb : Formula :=
  .existsRegion (.lit "roadway") "r"
    (.and (.atom "rel_occupies" [vS, vR] [])
          (.derived "drv_position_enters_region" [vS, vR] []))

/-- s5, "or other place of safety": s leaves a safety zone at the observation, its footprint then
    overlapping a roadway. -/
def leavesSafetyZone : Formula :=
  .and
    (.existsRegion (.lit "safety_zone") "z" (.derived "drv_position_leaves_region" [vS, vZ] []))
    (.existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vS, vR] []))

/-- Applicability: s departs a place of safety at the observation. -/
def applicability : Formula := .or leavesCurb leavesSafetyZone

/-- s5, "suddenly": s was at rest at no observation of the departure window behind. -/
def sudden : Formula :=
  .not (.onceWithin .time pPedestrianSuddenDepartureWindow "s"
          (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))

/-- v's speed. -/
def speedV : Term := .measure "kin_speed" [vV]

/-- The gap between the bodies of v and s. -/
def gapVS : Term := .measure "rel_surface_gap" [vV, vS]

/-- Twice the full-braking deceleration. -/
def twiceDecel : Term := .add pEmergencyBrakingDeceleration pEmergencyBrakingDeceleration

/-- s6, "so close that it is impossible for the driver to yield": v's stopping distance
    speed·t_pr + speed²/(2a) exceeds the gap, written multiplied through by 2a (no division):
    speed² + 2a·t_pr·speed > 2a·gap. -/
def cannotYield : Formula :=
  .cmp (.add (.mul speedV speedV) (.mul twiceDecel (.mul pPerceptionReactionTime speedV)))
       .gt (.mul twiceDecel gapVS)

/-- s5, "into the path of a vehicle": a predicted conflict of the two centres. -/
def intoPath : Formula :=
  .and (.derived "prim_closest_approach_within" [vV, vS] [pPedestrianCrossingConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vV, vS] [pPedestrianCrossingConflictHorizon])
             .lt pPedestrianCrossingConflictClearance)

/-- Some vehicle into whose path s steps and that is too close to yield. -/
def vehicleTooClose : Formula :=
  .existsUser "v"
    (.and (.atom "ru_aggregate" [vV, .lit "DEF-NRS-484A-320::vehicle"] [])
          (.and intoPath cannotYield))

/-- Obligation (s5, s6): the departure is not both sudden and into the path of a vehicle too close
    to yield. -/
def obligation : Formula := .not (.and sudden vehicleTooClose)

def rule : Rule :=
  { id := "NRS_484B_283_1b"
    laws := ["NRS-484B-283-1b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "so close that it is impossible for the driver to yield"
          concepts := ["kin.speed", "rel.surface_gap"]
          params := ["p.perception_reaction_time", "p.emergency_braking_deceleration"]
          convention := "stopping-distance model: the vehicle cannot yield where its stopping distance, speed times the perception-reaction time plus the square of its speed over twice the full-braking deceleration, exceeds the gap between its body and the pedestrian's (rel.surface_gap 'distance between the nearest points of two bodies'; kin.speed 'magnitude of velocity')"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_283_1b
