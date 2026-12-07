/-
  NRS_484B_407 — NRS-484B-407

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): A vehicle
    s2 (obligation): shall not be turned so as to proceed in the opposite direction
    s3 (condition): upon any curve
    s4 (condition): or upon the approach to or near the crest of a grade
    s5 (condition): where such vehicle cannot be seen by the driver of any other vehicle approaching from either direction within 500 feet

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms [], derived ['drv.motion.turns_to_opposite_direction']
    s3: atoms ['st.curvature'], derived []
    s4: atoms ['st.crest', 'st.region_geometry'], derived []
    s5: atoms ['st.sight_distance'], derived []

  Literals the text states (each written through its Units constructor):
    s5: 500 ft — 500 feet

  How each span is written:
    s1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` as the binder's class.
    s2: the act `drv_motion_turns_to_opposite_direction(s; p.u_turn_window, p.u_turn_heading_min)`,
        judged once at its recognition: the obligation is `not (rises act)`, so the instant at which
        the turn is recognized is violated wherever the applicability holds there.
    occasion (boundary window, s3/s4/s5 read some_moment): the applicability is
        `onceWithin time p.u_turn_window s (U ∧ ((s3 ∨ s4) ∧ s5))`, the three conditions read
        together at one common observation while the turn is under way; U (under way) is
        `|kin_yaw_rate s| > p.yaw_rate_resolution`.
    s3: `st_curvature s > p.curvature_resolution`.
    s4: some crest region `c` (quantifier over kind `crest`, st.crest) whose ground distance from s's
        body (`st_region_geometry_distance s c`, st.region_geometry) is at most p.crest_vicinity_reach.
    s5: st.sight_distance is a structure's attribute; "at s" is read on the roadway region s's body
        lies on (`st_region_geometry_distance s r ≤ 0`, the body overlapping it), whose sight
        distance is below the literal 500 ft (`Units.feet 500`).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_407

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCrestVicinityReach : Term := .param "p.crest_vicinity_reach"
def pCurvatureResolution : Term := .param "p.curvature_resolution"
def pUTurnHeadingMin : Term := .param "p.u_turn_heading_min"
def pUTurnWindow : Term := .param "p.u_turn_window"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- s5's literal: 500 feet. -/
def sight500ft : Term := .lit (Units.feet 500) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s2: the turn to the opposite direction (the act). -/
def turnsAround : Formula :=
  .derived "drv_motion_turns_to_opposite_direction" [vS] [pUTurnWindow, pUTurnHeadingMin]

/-- Occasion under way: s's heading changing. -/
def underWay : Formula :=
  .cmp (.abs (.measure "kin_yaw_rate" [vS])) .gt pYawRateResolution

/-- s3: upon any curve. -/
def onCurve : Formula :=
  .cmp (.measure "st_curvature" [vS]) .gt pCurvatureResolution

/-- s4: upon the approach to or near the crest of a grade. -/
def nearCrest : Formula :=
  .existsRegion (.lit "crest") "c"
    (.cmp (.measure "st_region_geometry_distance" [vS, .var "c"]) .le pCrestVicinityReach)

/-- s5: the sight distance at s below 500 ft. -/
def hiddenWithin500ft : Formula :=
  .existsRegion (.lit "roadway") "r"
    (.and (.cmp (.measure "st_region_geometry_distance" [vS, .var "r"]) .le
                (.neg (.measure "st_region_geometry_distance" [vS, .var "r"])))
          (.cmp (.measure "st_sight_distance" [.var "r"]) .lt sight500ft))

/-- Applicability: s3 (condition): upon any curve; s4 (condition): or upon the approach to or near the crest of a grade; s5 (condition): where such vehicle cannot be seen by the driver of any other vehicle approaching from either direction within 500 feet -/
def applicability : Formula :=
  .onceWithin .time pUTurnWindow "s"
    (.and underWay (.and (.or onCurve nearCrest) hiddenWithin500ft))

/-- Obligation: s2 (obligation): shall not be turned so as to proceed in the opposite direction -/
def obligation : Formula := .not (.rises turnsAround)

def rule : Rule :=
  { id := "NRS_484B_407"
    laws := ["NRS-484B-407"]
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

end TrafficSpec.Rules.NRS_484B_407
