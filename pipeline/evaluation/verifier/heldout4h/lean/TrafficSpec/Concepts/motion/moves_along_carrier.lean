/-
  drv.motion.moves_along_carrier — Road user u moves along the carrier c at the observation, in either sense: it is moving, its speed (kin.speed) exceeding speed_tolerance, a magnitude that stands only for the source's speed resolution, and its direction of motion lies close to the axis of c's designated direction (st.lane_direction), read normalised: the absolute value of the component of its velocity (kin.velocity) along that direction is at least alignment_tolerance times its speed, alignment_tolerance being the cosine of the largest angle between the motion and the axis still counted as along it. False where u is at rest within speed_tolerance or moves farther off the axis; unknown where its velocity or speed, or c's direction, is unobserved, and where c carries no direction. Not denoted: whether u is on c (its occupancy is the caller's), whether it moves with or against c's direction, its heading (the direction its body points), or how far it has moved.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    its speed (kin.speed): atoms ['kin.speed'], concepts []
    c's designated direction (st.lane_direction): atoms ['st.lane_direction'], concepts []
    the component of its velocity (kin.velocity): atoms ['kin.velocity'], concepts []

  No magnitude below is this file's own: parameters are formals the caller fills.

  Writing:
    "its speed exceeding speed_tolerance" → kin_speed(u) > speed_tolerance (strict, "exceeding").
    "the absolute value of the component of its velocity along that direction is at least
     alignment_tolerance times its speed" → |v_x·d_x + v_y·d_y| ≥ alignment_tolerance · kin_speed(u),
     with v = kin_velocity(u) and d = st_lane_direction(c) read component-wise; the evaluator reads
     the direction normalised (a zero or absent direction is unknown, so "c carries no direction"
     is unknown). The absolute value admits either sense. The ratio is written as a product, so no
     measured divisor appears.
    The two conjuncts are joined by Kleene `and`: false where u is at rest within the tolerance
    (whatever the direction), unknown where a read atom is unobserved and nothing else decides.
  No choice beyond the contract's words: no narrowing.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.moves_along_carrier

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"
def aC : Arg := .var "c"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pSpeedTolerance : Term := .param "speed_tolerance"
def pAlignmentTolerance : Term := .param "alignment_tolerance"

/-- u's speed (kin.speed). -/
def speed : Term := .measure "kin_speed" [aU]

/-- The component of u's velocity (kin.velocity) along c's designated direction
    (st.lane_direction, which the evaluator reads normalised): vx·dx + vy·dy. -/
def alongComponent : Term :=
  .add (.mul (.measure "kin_velocity" [aU, .lit "x"]) (.measure "st_lane_direction" [aC, .lit "x"]))
       (.mul (.measure "kin_velocity" [aU, .lit "y"]) (.measure "st_lane_direction" [aC, .lit "y"]))

/-- Moving: its speed exceeding speed_tolerance. -/
def moving : Formula := .cmp speed .gt pSpeedTolerance

/-- Along the axis, in either sense: |component along the direction| ≥ alignment_tolerance · speed. -/
def alongAxis : Formula := .cmp (.abs alongComponent) .ge (.mul pAlignmentTolerance speed)

def body : Formula := .and moving alongAxis

def concept : Concept :=
  { id := "drv.motion.moves_along_carrier"
    contract := "Road user u moves along the carrier c at the observation, in either sense: it is moving, its speed (kin.speed) exceeding speed_tolerance, a magnitude that stands only for the source's speed resolution, and its direction of motion lies close to the axis of c's designated direction (st.lane_direction), read normalised: the absolute value of the component of its velocity (kin.velocity) along that direction is at least alignment_tolerance times its speed, alignment_tolerance being the cosine of the largest angle between the motion and the axis still counted as along it. False where u is at rest within speed_tolerance or moves farther off the axis; unknown where its velocity or speed, or c's direction, is unobserved, and where c carries no direction. Not denoted: whether u is on c (its occupancy is the caller's), whether it moves with or against c's direction, its heading (the direction its body points), or how far it has moved."
    definition := none
    args := [("u", .track), ("c", .region)]
    params := [⟨"speed_tolerance", .metrePerSecond⟩, ⟨"alignment_tolerance", .ratio⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.moves_along_carrier
