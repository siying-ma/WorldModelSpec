/-
  drv.position.halted_at_region — Road user x is at rest at region m at an observation: x is at rest (drv.motion.halted with the formal speed_tolerance) and the ground distance between x's body outline and m (st.region_geometry; zero where they overlap) is at most the formal reach, the distance within which a region counts as the place where x stands. It is false where x is moving or the distance exceeds reach, and unknown where the speed or the distance (an outline or a boundary not recorded) that could decide it is not observed. A state at one observation; it gives no side, so x may stand short of m, on it or just past it within reach. It does not establish that m marks the entrance x approaches through or that m governs x, which the caller states. Not denoted: a halt held for a duration, a halt that must lie short of a region x must not enter (the caller states the side), a slowing, or the kind of m.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    x is at rest (drv.motion.halted with the formal speed_tolerance): atoms [], concepts ['drv.motion.halted']
    the ground distance between x's body outline and m (st.region_geometry; zero where they overlap) is at most the formal reach: atoms ['st.region_geometry'], concepts []

  No magnitude below is this file's own: parameters are formals the caller fills.

  The writing:
    body := drv_motion_halted(x; speed_tolerance) ∧ st_region_geometry_distance(x, m) ≤ reach
  The distance is st.region_geometry's accessor `st_region_geometry_distance`: zero where x's
  footprint overlaps m's boundary, otherwise the nearest approach between the two outlines; it
  gives no side, as the contract says. No choice was left open: no narrowing.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.position.halted_at_region

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aX : Arg := .var "x"
def aM : Arg := .var "m"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pSpeedTolerance : Term := .param "speed_tolerance"
def pReach : Term := .param "reach"

/-- x is at rest (accepted concept drv.motion.halted, with the formal speed_tolerance). -/
def halted : Formula := .derived "drv_motion_halted" [aX] [pSpeedTolerance]

/-- The ground distance between x's body outline and m (st.region_geometry's distance accessor;
    zero where they overlap, unknown where an outline or the boundary is not recorded). -/
def distance : Term := .measure "st_region_geometry_distance" [aX, aM]

/-- The distance is at most the formal reach. -/
def withinReach : Formula := .cmp distance .le pReach

/-- At rest, and within reach of m (Kleene conjunction: false where either is false, unknown where
    neither is false and one is unknown). -/
def body : Formula := .and halted withinReach

def concept : Concept :=
  { id := "drv.position.halted_at_region"
    contract := "Road user x is at rest at region m at an observation: x is at rest (drv.motion.halted with the formal speed_tolerance) and the ground distance between x's body outline and m (st.region_geometry; zero where they overlap) is at most the formal reach, the distance within which a region counts as the place where x stands. It is false where x is moving or the distance exceeds reach, and unknown where the speed or the distance (an outline or a boundary not recorded) that could decide it is not observed. A state at one observation; it gives no side, so x may stand short of m, on it or just past it within reach. It does not establish that m marks the entrance x approaches through or that m governs x, which the caller states. Not denoted: a halt held for a duration, a halt that must lie short of a region x must not enter (the caller states the side), a slowing, or the kind of m."
    definition := none
    args := [("x", .track), ("m", .region)]
    params := [⟨"speed_tolerance", .metrePerSecond⟩, ⟨"reach", .metre⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.position.halted_at_region
