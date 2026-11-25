/-
  NRS_484B_250_1 — NRS-484B-250-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (subject): The driver of a vehicle
    a2 (trigger): approaching an intersection
    a3 (obligation): shall yield
    a4 (standard): the right-of-way
    a5 (condition): to a vehicle which has entered the intersection from a different highway.
    a6 (reference): Except as otherwise provided in subsection 4 [NRS-484B-250-4],
    a7 (exception): this section does not apply at intersections controlled by official traffic-control devices
    a8 (exception): or to vehicles approaching each other from opposite directions,
    a9 (exception): when the driver of one of the vehicles is intending to
    a10 (exception): or is making a left turn.

  Elements (span → atoms, derived):
    a1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a2: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.lane', 'st.roadway'], derived ['drv.position.enters_region']
    a3: atoms [], derived ['drv.motion.at_rest']
    a5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.on_way', 'st.highway', 'st.lane', 'st.roadway'], derived ['drv.position.enters_region']
    a7: atoms ['dev.traffic_signal', 'dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters', 'rel.occupies', 'st.intersection', 'st.lane', 'st.roadway'], derived []
    a8: atoms ['st.lane_direction', 'st.lane_enters', 'rel.occupies', 'st.lane', 'st.roadway'], derived []
    a10: atoms [], derived ['drv.motion.left_turn']

  Compositions (span → node, as, map):
    a6: NRS_484B_250_4_o1 as unless map {'ego': 'ego'} scopes a7

  How each is written.
    a1  `clsEgo`: ru_aggregate of ego with the aggregate id DEF-NRS-484A-320::vehicle.
    a2  `approach`: over an intersection `i` and a carrier `c` (a lane or a roadway, the two carrier
        kinds the record names, each its own quantifier with the same body): `c` enters `i`
        (st_lane_enters) and ego occupies `c`, or ego enters `i` at the observation
        (drv_position_enters_region) and occupied `c` at the observation before (it does not occupy
        `c` here: `rises (not (occupies ego c))`).
    a5  `enteredFrom`: some vehicle `v`, not ego, occupies `i` continuously since its latest entry
        (`since (occupies v i) (enters v i ∧ …)`), and at the observation before that entry it
        occupied a carrier `c2` (lane or roadway) entering `i`. "Occupied c2 at the observation
        before" is written `rises (¬ occupies v c2 ∨ occupies v i)` at the entry: at the entry `v`
        occupies `i`, so the disjunction holds there; at the observation before it does not occupy
        `i`, so the disjunction was false there exactly where `v` occupied `c2`. The language has no
        `previous`; this is that reading, exact on the three values. "From a different highway":
        no highway `h` on which both `c` and `c2` lie (st_on_way).
    a7  `controlled`: some traffic signal head, stop sign or yield sign governs `i` or a carrier
        (lane or roadway) entering `i` (dev_governs, through st_lane_enters as its contract
        directs). The unless composition a6 is conjoined into this span: `deviceException` is
        `controlled ∧ ¬ ruleApplies NRS_484B_250_4_o1 {ego ↦ ego}`, and the applicability carries
        `¬ deviceException`.
    a8  `opposed`: the scalar product of the designated directions of `c` and `c2`
        (st_lane_direction, components x and y) is below minus p.opposite_direction_tolerance.
    a9  `int.left_turn` declared for ego or for `v` at `i`, read at the judged observation.
    a10 drv_motion_left_turn of ego or of `v`, with p.turn_window, p.left_turn_min_angle,
        p.yaw_rate_resolution in the concept's parameter order.
        a8–a10 lift the duty for the pair: `¬ (opposed ∧ (a9 ∨ a10))`, inside the selection of
        `v` and its carrier `c2`.
    a3/a4 `yields`: ego at rest (drv_motion_at_rest with p.speed_resolution), or not in conflict
        with `v`: not both prim_closest_approach_within (p.right_of_way_horizon) and
        prim_closest_approach_distance (same horizon) below p.right_of_way_clearance.
    Obligation: for every intersection `i` and every road user `v`, where the whole selection of
        the applicability holds for `i`, `v` and some pair of carriers (the device exception with
        its suspension, the class of `v`, the approach, the entry and the pair exception), ego
        yields to `v`: the duty is owed through each carrier ego approaches by and to each vehicle
        owed precedence, as the st.lane_enters contract requires.

  No choice beyond the record's own narrowings was made; `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_1

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pLeftTurnMinAngle : Term := .param "p.left_turn_min_angle"
def pOppositeDirectionTolerance : Term := .param "p.opposite_direction_tolerance"
def pRightOfWayClearance : Term := .param "p.right_of_way_clearance"
def pRightOfWayHorizon : Term := .param "p.right_of_way_horizon"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pTurnWindow : Term := .param "p.turn_window"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- Quantifier variables: the intersection, ego's approach carrier, the other vehicle, the carrier
    it entered from, a carrier a device governs, a highway, a device. -/
def vI : Arg := .var "i"
def vC : Arg := .var "c"
def vV : Arg := .var "v"
def vC2 : Arg := .var "c2"
def vC3 : Arg := .var "c3"
def vH : Arg := .var "h"
def vD : Arg := .var "d"

def aggVehicle : Arg := .lit "DEF-NRS-484A-320::vehicle"

def occupies (x r : Arg) : Formula := .atom "rel_occupies" [x, r] []
def entersRegion (x r : Arg) : Formula := .derived "drv_position_enters_region" [x, r] []
def laneEnters (c i : Arg) : Formula := .atom "st_lane_enters" [c, i] []
def onWay (r h : Arg) : Formula := .atom "st_on_way" [r, h] []
def isVehicle (x : Arg) : Formula := .atom "ru_aggregate" [x, aggVehicle] []

/-- Some carrier (a lane or a roadway, the record's carrier kinds) bound to `var` satisfies φ. -/
def existsCarrier (var : String) (φ : Formula) : Formula :=
  .or (.existsRegion (.lit "lane") var φ) (.existsRegion (.lit "roadway") var φ)

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := isVehicle vEgo

/-- a7: device `d` governs the intersection or a carrier entering it. -/
def governsIntersection : Formula :=
  .or (.atom "dev_governs" [vD, vI] [])
      (existsCarrier "c3" (.and (laneEnters vC3 vI) (.atom "dev_governs" [vD, vC3] [])))

/-- a7: the intersection is controlled by a traffic signal head, a stop sign or a yield sign. -/
def controlled : Formula :=
  .or (.existsDevice (.lit "traffic_signal") "d" governsIntersection)
    (.or (.existsDevice (.lit "stop_sign") "d" governsIntersection)
         (.existsDevice (.lit "yield_sign") "d" governsIntersection))

/-- a7 with the unless composition a6: the device exception, suspended where NRS_484B_250_4_o1
    applies to ego. -/
def deviceException : Formula :=
  .and controlled (.not (.ruleApplies "NRS_484B_250_4_o1" [("ego", "ego")]))

/-- a2: ego approaches `i` through carrier `c`. -/
def approach : Formula :=
  .and (laneEnters vC vI)
    (.or (occupies vEgo vC)
         (.and (entersRegion vEgo vI) (.rises (.not (occupies vEgo vC)))))

/-- a5: `v` occupies `i` continuously since its latest entry, at the observation before which it
    occupied carrier `c2` entering `i`. -/
def enteredFrom : Formula :=
  .and (laneEnters vC2 vI)
    (.since (occupies vV vI)
      (.and (entersRegion vV vI) (.rises (.or (.not (occupies vV vC2)) (occupies vV vI)))))

/-- a5: some highway on which both `c` and `c2` lie (negated: a different highway). -/
def sharedHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.and (onWay vC vH) (onWay vC2 vH))

def dirComp (r : Arg) (axis : String) : Term := .measure "st_lane_direction" [r, .lit axis]

/-- a8: the directions of `c` and `c2` are opposed. -/
def opposed : Formula :=
  .cmp (.add (.mul (dirComp vC "x") (dirComp vC2 "x")) (.mul (dirComp vC "y") (dirComp vC2 "y")))
    .lt (.neg pOppositeDirectionTolerance)

def leftTurn (x : Arg) : Formula :=
  .derived "drv_motion_left_turn" [x] [pTurnWindow, pLeftTurnMinAngle, pYawRateResolution]

/-- a9, a10: ego or `v` intends a left turn at `i`, or is making one. -/
def leftTurnPair : Formula :=
  .or (.or (.intent "int.left_turn" vEgo vI) (.intent "int.left_turn" vV vI))
      (.or (leftTurn vEgo) (leftTurn vV))

/-- a5 with a8–a10: `v` entered `i` from a carrier `c2` on no highway ego's carrier `c` lies on,
    and the pair is not excepted. -/
def owedVia : Formula :=
  existsCarrier "c2"
    (.and enteredFrom (.and (.not sharedHighway) (.not (.and opposed leftTurnPair))))

/-- The selection, for an intersection `i` and a road user `v`: `i` not controlled (unless
    suspended), `v` a vehicle other than ego, ego approaching `i` through some carrier `c` and `v`
    owed precedence through it. -/
def selection : Formula :=
  .and (.not deviceException)
    (.and (isVehicle vV)
      (.and (.not (.same vV vEgo))
        (existsCarrier "c" (.and approach owedVia))))

/-- Applicability: a2 (trigger): approaching an intersection; a5 (condition): to a vehicle which has entered the intersection from a different highway.; a7 (exception, lifts_duty: negated): this section does not apply at intersections controlled by official traffic-control devices; a8 (exception, lifts_duty: negated): or to vehicles approaching each other from opposite directions,; a9 (exception, lifts_duty: negated): when the driver of one of the vehicles is intending to; a10 (exception, lifts_duty: negated): or is making a left turn. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "i" (.existsUser "v" selection)

/-- a4: ego and `v` in conflict under the time-to-collision criterion. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vEgo, vV] [pRightOfWayHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vEgo, vV] [pRightOfWayHorizon])
          .lt pRightOfWayClearance)

/-- a3: ego at rest, or not in conflict with `v`. -/
def yields : Formula :=
  .or (.derived "drv_motion_at_rest" [vEgo] [pSpeedResolution]) (.not conflict)

/-- Obligation: a3 (obligation): shall yield; a4 (standard): the right-of-way -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "i" (.forallUser "v" (.implies selection yields))

def rule : Rule :=
  { id := "NRS_484B_250_1"
    laws := ["NRS-484B-250-1"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations :=
      [ { standard := "the right-of-way: precedence where the two approach \"under such circumstances of direction, speed and proximity as to give rise to the danger of a crash\" (DEF-NRS-484A-210)"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.right_of_way_horizon", "p.right_of_way_clearance"]
          convention := "Time-to-collision conflict criterion of the traffic conflict technique: the subject and the other vehicle are in conflict where, under constant velocities, their centres reach their closest approach within the horizon (prim.closest_approach_within) at a centre distance below the clearance (prim.closest_approach_distance). Direction, speed and proximity, the factors the definition names, enter through the velocities and positions the primitives read, so the bound moves with each."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_250_1
