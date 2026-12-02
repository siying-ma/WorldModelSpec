/-
  NRS_484B_127_2 — NRS-484B-127-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    x0 (boilerplate): 2.
    x1 (subject): The driver of any truck or combination of vehicles 80 inches or more in overall width
    x2 (condition): which is following a truck, or combination of vehicles 80 inches or more in overall width
    x3 (standard): shall, whenever conditions permit,
    x5 (obligation): leave a space of 500 feet
    x6 (definitional): so that an overtaking vehicle may enter and occupy such space without danger
    x7 (exception): but this shall not prevent a truck or combination of vehicles from overtaking and passing any vehicle or combination of vehicles
    x8 (exception): This subsection does not apply to any vehicle or combination of vehicles while moving on a highway on which there are two or more lanes available for traffic moving in the same direction

  Elements (span → atoms, derived):
    x1: atoms ['ru.aggregate=DEF-NRS-484A-305::truck', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles', 'kin.extent'], derived []
    x2: atoms ['ru.aggregate=DEF-NRS-484A-305::truck', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles', 'kin.extent'], derived ['drv.interaction.following']
    x5: atoms ['rel.surface_gap'], derived []
    x7: atoms ['ru.aggregate=DEF-NRS-484A-305::truck', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.interaction.overtaking']
    x8: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles', 'st.lane', 'st.lane_adjacency', 'rel.occupies', 'kin.speed'], derived []

  Literals the text states (each written through its Units constructor):
    x1: 80 in — 80 inches
    x2: 80 in — 80 inches
    x5: 500 ft — 500 feet
    x8: 2 count — two

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    x1: the binder class is the record's class_elements (ru_aggregate truck ∨ combination); the
        width ("80 inches or more in overall width") is in the applicability: kin_extent "width"
        (the full width) ≥ 80 in.
    x2 + x3 (`selected l`): l is a truck or a combination of vehicles, its full width ≥ 80 in,
        drv_interaction_following(ego, l) with p.following_heading_tolerance and
        p.speed_resolution; conditions permit (the operationalization): the same following held
        at every observation of p.following_space_adjust_window behind (holdsFor .time, measured
        on ego), and kin_accel_longitudinal of l ≥ −p.lead_braking_decel. The applicability asks
        for some such l; the obligation re-binds every l with the whole selection.
    x5: for every selected l, rel_surface_gap(ego, l) "longitudinal" ≥ 500 ft.
    x7 (lifts_duty, negated): ego overtaking (drv_interaction_overtaking, same parameters) some
        road user w that is a vehicle or a combination of vehicles; ego's own class ("a truck or
        combination of vehicles") is already the binder class and is not restated.
    x8 (lifts_duty, negated): ego a vehicle or a combination of vehicles, its speed above
        p.speed_resolution ("while moving"), and some lane (existsRegion "lane") ego occupies
        whose count of lanes in its direction (st_lane_adjacency "count") is at least two.
    x6: residue (the node's).
  No reading of my own narrows a span: `narrowings` is empty.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_127_2

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pFollowingSpaceAdjustWindow : Term := .param "p.following_space_adjust_window"
def pLeadBrakingDecel : Term := .param "p.lead_braking_decel"
def pSpeedResolution : Term := .param "p.speed_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- The literals the text states. -/
def eightyInches : Term := .lit (Units.inches 80) .metre
def fiveHundredFeet : Term := .lit (Units.feet 500) .metre
def twoLanes : Term := .lit (Q.ofInt 2) .count

/-- The aggregate ids the node admits. -/
def aggTruck : String := "DEF-NRS-484A-305::truck"
def aggCombination : String := "DEF-NRS-484A-050::combination_of_vehicles"
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"

def isAgg (x : String) (agg : String) : Formula := .atom "ru_aggregate" [.var x, .lit agg] []

/-- A truck or a combination of vehicles (x1, x2, x7). -/
def truckOrCombination (x : String) : Formula := .or (isAgg x aggTruck) (isAgg x aggCombination)

/-- A vehicle or a combination of vehicles (x7, x8). -/
def vehicleOrCombination (x : String) : Formula := .or (isAgg x aggVehicle) (isAgg x aggCombination)

/-- 80 inches or more in overall width: the full width (kin.extent) at least the literal (x1, x2). -/
def wide (x : String) : Formula :=
  .cmp (.measure "kin_extent" [.var x, .lit "width"]) .ge eightyInches

/-- drv.interaction.following(ego, l) (x2). -/
def follows (l : String) : Formula :=
  .derived "drv_interaction_following" [vEgo, .var l] [pFollowingHeadingTolerance, pSpeedResolution]

/-- The selection of the road user followed: x2's class, width and following, and x3's
    "whenever conditions permit" as the operationalization states it (following held at every
    observation of the adjustment window behind, the leader not braking harder than comfortable
    deceleration). Written once, used in the applicability and again in the obligation. -/
def selected (l : String) : Formula :=
  .and (truckOrCombination l)
    (.and (wide l)
      (.and (follows l)
        (.and (.holdsFor .time pFollowingSpaceAdjustWindow "ego" (follows l))
          (.cmp (.measure "kin_accel_longitudinal" [.var l]) .ge (.neg pLeadBrakingDecel)))))

/-- x7: ego overtaking (drv.interaction.overtaking) a vehicle or a combination of vehicles. -/
def overtakingSomeVehicle : Formula :=
  .existsUser "w"
    (.and (vehicleOrCombination "w")
      (.derived "drv_interaction_overtaking" [vEgo, .var "w"] [pFollowingHeadingTolerance, pSpeedResolution]))

/-- x8: ego, a vehicle or a combination of vehicles, moving (kin.speed above the resolution) in a
    lane (st.lane, rel.occupies) whose count of lanes in its direction (st.lane_adjacency) is at
    least two. -/
def multiLaneSameDirection : Formula :=
  .and (vehicleOrCombination "ego")
    (.and (.cmp (.measure "kin_speed" [vEgo]) .gt pSpeedResolution)
      (.existsRegion (.lit "lane") "r"
        (.and (.atom "rel_occupies" [vEgo, .var "r"] [])
          (.cmp (.measure "st_lane_adjacency" [.var "r", .lit "count"]) .ge twoLanes))))

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-305::truck, ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles -/
def clsEgo : Formula := truckOrCombination "ego"

/-- Applicability: x1's width; x2 (condition) with x3's conditions permitting; x7 and x8
    (exceptions, lifts_duty) negated. -/
def applicability : Formula :=
  .and (wide "ego")
    (.and (.existsUser "l" (selected "l"))
      (.and (.not overtakingSomeVehicle)
        (.not multiLaneSameDirection)))

/-- Obligation: x5, for every road user selected as in the applicability (x2, x3 re-bound), the
    longitudinal component of rel.surface_gap(ego, l) is at least 500 ft. -/
def obligation : Formula :=
  .forallUser "l"
    (.implies (selected "l")
      (.cmp (.measure "rel_surface_gap" [vEgo, .var "l", .lit "longitudinal"]) .ge fiveHundredFeet))

def rule : Rule :=
  { id := "NRS_484B_127_2"
    laws := ["NRS-484B-127-2"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "whenever conditions permit"
          concepts := ["drv.interaction.following", "kin.accel_longitudinal"]
          params := ["p.following_space_adjust_window", "p.lead_braking_decel"]
          convention := "Conditions permit leaving the space where the subject has followed the same leader continuously for at least the time a following truck needs to open the gap at comfortable deceleration (drv.interaction.following held at every observation of the window behind) and the leader is not now braking harder than comfortable deceleration (kin.accel_longitudinal of the leader not below the negative of the bound): a shortfall caused by a vehicle that has just come between them, or by the leader's hard braking, is not yet one the subject could have avoided."
          surrogate := false } ]
    residues := ["The purpose of the space; the duty is the stated space of 500 feet whether or not an overtaking vehicle is present to use it."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_127_2
