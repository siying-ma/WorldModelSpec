/-
  drv.motion.moves_against_carrier — Road user u moves along the carrier c against c's designated direction at the observation: it is moving, its speed (kin.speed) exceeding speed_tolerance, a magnitude that stands only for the source's speed resolution, and the component of its velocity (kin.velocity) along c's designated direction (st.lane_direction, read normalised) is negative with an absolute value of at least alignment_tolerance times its speed, alignment_tolerance being the cosine of the largest angle between the motion and the reversed direction still counted as against it. False where u is at rest within speed_tolerance, moves with the direction, or moves farther off the reversed direction; unknown where its velocity or speed, or c's direction, is unobserved, and where c carries no direction. Not denoted: whether u is on c (its occupancy is the caller's), whether any road user travels on c, its heading (the direction its body points), or which side of a roadway c lies on.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    its speed (kin.speed): atoms ['kin.speed'], concepts []
      → `kin_speed u`, compared strictly above `speed_tolerance` ("exceeding"), and the factor of
        the alignment bound.
    the component of its velocity (kin.velocity): atoms ['kin.velocity'], concepts []
      → `kin_velocity u "x"`, `kin_velocity u "y"`, the world-frame components (m/s).
    c's designated direction (st.lane_direction, read normalised): atoms ['st.lane_direction'], concepts []
      → `st_lane_direction c "x"`, `st_lane_direction c "y"`, which Core reads normalised; the
        component along it is the dot product vx·dx + vy·dy (m/s).

  The component is required negative (`< 0`) and its absolute value at least
  alignment_tolerance × speed, the two clauses of the contract written as they are stated. Every
  atom read is unknown where its field is unobserved, so the conjunction is unknown where the
  velocity, the speed or c's direction is unobserved or c carries none (unless another conjunct
  already decides false). Occupancy of c is not read (the caller's).

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.moves_against_carrier

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"
def aC : Arg := .var "c"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pSpeedTolerance : Term := .param "speed_tolerance"
def pAlignmentTolerance : Term := .param "alignment_tolerance"

/-- u's speed (m/s). -/
def speed : Term := .measure "kin_speed" [aU]

/-- The component of u's velocity along c's designated direction, read normalised (m/s). -/
def along : Term :=
  .add (.mul (.measure "kin_velocity" [aU, .lit "x"]) (.measure "st_lane_direction" [aC, .lit "x"]))
       (.mul (.measure "kin_velocity" [aU, .lit "y"]) (.measure "st_lane_direction" [aC, .lit "y"]))

def zeroSpeed : Term := .lit Q.zero .metrePerSecond

/-- Moving (speed above the resolution), the component along c's direction negative, and its
    absolute value at least alignment_tolerance times the speed. -/
def body : Formula :=
  .and (.cmp speed .gt pSpeedTolerance)
    (.and (.cmp along .lt zeroSpeed)
      (.cmp (.abs along) .ge (.mul pAlignmentTolerance speed)))

def concept : Concept :=
  { id := "drv.motion.moves_against_carrier"
    contract := "Road user u moves along the carrier c against c's designated direction at the observation: it is moving, its speed (kin.speed) exceeding speed_tolerance, a magnitude that stands only for the source's speed resolution, and the component of its velocity (kin.velocity) along c's designated direction (st.lane_direction, read normalised) is negative with an absolute value of at least alignment_tolerance times its speed, alignment_tolerance being the cosine of the largest angle between the motion and the reversed direction still counted as against it. False where u is at rest within speed_tolerance, moves with the direction, or moves farther off the reversed direction; unknown where its velocity or speed, or c's direction, is unobserved, and where c carries no direction. Not denoted: whether u is on c (its occupancy is the caller's), whether any road user travels on c, its heading (the direction its body points), or which side of a roadway c lies on."
    definition := none
    args := [("u", .track), ("c", .region)]
    params := [⟨"speed_tolerance", .metrePerSecond⟩, ⟨"alignment_tolerance", .ratio⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []
    supersedes := none }

end TrafficSpec.Concepts.motion.moves_against_carrier
