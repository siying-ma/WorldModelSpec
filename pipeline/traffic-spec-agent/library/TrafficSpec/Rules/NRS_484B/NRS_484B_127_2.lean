/-
  NRS_484B_127_2 — NRS-484B-127-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 2.
    s2 (subject): The driver of any truck or combination of vehicles
    s3 (condition): 80 inches or more in overall width
    s4 (condition): which is following a truck, or combination of vehicles 80 inches or more in overall width
    s5 (standard): shall, whenever conditions permit
    s6 (obligation): leave a space of 500 feet so that an overtaking vehicle may enter and occupy such space without danger
    s7 (exception): but this shall not prevent a truck or combination of vehicles from overtaking and passing any vehicle or combination of vehicles
    s8 (exception): This subsection does not apply to any vehicle or combination of vehicles while moving on a highway on which there are two or more lanes available for traffic moving in the same direction

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-305::truck', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles'], derived []
    s3: atoms ['kin.extent'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-305::truck', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles', 'kin.extent'], derived ['drv.interaction.follows']
    s6: atoms ['rel.surface_gap'], derived []
    s7: atoms ['ru.aggregate=DEF-NRS-484A-305::truck', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.interaction.passes_alongside']
    s8: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency'], derived ['drv.motion.at_rest']

  Literals the text states (each written through its Units constructor):
    s3: 80 in — 80 inches
    s4: 80 in — 80 inches
    s6: 500 ft — 500 feet
    s8: 2 count — two

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    s2: the class of s is ru_aggregate DEF-NRS-484A-305::truck or DEF-NRS-484A-050::combination_of_vehicles.
    s3: kin_extent of s, selector "width" (the full width, twice the half-width), at least 80 inches.
    s4: some road user b other than s, of the same two aggregates, of full width at least 80 inches,
        with drv_interaction_follows(s, b) (heading tolerance p.following_heading_tolerance).
    s5: the operationalization — holdsFor time p.space_opening_time s of follows(s, b), and
        drv_motion_at_rest(s) (p.halt_speed_tolerance) false.
    s6: for every road user b selected as in s4/s5, rel_surface_gap(s, b) longitudinal ≥ 500 feet.
    s7: lifts_duty, negated in the applicability: some road user v other than s, of
        DEF-NRS-484A-320::vehicle or DEF-NRS-484A-050::combination_of_vehicles, with
        drv_interaction_passes_alongside(s, v) at some observation within p.overtaking_approach_time ahead.
    s8: lifts_duty, negated in the applicability: s moving and occupying some region of kind lane
        whose st_lane_adjacency count is at least two.
  No reading of my own is chosen beyond the record's: `narrowings` is empty.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_127_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pOvertakingApproachTime : Term := .param "p.overtaking_approach_time"
def pSpaceOpeningTime : Term := .param "p.space_opening_time"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's literals, each through its Units constructor. -/
def eightyInches : Term := .lit (Units.inches 80) .metre
def fiveHundredFeet : Term := .lit (Units.feet 500) .metre
def twoLanes : Term := .lit (Q.ofInt 2) .count

/-- The admitted aggregates (s2, s4, s7), read through `ru_aggregate` with the aggregate id. -/
def truckOrCombination (x : Arg) : Formula :=
  .or (.atom "ru_aggregate" [x, .lit "DEF-NRS-484A-305::truck"] [])
      (.atom "ru_aggregate" [x, .lit "DEF-NRS-484A-050::combination_of_vehicles"] [])

def vehicleOrCombination (x : Arg) : Formula :=
  .or (.atom "ru_aggregate" [x, .lit "DEF-NRS-484A-320::vehicle"] [])
      (.atom "ru_aggregate" [x, .lit "DEF-NRS-484A-050::combination_of_vehicles"] [])

/-- s3/s4: full (overall) width at least 80 inches (kin.extent, width). -/
def wide (x : Arg) : Formula :=
  .cmp (.measure "kin_extent" [x, .lit "width"]) .ge eightyInches

/-- s4: s follows b (drv.interaction.follows). -/
def follows (b : Arg) : Formula :=
  .derived "drv_interaction_follows" [vS, b] [pFollowingHeadingTolerance]

/-- s5 (operationalization): s has followed b at every observation of the last p.space_opening_time. -/
def followedThroughout (b : Arg) : Formula :=
  .holdsFor .time pSpaceOpeningTime "s" (follows b)

/-- The road user b the applicability selects (s4 with the s5 standard): another road user, a truck
    or combination of full width at least 80 inches, followed now and throughout the opening time. -/
def selected (b : Arg) : Formula :=
  .and (.not (.same vS b))
    (.and (truckOrCombination b)
      (.and (wide b)
        (.and (follows b) (followedThroughout b))))

/-- s5: the subject moves (drv.motion.at_rest false). -/
def moving : Formula :=
  .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- s7 (lifts_duty): s draws alongside some other vehicle or combination within the window ahead. -/
def overtaking : Formula :=
  .existsUser "v"
    (.and (.not (.same vS (.var "v")))
      (.and (vehicleOrCombination (.var "v"))
        (.within .time pOvertakingApproachTime "s"
          (.derived "drv_interaction_passes_alongside" [vS, .var "v"]
            [pFollowingHeadingTolerance, pHaltSpeedTolerance]))))

/-- s8 (lifts_duty): s moving on a lane whose count of lanes in its direction is two or more. -/
def multiLane : Formula :=
  .and moving
    (.existsRegion (.lit "lane") "l"
      (.and (.atom "rel_occupies" [vS, .var "l"] [])
        (.cmp (.measure "st_lane_adjacency" [.var "l", .lit "count"]) .ge twoLanes)))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-305::truck, ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles -/
def clsS : Formula := truckOrCombination vS

/-- Applicability: s3 (condition): 80 inches or more in overall width; s4 (condition): which is following a truck, or combination of vehicles 80 inches or more in overall width; s7 (exception, lifts_duty: negated): but this shall not prevent a truck or combination of vehicles from overtaking and passing any vehicle or combination of vehicles; s8 (exception, lifts_duty: negated): This subsection does not apply to any vehicle or combination of vehicles while moving on a highway on which there are two or more lanes available for traffic moving in the same direction -/
def applicability : Formula :=
  .and (wide vS)
    (.and (.existsUser "b" (selected (.var "b")))
      (.and moving
        (.and (.not overtaking) (.not multiLane))))

/-- Obligation: s5 (standard): shall, whenever conditions permit; s6 (obligation): leave a space of 500 feet so that an overtaking vehicle may enter and occupy such space without danger -/
def obligation : Formula :=
  .forallUser "b"
    (.implies (selected (.var "b"))
      (.cmp (.measure "rel_surface_gap" [vS, .var "b", .lit "longitudinal"]) .ge fiveHundredFeet))

def rule : Rule :=
  { id := "NRS_484B_127_2"
    laws := ["NRS-484B-127-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "whenever conditions permit"
          concepts := ["drv.interaction.follows", "drv.motion.at_rest"]
          params := ["p.space_opening_time", "p.halt_speed_tolerance"]
          convention := "heavy-vehicle gap opening: conditions permit leaving the space once the truck has followed the same vehicle throughout the time a heavy vehicle needs to drop back and open a gap by easing off, and while the truck moves; a truck that has just come up behind a vehicle (or had one cut in ahead of it), or that is held at rest in a queue, cannot yet have opened the space."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_127_2
