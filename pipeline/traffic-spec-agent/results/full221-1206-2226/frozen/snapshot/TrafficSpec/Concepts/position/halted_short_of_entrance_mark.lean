/-
  drv.position.halted_short_of_entrance_mark — Road user u is at rest at the stopping place of its approach through the carrier c into the intersection x, at the observation. Its approach: u's footprint overlaps c and does not overlap x (rel.occupies), and c is a carrier whose entrance end is x (st.lane_enters). Its stopping place: a stop line (st.stop_line) or a crosswalk (st.crosswalk) that the source records as marking the entrance of c (st.entrance_of); or, where the source records that no stop line and no crosswalk marks the entrance of c (the entrance lists of the scene's stop lines and crosswalks observed), the edge of x itself. At the place: the place lies at or ahead of u's reference point along the designated direction of c (prim.region_offset_along of the place, at least zero), u's footprint overlaps neither a crosswalk taken as the place nor x (a stop line may be overlapped), and the ground distance between u's body and the place (st.region_geometry) is at most stop_point_tolerance, the bound within which a halt counts as made at the place. At rest: u's speed is within speed_tolerance, a magnitude standing only for the source's speed resolution (drv.motion.at_rest). It holds where u is at rest at one such place; it fails where u moves faster than speed_tolerance, where u's footprint is off c or on x, where c does not enter x, or where every such place lies behind u, is a crosswalk u's footprint overlaps, or lies farther from u's body than stop_point_tolerance; it is unknown where u's speed, an occupancy, the entry of c, a mark's association with c, the direction of c or a distance is unobserved and could change the answer. Not denoted: how long u has been at rest or when it halted, which device governs c, why u halted, u's heading, or whether u reached the place by moving forward.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    u's footprint overlaps c and does not overlap x (rel.occupies): atoms ['rel.occupies', 'st.travel_region', 'st.intersection'], concepts []
    c is a carrier whose entrance end is x (st.lane_enters): atoms ['st.lane_enters'], concepts []
    a stop line (st.stop_line) or a crosswalk (st.crosswalk) that the source records as marking the entrance of c (st.entrance_of): atoms ['st.stop_line', 'st.crosswalk', 'st.entrance_of'], concepts []
    the place lies at or ahead of u's reference point along the designated direction of c (prim.region_offset_along of the place, at least zero): atoms ['prim.region_offset_along'], concepts []
    the ground distance between u's body and the place (st.region_geometry) is at most stop_point_tolerance: atoms ['st.region_geometry'], concepts []
    u's speed is within speed_tolerance, a magnitude standing only for the source's speed resolution (drv.motion.at_rest): atoms [], concepts ['drv.motion.at_rest']

  How they are written:
  - at rest: the call `drv_motion_at_rest u [speed_tolerance]`, the parameter passed through.
  - approach: `rel_occupies u c`, `¬ rel_occupies u x`, `st_lane_enters c x`, with the kind atoms
    `st_travel_region c` and `st_intersection x` (the element's: c is of a kind st.travel_region
    gathers, x an intersection).
  - stopping place, three alternatives joined by `or`: (a) some stop line l (a quantifier of kind
    `stop_line`) with `st_entrance_of l c`; (b) some crosswalk w (kind `crosswalk`) with
    `st_entrance_of w c` and `¬ rel_occupies u w`; (c) every stop line and every crosswalk of the
    scene has `¬ st_entrance_of _ c` (the source records that none marks c), the place being x.
    A stop line may be overlapped, so (a) reads no occupancy of l.
  - at the place p: `prim_region_offset_along u p c ≥ 0` and
    `st_region_geometry_distance u p ≤ stop_point_tolerance` (the body-to-place ground distance).
  Kleene connectives give the unknowns the contract names: an unobserved association leaves (a)
  and (c) unknown, and so the whole unknown unless some place decidedly holds.
  No choice was left open beyond these spellings.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.position.halted_short_of_entrance_mark

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"
def aC : Arg := .var "c"
def aX : Arg := .var "x"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pSpeedTolerance : Term := .param "speed_tolerance"
def pStopPointTolerance : Term := .param "stop_point_tolerance"

/-- At rest: u's sampled speed within speed_tolerance (the accepted concept, called). -/
def atRest : Formula := .derived "drv_motion_at_rest" [aU] [pSpeedTolerance]

/-- Its approach: u's footprint overlaps c, a travel region, and does not overlap x, an
    intersection; c's entrance end is x. -/
def approach : Formula :=
  .and (.atom "st_travel_region" [aC] [])
    (.and (.atom "st_intersection" [aX] [])
      (.and (.atom "rel_occupies" [aU, aC] [])
        (.and (.not (.atom "rel_occupies" [aU, aX] []))
          (.atom "st_lane_enters" [aC, aX] []))))

/-- The place `p` lies at or ahead of u's reference point along c's designated direction. -/
def ahead (p : Arg) : Formula :=
  .cmp (.quantity "prim_region_offset_along" [aU, p, aC] []) .ge (.lit Q.zero .metre)

/-- The ground distance between u's body and the place `p` is at most stop_point_tolerance. -/
def near (p : Arg) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [aU, p]) .le pStopPointTolerance

/-- A stop line recorded as marking c's entrance, ahead of u and near u's body (it may be overlapped). -/
def atStopLine : Formula :=
  .existsRegion (.lit "stop_line") "l"
    (.and (.atom "st_entrance_of" [.var "l", aC] [])
      (.and (ahead (.var "l")) (near (.var "l"))))

/-- A crosswalk recorded as marking c's entrance, ahead of u, not overlapped by u's footprint, and
    near u's body. -/
def atCrosswalk : Formula :=
  .existsRegion (.lit "crosswalk") "w"
    (.and (.atom "st_entrance_of" [.var "w", aC] [])
      (.and (.not (.atom "rel_occupies" [aU, .var "w"] []))
        (.and (ahead (.var "w")) (near (.var "w")))))

/-- The source records that no stop line and no crosswalk marks c's entrance: the place is the
    edge of x itself, ahead of u and near u's body (x's non-overlap is part of the approach). -/
def atIntersectionEdge : Formula :=
  .and (.forallRegion (.lit "stop_line") "l2" (.not (.atom "st_entrance_of" [.var "l2", aC] [])))
    (.and (.forallRegion (.lit "crosswalk") "w2" (.not (.atom "st_entrance_of" [.var "w2", aC] [])))
      (.and (ahead aX) (near aX)))

def body : Formula :=
  .and atRest (.and approach (.or atStopLine (.or atCrosswalk atIntersectionEdge)))

def concept : Concept :=
  { id := "drv.position.halted_short_of_entrance_mark"
    contract := "Road user u is at rest at the stopping place of its approach through the carrier c into the intersection x, at the observation. Its approach: u's footprint overlaps c and does not overlap x (rel.occupies), and c is a carrier whose entrance end is x (st.lane_enters). Its stopping place: a stop line (st.stop_line) or a crosswalk (st.crosswalk) that the source records as marking the entrance of c (st.entrance_of); or, where the source records that no stop line and no crosswalk marks the entrance of c (the entrance lists of the scene's stop lines and crosswalks observed), the edge of x itself. At the place: the place lies at or ahead of u's reference point along the designated direction of c (prim.region_offset_along of the place, at least zero), u's footprint overlaps neither a crosswalk taken as the place nor x (a stop line may be overlapped), and the ground distance between u's body and the place (st.region_geometry) is at most stop_point_tolerance, the bound within which a halt counts as made at the place. At rest: u's speed is within speed_tolerance, a magnitude standing only for the source's speed resolution (drv.motion.at_rest). It holds where u is at rest at one such place; it fails where u moves faster than speed_tolerance, where u's footprint is off c or on x, where c does not enter x, or where every such place lies behind u, is a crosswalk u's footprint overlaps, or lies farther from u's body than stop_point_tolerance; it is unknown where u's speed, an occupancy, the entry of c, a mark's association with c, the direction of c or a distance is unobserved and could change the answer. Not denoted: how long u has been at rest or when it halted, which device governs c, why u halted, u's heading, or whether u reached the place by moving forward."
    definition := none
    args := [("u", .track), ("c", .region), ("x", .region)]
    params := [⟨"speed_tolerance", .metrePerSecond⟩, ⟨"stop_point_tolerance", .metre⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.position.halted_short_of_entrance_mark
