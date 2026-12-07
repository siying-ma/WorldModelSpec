/-
  NRS_484B_213_2b — NRS-484B-213-2b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (subject): 2. A vehicle
    b2 (obligation): must not be driven to the left side of the highway at any time:
    b3 (condition): (b) When approaching within 100 feet or traversing any intersection or railroad grade crossing.
    b4 (exception): 3. Subsection 2 does not apply upon a one-way highway.

  Elements (span → atoms, derived):
    b1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b2: atoms ['rel.occupies', 'st.lane'], derived ['drv.motion.moves_against_carrier']
    b3: atoms ['st.intersection', 'st.railway_crossing', 'rel.occupies', 'st.region_geometry', 'kin.velocity', 'kin.position'], derived []
    b4: atoms ['rel.occupies', 'st.one_way_roadway'], derived []

  Literals the text states (each written through its Units constructor):
    b3: 100 ft — 100 feet

  How each span is written:
    b1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` as the class of `s`.
    b2: no lane L (quantifier of kind `lane`) that `s` occupies (`rel_occupies`) and against whose
        designated direction `s` moves (`drv_motion_moves_against_carrier s L` with
        p.halt_speed_tolerance, p.following_heading_tolerance). Violated where there is one.
    b3: some region X of kind `intersection`, or of kind `railway_crossing` with crossing kind
        `railroad` (`st_railway_crossing_kind X railroad`), that `s` occupies, or whose ground
        distance from `s`'s body (`st_region_geometry_distance`) is at most 100 ft and towards
        whose reference point (`st_region_geometry` x/y) from `s`'s position (`kin_position`)
        `s`'s velocity (`kin_velocity`) has a positive scalar product.
    b4 (lifts_duty): negated in the applicability: `s` occupies no region of kind
        `one_way_roadway`. It speaks of the road user's place, not of the selected intersection or
        crossing, so it stays in the applicability alone.

  No choice beyond the record's own narrowings was made.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_213_2b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- b3: the text's 100 feet. -/
def approachDistance : Term := .lit (Units.feet 100) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- b3: `s` traverses region `x` (its footprint overlaps it). -/
def traverses (x : String) : Formula := .atom "rel_occupies" [vS, .var x] []

/-- b3: `s` approaches region `x` within 100 feet: its body within 100 ft of `x`, and its velocity
    with a positive product with the vector from its position to `x`'s reference point. -/
def approaches (x : String) : Formula :=
  let toX (c : String) : Term :=
    .sub (.measure "st_region_geometry" [.var x, .lit c]) (.measure "kin_position" [vS, .lit c])
  -- the scalar product vx·dx + vy·dy > 0, written as vx·dx > -(vy·dy) so both sides carry one unit
  let along (c : String) : Term := .mul (.measure "kin_velocity" [vS, .lit c]) (toX c)
  .and (.cmp (.measure "st_region_geometry_distance" [vS, .var x]) .le approachDistance)
       (.cmp (along "x") .gt (.neg (along "y")))

/-- b3: approaching within 100 feet or traversing `x`. -/
def approachesOrTraverses (x : String) : Formula := .or (traverses x) (approaches x)

/-- b3: some intersection, or railroad grade crossing, approached or traversed. -/
def nearCrossing : Formula :=
  .or (.existsRegion (.lit "intersection") "x" (approachesOrTraverses "x"))
      (.existsRegion (.lit "railway_crossing") "x"
        (.and (.atom "st_railway_crossing_kind" [.var "x", .lit "railroad"] [])
              (approachesOrTraverses "x")))

/-- b4: `s` is upon a one-way roadway. -/
def onOneWay : Formula :=
  .existsRegion (.lit "one_way_roadway") "w" (.atom "rel_occupies" [vS, .var "w"] [])

/-- Applicability: b3 (condition): (b) When approaching within 100 feet or traversing any intersection or railroad grade crossing.; b4 (exception, lifts_duty: negated): 3. Subsection 2 does not apply upon a one-way highway. -/
def applicability : Formula := .and (.not onOneWay) nearCrossing

/-- Obligation: b2 (obligation): must not be driven to the left side of the highway at any time: -/
def obligation : Formula :=
  .not (.existsRegion (.lit "lane") "l"
    (.and (.atom "rel_occupies" [vS, .var "l"] [])
          (.derived "drv_motion_moves_against_carrier" [vS, .var "l"]
            [pHaltSpeedTolerance, pFollowingHeadingTolerance])))

def rule : Rule :=
  { id := "NRS_484B_213_2b"
    laws := ["NRS-484B-213-2b"]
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

end TrafficSpec.Rules.NRS_484B_213_2b
