/-
  NRS_484B_213_2c — NRS-484B-213-2c

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (subject): 2. A vehicle
    c2 (obligation): must not be driven to the left side of the highway at any time:
    c3 (standard): (c) When the view is obstructed
    c4 (condition): upon approaching within 100 feet of any bridge, viaduct or tunnel.
    c5 (exception): 3. Subsection 2 does not apply upon a one-way highway.

  Elements (span → atoms, derived):
    c1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c2: atoms ['rel.occupies', 'st.lane'], derived ['drv.motion.moves_against_carrier']
    c4: atoms ['st.elevated_structure', 'st.region_geometry', 'kin.velocity', 'kin.position'], derived []
    c5: atoms ['rel.occupies', 'st.one_way_roadway'], derived []

  Literals the text states (each written through its Units constructor):
    c4: 100 ft — 100 feet

  How each span is written:
    c1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` is the class of `s`.
    c2: the obligation is that no lane `l2` exists (quantifier over kind `lane`) that `s` occupies
        (`rel_occupies s l2`) and along which `s` moves against the designated direction
        (`drv_motion_moves_against_carrier s l2` with p.halt_speed_tolerance and
        p.following_heading_tolerance, in the concept's parameter order).
    c3: the view is obstructed where some lane `l` that `s` occupies has a sight distance
        (`st_sight_distance l`) below `kin_speed s` times p.passing_sight_time.
        Choice (narrowing, reading): "the sight distance at s's place" is read on the lanes s's
        footprint overlaps, since `st.sight_distance` is recorded on a region and the record names
        no region kind for it; any such lane with a short sight distance suffices.
    c4: some elevated structure `e` (quantifier over kind `elevated_structure`) lies at a ground
        distance from s's body (`st_region_geometry_distance s e`) of at most `Units.feet 100`, and
        the dot product of s's velocity with the vector from s's position to e's reference point
        (`st_region_geometry e x/y` minus `kin_position s x/y`) is positive, written as its x term
        greater than the negated y term (so both sides carry the product's unit, m²/s).
    c5 (lifts_duty): negated in the applicability: s's footprint overlaps no one-way roadway
        (quantifier over kind `one_way_roadway`, `rel_occupies s w`).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_213_2c

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPassingSightTime : Term := .param "p.passing_sight_time"

def zeroMetres : Term := .lit Q.zero .metre

/-- c4's literal: one hundred feet. -/
def hundredFeet : Term := .lit (Units.feet 100) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- c5: s's footprint overlaps a one-way roadway. -/
def onOneWay : Formula :=
  .existsRegion (.lit "one_way_roadway") "w" (.atom "rel_occupies" [vS, .var "w"] [])

/-- c3: the view is obstructed: a lane s occupies has a sight distance below s's speed times the
    passing sight time. -/
def viewObstructed : Formula :=
  .existsRegion (.lit "lane") "l"
    (.and (.atom "rel_occupies" [vS, .var "l"] [])
          (.cmp (.measure "st_sight_distance" [.var "l"]) .lt
                (.mul (.measure "kin_speed" [vS]) pPassingSightTime)))

/-- The component `k` of s's velocity times the component `k` of the vector from s's position to
    e's reference point. -/
def towardComp (k : String) : Term :=
  .mul (.measure "kin_velocity" [vS, .lit k])
       (.sub (.measure "st_region_geometry" [.var "e", .lit k]) (.measure "kin_position" [vS, .lit k]))

/-- c4: some bridge, viaduct or tunnel within 100 feet of s's body that s approaches. -/
def approachingStructure : Formula :=
  .existsRegion (.lit "elevated_structure") "e"
    (.and (.cmp (.measure "st_region_geometry_distance" [vS, .var "e"]) .le hundredFeet)
          (.cmp (towardComp "x") .gt (.neg (towardComp "y"))))

/-- Applicability: c4 (condition): upon approaching within 100 feet of any bridge, viaduct or tunnel.; c5 (exception, lifts_duty: negated): 3. Subsection 2 does not apply upon a one-way highway.; c3 (standard): the view is obstructed. -/
def applicability : Formula :=
  .and (.not onOneWay) (.and viewObstructed approachingStructure)

/-- Obligation: c2 (obligation): must not be driven to the left side of the highway at any time: no lane s occupies and moves against. -/
def obligation : Formula :=
  .not (.existsRegion (.lit "lane") "l2"
    (.and (.atom "rel_occupies" [vS, .var "l2"] [])
          (.derived "drv_motion_moves_against_carrier" [vS, .var "l2"]
            [pHaltSpeedTolerance, pFollowingHeadingTolerance])))

def rule : Rule :=
  { id := "NRS_484B_213_2c"
    laws := ["NRS-484B-213-2c"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "the view is obstructed"
          concepts := ["kin.speed", "st.sight_distance"]
          params := ["p.passing_sight_time"]
          convention := "MUTCD no-passing-zone warrant: the view is obstructed where the sight distance at the subject's place is shorter than the minimum passing sight distance for its speed, its speed times the minimum passing sight distance per unit of speed"
          surrogate := false } ]
    residues := []
    narrowings :=
      [ { span := "c3"
          why := "the sight distance at the subject's place is read as the sight distance recorded on a lane the subject's footprint overlaps (st.sight_distance is a region's; the record names no region kind), any such lane with a short sight distance sufficing"
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_213_2c
