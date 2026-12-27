/-
  NRS_484B_223_1b — NRS-484B-223-1b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (condition): 1. If a highway has two or more clearly marked lanes for traffic traveling in one direction
    d2 (subject): vehicles
    d3 (obligation): must: (b) Not be moved from that lane until the driver has given the appropriate turn signal and ascertained
    d4 (standard): that such movement can be made with safety.

  Elements (span → atoms, derived):
    d1: atoms ['st.lane', 'st.lane_adjacency', 'st.lane_marking'], derived []
    d2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    d3: atoms ['sig.turn_indicator', 'sig.hand_signal', 'rel.occupies', 'st.lane'], derived ['drv.lane.enters_neighbour_lane']

  How each span is written:
    d2: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    d1 + d3 (selection): two lanes `origin`, `target` (quantifiers of kind `lane`, st.lane) and a
        side (left, right — one disjunct per side): `s` occupies `origin` and `target`
        (rel.occupies), `drv_lane_enters_neighbour_lane s origin target side` (which reads
        st.lane_adjacency, the neighbour of the same direction) with the tolerance
        p.following_heading_tolerance, and `origin`'s marking on that side is a painted line
        (st_lane_marking type broken, solid, double_solid, solid_broken or dotted).
    d3 (signal): at that observation `sig_turn_indicator s side` or `sig_hand_signal s side`.
    d4 (standard): the operationalization, rebound for each selected origin/target/side:
        every other road user `o` occupying `target` has `rel_surface_gap s o` at least the larger
        of the two speeds (a `Term.cond` selection over kin_speed) times
        p.lane_change_critical_gap; every other road user `c` that approaches `s` within
        p.conflict_horizon (prim_closest_approach_within) has a closest approach distance
        (prim_closest_approach_distance) of at least p.conflict_clearance.
    The obligation quantifies over every lane pair and both sides again with the whole selection,
    as the record states ("for every such origin, target and side").

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_223_1b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantified variables: the lane left, the lane entered, the other road users. -/
def vOrigin : Arg := .var "origin"
def vTarget : Arg := .var "target"
def vOther : Arg := .var "o"
def vConflict : Arg := .var "c"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pLaneChangeCriticalGap : Term := .param "p.lane_change_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- d1: `origin`'s marking on side `sd` is of type `t`. -/
def markedAs (sd t : String) : Formula := .atom "st_lane_marking" [vOrigin, .lit sd, .lit t] []

/-- d1 'clearly marked': a painted line on the side the two lanes share. -/
def paintedOn (sd : String) : Formula :=
  .or (markedAs sd "broken")
    (.or (markedAs sd "solid")
      (.or (markedAs sd "double_solid")
        (.or (markedAs sd "solid_broken") (markedAs sd "dotted"))))

/-- d1 + d3: the subject is moved from the lane `origin` it occupies into the marked neighbour
    `target` on side `sd`, at the observation its body first reaches `target`. -/
def movesOn (sd : String) : Formula :=
  .and (.atom "rel_occupies" [vS, vOrigin] [])
    (.and (.atom "rel_occupies" [vS, vTarget] [])
      (.and (.derived "drv_lane_enters_neighbour_lane" [vS, vOrigin, vTarget, .lit sd]
              [pFollowingHeadingTolerance])
        (paintedOn sd)))

/-- d3: the appropriate signal, that of the side moved to. -/
def signalsSide (sd : String) : Formula :=
  .or (.atom "sig_turn_indicator" [vS, .lit sd] []) (.atom "sig_hand_signal" [vS, .lit sd] [])

/-- The larger of the subject's and `o`'s speeds. -/
def largerSpeed : Term :=
  .cond (.cmp (.measure "kin_speed" [vS]) .ge (.measure "kin_speed" [vOther]))
    (.measure "kin_speed" [vS]) (.measure "kin_speed" [vOther])

/-- d4 (gap acceptance): every other road user occupying `target` leaves a surface gap of at least
    the larger speed times the critical gap. -/
def gapAccepted : Formula :=
  .forallUser "o"
    (.implies (.and (.not (.same vOther vS)) (.atom "rel_occupies" [vOther, vTarget] []))
      (.cmp (.measure "rel_surface_gap" [vS, vOther]) .ge (.mul largerSpeed pLaneChangeCriticalGap)))

/-- d4 (traffic conflict): no other road user approaches the subject within the horizon to a
    closest approach distance below the clearance. -/
def noConflict : Formula :=
  .forallUser "c"
    (.implies
      (.and (.not (.same vConflict vS))
        (.derived "prim_closest_approach_within" [vS, vConflict] [pConflictHorizon]))
      (.cmp (.quantity "prim_closest_approach_distance" [vS, vConflict] [pConflictHorizon])
        .ge pConflictClearance))

/-- Applicability: d1 (condition): 1. If a highway has two or more clearly marked lanes for traffic traveling in one direction -/
def applicability : Formula :=
  .existsRegion (.lit "lane") "origin"
    (.existsRegion (.lit "lane") "target" (.or (movesOn "left") (movesOn "right")))

/-- The duty for one side, under the whole selection. -/
def dutyOn (sd : String) : Formula :=
  .implies (movesOn sd) (.and (signalsSide sd) (.and gapAccepted noConflict))

/-- Obligation: d3 (obligation): must: (b) Not be moved from that lane until the driver has given the appropriate turn signal and ascertained; d4 (standard): that such movement can be made with safety. -/
def obligation : Formula :=
  .forallRegion (.lit "lane") "origin"
    (.forallRegion (.lit "lane") "target" (.and (dutyOn "left") (dutyOn "right")))

def rule : Rule :=
  { id := "NRS_484B_223_1b"
    laws := ["NRS-484B-223-1b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "such movement can be made with safety"
          concepts := ["kin.speed", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.occupies", "rel.surface_gap", "st.lane"]
          params := ["p.lane_change_critical_gap", "p.conflict_horizon", "p.conflict_clearance"]
          convention := "Lane-change gap acceptance and the traffic-conflict technique, read at the observation the body reaches the target lane: no other road user occupying the target lane (rel.occupies, st.lane) has a surface gap to the subject (rel.surface_gap) below the larger of the two road users' speeds (kin.speed) times the critical gap p.lane_change_critical_gap, so the gap moves with the speeds; and no road user of the scene approaches the subject within p.conflict_horizon (prim.closest_approach_within) to a closest approach distance (prim.closest_approach_distance) below p.conflict_clearance."
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_223_1b
