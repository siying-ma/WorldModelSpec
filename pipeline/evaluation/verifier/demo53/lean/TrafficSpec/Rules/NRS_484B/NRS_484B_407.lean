/-
  NRS_484B_407 — NRS-484B-407

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (subject): A vehicle
    b2 (obligation): shall not be turned so as to proceed in the opposite direction
    b3 (condition): upon any curve
    b4 (standard): or upon the approach to or near the crest of a grade
    b5 (condition): where such vehicle cannot be seen by the driver of any other vehicle approaching from either direction within 500 feet

  Elements (span → atoms, derived):
    b1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b2: atoms [], derived ['drv.motion.course_reversal']
    b3: atoms ['st.curvature'], derived []
    b5: atoms ['st.sight_distance', 'rel.occupies', 'st.travel_region'], derived []

  Literals the text states (each written through its Units constructor):
    b5: 500 ft — 500 feet

  How each span is written:
    b1  the class of x: `ru_aggregate x "DEF-NRS-484A-320::vehicle"`.
    b2  'be turned' is the situation governed, read in the applicability at the observation
        judged: x is turning (`drv_motion_turning x [p.yaw_rate_resolution]`). 'So as to proceed
        in the opposite direction' is the obligation: the turning here is part of a reversal of
        course, `untilWithin .time p.course_reversal_window x (turning ∨ halted)
        (rises (drv_motion_course_reversal x [p.course_reversal_window,
        p.course_reversal_min_angle, p.turn_heading_cos]) ∧ (turning ∨ halted))`, negated: the
        reversal is recognized (becomes true) within the window ahead, and x is turning or at rest
        (`drv_motion_halted x [p.speed_resolution]`) at every observation from here up to that
        one, that one included; travel neither turning nor at rest ends its reach.
    occasion (window boundary): b3/b4 and b5 are read `some_moment`, together, at one common
        observation of x's turning: the observation judged, `turning ∧ (b3 ∨ b4) ∧ b5` in the
        applicability. That observation lies within the act's window behind its recognition,
        since the recognition lies within the window ahead of it.
    b3  `st_curvature x > p.curvature_resolution`.
    b4  some region of kind `crest` whose ground distance to x's body
        (`st_region_geometry_distance x c`) is at most p.crest_vicinity_distance; joined to b3 by
        `or`, as the words join them.
    b5  some region of kind `travel_region` that x occupies (`rel_occupies x r`) and whose
        `st_sight_distance r` is below 500 ft (`Units.feet 500`), the occupancy and the sight
        distance read of the same region in one formula.
    The record's applicability is x's turning at the place b3/b4 and b5 describe (the class of x
    is the binder's); the reversal of course sits in the obligation, as the record's obligation
    states.
    No choice beyond the record's was made: no narrowing of this session's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_407

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCourseReversalMinAngle : Term := .param "p.course_reversal_min_angle"
def pCourseReversalWindow : Term := .param "p.course_reversal_window"
def pCrestVicinityDistance : Term := .param "p.crest_vicinity_distance"
def pCurvatureResolution : Term := .param "p.curvature_resolution"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pTurnHeadingCos : Term := .param "p.turn_heading_cos"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- b5: the text's 500 feet. -/
def sightLimit : Term := .lit (Units.feet 500) .metre

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] []

/-- b2: x's course reversal (a U-turn). -/
def courseReversal : Formula :=
  .derived "drv_motion_course_reversal" [vX] [pCourseReversalWindow, pCourseReversalMinAngle, pTurnHeadingCos]

/-- Occasion, under way: x is turning. -/
def turning : Formula := .derived "drv_motion_turning" [vX] [pYawRateResolution]

/-- Occasion: x is at rest (a halt between the movements of a reversal keeps the run). -/
def halted : Formula := .derived "drv_motion_halted" [vX] [pSpeedResolution]

/-- b3: upon any curve. -/
def uponCurve : Formula := .cmp (.measure "st_curvature" [vX]) .gt pCurvatureResolution

/-- b4: upon the approach to or near the crest of a grade. -/
def nearCrest : Formula :=
  .existsRegion (.lit "crest") "c"
    (.cmp (.measure "st_region_geometry_distance" [vX, .var "c"]) .le pCrestVicinityDistance)

/-- b5: a travel region x occupies has a sight distance below 500 feet. -/
def sightRestricted : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vX, .var "r"] [])
      (.cmp (.measure "st_sight_distance" [.var "r"]) .lt sightLimit))

/-- An observation at which x is turning upon a curve or near a crest with sight below 500 feet. -/
def turnedThere : Formula := .and turning (.and (.or uponCurve nearCrest) sightRestricted)

/-- Applicability: b2 ('be turned'), b3/b4 (place) and b5 (sight), read together at this one
    observation of x's turning. -/
def applicability : Formula := turnedThere

/-- Turning or at rest: an observation that keeps the reversal's run. -/
def turningOrHalted : Formula := .or turning halted

/-- Obligation: b2 (obligation): shall not be turned so as to proceed in the opposite direction:
    the reversal is recognized within the window ahead, x turning or at rest up to it, it included. -/
def obligation : Formula :=
  .not (.untilWithin .time pCourseReversalWindow "x" turningOrHalted
    (.and (.rises courseReversal) turningOrHalted))

def rule : Rule :=
  { id := "NRS_484B_407"
    laws := ["NRS-484B-407"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "upon the approach to or near the crest of a grade"
          concepts := ["st.crest", "st.region_geometry"]
          params := ["p.crest_vicinity_distance"]
          convention := "Vicinity of a crest vertical curve: a road user is upon the approach to or near a crest where the ground distance from its body to the crest region (st.crest, carried as a region with a boundary so that the distance is read through st.region_geometry) is at most p.crest_vicinity_distance, the stretch on either side of a crest over which a crest vertical curve restricts the view along the road (stopping-sight-distance model of crest vertical curves)."
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_407
