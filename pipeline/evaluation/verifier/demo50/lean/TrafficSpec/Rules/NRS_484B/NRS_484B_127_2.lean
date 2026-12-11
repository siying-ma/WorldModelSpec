/-
  NRS_484B_127_2 — NRS-484B-127-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s0 (boilerplate): 2.
    s1 (subject): The driver of any truck or combination of vehicles
    s2 (subject): 80 inches or more in overall width
    s3 (trigger): which is following
    s4 (trigger): a truck, or combination of vehicles 80 inches or more in overall width
    s5 (standard): shall, whenever conditions permit,
    s6 (obligation): leave a space of 500 feet so that an overtaking vehicle may enter and occupy such space without danger
    s7 (exception): but this shall not prevent a truck or combination of vehicles from overtaking and passing any vehicle or combination of vehicles
    s8 (exception): This subsection does not apply to any vehicle or combination of vehicles
    s9 (exception): while moving
    s10 (exception): on a highway on which there are two or more lanes available for traffic moving in the same direction

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-305::truck', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles'], derived []
    s2: atoms ['kin.extent'], derived []
    s3: atoms [], derived ['drv.interaction.following_along_lane_line']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-305::truck', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles', 'kin.extent'], derived []
    s6: atoms ['rel.surface_gap'], derived []
    s7: atoms ['ru.aggregate=DEF-NRS-484A-305::truck', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.interaction.passing_from_behind']
    s8: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles'], derived []
    s9: atoms [], derived ['drv.motion.halted']
    s10: atoms ['rel.occupies', 'st.lane', 'st.highway', 'st.on_way', 'st.lane_adjacency', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived []

  Literals the text states (each written through its Units constructor):
    s2: 80 in — 80 inches
    s4: 80 in — 80 inches
    s6: 500 ft — 500 feet
    s10: 2 count — two

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    s1: class of x: ru_aggregate x truck ∨ ru_aggregate x combination_of_vehicles.
    s2: applicability: kin_extent x "width" (full width) ≥ 80 in.
    s3: drv_interaction_following_along_lane_line x y (p.same_direction_tolerance): x travels
        behind y along one line of lanes (in a lane both occupy, or y ahead in x's frame on a lane
        x's lane leads into, directly or through one lane); the same leaf in the applicability's and
        the obligation's selection of y and inside the shortfall window. y is quantified (existsUser
        in the applicability, forallUser in the obligation), never a binder; `not (same x y)`.
    s4: y is truck ∨ combination_of_vehicles, kin_extent y "width" ≥ 80 in.
    s5/s6: obligation: no such y for which, at every observation of the time window of length
        p.truck_space_recovery_time behind (holdsFor .time), x followed y, rel_surface_gap x y (the
        distance, no component) < 500 ft, and y not drv_motion_halted (p.speed_resolution).
    s7: lifts_duty, per y: `within .time p.passing_manoeuvre_window` of
        drv_interaction_passing_from_behind x y (Core's `within` includes the judged observation,
        so "here or within the window ahead" is one leaf), with y a vehicle or combination of
        vehicles (ru_aggregate y vehicle ∨ combination_of_vehicles), as the element reads the passed
        road user. x as overtaker is the class of x (s1). Placed in the y-selection both in the
        applicability and, negated, in the obligation's selection, so a y being passed neither
        engages the rule nor counts in the duty.
    s8–s10: lifts_duty, on x, in the applicability negated: x vehicle ∨ combination_of_vehicles,
        x member of traffic, x not drv_motion_halted, and some lane l (existsRegion "lane") that x
        occupies (rel_occupies) lying on some highway h (existsRegion "highway", st_on_way l h) with
        st_lane_adjacency_count l ≥ 2.
  No choice beyond the record's mapping was needed; no narrowing is declared.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_127_2

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pPassingManoeuvreWindow : Term := .param "p.passing_manoeuvre_window"
def pSameDirectionTolerance : Term := .param "p.same_direction_tolerance"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pTruckSpaceRecoveryTime : Term := .param "p.truck_space_recovery_time"

def zeroMetres : Term := .lit Q.zero .metre

def vY : Arg := .var "y"
def vL : Arg := .var "l"
def vH : Arg := .var "h"

/-- The text's literals. -/
def eightyInches : Term := .lit (Units.inches 80) .metre
def fiveHundredFeet : Term := .lit (Units.feet 500) .metre
def twoLanes : Term := .lit (Q.ofInt 2) .count

def truckAgg : String := "DEF-NRS-484A-305::truck"
def combAgg : String := "DEF-NRS-484A-050::combination_of_vehicles"
def vehicleAgg : String := "DEF-NRS-484A-320::vehicle"
def trafficAgg : String := "DEF-NRS-484A-285::traffic"

def member (v : Arg) (agg : String) : Formula := .atom "ru_aggregate" [v, .lit agg] []

/-- s2/s4: overall width (full width, kin.extent) at least 80 in. -/
def wideEnough (v : Arg) : Formula :=
  .cmp (.measure "kin_extent" [v, .lit "width"]) .ge eightyInches

/-- s1/s4: a truck or a combination of vehicles. -/
def truckOrComb (v : Arg) : Formula := .or (member v truckAgg) (member v combAgg)

/-- s3: x travels behind y along one line of lanes. -/
def follows : Formula :=
  .derived "drv_interaction_following_along_lane_line" [vX, vY] [pSameDirectionTolerance]

/-- s7: x overtaking and passing y (a vehicle or combination of vehicles), here or within the
    passing-manoeuvre window ahead. -/
def passing : Formula :=
  .and
    (.within .time pPassingManoeuvreWindow "x"
      (.derived "drv_interaction_passing_from_behind" [vX, vY]
        [pSameDirectionTolerance, pSpeedResolution, pPassingManoeuvreWindow]))
    (.or (member vY vehicleAgg) (member vY combAgg))

/-- s4 with s3 and s7: a wide truck or combination y, not x, that x follows and is not passing. -/
def leadVehicle : Formula :=
  .and (.not (.same vX vY))
    (.and (truckOrComb vY)
      (.and (wideEnough vY)
        (.and follows (.not passing))))

/-- s8–s10: x a vehicle or combination of vehicles and a member of traffic, moving, in a lane on a
    highway with two or more lanes in its direction. -/
def multiLaneException : Formula :=
  .and (.or (member vX vehicleAgg) (member vX combAgg))
    (.and (member vX trafficAgg)
      (.and (.not (.derived "drv_motion_halted" [vX] [pSpeedResolution]))
        (.existsRegion (.lit "lane") "l"
          (.and (.atom "rel_occupies" [vX, vL] [])
            (.and
              (.existsRegion (.lit "highway") "h" (.atom "st_on_way" [vL, vH] []))
              (.cmp (.measure "st_lane_adjacency_count" [vL]) .ge twoLanes))))))

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-305::truck, ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles -/
def clsX : Formula := truckOrComb vX

/-- Applicability: s3 (trigger): which is following; s4 (trigger): a truck, or combination of vehicles 80 inches or more in overall width; s7 (exception, lifts_duty: negated): but this shall not prevent a truck or combination of vehicles from overtaking and passing any vehicle or combination of vehicles; s8 (exception, lifts_duty: negated): This subsection does not apply to any vehicle or combination of vehicles; s9 (exception, lifts_duty: negated): while moving; s10 (exception, lifts_duty: negated): on a highway on which there are two or more lanes available for traffic moving in the same direction -/
def applicability : Formula :=
  .and (wideEnough vX)
    (.and (.existsUser "y" leadVehicle)
      (.not multiLaneException))

/-- s5–s6: throughout the recovery window behind, x followed y with a gap below 500 ft while y
    was moving. -/
def shortfall : Formula :=
  .holdsFor .time pTruckSpaceRecoveryTime "x"
    (.and follows
      (.and (.cmp (.measure "rel_surface_gap" [vX, vY]) .lt fiveHundredFeet)
        (.not (.derived "drv_motion_halted" [vY] [pSpeedResolution]))))

/-- Obligation: s5 (standard): shall, whenever conditions permit,; s6 (obligation): leave a space of 500 feet so that an overtaking vehicle may enter and occupy such space without danger -/
def obligation : Formula :=
  .forallUser "y" (.implies leadVehicle (.not shortfall))

def rule : Rule :=
  { id := "NRS_484B_127_2"
    laws := ["NRS-484B-127-2"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "whenever conditions permit"
          concepts := ["drv.motion.halted", "kin.time", "rel.surface_gap"]
          params := ["p.truck_space_recovery_time", "p.speed_resolution"]
          convention := "Conditions permit leaving the space unless traffic ahead is stopped or the space has just been reduced: a shortfall counts only where, at every observation of the window of length p.truck_space_recovery_time behind (the grace a following heavy vehicle has to restore a reduced space by dropping back), x followed y, the gap (rel.surface_gap) stayed below 500 ft and y was moving (not drv.motion.halted with p.speed_resolution, the stop-detection resolution). A stopped lead vehicle (a queue) is a condition that does not permit the space."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_127_2
