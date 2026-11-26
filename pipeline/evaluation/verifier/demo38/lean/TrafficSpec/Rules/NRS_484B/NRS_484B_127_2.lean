/-
  NRS_484B_127_2 — NRS-484B-127-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): The driver of any truck or combination of vehicles 80 inches or more in overall width,
    s2 (trigger): which is following a truck, or combination of vehicles 80 inches or more in overall width,
    s3 (standard): shall, whenever conditions permit,
    s4 (obligation): leave a space of 500 feet so that an overtaking vehicle may enter and occupy such space without danger,
    s6 (exception): but this shall not prevent a truck or combination of vehicles from overtaking and passing any vehicle or combination of vehicles.
    s7 (exception): This subsection does not apply to any vehicle or combination of vehicles while moving on a highway on which there are two or more lanes available for traffic moving in the same direction.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-305::truck', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles', 'kin.extent'], derived []
    s2: atoms ['ru.aggregate=DEF-NRS-484A-305::truck', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles', 'kin.extent', 'st.lane', 'rel.occupies'], derived ['drv.interaction.following']
    s4: atoms ['rel.surface_gap'], derived []
    s6: atoms ['ru.aggregate=DEF-NRS-484A-305::truck', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.interaction.side_by_side']
    s7: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles', 'st.highway', 'st.lane', 'st.on_way', 'rel.occupies', 'st.lane_adjacency'], derived []

  Literals the text states (each written through its Units constructor):
    s1: 80 in — 80 inches
    s2: 80 in — 80 inches
    s4: 500 ft — 500 feet
    s7: 2 count — two

  How each span is written:
    s1: the class of `ego` — ru_aggregate truck or combination_of_vehicles, and full width
        (kin_extent "width", twice the half-width) at least 80 in.
    s2: some lane `lane` the subject occupies (rel_occupies) and some road user `leader`, itself a
        truck or combination of vehicles of full width at least 80 in, that the subject follows in
        that lane (drv_interaction_following ego leader lane, with p.same_direction_tolerance and
        p.speed_resolution). The leader is quantified, never a binder.
    s6 (lifts_duty): for that leader, not where the subject is side by side with it
        (drv_interaction_side_by_side ego leader) and it is a vehicle or combination of vehicles,
        at some observation within p.overtake_window ahead. It speaks of the selected leader, so it
        is part of the selection and is carried, negated, in the obligation's selection too (3c).
    s7 (lifts_duty): not where the subject (vehicle or combination of vehicles) occupies a lane
        lying on a highway (st_on_way to an existsRegion highway) whose same-direction lane count
        (st_lane_adjacency "count") is at least 2. It speaks of the subject's road, not of the
        selected leader, so it stays in the applicability alone.
    s3 + s4: for every lane and leader the applicability's selection picks (written again whole in
        the obligation), violated where the longitudinal surface gap to the leader has been below
        500 ft and the subject's speed at least p.space_min_speed at every observation of the last
        p.space_restore_time (holdsFor, time).
  No choice of this file's own beyond the record: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_127_2

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pOvertakeWindow : Term := .param "p.overtake_window"
def pSameDirectionTolerance : Term := .param "p.same_direction_tolerance"
def pSpaceMinSpeed : Term := .param "p.space_min_speed"
def pSpaceRestoreTime : Term := .param "p.space_restore_time"
def pSpeedResolution : Term := .param "p.speed_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's literals. -/
def widthMin : Term := .lit (Units.inches 80) .metre        -- s1, s2: "80 inches"
def spaceMin : Term := .lit (Units.feet 500) .metre         -- s4: "500 feet"
def laneCountMin : Term := .lit (Q.ofInt 2) .count          -- s7: "two"

/-- The aggregates the node claims. -/
def aggTruck : Arg := .lit "DEF-NRS-484A-305::truck"
def aggCombination : Arg := .lit "DEF-NRS-484A-050::combination_of_vehicles"
def aggVehicle : Arg := .lit "DEF-NRS-484A-320::vehicle"

def isOf (x : Arg) (agg : Arg) : Formula := .atom "ru_aggregate" [x, agg] []

/-- A truck or combination of vehicles 80 inches or more in overall width (s1, s2). -/
def wideTruckOrCombination (x : Arg) : Formula :=
  .and (.or (isOf x aggTruck) (isOf x aggCombination))
       (.cmp (.measure "kin_extent" [x, .lit "width"]) .ge widthMin)

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-305::truck, ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles,
    with the s1 width qualifier (kin.extent, full width). -/
def clsEgo : Formula := wideTruckOrCombination vEgo

def vLane : Arg := .var "lane"
def vLeader : Arg := .var "leader"

/-- s6: the subject overtaking and passing the vehicle it follows, read by the pass it leads to:
    side by side with it, that vehicle a vehicle or combination of vehicles, at some observation
    within the overtaking window ahead. -/
def overtakingLeader : Formula :=
  .within .time pOvertakeWindow "ego"
    (.and (.derived "drv_interaction_side_by_side" [vEgo, vLeader] [pSameDirectionTolerance])
          (.or (isOf vLeader aggVehicle) (isOf vLeader aggCombination)))

/-- The selection of the leader in the lane: s2 (following, in a lane the subject occupies, a wide
    truck or combination) and, for that leader, s6 negated. -/
def selection : Formula :=
  .and (.atom "rel_occupies" [vEgo, vLane] [])
    (.and (wideTruckOrCombination vLeader)
      (.and (.derived "drv_interaction_following" [vEgo, vLeader, vLane]
                [pSameDirectionTolerance, pSpeedResolution])
            (.not overtakingLeader)))

/-- s7: the subject, a vehicle or combination of vehicles, on a lane it occupies that lies on a
    highway and has two or more lanes in its direction. -/
def multiLaneHighway : Formula :=
  .and (.or (isOf vEgo aggVehicle) (isOf vEgo aggCombination))
    (.existsRegion (.lit "lane") "ownLane"
      (.and (.atom "rel_occupies" [vEgo, .var "ownLane"] [])
        (.and (.existsRegion (.lit "highway") "way" (.atom "st_on_way" [.var "ownLane", .var "way"] []))
              (.cmp (.measure "st_lane_adjacency" [.var "ownLane", .lit "count"]) .ge laneCountMin))))

/-- Applicability: s2 (trigger): which is following a truck, or combination of vehicles 80 inches or more in overall width,; s6 (exception, lifts_duty: negated): but this shall not prevent a truck or combination of vehicles from overtaking and passing any vehicle or combination of vehicles.; s7 (exception, lifts_duty: negated): This subsection does not apply to any vehicle or combination of vehicles while moving on a highway on which there are two or more lanes available for traffic moving in the same direction. -/
def applicability : Formula :=
  .and (.existsRegion (.lit "lane") "lane" (.existsUser "leader" selection))
       (.not multiLaneHighway)

/-- s3 + s4: the shortfall of the 500-foot space, at a speed at which conditions permit it,
    sustained throughout the restore time. -/
def sustainedShortfall : Formula :=
  .holdsFor .time pSpaceRestoreTime "ego"
    (.and (.cmp (.measure "rel_surface_gap" [vEgo, vLeader, .lit "longitudinal"]) .lt spaceMin)
          (.cmp (.measure "kin_speed" [vEgo]) .ge pSpaceMinSpeed))

/-- Obligation: s3 (standard): shall, whenever conditions permit,; s4 (obligation): leave a space of 500 feet so that an overtaking vehicle may enter and occupy such space without danger, -/
def obligation : Formula :=
  .forallRegion (.lit "lane") "lane"
    (.forallUser "leader" (.implies selection (.not sustainedShortfall)))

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
          concepts := ["kin.speed", "rel.surface_gap"]
          params := ["p.space_min_speed", "p.space_restore_time"]
          convention := "Feasibility of the space: conditions permit the 500-foot space where the subject travels at least the free-flow speed threshold (congested, slow traffic does not permit it) and the shortfall has lasted long enough to be restored by ordinary deceleration (a space just closed by a cut-in or by the leader's braking does not yet permit it): the duty is violated only where the gap has stayed below the literal and the subject's speed at least p.space_min_speed throughout the last p.space_restore_time."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_127_2
