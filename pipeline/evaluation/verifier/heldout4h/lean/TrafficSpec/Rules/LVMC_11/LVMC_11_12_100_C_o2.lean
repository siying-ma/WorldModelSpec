/-
  LVMC_11_12_100_C_o2 — LVMC-11-12-100-C

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c0 (boilerplate): (C)
    c1 (subject): A vehicle
    c2 (sibling): shall not be driven in
    c3 (sibling): a designated two-way left-turn lane
    c4 (sibling): except when preparing for
    c5 (sibling): or making a left turn.
    c6 (obligation): A left turn shall not be made from any other lane
    c7 (condition): where a two-way left-turn lane has been designated.

  Elements (span → atoms, derived):
    c1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c6: atoms ['st.lane', 'st.centre_turn_lane', 'rel.occupies'], derived ['drv.motion.turns_left', 'drv.motion.moves_along_carrier']
    c7: atoms ['st.centre_turn_lane', 'st.highway', 'st.on_way', 'prim.region_gap_along', 'rel.occupies', 'st.lane'], derived []

  How each is written:
    c1  `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the subject's class.
    c7  `designatedAt h k`: some lane L (a kind a centre turn lane refines, so L ranges over it too,
        as the record names the kind) that s occupies lies on highway h, and the centre turn lane k
        lying on h is abreast of s along L (`prim_region_gap_along s k L ≤ 0`, "not positive").
        `c7Now` binds L, then h, then k. The occasion reads c7 `some_moment` over the turn's window:
        `onceWithin time p.left_turn_completion_time s (U ∧ c7Now)`, U the under-way element
        (|kin.yaw_rate| > p.yaw_rate_resolution).
        Applicability: c7Now ∨ (rises turns_left ∧ onceWithin W s (U ∧ c7Now)), the record's.
    c6  `turnsLeft` is `drv_motion_turns_left(s; W, p.turn_heading_min, p.u_turn_heading_min)`; the
        duty is judged at its rise. The lane the turn is made from: at some observation of the window
        W behind, s occupies a lane M lying on h, occupies no centre turn lane, and moves along M
        (`drv_motion_moves_along_carrier(s, M; p.halt_speed_tolerance,
        p.following_heading_tolerance)`). "M is no centre turn lane" is not written as a separate
        leaf: s occupying M and no centre turn lane already makes M none.
        Rule 3c: h is "the highway of the centre turn lane of the applicability", so the obligation
        selects h and k again with the applicability's whole selection (k on h, and k abreast of s
        along an occupied lane on h, at the observation or at an under-way observation of the window).
  No narrowing of my own: every choice above is the record's.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_12_100_C_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pLeftTurnCompletionTime : Term := .param "p.left_turn_completion_time"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- The left turn (c6): drv.motion.turns_left over the occasion's window. -/
def turnsLeft : Formula :=
  .derived "drv_motion_turns_left" [vS] [pLeftTurnCompletionTime, pTurnHeadingMin, pUTurnHeadingMin]

/-- The occasion's under-way element: s is turning, |kin.yaw_rate| above the resolution. -/
def underWay : Formula :=
  .cmp (.abs (.measure "kin_yaw_rate" [vS])) .gt pYawRateResolution

/-- c7 for a given highway `h` and centre turn lane `k`: a lane `l` s occupies lies on `h`, and `k`
    is abreast of s along it. -/
def designatedAt (h k l : String) : Formula :=
  .existsRegion (.lit "lane") l
    (.and (.atom "rel_occupies" [vS, .var l] [])
      (.and (.atom "st_on_way" [.var l, .var h] [])
        (.cmp (.quantity "prim_region_gap_along" [vS, .var k, .var l] []) .le zeroMetres)))

/-- c7 at the observation: s occupies a lane L on a highway h on which a centre turn lane k lies,
    abreast of s along L. -/
def c7Now : Formula :=
  .existsRegion (.lit "lane") "L"
    (.and (.atom "rel_occupies" [vS, .var "L"] [])
      (.existsRegion (.lit "highway") "h"
        (.and (.atom "st_on_way" [.var "L", .var "h"] [])
          (.existsRegion (.lit "centre_turn_lane") "k"
            (.and (.atom "st_on_way" [.var "k", .var "h"] [])
              (.cmp (.quantity "prim_region_gap_along" [vS, .var "k", .var "L"] []) .le zeroMetres))))))

/-- Applicability: c7 at the observation, or, at the rise of the left turn, at some under-way
    observation of the turn's window. -/
def applicability : Formula :=
  .or c7Now
    (.and (.rises turnsLeft)
      (.onceWithin .time pLeftTurnCompletionTime "s" (.and underWay c7Now)))

/-- The applicability's selection of highway `h` (through its centre turn lane `k`), written again
    for the obligation (rule 3c). -/
def selectedHighway (h : String) : Formula :=
  .existsRegion (.lit "centre_turn_lane") "k"
    (.and (.atom "st_on_way" [.var "k", .var h] [])
      (.or (designatedAt h "k" "L1")
        (.onceWithin .time pLeftTurnCompletionTime "s" (.and underWay (designatedAt h "k" "L2")))))

/-- c6: s travels along a lane M on `h` other than a centre turn lane, overlapping no centre turn lane. -/
def fromOtherLane (h : String) : Formula :=
  .existsRegion (.lit "lane") "M"
    (.and (.atom "rel_occupies" [vS, .var "M"] [])
      (.and (.atom "st_on_way" [.var "M", .var h] [])
        (.and (.not (.existsRegion (.lit "centre_turn_lane") "k2" (.atom "rel_occupies" [vS, .var "k2"] [])))
          (.derived "drv_motion_moves_along_carrier" [vS, .var "M"] [pHaltSpeedTolerance, pFollowingHeadingTolerance]))))

/-- Obligation: c6 (obligation): A left turn shall not be made from any other lane -/
def obligation : Formula :=
  .implies (.rises turnsLeft)
    (.not (.existsRegion (.lit "highway") "h"
      (.and (selectedHighway "h")
        (.onceWithin .time pLeftTurnCompletionTime "s" (fromOtherLane "h")))))

def rule : Rule :=
  { id := "LVMC_11_12_100_C_o2"
    laws := ["LVMC-11-12-100-C"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_12_100_C_o2
