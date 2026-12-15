/-
  NRS_484B_213_1 — NRS-484B-213-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (subject): 1. A vehicle
    d2 (obligation): must not be driven to the left side of the center
    d3 (condition): of a two-lane, two-directional highway
    d4 (condition): and overtaking and passing another vehicle proceeding in the same direction,
    d5 (standard): unless such left side is clearly visible and is free of oncoming traffic for a sufficient distance ahead to permit such overtaking and passing to be completely made without interfering with the safe operation of any vehicle approaching from the opposite direction or any vehicle overtaken.

  Elements (span → atoms, derived):
    d1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    d2: atoms ['rel.occupies', 'st.lane'], derived ['drv.motion.moves_against_carrier']
    d3: atoms ['st.lane', 'st.lane_adjacency', 'st.lane_direction', 'st.on_way', 'st.highway', 'st.one_way_roadway', 'rel.occupies'], derived []
    d4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.interaction.passes_alongside']

  Literals the text states (each written through its Units constructor):
    d3: 2 count — two

  How each is written:
    d1: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    d2 + d3 (`leftSide l`): some lane `l` (region quantifier of kind `lane`, st.lane) whose
        footprint `s` overlaps (rel_occupies) and against whose designated direction `s` moves
        (drv_motion_moves_against_carrier, speed tolerance p.halt_speed_tolerance, alignment
        tolerance p.following_heading_tolerance); `l` lies on a highway `h` (kind `highway`,
        st_on_way) on which a lane `lo` also lies whose normalised direction (st_lane_direction,
        x and y components) has a negative dot product with `l`'s; the per-direction lane counts
        (st_lane_adjacency "count") of `l` and `lo` sum to the literal two (count). And `s`
        occupies no region of kind `one_way_roadway`.
    d4: some road user `v`, a member of DEF-NRS-484A-320::vehicle, that `s` passes alongside
        (drv_interaction_passes_alongside, heading tolerance p.following_heading_tolerance,
        speed tolerance p.halt_speed_tolerance).
    d5 (obligation): (i) the sight distance (st_sight_distance) of every lane whose footprint `s`
        overlaps, and the visibility (env_visibility), each at least kin_speed(s) times
        p.passing_sight_time; (ii) every road user `w` other than `s` that is oncoming to `s`
        (rel_oncoming, p.oncoming_heading_tolerance) or a member of DEF-NRS-484A-320::vehicle does
        not approach `s` within p.passing_completion_time (prim_closest_approach_within) to a
        closest-approach centre distance (prim_closest_approach_distance, same horizon) below
        p.conflict_clearance.

  Choice the record left open (declared in `narrowings`):
    d5: "the sight distance at s's place" is read as the sight distance of every lane region
        `s`'s footprint overlaps at the judged observation (all must meet the bound).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_213_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"
def pPassingCompletionTime : Term := .param "p.passing_completion_time"
def pPassingSightTime : Term := .param "p.passing_sight_time"

def zeroMetres : Term := .lit Q.zero .metre
def zeroRatio : Term := .lit Q.zero .ratio

/-- d3: the literal "two" (count). -/
def twoLanes : Term := .lit (Units.ratio 2 1) .count

def vehicleAggregate : Arg := .lit "DEF-NRS-484A-320::vehicle"

/-- Membership of DEF-NRS-484A-320::vehicle. -/
def isVehicle (x : Arg) : Formula := .atom "ru_aggregate" [x, vehicleAggregate] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := isVehicle vS

/-- The dot product of the normalised designated directions of two lanes. -/
def directionDot (a b : String) : Term :=
  .add (.mul (.measure "st_lane_direction" [.var a, .lit "x"]) (.measure "st_lane_direction" [.var b, .lit "x"]))
       (.mul (.measure "st_lane_direction" [.var a, .lit "y"]) (.measure "st_lane_direction" [.var b, .lit "y"]))

/-- The count of lanes in a lane's direction. -/
def laneCount (a : String) : Term := .measure "st_lane_adjacency" [.var a, .lit "count"]

/-- d2 + d3: lane `l` is the left side of the center of a two-lane, two-directional highway that
    `s` is driven on: `s` occupies `l` and moves against its direction; `l` lies on a highway on
    which an opposed lane lies, the two directions' lane counts summing to two. -/
def leftSide (l : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var l] [])
    (.and (.derived "drv_motion_moves_against_carrier" [vS, .var l] [pHaltSpeedTolerance, pFollowingHeadingTolerance])
      (.existsRegion (.lit "highway") "h"
        (.and (.atom "st_on_way" [.var l, .var "h"] [])
          (.existsRegion (.lit "lane") "lo"
            (.and (.atom "st_on_way" [.var "lo", .var "h"] [])
              (.and (.cmp (directionDot l "lo") .lt zeroRatio)
                    (.cmp (.add (laneCount l) (laneCount "lo")) .eq twoLanes)))))))

/-- d3: `s` occupies no one-way roadway. -/
def notOneWay : Formula :=
  .not (.existsRegion (.lit "one_way_roadway") "r" (.atom "rel_occupies" [vS, .var "r"] []))

/-- d4: `s` passes alongside a vehicle proceeding in the same direction. -/
def overtaking : Formula :=
  .existsUser "v"
    (.and (isVehicle (.var "v"))
          (.derived "drv_interaction_passes_alongside" [vS, .var "v"] [pFollowingHeadingTolerance, pHaltSpeedTolerance]))

/-- Applicability: d3 (condition): of a two-lane, two-directional highway; d4 (condition): and overtaking and passing another vehicle proceeding in the same direction, -/
def applicability : Formula :=
  .and (.existsRegion (.lit "lane") "l" (leftSide "l"))
    (.and notOneWay overtaking)

/-- The distance that must be clearly visible: the subject's speed times the passing sight time. -/
def sightReach : Term := .mul (.measure "kin_speed" [vS]) pPassingSightTime

/-- d5 (i): clearly visible far enough ahead. -/
def clearlyVisible : Formula :=
  .and (.forallRegion (.lit "lane") "l"
          (.implies (.atom "rel_occupies" [vS, .var "l"] [])
                    (.cmp (.measure "st_sight_distance" [.var "l"]) .ge sightReach)))
       (.cmp (.measure "env_visibility" []) .ge sightReach)

/-- d5 (ii): no oncoming road user and no vehicle comes within the conflict clearance of `s`
    within the passing completion time. -/
def noInterference : Formula :=
  .forallUser "w"
    (.implies
      (.and (.not (.same vS (.var "w")))
            (.or (.atom "rel_oncoming" [vS, .var "w"] [pOncomingHeadingTolerance]) (isVehicle (.var "w"))))
      (.not (.and (.derived "prim_closest_approach_within" [vS, .var "w"] [pPassingCompletionTime])
                  (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "w"] [pPassingCompletionTime])
                        .lt pConflictClearance))))

/-- Obligation: d2 (obligation): must not be driven to the left side of the center; d5 (standard): unless such left side is clearly visible and is free of oncoming traffic for a sufficient distance ahead to permit such overtaking and passing to be completely made without interfering with the safe operation of any vehicle approaching from the opposite direction or any vehicle overtaken. -/
def obligation : Formula := .and clearlyVisible noInterference

def rule : Rule :=
  { id := "NRS_484B_213_1"
    laws := ["NRS-484B-213-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "clearly visible and free of oncoming traffic for a sufficient distance ahead to permit the overtaking and passing to be completely made without interfering with the safe operation of any vehicle approaching from the opposite direction or any vehicle overtaken"
          concepts := ["env.visibility", "kin.speed", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.oncoming", "st.sight_distance"]
          params := ["p.passing_sight_time", "p.passing_completion_time", "p.conflict_clearance", "p.oncoming_heading_tolerance"]
          convention := "MUTCD minimum passing sight distance per unit of speed for the distance that must be clearly visible; AASHTO time in the opposing lane as the horizon within which no oncoming road user and no vehicle may come within the conflict clearance under constant velocities"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "d5"
          why := "the sight distance at the subject's place is read as the sight distance of every lane the subject's footprint overlaps at the judged observation; each must reach the subject's speed times the passing sight time"
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_213_1
