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
    s6 (condition): where such vehicle cannot be seen by the driver of any other vehicle approaching from either direction within 500 feet.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms [], derived ['drv.motion.u_turn']
    s3: atoms ['st.curvature'], derived []
    s5: atoms ['st.crest', 'st.region_geometry'], derived []
    s6: atoms ['st.sight_distance', 'st.travel_region', 'rel.occupies'], derived []

  How each is written:
    s1: the binder class `ru_aggregate(ego, "DEF-NRS-484A-320::vehicle")`.
    s2: the act drv.motion.u_turn (window p.turn_window, reversal angle p.u_turn_reversal_angle,
        yaw tolerance p.yaw_rate_resolution); the applicability is its recognition, `rises`.
        The occasion's `under_way` element is drv.motion.yawing_left or drv.motion.yawing_right
        (yaw tolerance p.yaw_rate_resolution).
    s3: st_curvature(ego) > p.curvature_resolution.
    s4/s5: some region of kind `crest` (variable `crest`) with
        st_region_geometry_distance(ego, crest) <= p.crest_vicinity_distance (the operationalization).
    s6: some region of kind `travel_region` (variable `place`) with rel_occupies(ego, place) and
        st_sight_distance(place) < 500 ft (Units.feet 500, the literal).
    Occasion (boundary window, every span some_moment): the prohibited situation is
        not (holdsFor time p.turn_window ego (not (U and (s3 or s4/s5) and s6))),
    the conjunction read at one common observation of the window behind the recognition; "shall
    not" makes the obligation its negation, the record's form
        holdsFor time p.turn_window ego (not (U and (s3 or s4/s5) and s6)).

  Literals the text states (each written through its Units constructor):
    s6: 500 ft — 500 feet

  No choice beyond the record's: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_407

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCrestVicinityDistance : Term := .param "p.crest_vicinity_distance"
def pCurvatureResolution : Term := .param "p.curvature_resolution"
def pTurnWindow : Term := .param "p.turn_window"
def pUTurnReversalAngle : Term := .param "p.u_turn_reversal_angle"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- s6's literal: 500 feet. -/
def sightFigure : Term := .lit (Units.feet 500) .metre

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s2: the U-turn (drv.motion.u_turn). -/
def uTurn : Formula :=
  .derived "drv_motion_u_turn" [vEgo] [pTurnWindow, pUTurnReversalAngle, pYawRateResolution]

/-- The occasion's under-way element: the heading turning off the bend, either hand. -/
def underWay : Formula :=
  .or (.derived "drv_motion_yawing_left" [vEgo] [pYawRateResolution])
      (.derived "drv_motion_yawing_right" [vEgo] [pYawRateResolution])

/-- s3: upon any curve. -/
def onCurve : Formula :=
  .cmp (.measure "st_curvature" [vEgo]) .gt pCurvatureResolution

/-- s4/s5: upon the approach to or near the crest of a grade. -/
def nearCrest : Formula :=
  .existsRegion (.lit "crest") "crest"
    (.cmp (.measure "st_region_geometry_distance" [vEgo, .var "crest"]) .le pCrestVicinityDistance)

/-- s6: the place the vehicle is at offers less than 500 ft of sight. -/
def shortSight : Formula :=
  .existsRegion (.lit "travel_region") "place"
    (.and (.atom "rel_occupies" [vEgo, .var "place"] [])
          (.cmp (.measure "st_sight_distance" [.var "place"]) .lt sightFigure))

/-- Applicability: the U-turn is recognized at the judged observation. -/
def applicability : Formula := .rises uTurn

/-- Obligation: no observation of the window behind the recognition at which the turn is under way
    upon a curve or near a crest at a place of short sight. -/
def obligation : Formula :=
  .holdsFor .time pTurnWindow "ego"
    (.not (.and underWay (.and (.or onCurve nearCrest) shortSight)))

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
      [ { standard := "upon the approach to or near (the crest of a grade)"
          concepts := ["st.region_geometry"]
          params := ["p.crest_vicinity_distance"]
          convention := "the ground distance from the vehicle's body to the crest region (st.region_geometry) is at most p.crest_vicinity_distance, half the length of a crest vertical curve that limits stopping sight distance at highway speeds, the stretch on either side of the crest, the approach included, over which the crest restricts the sight line (AASHTO crest vertical curve design)"
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_407
