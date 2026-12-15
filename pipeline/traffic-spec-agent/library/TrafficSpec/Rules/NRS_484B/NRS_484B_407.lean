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
    s5: atoms ['st.sight_distance', 'st.roadway', 'rel.occupies'], derived []

  Literals the text states (each written through its Units constructor):
    s5: 500 ft — 500 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    s1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the binder's class.
    s2: the obligation `¬ rises (drv_motion_turns_to_opposite_direction s [p.u_turn_window,
        p.u_turn_heading_min])`: violated at the recognition of the turn, compliant elsewhere.
    occasion (window boundary, under_way = |kin_yaw_rate s| > p.yaw_rate_resolution): s3, s4, s5
        are each read `some_moment`, joined by `and`, so the applicability is
        `onceWithin .time p.u_turn_window s (U ∧ (s3 ∨ s4) ∧ s5)`: one common observation.
    s3: `st_curvature s > p.curvature_resolution`.
    s4: `∃ c : crest, st_region_geometry_distance s c ≤ p.crest_vicinity_reach`.
    s5: `∃ r : roadway, rel_occupies s r ∧ st_sight_distance r < 500 ft` (the record's observable
        reading, perception, not restated here).
  No choice beyond the record's was made: no narrowing of mine.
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

/-- s5's literal: 500 feet, the text's own figure. -/
def fiveHundredFeet : Term := .lit (Units.feet 500) .metre

/-- Class of `s` (s1): ru.aggregate=DEF-NRS-484A-320::vehicle, claimed as the aggregate. -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- The act (s2): drv.motion.turns_to_opposite_direction with window p.u_turn_window and
    reversal_heading_min p.u_turn_heading_min. -/
def turnsOpposite : Formula :=
  .derived "drv_motion_turns_to_opposite_direction" [vS] [pUTurnWindow, pUTurnHeadingMin]

/-- Under way (occasion): s's heading is changing, |kin.yaw_rate| above p.yaw_rate_resolution. -/
def underWay : Formula :=
  .cmp (.abs (.measure "kin_yaw_rate" [vS])) .gt pYawRateResolution

/-- s3: the roadway curvature at s exceeds p.curvature_resolution. -/
def onCurve : Formula :=
  .cmp (.measure "st_curvature" [vS]) .gt pCurvatureResolution

/-- s4: the ground distance from s's body to some crest region is at most p.crest_vicinity_reach. -/
def nearCrest : Formula :=
  .existsRegion (.lit "crest") "c"
    (.cmp (.measure "st_region_geometry_distance" [vS, .var "c"]) .le pCrestVicinityReach)

/-- s5: some roadway region s's footprint overlaps has st.sight_distance below 500 ft. -/
def cannotBeSeen : Formula :=
  .existsRegion (.lit "roadway") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
          (.cmp (.measure "st_sight_distance" [.var "r"]) .lt fiveHundredFeet))

/-- Applicability: s3 (condition): upon any curve; s4 (condition): or upon the approach to or near
    the crest of a grade; s5 (condition): where such vehicle cannot be seen by the driver of any
    other vehicle approaching from either direction within 500 feet. All three are read
    `some_moment` of the window-bounded occasion, together at one common observation. -/
def applicability : Formula :=
  .onceWithin .time pUTurnWindow "s"
    (.and underWay (.and (.or onCurve nearCrest) cannotBeSeen))

/-- Obligation: s2 (obligation): shall not be turned so as to proceed in the opposite direction —
    violated at the observation at which the turn is recognized (the concept rises). -/
def obligation : Formula := .not (.rises turnsOpposite)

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
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_407
