/-
  drv.motion.moves_across_carrier — Road user u moves across the carrier c at the observation, at right angles to its axis: it is moving, its speed (kin.speed) exceeding speed_tolerance, a magnitude that stands only for the source's speed resolution, and the absolute value of the component of its velocity (kin.velocity) along c's designated direction (st.lane_direction, read normalised) is at most perpendicular_tolerance times its speed, perpendicular_tolerance being the cosine of the angle between the motion and the axis at or below which the motion counts as at right angles to it. False where u is at rest within speed_tolerance or its motion lies farther from the perpendicular; unknown where its velocity or speed, or c's direction, is unobserved, and where c carries no direction. Not denoted: whether u is on c (its occupancy is the caller's), toward which side it moves, its heading (the direction its body points), or whether it reaches the far side.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    its speed (kin.speed): atoms ['kin.speed'], concepts []
    the component of its velocity (kin.velocity): atoms ['kin.velocity'], concepts []
    c's designated direction (st.lane_direction, read normalised): atoms ['st.lane_direction'], concepts []

  No magnitude below is this file's own: parameters are formals the caller fills.

  Writing: "moving, its speed exceeding speed_tolerance" is `kin_speed u > speed_tolerance`; "the
  component of its velocity along c's designated direction" is the dot product of
  `kin_velocity u` (x, y) with `st_lane_direction c` (x, y), the accessor already reading the
  direction normalised; "at most perpendicular_tolerance times its speed" is
  `|dot| ≤ perpendicular_tolerance · kin_speed u` (a product, never a ratio by a measurement).
  Unknown propagates from any of the three atoms, and from a carrier with no direction (the
  accessor reads `none`). No narrowing: the contract states every comparison and its sense.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.moves_across_carrier

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"
def aC : Arg := .var "c"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pSpeedTolerance : Term := .param "speed_tolerance"
def pPerpendicularTolerance : Term := .param "perpendicular_tolerance"

/-- u's speed (kin.speed). -/
def speed : Term := .measure "kin_speed" [aU]

/-- The component of u's velocity (kin.velocity) along c's designated direction
    (st.lane_direction, read normalised by the accessor): vx·dx + vy·dy. -/
def alongAxis : Term :=
  .add (.mul (.measure "kin_velocity" [aU, .lit "x"]) (.measure "st_lane_direction" [aC, .lit "x"]))
       (.mul (.measure "kin_velocity" [aU, .lit "y"]) (.measure "st_lane_direction" [aC, .lit "y"]))

/-- Moving (speed above speed_tolerance), and |component along the axis| ≤ perpendicular_tolerance × speed. -/
def body : Formula :=
  .and (.cmp speed .gt pSpeedTolerance)
       (.cmp (.abs alongAxis) .le (.mul pPerpendicularTolerance speed))

def concept : Concept :=
  { id := "drv.motion.moves_across_carrier"
    contract := "Road user u moves across the carrier c at the observation, at right angles to its axis: it is moving, its speed (kin.speed) exceeding speed_tolerance, a magnitude that stands only for the source's speed resolution, and the absolute value of the component of its velocity (kin.velocity) along c's designated direction (st.lane_direction, read normalised) is at most perpendicular_tolerance times its speed, perpendicular_tolerance being the cosine of the angle between the motion and the axis at or below which the motion counts as at right angles to it. False where u is at rest within speed_tolerance or its motion lies farther from the perpendicular; unknown where its velocity or speed, or c's direction, is unobserved, and where c carries no direction. Not denoted: whether u is on c (its occupancy is the caller's), toward which side it moves, its heading (the direction its body points), or whether it reaches the far side."
    definition := none
    args := [("u", .track), ("c", .region)]
    params := [⟨"speed_tolerance", .metrePerSecond⟩, ⟨"perpendicular_tolerance", .ratio⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.moves_across_carrier
