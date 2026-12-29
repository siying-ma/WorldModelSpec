/-
  NRS_484B_127_2 — NRS-484B-127-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s0 (boilerplate): 2.
    s1 (subject): The driver of any truck or combination of vehicles
    s2 (condition): 80 inches or more in overall width
    s3 (trigger): which is following
    s4 (condition): a truck, or combination of vehicles 80 inches or more in overall width
    s5 (standard): shall, whenever conditions permit,
    s6 (obligation): leave a space of 500 feet so that an overtaking vehicle may enter and occupy such space without danger
    s7 (exception): but this shall not prevent a truck or combination of vehicles from overtaking and passing any vehicle or combination of vehicles
    s8 (exception): This subsection does not apply to any vehicle or combination of vehicles
    s9 (exception): while moving
    s10 (exception): on a highway on which there are two or more lanes available for traffic moving in the same direction

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-305::truck', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles'], derived []
    s2: atoms ['kin.extent'], derived []
    s3: atoms [], derived ['drv.interaction.following_in_line_of_traffic']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-305::truck', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles', 'kin.extent'], derived []
    s6: atoms ['rel.surface_gap'], derived ['drv.interaction.following_in_line_of_traffic']
    s7: atoms ['ru.aggregate=DEF-NRS-484A-305::truck', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles', 'ru.aggregate=DEF-NRS-484A-320::vehicle', 'kin.time'], derived ['drv.interaction.passing_from_line_of_traffic']
    s8: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles'], derived []
    s9: atoms [], derived ['drv.motion.halted']
    s10: atoms ['rel.occupies', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'st.highway', 'st.lane', 'st.on_way', 'st.lane_direction', 'st.lane_adjacency', 'prim.region_gap_along', 'dev.governs', 'dev.regulatory_sign', 'prim.conditions_hold', 'dev.temporary_traffic_control', 'dev.lane_control_signal', 'rel.same_direction'], derived ['drv.motion.halted']

  Literals the text states (each written through its Units constructor):
    s2: 80 in — 80 inches
    s4: 80 in — 80 inches
    s6: 500 ft — 500 feet
    s10: 2 count — two

  How each span is written:
    s1: the binder's class is `ru_aggregate x truck ∨ ru_aggregate x combination_of_vehicles`.
    s2: `kin_extent x width ≥ 80 in` (the full width, twice the half-width the trace writes).
    s3/s4: some road user y, not x (`same`), with `ru_aggregate y truck ∨ … combination`,
        `kin_extent y width ≥ 80 in`, and drv.interaction.following_in_line_of_traffic(x, y)
        (p.same_direction_tolerance): `followedLead`.
    s7 (lifts_duty, negated inside `followedLead`): `within .time p.passing_manoeuvre_window`
        of drv.interaction.passing_from_line_of_traffic(x, y) (p.same_direction_tolerance,
        p.speed_resolution, p.passing_manoeuvre_window), with y a vehicle or a combination of
        vehicles (`ru_aggregate`); the duty toward y is lifted, so it is part of y's selection and
        is carried again in the obligation's selection of y (rule 3c).
    s8–s10 (lifts_duty, negated in the applicability): x a vehicle or a combination, x traffic,
        drv.motion.halted(x) (p.speed_resolution) false, and a lane l x's footprint overlaps
        (rel_occupies) lying on a highway h (st_on_way, quantifier of kind highway) with two lanes
        a, b on h whose normalised designated directions (st_lane_direction, x/y components) make
        with l's a dot product above p.same_direction_tolerance, each abreast of x along l
        (prim_region_gap_along(x, ·, l) = 0), ordinal(a) < ordinal(b) (st_lane_adjacency_ordinal),
        each available: (i) every regulatory sign governing it (dev_governs) is not both of code
        closed_to_traffic or do_not_enter and one whose conditions hold for x
        (prim_conditions_hold(sign, x)); (ii) every lane control signal governing it shows other
        than red_x; (iii) `definedWhen` (no temporary traffic control device governs it, or
        traffic moving in x's direction travels in it) `tt`, conjoined with (i) and (ii). The
        traffic in lane r is some road user z (`existsUser`, x not excluded) with
        `ru_aggregate z traffic`, drv.motion.halted(z) (p.speed_resolution) false,
        `rel_same_direction z x` (p.same_direction_tolerance), `rel_occupies z r`, and every lane k
        z's footprint overlaps (`forallRegion lane k`, `rel_occupies z k`) of r's ordinal
        (`st_lane_adjacency_ordinal k = st_lane_adjacency_ordinal r`). Where such a device governs
        the lane, no such traffic is in it and (i), (ii) hold, its availability is unknown; where
        (i) or (ii) fails it is unavailable whatever governs it or travels in it.
        The literal "two" is the
        pair of distinct lanes a and b: the number of lanes side by side the pair shows is two
        where ordinal(a) < ordinal(b) and none otherwise (`Term.cond`), compared at least the
        literal two (count) — the same condition as ordinal(a) < ordinal(b), three-valued alike.
    s5/s6 (obligation with its operationalization): for every y selected as in the applicability
        (s3, s4, s7), not `holdsFor .time p.truck_space_recovery_time` of (following(x, y) ∧
        rel_surface_gap(x, y) < 500 ft ∧ ¬drv.motion.halted(y) with p.speed_resolution).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_127_2

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"
/-- The followed road user, a quantifier variable. -/
def vY : Arg := .var "y"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pPassingManoeuvreWindow : Term := .param "p.passing_manoeuvre_window"
def pSameDirectionTolerance : Term := .param "p.same_direction_tolerance"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pTruckSpaceRecoveryTime : Term := .param "p.truck_space_recovery_time"

def zeroMetres : Term := .lit Q.zero .metre

/-- s2, s4: 80 inches. -/
def widthLiteral : Term := .lit (Units.inches 80) .metre
/-- s6: 500 feet. -/
def spaceLiteral : Term := .lit (Units.feet 500) .metre

def aggTruck : String := "DEF-NRS-484A-305::truck"
def aggCombination : String := "DEF-NRS-484A-050::combination_of_vehicles"
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggTraffic : String := "DEF-NRS-484A-285::traffic"

def agg (v : Arg) (id : String) : Formula := .atom "ru_aggregate" [v, .lit id] []

/-- A truck or a combination of vehicles. -/
def truckOrCombination (v : Arg) : Formula := .or (agg v aggTruck) (agg v aggCombination)

/-- A vehicle or a combination of vehicles. -/
def vehicleOrCombination (v : Arg) : Formula := .or (agg v aggVehicle) (agg v aggCombination)

/-- Full width (kin.extent) at least 80 inches. -/
def wideEnough (v : Arg) : Formula :=
  .cmp (.measure "kin_extent" [v, .lit "width"]) .ge widthLiteral

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-305::truck, ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles -/
def clsX : Formula := truckOrCombination vX

/-- x travels behind y in y's line of traffic. -/
def followingXY : Formula :=
  .derived "drv_interaction_following_in_line_of_traffic" [vX, vY] [pSameDirectionTolerance]

/-- x passes y from its line of traffic. -/
def passingXY : Formula :=
  .derived "drv_interaction_passing_from_line_of_traffic" [vX, vY]
    [pSameDirectionTolerance, pSpeedResolution, pPassingManoeuvreWindow]

/-- s7: at some observation of the window ahead x passes y, y a vehicle or a combination. -/
def passingException : Formula :=
  .and (.within .time pPassingManoeuvreWindow "x" passingXY) (vehicleOrCombination vY)

/-- s3, s4 with s7 negated: y, not x, a truck or combination at least 80 inches wide, that x
    follows in its line of traffic and is not about to pass. -/
def followedLead : Formula :=
  .and (.not (.same vX vY))
    (.and (truckOrCombination vY)
      (.and (wideEnough vY)
        (.and followingXY (.not passingException))))

def dirComp (r : String) (k : String) : Term := .measure "st_lane_direction" [.var r, .lit k]

/-- The designated direction of lane `r` makes with that of lane `l` a cosine above the tolerance. -/
def alignedWithL (r : String) : Formula :=
  .cmp (.add (.mul (dirComp r "x") (dirComp "l" "x")) (.mul (dirComp r "y") (dirComp "l" "y")))
    .gt pSameDirectionTolerance

/-- Lane `r` is abreast of x along l. -/
def abreastOfX (r : String) : Formula :=
  .cmp (.quantity "prim_region_gap_along" [vX, .var r, .var "l"] []) .eq zeroMetres

def ordinalOf (r : String) : Term := .measure "st_lane_adjacency_ordinal" [.var r]

/-- Traffic moving in x's direction travels in lane `r`: some road user z (x included) that is
    traffic, moving, heading aligned with x, whose footprint overlaps r and no lane of another
    ordinal. -/
def trafficInLane (r : String) : Formula :=
  let z := "z_" ++ r
  let k := "k_" ++ r
  .existsUser z
    (.and (agg (.var z) aggTraffic)
      (.and (.not (.derived "drv_motion_halted" [.var z] [pSpeedResolution]))
        (.and (.atom "rel_same_direction" [.var z, vX] [pSameDirectionTolerance])
          (.and (.atom "rel_occupies" [.var z, .var r] [])
            (.forallRegion (.lit "lane") k
              (.implies (.atom "rel_occupies" [.var z, .var k] [])
                (.cmp (ordinalOf k) .eq (ordinalOf r))))))))

/-- Lane `r` is available: (i) no regulatory sign governing it posts a closure (closed_to_traffic,
    do_not_enter) whose conditions hold for x; (ii) no lane control signal governing it shows red_x;
    (iii) defined only where no temporary traffic control device governs it or traffic moving in
    x's direction travels in it (unknown otherwise, unless (i) or (ii) already decides it
    unavailable). -/
def availableLane (r : String) : Formula :=
  let ds := "ds_" ++ r
  let dt := "dt_" ++ r
  let dl := "dl_" ++ r
  .and
    (.and
      (.forallDevice (.lit "regulatory_sign") ds
        (.implies (.atom "dev_governs" [.var ds, .var r] [])
          (.not (.and
            (.or (.atom "dev_regulatory_sign_code" [.var ds, .lit "closed_to_traffic"] [])
                 (.atom "dev_regulatory_sign_code" [.var ds, .lit "do_not_enter"] []))
            (.derived "prim_conditions_hold" [.var ds, vX] [])))))
      (.forallDevice (.lit "lane_control_signal") dl
        (.implies (.atom "dev_governs" [.var dl, .var r] [])
          (.not (.atom "dev_lane_control_signal_state" [.var dl, .lit "red_x"] [])))))
    (.definedWhen
      (.or
        (.forallDevice (.lit "temporary_traffic_control") dt
          (.not (.atom "dev_governs" [.var dt, .var r] [])))
        (trafficInLane r))
      .tt)

/-- Lane `r` counts: on h, of l's direction, abreast of x, available. -/
def countedLane (r : String) : Formula :=
  .and (.atom "st_on_way" [.var r, .var "h"] [])
    (.and (alignedWithL r) (.and (abreastOfX r) (availableLane r)))

/-- s10: the literal two (lanes). -/
def twoLanes : Term := .lit (Q.ofInt 2) .count

/-- The number of distinct lanes side by side the pair a, b shows: two where a's ordinal in the
    carriageway is below b's (two different lanes lying side by side), none otherwise. -/
def lanesSideBySide : Term :=
  .cond (.cmp (.measure "st_lane_adjacency_ordinal" [.var "a"]) .lt
              (.measure "st_lane_adjacency_ordinal" [.var "b"]))
    twoLanes (.lit Q.zero .count)

/-- s10: x's footprint overlaps a lane l on a highway h on which two lanes a, b of l's direction,
    side by side at x's place (ordinal a < ordinal b), are available. -/
def onHighwayWithTwoLanes : Formula :=
  .existsRegion (.lit "lane") "l"
    (.and (.atom "rel_occupies" [vX, .var "l"] [])
      (.existsRegion (.lit "highway") "h"
        (.and (.atom "st_on_way" [.var "l", .var "h"] [])
          (.existsRegion (.lit "lane") "a"
            (.existsRegion (.lit "lane") "b"
              (.and (countedLane "a")
                (.and (countedLane "b")
                  (.cmp lanesSideBySide .ge twoLanes))))))))

/-- s8, s9, s10: x a vehicle or combination, traffic, moving, on such a highway. -/
def subsectionException : Formula :=
  .and (vehicleOrCombination vX)
    (.and (agg vX aggTraffic)
      (.and (.not (.derived "drv_motion_halted" [vX] [pSpeedResolution]))
        onHighwayWithTwoLanes))

/-- Applicability: s2 (condition): 80 inches or more in overall width; s3 (trigger): which is following; s4 (condition): a truck, or combination of vehicles 80 inches or more in overall width; s7 (exception, lifts_duty: negated): but this shall not prevent a truck or combination of vehicles from overtaking and passing any vehicle or combination of vehicles; s8 (exception, lifts_duty: negated): This subsection does not apply to any vehicle or combination of vehicles; s9 (exception, lifts_duty: negated): while moving; s10 (exception, lifts_duty: negated): on a highway on which there are two or more lanes available for traffic moving in the same direction -/
def applicability : Formula :=
  .and (wideEnough vX)
    (.and (.existsUser "y" followedLead) (.not subsectionException))

/-- The shortfall with y moving: x follows y, the body gap below 500 feet, y not at rest. -/
def shortfall : Formula :=
  .and followingXY
    (.and (.cmp (.measure "rel_surface_gap" [vX, vY]) .lt spaceLiteral)
      (.not (.derived "drv_motion_halted" [vY] [pSpeedResolution])))

/-- Obligation: s5 (standard): shall, whenever conditions permit,; s6 (obligation): leave a space of 500 feet so that an overtaking vehicle may enter and occupy such space without danger -/
def obligation : Formula :=
  .forallUser "y"
    (.implies followedLead
      (.not (.holdsFor .time pTruckSpaceRecoveryTime "x" shortfall)))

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
          convention := "Conditions permit the space where the lead vehicle y is moving (drv.motion.halted on y with p.speed_resolution not holding: a stopped lead vehicle closes the space whatever the follower does) and the follower has had time to restore it: a shortfall of the space (rel.surface_gap below the literal while following) counts only once it has lasted the grace p.truck_space_recovery_time of the time-headway recovery convention, measured on the clock (kin.time)."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_127_2
