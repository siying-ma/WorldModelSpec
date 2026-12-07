/-
  NRS_484B_213_2a — NRS-484B-213-2a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (subject): 2. A vehicle
    a2 (obligation): must not be driven to the left side of the highway at any time:
    a3 (condition): (a) When approaching the crest of a grade
    a4 (condition): or upon a curve in the highway
    a5 (standard): where the driver’s view is obstructed within such distance as to create a hazard in the event another vehicle might approach from the opposite direction.
    a6 (exception): 3. Subsection 2 does not apply upon a one-way highway.

  Elements (span → atoms, derived):
    a1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a2: atoms ['rel.occupies', 'st.lane'], derived ['drv.motion.moves_against_carrier']
    a3: atoms ['st.crest', 'st.region_geometry', 'kin.velocity', 'kin.position'], derived []
    a4: atoms ['st.curvature'], derived []
    a6: atoms ['rel.occupies', 'st.one_way_roadway'], derived []

  How each span is written:
    a1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` as the class of `s`.
    a2: the obligation: no lane L (st.lane) that s's footprint overlaps (rel_occupies) and along
        which s moves against L's designated direction (drv_motion_moves_against_carrier s L, with
        speed_tolerance p.halt_speed_tolerance and alignment_tolerance
        p.following_heading_tolerance).
    a3: some crest C (st.crest) whose ground distance from s's body
        (st_region_geometry_distance s C) is at most kin_speed(s) · p.passing_sight_time, and toward
        whose reference point (st_region_geometry C) s's velocity points: the dot product
        v · (C − position) is positive, written as vx·(Cx − px) > −(vy·(Cy − py)) so no literal of
        a derived unit is needed.
    a4: st_curvature(s) > p.curvature_resolution.
    a5: the operationalization: the sight distance at s's place is below kin_speed(s) ·
        p.passing_sight_time. CHOICE (narrowing, reading): st.sight_distance is a region's
        attribute; "the sight distance at s's place" is read as that of some lane (st.lane, the
        node's claimed carrier kind) s's footprint overlaps.
    a6: lifts_duty, in the applicability negated: s's footprint overlaps no one-way roadway.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_213_2a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCurvatureResolution : Term := .param "p.curvature_resolution"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPassingSightTime : Term := .param "p.passing_sight_time"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- The hazard distance of a5: the subject's speed times the passing sight time. -/
def hazardDistance : Term := .mul (.measure "kin_speed" [vS]) pPassingSightTime

/-- a6: s's footprint overlaps a one-way roadway. -/
def onOneWay : Formula :=
  .existsRegion (.lit "one_way_roadway") "W" (.atom "rel_occupies" [vS, .var "W"] [])

/-- a5: the sight distance of a lane s occupies is below the hazard distance. -/
def sightShort : Formula :=
  .existsRegion (.lit "lane") "R"
    (.and (.atom "rel_occupies" [vS, .var "R"] [])
          (.cmp (.measure "st_sight_distance" [.var "R"]) .lt hazardDistance))

/-- a3: approaching a crest within the hazard distance. -/
def approachingCrest : Formula :=
  .existsRegion (.lit "crest") "C"
    (.and (.cmp (.measure "st_region_geometry_distance" [vS, .var "C"]) .le hazardDistance)
          (.cmp (.mul (.measure "kin_velocity" [vS, .lit "x"])
                      (.sub (.measure "st_region_geometry" [.var "C", .lit "x"])
                            (.measure "kin_position" [vS, .lit "x"])))
                .gt
                (.neg (.mul (.measure "kin_velocity" [vS, .lit "y"])
                            (.sub (.measure "st_region_geometry" [.var "C", .lit "y"])
                                  (.measure "kin_position" [vS, .lit "y"]))))))

/-- a4: upon a curve. -/
def onCurve : Formula := .cmp (.measure "st_curvature" [vS]) .gt pCurvatureResolution

/-- Applicability: a3 (condition): (a) When approaching the crest of a grade; a4 (condition): or upon a curve in the highway; a6 (exception, lifts_duty: negated): 3. Subsection 2 does not apply upon a one-way highway. -/
def applicability : Formula :=
  .and (.not onOneWay) (.and sightShort (.or approachingCrest onCurve))

/-- Obligation: a2 (obligation): must not be driven to the left side of the highway at any time:; a5 (standard): where the driver’s view is obstructed within such distance as to create a hazard in the event another vehicle might approach from the opposite direction. -/
def obligation : Formula :=
  .not (.existsRegion (.lit "lane") "L"
    (.and (.atom "rel_occupies" [vS, .var "L"] [])
          (.derived "drv_motion_moves_against_carrier" [vS, .var "L"]
            [pHaltSpeedTolerance, pFollowingHeadingTolerance])))

def rule : Rule :=
  { id := "NRS_484B_213_2a"
    laws := ["NRS-484B-213-2a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "the driver's view is obstructed within such distance as to create a hazard in the event another vehicle might approach from the opposite direction"
          concepts := ["kin.speed", "st.sight_distance"]
          params := ["p.passing_sight_time"]
          convention := "MUTCD no-passing-zone warrant: where the sight distance is shorter than the minimum passing sight distance for the speed, a vehicle in the opposing lane cannot see an opposing vehicle in time; the bound is the subject's speed times the minimum passing sight distance per unit of speed"
          surrogate := false } ]
    residues := []
    narrowings :=
      [ { span := "a5"
          why := "the sight distance at the subject's place is read as the sight distance recorded for some lane the subject's footprint overlaps"
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_213_2a
