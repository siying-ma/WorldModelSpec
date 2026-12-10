/-
  LVMC_11_52_130_A13 — LVMC-11-52-130-A13

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): (A) No person
    s2 (obligation): shall stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): in compliance with law
    s6 (exception): or the directions of a police officer
    s7 (exception): or a traffic control device
    s8 (boilerplate): in any of the following places
    s9 (condition): (13) Within thirty feet of any official traffic control signal or device
    s10 (condition): located at the side of any roadway, highway, street or other public thoroughfare

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry'], derived []
    s9: atoms ['dev.traffic_signal', 'dev.pedestrian_signal', 'dev.stop_sign', 'dev.yield_sign', 'dev.regulatory_sign', 'dev.speed_limit_sign', 'dev.zone_sign', 'dev.crossing_warning_signal', 'dev.speed_limit_beacon', 'dev.railway_signal_or_gate', 'dev.position', 'kin.position', 'kin.heading', 'kin.extent'], derived []
    s10: atoms ['dev.mounting'], derived []

  Literals the text states (each written through its Units constructor):
    s9: 30 ft — thirty feet

  How each span is written:
    s1/s3: the binder s, class `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    s9/s10: applicability is a disjunction over the ten device kinds, each
      `existsDevice <kind> d (dev_mounting d roadside ∧ within30ft d)`. The distance is the record's
      footprint-to-point formula; with a = max(|along| − length/2, 0), b = max(|across| − width/2, 0),
      it is written scaled by four, (4a)² + (4b)² ≤ (4 · 30 ft)², so that no constant but the
      text's thirty feet enters: with A = |along| + |along| − length, 4a = A + |A| (and likewise b).
      Equivalent to a² + b² ≤ (30 ft)²; no choice.
    s2: `drv_motion_at_rest s` (p.halt_speed_tolerance); the duty is its negation.
    s4: some road user t, not s, of DEF-NRS-484A-285::traffic, with closest approach within
      p.conflict_horizon at a centre distance < p.conflict_clearance, or in s's path ahead with
      rel_surface_gap (the distance) ≤ p.queue_standstill_gap.
    s5: `requiredBy .halt "s"`.
    s6: a human_direction device of role police_officer, indication stop, governing a travel region
      s occupies.
    s7: a travel region s occupies, governed by a stop sign or by a signal head showing circular_red,
      red_arrow(any direction) or flashing_red, with a stop line or crosswalk recorded as marking its
      entrance within p.stop_point_tolerance of s's body (st_region_geometry_distance); or a railway
      signal or gate with lights flashing or gate lowering/down governing a travel region s occupies.
    The four exceptions are meets_duty: disjoined beside the duty in the obligation.
    No reading was chosen beyond the record: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A13

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- s1/s3: the vehicle aggregate, claimed as one atom. -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-! ### s9/s10: a roadside device within thirty feet of s's body -/

/-- s9: the literal thirty feet, as the text states it. -/
def thirtyFeet : Term := .lit (Units.feet 30) .metre

/-- Component `k` of the device's position minus s's reference point. -/
def offset (d : String) (k : String) : Term :=
  .sub (.measure "dev_position" [.var d, .lit k]) (.measure "kin_position" [vS, .lit k])

def headingX : Term := .measure "kin_heading" [vS, .lit "x"]
def headingY : Term := .measure "kin_heading" [vS, .lit "y"]

/-- The offset along s's heading. -/
def along (d : String) : Term :=
  .add (.mul (offset d "x") headingX) (.mul (offset d "y") headingY)

/-- The offset along the heading's left normal (−hy, hx). -/
def across (d : String) : Term :=
  .sub (.mul (offset d "y") headingX) (.mul (offset d "x") headingY)

/-- Four times the excess of |c| over half the full extent e, floored at zero:
    with A = 2|c| − e, 4 · max(|c| − e/2, 0) = A + |A|. Scaled so that no constant other than the
    text's enters, and written without a selection. -/
def excess4 (c : Term) (e : Term) : Term :=
  let a : Term := .sub (.add (.abs c) (.abs c)) e
  .add a (.abs a)

/-- Four times thirty feet. -/
def thirtyFeet4 : Term := .add (.add thirtyFeet thirtyFeet) (.add thirtyFeet thirtyFeet)

/-- s9: the ground distance from s's footprint rectangle to the device position is at most thirty
    feet: (4a)² + (4b)² ≤ (4 · 30 ft)², i.e. a² + b² ≤ (30 ft)². -/
def within30ft (d : String) : Formula :=
  let a := excess4 (along d) (.measure "kin_extent" [vS, .lit "length"])
  let b := excess4 (across d) (.measure "kin_extent" [vS, .lit "width"])
  .cmp (.add (.mul a a) (.mul b b)) .le (.mul thirtyFeet4 thirtyFeet4)

/-- s10 and s9: the device is mounted at the side of the roadway and lies within thirty feet. -/
def roadsideNear (d : String) : Formula :=
  .and (.atom "dev_mounting" [.var d, .lit "roadside"] []) (within30ft d)

def nearKind (k : String) : Formula := .existsDevice (.lit k) "d" (roadsideNear "d")

/-- Applicability: s9 (condition): (13) Within thirty feet of any official traffic control signal or device; s10 (condition): located at the side of any roadway, highway, street or other public thoroughfare -/
def applicability : Formula :=
  .or (nearKind "traffic_signal")
  (.or (nearKind "pedestrian_signal")
  (.or (nearKind "stop_sign")
  (.or (nearKind "yield_sign")
  (.or (nearKind "regulatory_sign")
  (.or (nearKind "speed_limit_sign")
  (.or (nearKind "zone_sign")
  (.or (nearKind "crossing_warning_signal")
  (.or (nearKind "speed_limit_beacon")
       (nearKind "railway_signal_or_gate")))))))))

/-! ### s2 and its exceptions -/

/-- s2: s at rest at the observation. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s4: some road user t of the traffic aggregate, other than s, approaches s within the horizon to
    a centre distance below the clearance, or lies in s's path ahead within the standstill gap. -/
def conflict : Formula :=
  .existsUser "t"
    (.and (.not (.same (.var "t") vS))
    (.and (.atom "ru_aggregate" [.var "t", .lit "DEF-NRS-484A-285::traffic"] [])
      (.or
        (.and (.derived "prim_closest_approach_within" [vS, .var "t"] [pConflictHorizon])
              (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "t"] [pConflictHorizon]) .lt pConflictClearance))
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "t"] [])
              (.cmp (.measure "rel_surface_gap" [vS, .var "t"]) .le pQueueStandstillGap)))))

/-- s5: some rule of the library requires s to halt here. -/
def requiredHalt : Formula := .requiredBy .halt "s"

/-- s6: a police officer's stop direction governs a travel region s's footprint overlaps. -/
def officerStop : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
    (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
      (.existsRegion (.lit "travel_region") "cP"
        (.and (.atom "dev_governs" [.var "h", .var "cP"] [])
              (.atom "rel_occupies" [vS, .var "cP"] [])))))

/-- s7: a signal head governing region `c` displays circular red, a red arrow or flashing red. -/
def redSignalGoverns (c : String) : Formula :=
  .existsDevice (.lit "traffic_signal") "g"
    (.and (.atom "dev_governs" [.var "g", .var c] [])
      (.or (.atom "dev_traffic_signal_shows" [.var "g", .lit "circular_red"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(right)"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(straight)"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(u_turn)"] [])
           (.atom "dev_traffic_signal_shows" [.var "g", .lit "flashing_red"] [])))))))

/-- s7: a stop sign governs region `c`. -/
def stopSignGoverns (c : String) : Formula :=
  .existsDevice (.lit "stop_sign") "k" (.atom "dev_governs" [.var "k", .var c] [])

/-- s7: s's body lies within the stop-point tolerance of a mark (of kind `kind`) recorded as
    marking `c`'s entrance. -/
def atMark (kind : String) (v : String) (c : String) : Formula :=
  .existsRegion (.lit kind) v
    (.and (.atom "st_entrance_of" [.var v, .var c] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, .var v]) .le pStopPointTolerance))

/-- s7: halt at the mark of a carrier a stop sign or a red signal governs, or on a carrier a warning
    railway signal or gate governs. -/
def deviceHalt : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "cD"
      (.and (.atom "rel_occupies" [vS, .var "cD"] [])
      (.and (.or (stopSignGoverns "cD") (redSignalGoverns "cD"))
            (.or (atMark "stop_line" "lS" "cD") (atMark "crosswalk" "lC" "cD")))))
    (.existsDevice (.lit "railway_signal_or_gate") "r"
      (.and (.or (.atom "dev_railway_signal_or_gate_lights" [.var "r", .lit "flashing"] [])
            (.or (.atom "dev_railway_signal_or_gate_gate" [.var "r", .lit "lowering"] [])
                 (.atom "dev_railway_signal_or_gate_gate" [.var "r", .lit "down"] [])))
            (.existsRegion (.lit "travel_region") "cR"
              (.and (.atom "dev_governs" [.var "r", .var "cR"] [])
                    (.atom "rel_occupies" [vS, .var "cR"] [])))))

/-- Obligation: s2 (obligation): shall stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or a traffic control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or conflict (.or requiredHalt (.or officerStop deviceHalt)))

def rule : Rule :=
  { id := "LVMC_11_52_130_A13"
    laws := ["LVMC-11-52-130-A13"]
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

end TrafficSpec.Rules.LVMC_11_52_130_A13
