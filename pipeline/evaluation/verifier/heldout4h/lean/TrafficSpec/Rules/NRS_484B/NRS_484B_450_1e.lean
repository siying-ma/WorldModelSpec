/-
  NRS_484B_450_1e — NRS-484B-450-1e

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
    s9 (condition): (e) On a crosswalk

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    s9: atoms ['rel.occupies', 'st.crosswalk'], derived []

  How each span is written:
    s1/s3: binder s, class ru_aggregate(s, DEF-NRS-484A-320::vehicle); ru_subject(s) in the
      applicability (s is the ego).
    s9: applicability — some crosswalk c (quantifier kind `crosswalk`, marked or unmarked) with
      rel_occupies(s, c).
    s2: the duty is ¬ drv_motion_at_rest(s; p.halt_speed_tolerance); every exception (all
      meets_duty) is a disjunct beside it.
    s4: ∃ u ≠ s of DEF-NRS-484A-285::traffic with [drv_interaction_in_path_ahead(s, u) ∧
      rel_surface_gap(s, u) (the distance form, no component) ≤ p.queue_standstill_gap] ∨
      [prim_closest_approach_within(s, u; p.conflict_horizon) ∧
      prim_closest_approach_distance(s, u; p.conflict_horizon) < p.conflict_clearance].
    s5: requiredBy halt of s.
    s6: ∃ travel region r occupied by s, ∃ human_direction device h governing r with role
      police_officer and indication stop.
    s7: (i) ∃ travel region c occupied by s, ∃ intersection x with st_lane_enters(c, x), a stop
      sign or a traffic signal showing circular_red / red_arrow(any of the four directions) /
      flashing_red governs c, s does not occupy x, and s's ground distance
      (st_region_geometry_distance) to a stop line or crosswalk with st_entrance_of(·, c), or to
      x, is at most p.stop_point_tolerance; or (ii) ∃ travel region q occupied by s and a
      railway_signal_or_gate governing q with lights flashing or gate lowering or down.
  Choices the record left open: "s's footprint not overlapping x" is read as qualifying all three
  marks (it follows the whole list); the carrier c ranges over `travel_region` as the record names
  it, with the lane-first guard st.lane_enters's contract states for such a range (c is a lane, or
  no lane s occupies enters x), written as the gate prescribes it (st_lane, quantifier kind `lane`).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1e

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vU : Arg := .var "u"

def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
def distS (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]
def orAll : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (orAll rest)

/-- Class of `s` (s3): ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s1 (s is the ego, ru_subject) and s9: s's footprint overlaps a crosswalk,
    marked or unmarked (rel_occupies, st.crosswalk). -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "crosswalk") "c" (occ "s" "c"))

/-- s2: s at rest (drv.motion.at_rest, p.halt_speed_tolerance). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s4: some member u of the traffic aggregate, other than s, lies in s's path ahead with the gap
    between the bodies at most p.queue_standstill_gap, or s and u approach within
    p.conflict_horizon to a closest-approach centre distance below p.conflict_clearance. -/
def avoidConflict : Formula :=
  .existsUser "u"
    (.and (.not (.same vU vS))
      (.and (.atom "ru_aggregate" [vU, .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, vU] [])
            (.cmp (.measure "rel_surface_gap" [vS, vU]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, vU] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pConflictHorizon]) .lt
              pConflictClearance)))))

/-- s5: some rule of the library requires s to halt here. -/
def complianceWithLaw : Formula := .requiredBy .halt "s"

/-- s6: a direction of role police_officer with indication stop governs a travel region s occupies. -/
def policeDirection : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (occ "s" "r")
      (.existsDevice (.lit "human_direction") "h"
        (.and (governs "h" "r")
          (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
            (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])))))

/-- s7, first limb: a stop sign, or a signal head showing circular_red, a red_arrow of any
    direction or flashing_red, governs carrier `c`. -/
def haltDeviceOn (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" (governs "d" c))
    (.existsDevice (.lit "traffic_signal") "g"
      (.and (governs "g" c)
        (orAll ([ "circular_red", "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)",
                  "red_arrow(u_turn)", "flashing_red" ].map fun (i : String) =>
          Formula.atom "dev_traffic_signal_shows" [.var "g", .lit i] []))))

/-- s7: s's body within p.stop_point_tolerance of a stop line or crosswalk recorded as marking
    carrier `c`'s entrance, or of intersection `x`. -/
def atMark (c x : String) : Formula :=
  orAll
    [ .existsRegion (.lit "stop_line") "l"
        (.and (.atom "st_entrance_of" [.var "l", .var c] []) (.cmp (distS "l") .le pStopPointTolerance))
    , .existsRegion (.lit "crosswalk") "k"
        (.and (.atom "st_entrance_of" [.var "k", .var c] []) (.cmp (distS "k") .le pStopPointTolerance))
    , .cmp (distS x) .le pStopPointTolerance ]

/-- The lane-first guard st.lane_enters states for a carrier `c` ranged over `travel_region`: `c` is
    a lane, or no lane s occupies enters `x`. -/
def laneFirstGuard : Formula :=
  .or (.atom "st_lane" [.var "c"] [])
    (.not (.existsRegion (.lit "lane") "ln"
      (.and (occ "s" "ln") (.atom "st_lane_enters" [.var "ln", .var "x"] []))))

/-- s7: an official traffic-control device: (i) s occupies a carrier c entering intersection x, a stop
    sign or red / flashing red signal governs c, s is at c's marked place and does not overlap x; or
    (ii) a railway signal or gate, lights flashing or gate lowering or down, governs a travel region
    s occupies. -/
def deviceDirection : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "c"
      (.and (occ "s" "c")
        (.existsRegion (.lit "intersection") "x"
          (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
            (.and laneFirstGuard
            (.and (haltDeviceOn "c")
              (.and (.not (occ "s" "x")) (atMark "c" "x"))))))))
    (.existsRegion (.lit "travel_region") "q"
      (.and (occ "s" "q")
        (.existsDevice (.lit "railway_signal_or_gate") "y"
          (.and (governs "y" "q")
            (orAll
              [ .atom "dev_railway_signal_or_gate_lights" [.var "y", .lit "flashing"] []
              , .atom "dev_railway_signal_or_gate_gate" [.var "y", .lit "lowering"] []
              , .atom "dev_railway_signal_or_gate_gate" [.var "y", .lit "down"] [] ])))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  orAll [ .not atRest, avoidConflict, complianceWithLaw, policeDirection, deviceDirection ]

def rule : Rule :=
  { id := "NRS_484B_450_1e"
    laws := ["NRS-484B-450-1e"]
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
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_450_1e
