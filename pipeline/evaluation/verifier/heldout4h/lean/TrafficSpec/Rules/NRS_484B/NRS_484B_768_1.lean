/-
  NRS_484B_768_1 — NRS-484B-768-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (exception): 1. Except as otherwise provided in subsection 2,
    g2 (subject): an operator of a bicycle, an electric bicycle or an electric scooter
    g3 (trigger): upon a roadway
    g4 (obligation): shall not turn from a direct course
    g5 (exception): unless the movement may be made with reasonable safety
    g6 (exception): and the operator gives an appropriate signal.
    g7 (condition): The operator shall give the appropriate signal at least one time
    g8 (condition): but is not required to give the signal continuously.
    g9 (subject): 2. An operator of a bicycle, an electric bicycle or an electric scooter
    g10 (exception): is not required to give a signal if:
    g11 (exception): (a) The bicycle, electric bicycle or electric scooter is in a designated turn lane; or
    g12 (exception): (b) Safe operation of the bicycle, electric bicycle or electric scooter requires the operator to keep both hands on the bicycle, electric bicycle or electric scooter.

  How each span is written:
    g2/g9  the class of `s`: ru_aggregate of one of the three admitted aggregates (the record's
           observable reading of "an operator of": the device's own controlled motion).
    g4     the act: drv.motion.turns_from_course of s (window p.turn_completion_time, turn
           p.turn_heading_min), judged once at its recognition (`rises`, the occasion's
           recognition point); or a lane change, drv.lane.enters_neighbour_lane of s from a lane
           `o` it occupies into a lane `t` it occupies, to the left or to the right
           (p.following_heading_tolerance), an event judged where it holds.
    g3     the occasion's `some_moment` reading of the turn: within the window
           p.turn_completion_time behind the recognition, at one observation the turn is under way
           (|kin.yaw_rate| beyond p.yaw_rate_resolution, the under_way element) and s's footprint
           overlaps a roadway (rel.occupies, st.roadway). For the lane change (an event, no
           occasion declared for it) the roadway is read at the event's observation.
    g5     the operationalization: at no observation of the window p.turn_completion_time behind
           the judged observation does another road user (`o`, not s) approach s within
           p.conflict_horizon (prim.closest_approach_within) to a closest-approach centre distance
           below p.conflict_clearance (prim.closest_approach_distance).
    g6/g7  at the recognition, at some observation of the window behind it (`onceWithin`, "at
           least one time"; g8 is a residue), s's hand signal means the side of the turn or its
           turn indicator shows that side. The side of a lane change is the concept's literal;
           the side of a turn is the sign of s's yaw rate at the recognition (left beyond
           p.yaw_rate_resolution, right below its negative) — the turn concept does not denote
           a side, and the record's under_way element reads the turn through kin.yaw_rate.
    g11    at the judged observation s's footprint overlaps a turn lane or a centre turn lane.
    g12    the operationalization at the judged observation: s's longitudinal acceleration is at
           or below minus p.conflict_response_deceleration, or the surface is icy or snow-covered.
    g1, g8, g10 are residues; every exception is meets_duty and sits in the obligation:
           safety ∧ (signal ∨ turn lane ∨ both hands needed).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_768_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pTurnCompletionTime : Term := .param "p.turn_completion_time"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-NRS-484B-017::electric_bicycle, ru.aggregate=DEF-NRS-484B-018::electric_scooter -/
def clsS : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484B-017::electric_bicycle"] [])
      (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484B-018::electric_scooter"] []))

/-- g4: the turn from the course (the occasion's act). -/
def turns : Formula :=
  .derived "drv_motion_turns_from_course" [vS] [pTurnCompletionTime, pTurnHeadingMin]

/-- g4: the turn's recognition, the observation at which the act first holds. -/
def recognized : Formula := .rises turns

/-- The s yaw rate. -/
def yaw : Term := .measure "kin_yaw_rate" [vS]

/-- The occasion's under_way element: the heading is changing beyond the yaw-rate resolution. -/
def underWay : Formula := .cmp (.abs yaw) .gt pYawRateResolution

/-- g3: s's footprint overlaps a roadway. -/
def onRoadway : Formula :=
  .existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vS, .var "r"] [])

/-- g4: a lane change to `side`, from a lane s occupies into its neighbouring lane. -/
def laneChange (side : String) : Formula :=
  .existsRegion (.lit "lane") "o"
    (.existsRegion (.lit "lane") "t"
      (.and (.atom "rel_occupies" [vS, .var "o"] [])
        (.and (.atom "rel_occupies" [vS, .var "t"] [])
          (.derived "drv_lane_enters_neighbour_lane" [vS, .var "o", .var "t", .lit side]
            [pFollowingHeadingTolerance]))))

/-- g4 with g3: a turn recognized here, under way on a roadway at some observation of its window. -/
def turnOnRoadway : Formula :=
  .and recognized (.onceWithin .time pTurnCompletionTime "s" (.and underWay onRoadway))

/-- g4 with g3: a lane change made on a roadway. -/
def laneChangeOnRoadway : Formula :=
  .and (.or (laneChange "left") (laneChange "right")) onRoadway

/-- Applicability: g3 (trigger): upon a roadway; g4: the turn from a direct course. -/
def applicability : Formula := .or turnOnRoadway laneChangeOnRoadway

/-- g5: no other road user approaches s within the horizon to below the clearance at any
    observation of the window. -/
def reasonablySafe : Formula :=
  .not (.onceWithin .time pTurnCompletionTime "s"
    (.existsUser "o"
      (.and (.not (.same (.var "o") vS))
        (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
            .lt pConflictClearance)))))

/-- g6/g7: a signal for `side` given at least once in the window behind. -/
def signalled (side : String) : Formula :=
  .onceWithin .time pTurnCompletionTime "s"
    (.or (.atom "sig_hand_signal" [vS, .lit side] []) (.atom "sig_turn_indicator" [vS, .lit side] []))

/-- The side of the movement: a recognized turn by its yaw rate, a lane change by its side. -/
def movesLeft : Formula :=
  .or (.and recognized (.cmp yaw .gt pYawRateResolution)) (laneChange "left")
def movesRight : Formula :=
  .or (.and recognized (.cmp yaw .lt (.neg pYawRateResolution))) (laneChange "right")

/-- g6/g7: the appropriate signal. -/
def appropriateSignal : Formula :=
  .or (.and movesLeft (signalled "left")) (.and movesRight (signalled "right"))

/-- g11: s is in a designated turn lane. -/
def inTurnLane : Formula :=
  .or (.existsRegion (.lit "turn_lane") "l" (.atom "rel_occupies" [vS, .var "l"] []))
    (.existsRegion (.lit "centre_turn_lane") "c" (.atom "rel_occupies" [vS, .var "c"] []))

/-- g12: safe operation requires both hands on the device. -/
def bothHandsNeeded : Formula :=
  .or (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))
    (.atom "env_ice_or_snow" [] [])

/-- Obligation: g4 with its meets_duty exceptions g5, g6/g7, g11, g12. -/
def obligation : Formula :=
  .and reasonablySafe (.or appropriateSignal (.or inTurnLane bothHandsNeeded))

def rule : Rule :=
  { id := "NRS_484B_768_1"
    laws := ["NRS-484B-768-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "the movement may be made with reasonable safety"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_clearance", "p.conflict_horizon"]
          convention := "traffic-conflict technique: the turn is made with reasonable safety where no other road user approaches the rider within the conflict horizon to a closest-approach centre distance below the conflict clearance at any observation of the turn's window"
          surrogate := false }
      , { standard := "safe operation requires the operator to keep both hands on the device"
          concepts := ["env.ice_or_snow", "kin.accel_longitudinal"]
          params := ["p.conflict_response_deceleration"]
          convention := "two-wheeler handling: a rider needs both hands on the handlebars where braking at least as hard as a conflict-response deceleration or where riding on an icy or snow-covered surface"
          surrogate := false } ]
    residues := ["the words only point to subsection 2, whose provisions are carried by their own spans g10 to g12", "the duty is the same either way: a signal given at least once meets the condition, and the words only confirm that no continuous signal is required", "the words introduce the cases (a) and (b), carried by their own spans g11 and g12"]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_768_1
