/-
  NRS_484B_403_1 — NRS-484B-403-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (boilerplate): 1.
    g2 (subject): A U-turn
    g3 (permission): may be made
    g4 (condition): on any
    g5 (condition): road
    g6 (standard): where the turn can be made with safety
    g7 (reference): except as prohibited by this section [NRS-484B-403-2, NRS-484B-403-3]
    g8 (reference): and by the provisions of NRS 484B.227, 484B.363 and 484B.407 [NRS-484B-227-1, NRS-484B-363-3, NRS-484B-407]

  Elements (span → atoms, derived):
    g2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    g3: atoms ['kin.yaw_rate'], derived ['drv.motion.turns_to_opposite_direction']
    g4: atoms ['rel.occupies', 'st.highway'], derived []

  Compositions (span → node, as, map):
    g7: NRS_484B_403_2 as compliance map {'s': 's'}
    g7: NRS_484B_403_3 as compliance map {'s': 's'}
    g8: NRS_484B_227_1_o1 as compliance map {'s': 's'}
    g8: NRS_484B_227_1_o2 as compliance map {'s': 's'}
    g8: NRS_484B_363_3 as compliance map {'s': 's'}
    g8: NRS_484B_407 as compliance map {'s': 's'}

  How each is written:
    g2: binder class `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    g3: the U-turn is the concept drv.motion.turns_to_opposite_direction(s) with p.u_turn_window
        and p.u_turn_heading_min; the applicability judges it once, at its recognition
        (`.rises`). The case's `shown` is that same recognition.
    Under way (the act's window boundary): an observation in the window of p.u_turn_window behind
        the recognition at which |kin.yaw_rate s| > p.yaw_rate_resolution.
    g4: some highway region h (existsRegion "highway") with rel_occupies s h, read some_moment
        while the turn is under way: `.onceWithin .time W s (.and U onHighway)`.
    g5: the assumption asm.within_city_limits not holding (the node's reading of "road").
    g6: throughout while under way, no other road user o (not `same` s) with
        prim.closest_approach_within(s, o, p.conflict_horizon) and
        prim.closest_approach_distance(s, o, p.conflict_horizon) < p.conflict_clearance:
        `.not (.onceWithin .time W s (.and U (∃ o, conflict)))`.
    g7, g8: `.rule <id> [("s","s")]` for each composed rule, conjoined with g6 into the `when` of
        the permits case `u_turn_with_safety`; the obligation is `tt` (a permission).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_403_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"
def pUTurnWindow : Term := .param "p.u_turn_window"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s` (g2): ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- g3: the U-turn, drv.motion.turns_to_opposite_direction of s (window p.u_turn_window,
    reversal p.u_turn_heading_min). -/
def turnsOpposite : Formula :=
  .derived "drv_motion_turns_to_opposite_direction" [vS] [pUTurnWindow, pUTurnHeadingMin]

/-- The U-turn recognized: the concept rises at the observation (its declared recognition). -/
def turnRecognized : Formula := .rises turnsOpposite

/-- The turn under way at an observation: s's heading changing, |kin.yaw_rate| above
    p.yaw_rate_resolution. -/
def underWay : Formula :=
  .cmp (.abs (.measure "kin_yaw_rate" [vS])) .gt pYawRateResolution

/-- g4: s's footprint overlaps a highway region (rel.occupies, st.highway). -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- g4, read some_moment while the turn is under way (window boundary of the act). -/
def onHighwayWhileTurning : Formula :=
  .onceWithin .time pUTurnWindow "s" (.and underWay onHighway)

/-- g5: the scene outside the territorial limits of a city. -/
def outsideCity : Formula := .not (.asm "asm.within_city_limits")

/-- Applicability: g3 the U-turn recognized; g4 on a highway while it is under way; g5 outside a
    city's limits. -/
def applicability : Formula :=
  .and turnRecognized (.and onHighwayWhileTurning outsideCity)

/-- g6, a serious conflict with road user `o` at an observation: the centres approach within
    p.conflict_horizon (prim.closest_approach_within) to a closest-approach centre distance below
    p.conflict_clearance (prim.closest_approach_distance). -/
def conflictWith (o : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var o] [pConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, .var o] [pConflictHorizon]) .lt
      pConflictClearance)

/-- g6 (standard): the turn made with safety — at no observation while it is under way does
    another road user approach s in a serious conflict (throughout reading over the window). -/
def withSafety : Formula :=
  .not (.onceWithin .time pUTurnWindow "s"
    (.and underWay (.existsUser "o" (.and (.not (.same vS (.var "o"))) (conflictWith "o")))))

/-- g7, g8: s complies with the composed prohibitions. -/
def compliesWithProhibitions : Formula :=
  .and (.rule "NRS_484B_403_2" [("s", "s")])
    (.and (.rule "NRS_484B_403_3" [("s", "s")])
      (.and (.rule "NRS_484B_227_1_o1" [("s", "s")])
        (.and (.rule "NRS_484B_227_1_o2" [("s", "s")])
          (.and (.rule "NRS_484B_363_3" [("s", "s")])
            (.rule "NRS_484B_407" [("s", "s")])))))

/-- Obligation: a permission, `tt`; what it permits is the case below. -/
def obligation : Formula := .tt

/-- Case `u_turn_with_safety` (g3): s may make the U-turn where it can be made with safety (g6)
    and s complies with the composed prohibitions (g7, g8). -/
def caseUTurnWithSafety : RuleCase :=
  { name := "u_turn_with_safety"
    kind := .permits
    shown := turnRecognized
    when := .and withSafety compliesWithProhibitions }

def rule : Rule :=
  { id := "NRS_484B_403_1"
    laws := ["NRS-484B-403-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases := [caseUTurnWithSafety]
    permission := true
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "where the turn can be made with safety"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance"]
          convention := "traffic-conflict technique: a turn is made with safety where no other road user approaches the turning vehicle, while the turn is under way, within the time-to-collision threshold of a serious conflict to a closest-approach centre distance below the clearance at which bodies would touch or nearly touch"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_403_1
