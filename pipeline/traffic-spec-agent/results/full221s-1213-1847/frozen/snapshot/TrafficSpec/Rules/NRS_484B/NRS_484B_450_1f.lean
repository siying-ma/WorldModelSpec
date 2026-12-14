/-
  NRS_484B_450_1f — NRS-484B-450-1f

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s0 (boilerplate): 1.
    s1 (subject): A person
    s2 (obligation): shall not stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): or in compliance with law
    s6 (exception): or the directions of a police officer
    s7 (exception): or official traffic-control device
    s8 (boilerplate): in any of the following places:
    s9 (condition): (f) Within 20 feet of a crosswalk

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    s9: atoms ['st.crosswalk', 'st.region_geometry'], derived []

  Literals the text states (each written through its Units constructor):
    s9: 20 ft — 20 feet

  How each span is written:
    s1, s3 (class of s): `ru_subject s` and `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    s9 (applicability): some region of kind crosswalk whose ground distance from s's body
      (`st_region_geometry_distance`) is at most the literal 20 ft.
    s2 (duty): s not at rest, `drv_motion_at_rest s` with p.halt_speed_tolerance, negated.
    s4 (meets_duty, beside the duty): some road user u, not s, of the traffic aggregate, with
      either `drv_interaction_in_path_ahead s u` and the surface gap (`rel_surface_gap`, the
      distance read) at most p.queue_standstill_gap, or `prim_closest_approach_within s u` over
      p.conflict_horizon and the closest-approach centre distance below p.conflict_clearance.
    s5 (meets_duty): `requiredBy .halt "s"`.
    s6 (meets_duty): some human_direction device of role police_officer and indication stop
      governing a travel region s occupies.
    s7 (meets_duty): some travel region c s occupies, entering (`st_lane_enters`) an
      intersection x; a stop sign governing c, or a traffic signal governing c showing
      circular_red, red_arrow(left|right|straight|u_turn) or flashing_red; s's body within
      p.stop_point_tolerance of a stop line or a crosswalk recorded as marking c's entrance
      (`st_entrance_of`), or of x; s not occupying x. Or some railway signal or gate with lights
      flashing or gate lowering or down governing a travel region s occupies.
      The carrier c, ranged over `travel_region`, carries the lane-first guard st.lane_enters'
      contract prescribes (and the gate requires): c is a lane (`st_lane`), or no lane s occupies
      enters x; the guard reads the kind `lane`, which the record does not list among s7's atoms.
  No choice beyond the record's own mapping was made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1f

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- s9: the literal 20 feet. -/
def twentyFeet : Term := .lit (Units.feet 20) .metre

def vU : Arg := .var "u"
def vC : Arg := .var "c"
def vX : Arg := .var "x"

/-- The ground distance from s's body to a region variable. -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: s9 (condition): (f) Within 20 feet of a crosswalk -/
def applicability : Formula :=
  .existsRegion (.lit "crosswalk") "w" (.cmp (distTo "w") .le twentyFeet)

/-- s2: s is at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s4: some other road user of the traffic aggregate holds s in place or is in conflict with it. -/
def avoidConflict : Formula :=
  .existsUser "u"
    (.and (.not (.same vS vU))
      (.and (.atom "ru_aggregate" [vU, .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, vU] [])
            (.cmp (.measure "rel_surface_gap" [vS, vU]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, vU] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pConflictHorizon]) .lt
              pConflictClearance)))))

/-- s5: some rule of the library requires s to halt. -/
def complianceWithLaw : Formula := .requiredBy .halt "s"

/-- s6: a police officer's direction to stop governs a travel region s occupies. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.existsRegion (.lit "travel_region") "r"
      (.and (.atom "rel_occupies" [vS, .var "r"] [])
        (.and (.atom "dev_governs" [.var "d", .var "r"] [])
          (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
            (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])))))

/-- s7: a red indication shown by signal head `g`. -/
def showsRed (g : String) : Formula :=
  let sh := fun (i : String) => Formula.atom "dev_traffic_signal_shows" [.var g, .lit i] []
  .or (sh "circular_red")
    (.or (sh "red_arrow(left)")
      (.or (sh "red_arrow(right)")
        (.or (sh "red_arrow(straight)")
          (.or (sh "red_arrow(u_turn)") (sh "flashing_red")))))

/-- s7: a stop sign, or a signal head showing red, governs carrier c. -/
def deviceRequiresHaltOn : Formula :=
  .or
    (.existsDevice (.lit "stop_sign") "g" (.atom "dev_governs" [.var "g", vC] []))
    (.existsDevice (.lit "traffic_signal") "h"
      (.and (.atom "dev_governs" [.var "h", vC] []) (showsRed "h")))

/-- s7: s's body within the stop-point tolerance of a stop line or crosswalk marking c's entrance,
    or of the intersection x. -/
def atMarkedPlace : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "l"
      (.and (.atom "st_entrance_of" [.var "l", vC] [])
        (.cmp (distTo "l") .le pStopPointTolerance)))
    (.or
      (.existsRegion (.lit "crosswalk") "k"
        (.and (.atom "st_entrance_of" [.var "k", vC] [])
          (.cmp (distTo "k") .le pStopPointTolerance)))
      (.cmp (distTo "x") .le pStopPointTolerance))

/-- s7: the lane-first guard of `st.lane_enters` on carrier c: c is a lane, or no lane s occupies
    enters x. -/
def laneFirst : Formula :=
  .or (.atom "st_lane" [vC] [])
    (.not (.existsRegion (.lit "lane") "l"
      (.and (.atom "rel_occupies" [vS, .var "l"] [])
        (.atom "st_lane_enters" [.var "l", vX] []))))

/-- s7: the halt at the approach's marked place under a stop sign or a red signal. -/
def approachDevice : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, vC] [])
      (.existsRegion (.lit "intersection") "x"
        (.and (.atom "st_lane_enters" [vC, vX] [])
          (.and laneFirst
          (.and deviceRequiresHaltOn
            (.and atMarkedPlace (.not (.atom "rel_occupies" [vS, vX] []))))))))

/-- s7: an active railway signal or gate governs a travel region s occupies. -/
def railwayDevice : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "y"
    (.existsRegion (.lit "travel_region") "q"
      (.and (.atom "rel_occupies" [vS, .var "q"] [])
        (.and (.atom "dev_governs" [.var "y", .var "q"] [])
          (.or (.atom "dev_railway_signal_or_gate_lights" [.var "y", .lit "flashing"] [])
            (.or (.atom "dev_railway_signal_or_gate_gate" [.var "y", .lit "lowering"] [])
              (.atom "dev_railway_signal_or_gate_gate" [.var "y", .lit "down"] []))))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or avoidConflict
      (.or complianceWithLaw
        (.or policeDirection
          (.or approachDevice railwayDevice))))

def rule : Rule :=
  { id := "NRS_484B_450_1f"
    laws := ["NRS-484B-450-1f"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_450_1f
