/-
  NRS_484B_407 — NRS-484B-407

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): A vehicle
    s2 (obligation): shall not be turned so as to proceed in the opposite direction
    s3 (condition): upon any curve,
    s4 (standard): or upon the approach to or near
    s5 (condition): the crest of a grade,
    s6 (condition): where such vehicle cannot be seen by the driver of any other vehicle approaching from either direction within 500 feet

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms [], derived ['drv.motion.u_turn']
    s3: atoms ['st.curvature', 'rel.occupies', 'st.roadway'], derived []
    s5: atoms ['st.crest', 'st.region_geometry'], derived []
    s6: atoms ['st.sight_distance', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []

  Literals the text states (each written through its Units constructor):
    s6: 500 ft — 500 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    s1: the binder class, `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`.
    s2: the applicability is the recognition of the act, `rises (drv_motion_u_turn ego
        p.turn_window p.u_turn_min_angle p.u_turn_max_angle)`; the obligation is read over the
        occasion (boundary `window`, p.turn_window): an observation within the window behind the
        recognition at which the turn is under way (|kin_yaw_rate ego| > p.turn_yaw_rate_tolerance).
    s3, s5, s6 (some_moment, read together at one common observation):
        s3: `st_curvature ego > p.curvature_resolution`, with ego's footprint overlapping a
            roadway region r (`rel_occupies ego r`, r of kind roadway);
        s4/s5 (operationalization): some crest region k with
            `st_region_geometry_distance ego k <= p.crest_vicinity_distance`;
        s6: `st_sight_distance r < 500 ft`. The atom is a region's figure (its accessor reads a
            structure), so "the sight distance at ego's place" is read from the roadway region r
            ego occupies — the same roadway whose occupancy s3's "upon" reads. The record's
            st.sight_distance(ego) is that region's figure; no other place is read.
    The whole condition is `.not (.holdsFor .time p.turn_window ego (.not (.and U φ)))`; the
    obligation is its negation.
  Choices the text did not dictate: none beyond the record's (no narrowing of my own).
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_407

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCrestVicinityDistance : Term := .param "p.crest_vicinity_distance"
def pCurvatureResolution : Term := .param "p.curvature_resolution"
def pTurnWindow : Term := .param "p.turn_window"
def pTurnYawRateTolerance : Term := .param "p.turn_yaw_rate_tolerance"
def pUTurnMaxAngle : Term := .param "p.u_turn_max_angle"
def pUTurnMinAngle : Term := .param "p.u_turn_min_angle"

def zeroMetres : Term := .lit Q.zero .metre

/-- s6: the text's literal, 500 feet, written through its Units constructor. -/
def sightLimit : Term := .lit (Units.feet 500) .metre

/-- Class of `ego` (s1, and "such vehicle" of s6): ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s2: the U-turn act, drv.motion.u_turn over p.turn_window with the reversal band. -/
def uTurn : Formula :=
  .derived "drv_motion_u_turn" [vEgo] [pTurnWindow, pUTurnMinAngle, pUTurnMaxAngle]

/-- Applicability: the U-turn of ego is recognized here (the concept rises). -/
def applicability : Formula := .rises uTurn

/-- Occasion `under_way`: ego's heading is changing, |kin.yaw_rate| above p.turn_yaw_rate_tolerance. -/
def underWay : Formula :=
  .cmp (.abs (.measure "kin_yaw_rate" [vEgo])) .gt pTurnYawRateTolerance

/-- s3: upon a curve — the roadway's curvature at ego above the map's curvature resolution. -/
def onCurve : Formula :=
  .cmp (.measure "st_curvature" [vEgo]) .gt pCurvatureResolution

/-- s4/s5: upon the approach to or near the crest of a grade — some crest region within
    p.crest_vicinity_distance of ego's body (st.region_geometry). -/
def nearCrest : Formula :=
  .existsRegion (.lit "crest") "k"
    (.cmp (.measure "st_region_geometry_distance" [vEgo, .var "k"]) .le pCrestVicinityDistance)

/-- The restricted place, at one observation: ego's footprint overlaps a roadway region r (s3's
    "upon"; r is ego's place), the sight distance recorded for r is below 500 ft (s6), and ego is
    upon a curve (s3) or upon the approach to or near a crest (s4/s5). -/
def restrictedPlace : Formula :=
  .existsRegion (.lit "roadway") "r"
    (.and (.atom "rel_occupies" [vEgo, .var "r"] [])
      (.and (.or onCurve nearCrest)
        (.cmp (.measure "st_sight_distance" [.var "r"]) .lt sightLimit)))

/-- Occasion, `some_moment` over the window boundary: at some observation within p.turn_window
    behind the recognition, the turn under way and the restricted place hold together. -/
def turnedAtRestrictedPlace : Formula :=
  .not (.holdsFor .time pTurnWindow "ego" (.not (.and underWay restrictedPlace)))

/-- Obligation: the U-turn was not made at a restricted place. -/
def obligation : Formula := .not turnedAtRestrictedPlace

def rule : Rule :=
  { id := "NRS_484B_407"
    laws := ["NRS-484B-407"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "upon the approach to or near the crest of a grade"
          concepts := ["st.crest", "st.region_geometry"]
          params := ["p.crest_vicinity_distance"]
          convention := "Crest vertical curve sight model of highway design: a crest hides a vehicle within the half-length of its vertical curve on either side; the subject is upon the approach to or near the crest where the ground distance from its body to a crest region (st.region_geometry) is at most p.crest_vicinity_distance."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_407
