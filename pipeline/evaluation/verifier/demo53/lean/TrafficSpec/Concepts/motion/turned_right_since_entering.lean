/-
  drv.motion.turned_right_since_entering — Road user x has turned to the right since it entered region r: the signed heading change of x (degrees, left positive, integrated from its yaw rate kin.yaw_rate), counted from the latest observation at which x's footprint began to overlap r (rel.occupies: overlapping there and not at the observation before), is below the negative of the formal min_turn_angle; max_step is the longest interval between consecutive observations integrated as one sample. False where that heading change is at least the negative of min_turn_angle (x went straight, turned to the left, or has not yet turned so far to the right); unknown where x has not entered r in the trace, where an unknown occupancy could hide the entry, where an interval since the observation before the entry exceeds max_step, or where a yaw rate since then is missing. A heading change beyond a right angle still holds. It reads x's own heading, so a road that bends to the right within r counts as a turn to the right. It does not require that x still overlaps r. Not denoted: a turn to the left, a lane change outside r, or x's leaving r.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the signed heading change of x (degrees, left positive, integrated from its yaw rate kin.yaw_rate): atoms ['kin.yaw_rate', 'kin.time'], concepts []
    counted from the latest observation at which x's footprint began to overlap r (rel.occupies: overlapping there and not at the observation before): atoms ['rel.occupies'], concepts []

  No magnitude below is this file's own: parameters are formals the caller fills.

  The writing:
    entry   := rises(rel_occupies(x, r))        ("x's footprint began to overlap r: overlapping
               there and not at the observation before")
    turn    := headingSince x max_step entry     (signed heading change, left positive, integrated
               from kin_yaw_rate over the observation times kin_time, counted from zero at the
               latest observation at which `entry` rose; max_step is the step bound)
    body    := turn < −min_turn_angle
  The onset is the rise of the overlap, not the overlap itself: with the bare overlap as the
  onset, an x that already overlaps r at the trace's first observation would be counted from that
  observation, while the contract makes that case unknown ("unknown where x has not entered r in
  the trace"). `rises` is false at the first observation, so such an x never shows an entry and
  the heading change is undefined (unknown). Since `entry` is false at the observation before any
  observation where it is true, every definite rise of `entry` is exactly a definite rise of the
  overlap; an unknown occupancy makes `entry` unknown, so it could hide the entry, as the
  contract says. headingSince is unaffected by `entry` turning false, so x need not still overlap
  r. Equality (−min_turn_angle exactly) reads false, as the contract states ("at least the
  negative of min_turn_angle"). No narrowing: every choice above is the contract's words.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.turned_right_since_entering

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aX : Arg := .var "x"
def aR : Arg := .var "r"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pMinTurnAngle : Term := .param "min_turn_angle"
def pMaxStep : Term := .param "max_step"

/-- "the latest observation at which x's footprint began to overlap r (rel.occupies: overlapping
    there and not at the observation before)". -/
def entry : Formula := .rises (.atom "rel_occupies" [aX, aR] [])

/-- "the signed heading change of x (degrees, left positive, integrated from its yaw rate
    kin.yaw_rate), counted from" the entry; max_step bounds each integrated interval. -/
def turn : Term := .headingSince "x" pMaxStep entry

/-- "is below the negative of the formal min_turn_angle". -/
def body : Formula := .cmp turn .lt (.neg pMinTurnAngle)

def concept : Concept :=
  { id := "drv.motion.turned_right_since_entering"
    contract := "Road user x has turned to the right since it entered region r: the signed heading change of x (degrees, left positive, integrated from its yaw rate kin.yaw_rate), counted from the latest observation at which x's footprint began to overlap r (rel.occupies: overlapping there and not at the observation before), is below the negative of the formal min_turn_angle; max_step is the longest interval between consecutive observations integrated as one sample. False where that heading change is at least the negative of min_turn_angle (x went straight, turned to the left, or has not yet turned so far to the right); unknown where x has not entered r in the trace, where an unknown occupancy could hide the entry, where an interval since the observation before the entry exceeds max_step, or where a yaw rate since then is missing. A heading change beyond a right angle still holds. It reads x's own heading, so a road that bends to the right within r counts as a turn to the right. It does not require that x still overlaps r. Not denoted: a turn to the left, a lane change outside r, or x's leaving r."
    definition := none
    args := [("x", .track), ("r", .region)]
    params := [⟨"min_turn_angle", .degree⟩, ⟨"max_step", .second⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.turned_right_since_entering
