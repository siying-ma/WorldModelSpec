/-
  NRS_484B_413_1_o1 — NRS-484B-413-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    h1 (boilerplate): 1.
    h2 (subject): A driver
    h3 (obligation): shall not turn a vehicle from a direct course
    h4 (condition): upon a highway
    h5 (standard): unless and until such movement can be made with reasonable safety
    h6 (sibling): and then only after giving a clearly audible signal by sounding the horn
    h7 (sibling): if any pedestrian may be affected by such movement
    h8 (sibling): and after giving an appropriate signal
    h9 (sibling): if any other vehicle may be affected by such movement

  Elements (span → atoms, derived):
    h2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    h3: atoms ['kin.yaw_rate', 'st.lane', 'rel.occupies'], derived ['drv.motion.turns_from_course', 'drv.lane.enters_neighbour_lane']
    h4: atoms ['rel.occupies', 'st.highway'], derived []

  How each is written:
    h2 — the class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    h3 — two ways of turning from a direct course, joined by `or`:
         (a) a turn: `drv_motion_turns_from_course s` (window p.turn_completion_time, heading
             p.turn_heading_min), held at the judged observation;
         (b) a lane change: for some lane `o` that s occupies (rel_occupies) and some lane `t`,
             `drv_lane_enters_neighbour_lane s o t side` for side left or right (alignment
             p.following_heading_tolerance).
    h4 — upon a highway: `existsRegion highway h (rel_occupies s h)`. For a turn it is read at the
         declared occasion (window boundary, `some_moment`): `onceWithin .time
         p.turn_completion_time s (U ∧ on-highway)`, U the under-way element; for a lane change it
         is read at the observation of entry.
    under_way (occasion) — U = |kin_yaw_rate s| > p.yaw_rate_resolution at the observation read
         inside the window: s is turning there, not travelling straight.
    h5 — the operationalization: conflict(u) = u is not s, prim_closest_approach_within s u
         (p.conflict_horizon) and prim_closest_approach_distance s u (p.conflict_horizon) <
         p.conflict_clearance, u any road user of the scene. The obligation: no conflict at the
         judged observation, and, where s turns, no conflict at an observation of the window behind
         at which U holds (the turn under way).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_413_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pTurnCompletionTime : Term := .param "p.turn_completion_time"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- h3 (a): s turns from its course (drv.motion.turns_from_course). -/
def turns : Formula :=
  .derived "drv_motion_turns_from_course" [vS] [pTurnCompletionTime, pTurnHeadingMin]

/-- The occasion's under-way element: s's yaw rate magnitude above the resolution. -/
def underWay : Formula :=
  .cmp (.abs (.measure "kin_yaw_rate" [vS])) .gt pYawRateResolution

/-- h4: s's footprint overlaps a highway region. -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- h3 (b): s enters, from a lane it occupies, the neighbouring lane on either side. -/
def changesLane : Formula :=
  .existsRegion (.lit "lane") "o"
    (.and (.atom "rel_occupies" [vS, .var "o"] [])
      (.existsRegion (.lit "lane") "t"
        (.or (.derived "drv_lane_enters_neighbour_lane" [vS, .var "o", .var "t", .lit "left"]
                [pFollowingHeadingTolerance])
             (.derived "drv_lane_enters_neighbour_lane" [vS, .var "o", .var "t", .lit "right"]
                [pFollowingHeadingTolerance]))))

/-- h5: some other road user approaches s within the horizon to below the clearance. -/
def conflict : Formula :=
  .existsUser "u"
    (.and (.not (.same (.var "u") vS))
      (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
        (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
          .lt pConflictClearance)))

/-- Applicability: h3 (turn, with h4 at some moment of the turn under way) or h3 (lane change, h4
    at the entry). -/
def applicability : Formula :=
  .or (.and turns (.onceWithin .time pTurnCompletionTime "s" (.and underWay onHighway)))
      (.and changesLane onHighway)

/-- Obligation: h3 (obligation): shall not turn a vehicle from a direct course; h5 (standard): unless and until such movement can be made with reasonable safety -/
def obligation : Formula :=
  .and (.not conflict)
    (.implies turns
      (.not (.onceWithin .time pTurnCompletionTime "s" (.and underWay conflict))))

def rule : Rule :=
  { id := "NRS_484B_413_1_o1"
    laws := ["NRS-484B-413-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "unless and until such movement can be made with reasonable safety"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance"]
          convention := "traffic-conflict technique: the movement is made with reasonable safety where no other road user approaches the turning vehicle, while the movement is under way, within the time-to-collision threshold of a serious conflict to a closest-approach centre distance below the clearance at which bodies would touch or nearly touch"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_413_1_o1
