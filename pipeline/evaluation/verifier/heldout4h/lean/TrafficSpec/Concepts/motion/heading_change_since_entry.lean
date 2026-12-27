/-
  drv.motion.heading_change_since_entry — The signed heading change (deg, left positive) of road user u since its footprint last entered region r: the change integrated from u's yaw rate (kin.yaw_rate) from the latest observation at which u entered r (drv.position.enters_region: its footprint overlaps r there and did not at the observation before), counted from zero at that observation, with step the longest interval between consecutive observations integrated as one sample. Leaving r, a halt or a reversal of motion does not end it; only the next entry of u into r starts it again. Undefined where u has entered r at no observation so far in the recording; unknown where an unknown occupancy could hide the latest entry, where an interval between consecutive observations since the entry is longer than step, or where a yaw rate since the entry is missing. Not denoted: whether u is in r now, the path it took, which way it left r, or whether the change makes a turn, which the caller decides by comparing the value with its own bounds.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    integrated from u's yaw rate: atoms ['kin.yaw_rate'], concepts []
    the latest observation at which u entered r: atoms [], concepts ['drv.position.enters_region']

  Written as `Term.headingSince "u" step (drv_position_enters_region u r)`: Core's heading change
  since ψ last rose, integrated from u's yaw rate, with ψ the claimed entry concept, called with the
  formals, and `step` the formal parameter as the integration's sampling bound. The yaw rate is read
  by `headingSince` itself (Core's integral over `kin.yaw_rate`). Since the entry is an event (true
  at the observation of entry only), its latest rise is the latest entry; its turning false
  afterwards does not end the change. No choice was left open by the contract.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.heading_change_since_entry

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"
def aR : Arg := .var "r"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pStep : Term := .param "step"

/-- The entry of u into r: `drv.position.enters_region u r`, the accepted concept the record claims
    (its footprint overlaps r here and did not at the observation before). -/
def entersR : Formula := .derived "drv_position_enters_region" [aU, aR] []

/-- The heading change of u, integrated from its yaw rate (`kin.yaw_rate`, read by
    `Term.headingSince`), since the latest entry of u into r, with `step` the longest interval
    integrated as one sample. Zero at the entry; leaving r, a halt or a reversal does not end it
    (`headingSince` is unaffected by ψ turning false); only the next entry restarts it. Undefined
    before any entry, unknown where an unknown occupancy could hide the latest entry, where an
    interval since the entry exceeds `step`, or where a yaw rate since it is missing. -/
def body : Term := .headingSince "u" pStep entersR

def concept : Concept :=
  { id := "drv.motion.heading_change_since_entry"
    contract := "The signed heading change (deg, left positive) of road user u since its footprint last entered region r: the change integrated from u's yaw rate (kin.yaw_rate) from the latest observation at which u entered r (drv.position.enters_region: its footprint overlaps r there and did not at the observation before), counted from zero at that observation, with step the longest interval between consecutive observations integrated as one sample. Leaving r, a halt or a reversal of motion does not end it; only the next entry of u into r starts it again. Undefined where u has entered r at no observation so far in the recording; unknown where an unknown occupancy could hide the latest entry, where an interval between consecutive observations since the entry is longer than step, or where a yaw rate since the entry is missing. Not denoted: whether u is in r now, the path it took, which way it left r, or whether the change makes a turn, which the caller decides by comparing the value with its own bounds."
    definition := none
    args := [("u", .track), ("r", .region)]
    params := [⟨"step", .second⟩]
    body := .quantity body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.heading_change_since_entry
