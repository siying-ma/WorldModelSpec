/-
  LVMC_11_52_130_A3 — LVMC-11-52-130-A3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): (A) No person
    s2 (obligation): shall stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): in compliance with law
    s6 (exception): or the directions of a police officer or a traffic control device
    s7 (boilerplate): in any of the following places
    s8 (condition): (3) At any location on a highway, street or public thoroughfare
    s9 (condition): where official signs have been posted to prohibit or restrict stopping, standing or parking
    s10 (condition): based upon a determination that such activity is dangerous or would unduly interfere with the free movement of traffic
    s11 (condition): including adjacent to any curb or road surface which is painted red
    s12 (condition): and is posted with signage indicating "NO STOPPING, STANDING OR PARKING"; "EMERGENCY VEHICLES ONLY"; or "ARMORED CARS ONLY"

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived []
    s6: atoms ['dev.human_direction', 'dev.traffic_signal', 'dev.stop_sign', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.stop_line', 'st.entrance_of', 'st.region_geometry'], derived []
    s8: atoms ['rel.occupies', 'st.highway'], derived []
    s9: atoms ['dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region'], derived []
    s10: atoms ['dev.regulatory_sign'], derived []
    s11: atoms ['rel.occupies', 'st.curb_zone'], derived []
    s12: atoms ['st.curb_zone', 'ru.emergency_vehicle', 'ru.official_vehicle'], derived []

  How each is written:
    s3: the binder class `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s1: `ru_subject s` in the applicability (the person read through the vehicle judged).
    s8: some highway region s occupies.
    s9/s10: some regulatory sign whose code is no_stopping, no_standing or no_parking, governing a
        travel region s occupies, whose conditions hold for s (`prim_conditions_hold`). Its being
        official, posted and determined is the record's status reading (its presence).
    s11/s12: some curb zone s occupies, colour red, kind no_stopping, or kind restricted_parking
        with s neither an emergency vehicle nor an official vehicle of kind armored_car.
    s2: where a no_stopping sign of s9 or a red curb zone of s11/s12 applies (the applicability's
        selection written again in full), s is not at rest (`drv_motion_at_rest`); where a
        no_standing or no_parking sign of s9 applies, s is not standing (`drv_motion_standing`);
        both with `p.halt_speed_tolerance`. Both implications are conjoined, so a place under both
        kinds of posting forbids any halt.
    s4 (meets_duty): some road user o other than s, of the traffic aggregate, whose centre
        approaches s's within `p.conflict_horizon` to a centre distance below `p.conflict_clearance`.
    s5 (meets_duty): `requiredBy .halt "s"`.
    s6 (meets_duty): a police officer indicating stop, governing a travel region s occupies; a
        traffic signal head showing circular_red, a red arrow (any direction) or flashing_red,
        governing a travel region s occupies; or a stop sign governing a travel region s occupies
        whose entrance a stop line marks, the body of s within `p.stop_point_tolerance` of it.
    The three exceptions are disjoined beside the duty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- A Boolean atom with no parameters. -/
def at' (n : String) (args : List Arg) : Formula := .atom n args []

/-- Disjunction of a non-empty list. -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- Some travel region `r` that device `dev` governs and s occupies. -/
def governsOccupied (dev : String) (r : String) : Formula :=
  .existsRegion (.lit "travel_region") r
    (.and (at' "dev_governs" [.var dev, .var r]) (at' "rel_occupies" [vS, .var r]))

/-- s9/s10: a regulatory sign of one of `codes`, governing a travel region s occupies, its
    conditions holding for s. -/
def signApplies (d r : String) (codes : List String) : Formula :=
  .existsDevice (.lit "regulatory_sign") d
    (.and (anyOf (codes.map fun c => at' "dev_regulatory_sign_code" [.var d, .lit c]))
      (.and (governsOccupied d r) (.derived "prim_conditions_hold" [.var d, vS] [])))

/-- s11/s12: a red curb zone s occupies, of kind no_stopping, or restricted_parking where s is
    neither an emergency vehicle nor an armored car. -/
def redCurb (c : String) : Formula :=
  .existsRegion (.lit "curb_zone") c
    (.and (at' "rel_occupies" [vS, .var c])
      (.and (at' "st_curb_zone_colour" [.var c, .lit "red"])
        (.or (at' "st_curb_zone_kind" [.var c, .lit "no_stopping"])
          (.and (at' "st_curb_zone_kind" [.var c, .lit "restricted_parking"])
            (.and (.not (at' "ru_emergency_vehicle" [vS]))
              (.not (.and (at' "ru_official_vehicle" [vS])
                (at' "ru_official_vehicle_kind" [vS, .lit "armored_car"]))))))))

/-- s8: s is on a highway. -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (at' "rel_occupies" [vS, .var "h"])

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := at' "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"]

/-- Applicability: s1, s8, s9–s12. -/
def applicability : Formula :=
  .and (at' "ru_subject" [vS])
    (.and onHighway
      (.or (signApplies "d" "r" ["no_stopping", "no_standing", "no_parking"]) (redCurb "c")))

/-- s2: the act the place restricts. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

def duty : Formula :=
  .and
    (.implies (.or (signApplies "d1" "r1" ["no_stopping"]) (redCurb "c1")) (.not atRest))
    (.implies (signApplies "d2" "r2" ["no_standing", "no_parking"]) (.not standing))

/-- s4: another road user of the traffic aggregate in conflict with s. -/
def excConflict : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.and (at' "ru_aggregate" [.var "o", .lit "DEF-NRS-484A-285::traffic"])
        (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
            .lt pConflictClearance))))

/-- s5: some rule of the library requires s to halt here. -/
def excLaw : Formula := .requiredBy .halt "s"

/-- s6: a police officer directing s to stop. -/
def excPolice : Formula :=
  .existsDevice (.lit "human_direction") "p"
    (.and (at' "dev_human_direction_role" [.var "p", .lit "police_officer"])
      (.and (at' "dev_human_direction_indication" [.var "p", .lit "stop"])
        (governsOccupied "p" "rp")))

/-- s6: a traffic signal head showing a red indication to s. -/
def excSignal : Formula :=
  .existsDevice (.lit "traffic_signal") "g"
    (.and
      (anyOf ([ "circular_red", "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)",
                "red_arrow(u_turn)", "flashing_red" ].map fun i =>
        at' "dev_traffic_signal_shows" [.var "g", .lit i]))
      (governsOccupied "g" "rg"))

/-- s6: a stop sign governing the carrier s occupies, s within the tolerance of its stop line. -/
def excStopSign : Formula :=
  .existsDevice (.lit "stop_sign") "k"
    (.existsRegion (.lit "travel_region") "a"
      (.and (at' "dev_governs" [.var "k", .var "a"])
        (.and (at' "rel_occupies" [vS, .var "a"])
          (.existsRegion (.lit "stop_line") "l"
            (.and (at' "st_entrance_of" [.var "l", .var "a"])
              (.cmp (.measure "st_region_geometry_distance" [vS, .var "l"]) .le
                pStopPointTolerance))))))

/-- Obligation: s2 (obligation): shall stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer or a traffic control device -/
def obligation : Formula :=
  anyOf [duty, excConflict, excLaw, excPolice, excSignal, excStopSign]

def rule : Rule :=
  { id := "LVMC_11_52_130_A3"
    laws := ["LVMC-11-52-130-A3"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_130_A3
