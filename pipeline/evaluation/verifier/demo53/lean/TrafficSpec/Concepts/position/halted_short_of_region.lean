/-
  drv.position.halted_short_of_region — Road user x is at rest short of region m, within reach of it, along carrier c at an observation: x is at rest (drv.motion.halted with the formal speed_tolerance); x's footprint does not overlap m (rel.occupies); m lies ahead of x along c's designated direction, the signed distance from x's reference point to m measured along that direction (prim.region_offset_along) being positive; and the ground distance between x's body outline and m (st.region_geometry) is at most the formal reach. It is false where x is moving, where its footprint overlaps m, where that signed distance is zero or negative (x at or past m along c), or where the ground distance exceeds reach; unknown where a speed, an occupancy, the signed distance (undefined, or c carrying no direction) or the ground distance that could decide it is not observed. A state at one observation. It does not establish that x occupies c or that m marks c's entrance, which the caller states. Not denoted: a halt within m or past it, a halt held for a duration, or the side of m read along x's heading (the side is read along c's direction only).

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    x is at rest (drv.motion.halted with the formal speed_tolerance): atoms [], concepts ['drv.motion.halted']
    x's footprint does not overlap m (rel.occupies): atoms ['rel.occupies'], concepts []
    m lies ahead of x along c's designated direction, the signed distance from x's reference point to m measured along that direction (prim.region_offset_along) being positive: atoms ['prim.region_offset_along'], concepts []
    the ground distance between x's body outline and m (st.region_geometry) is at most the formal reach: atoms ['st.region_geometry'], concepts []

  No magnitude below is this file's own: parameters are formals the caller fills.

  The writing:
    body := halted(x, speed_tolerance)
            ∧ ¬ occupies(x, m)
            ∧ region_offset_along(x, m, c) > 0
            ∧ region_geometry_distance(x, m) ≤ reach
  The primitive takes the road user, the region, then the carrier. "Positive" is strict (> 0), so
  a zero offset (reference point in or on m) is false, as the contract states. An undefined offset
  or a carrier without direction leaves the comparison unknown. Kleene conjunction: false where
  any conjunct is false, unknown where none is false and one is unknown. No choice was left open:
  no narrowing.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.position.halted_short_of_region

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aX : Arg := .var "x"
def aC : Arg := .var "c"
def aM : Arg := .var "m"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pSpeedTolerance : Term := .param "speed_tolerance"
def pReach : Term := .param "reach"

/-- x is at rest (accepted concept, with the formal speed_tolerance). -/
def halted : Formula := .derived "drv_motion_halted" [aX] [pSpeedTolerance]

/-- x's footprint does not overlap m. -/
def offRegion : Formula := .not (.atom "rel_occupies" [aX, aM] [])

/-- The signed distance from x's reference point to m along c's designated direction
    (prim.region_offset_along: x, the region, then the carrier). -/
def offsetAlong : Term := .quantity "prim_region_offset_along" [aX, aM, aC] []

/-- m lies ahead of x along c's direction: that signed distance is positive. -/
def ahead : Formula := .cmp offsetAlong .gt (.lit Q.zero .metre)

/-- The ground distance between x's body outline and m is at most reach. -/
def withinReach : Formula := .cmp (.measure "st_region_geometry_distance" [aX, aM]) .le pReach

/-- All four, Kleene conjunction, at one observation. -/
def body : Formula := .and halted (.and offRegion (.and ahead withinReach))

def concept : Concept :=
  { id := "drv.position.halted_short_of_region"
    contract := "Road user x is at rest short of region m, within reach of it, along carrier c at an observation: x is at rest (drv.motion.halted with the formal speed_tolerance); x's footprint does not overlap m (rel.occupies); m lies ahead of x along c's designated direction, the signed distance from x's reference point to m measured along that direction (prim.region_offset_along) being positive; and the ground distance between x's body outline and m (st.region_geometry) is at most the formal reach. It is false where x is moving, where its footprint overlaps m, where that signed distance is zero or negative (x at or past m along c), or where the ground distance exceeds reach; unknown where a speed, an occupancy, the signed distance (undefined, or c carrying no direction) or the ground distance that could decide it is not observed. A state at one observation. It does not establish that x occupies c or that m marks c's entrance, which the caller states. Not denoted: a halt within m or past it, a halt held for a duration, or the side of m read along x's heading (the side is read along c's direction only)."
    definition := none
    args := [("x", .track), ("c", .region), ("m", .region)]
    params := [⟨"speed_tolerance", .metrePerSecond⟩, ⟨"reach", .metre⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.position.halted_short_of_region
