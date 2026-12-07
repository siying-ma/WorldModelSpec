/-
  drv.motion.heading_change_since_entry_into_kind — The signed heading change (deg, left positive) of road user u since its footprint last came onto the regions of the kind given: integrated from u's yaw rate (kin.yaw_rate) from the latest observation at which u's footprint overlaps some region of that kind (rel.occupies) and overlapped none at the observation before, counted from zero at that observation, with step the longest interval between consecutive observations integrated as one sample. Moving from one region of the kind into an adjoining one while still overlapping one is no new entry, so a stay over several such regions is measured from its start. Leaving the regions of the kind, a halt or a reversal of motion does not end it; only the next entry onto regions of the kind, after overlapping none, starts it again. Where u overlaps such a region from its first observation, it is counted from that observation. Undefined where u has overlapped a region of the kind at no observation so far in the recording; unknown where an unknown occupancy could hide the latest entry, where an interval between consecutive observations since the entry is longer than step, or where a yaw rate since the entry is missing. Not denoted: which region of the kind u entered or occupies now, whether u is on one now, the path it took, or whether the change makes a turn, which the caller decides by comparing the value with its own bounds.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    integrated from u's yaw rate (kin.yaw_rate): atoms ['kin.yaw_rate'], concepts []
    u's footprint overlaps some region of that kind (rel.occupies): atoms ['rel.occupies', 'st.centre_turn_lane', 'st.turn_lane', 'st.intersection'], concepts []

  Written as `headingSince "u" step ψ` with ψ = `existsRegion kind r (rel_occupies u r)`:
  - ψ is overlap with the union of the regions of the kind, so a passage from one region of the
    kind into an adjoining one while overlapping one is no rise of ψ and no new entry; the literal
    formal `kind` is the quantifier's kind, which reads st.centre_turn_lane, st.turn_lane or
    st.intersection by the value the caller gives.
  - `headingSince` is the contract's integral as stated: from the latest definite rise of ψ (or the
    first observation where ψ holds from it), zero there, unaffected by ψ turning false or by a
    halt; undefined where ψ never held; unknown where an unknown ψ could hide the start, where an
    interval since the start exceeds `step`, or where a yaw rate since the start is missing.
  - `step` is the formal parameter, passed directly as the step bound.
  No choice was left open by the contract: no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.heading_change_since_entry_into_kind

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"
def aKind : Arg := .var "kind"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pStep : Term := .param "step"

/-- u's footprint overlaps some region of the kind given: the union of the regions of that kind,
    so moving from one such region into an adjoining one while overlapping one stays true. -/
def onKind : Formula :=
  .existsRegion aKind "r" (.atom "rel_occupies" [aU, .var "r"] [])

/-- The heading change of u, integrated from its yaw rate with `step` as the sampling bound,
    since `onKind` last rose (or since the first observation where it holds from it). -/
def body : Term := .headingSince "u" pStep onKind

def concept : Concept :=
  { id := "drv.motion.heading_change_since_entry_into_kind"
    contract := "The signed heading change (deg, left positive) of road user u since its footprint last came onto the regions of the kind given: integrated from u's yaw rate (kin.yaw_rate) from the latest observation at which u's footprint overlaps some region of that kind (rel.occupies) and overlapped none at the observation before, counted from zero at that observation, with step the longest interval between consecutive observations integrated as one sample. Moving from one region of the kind into an adjoining one while still overlapping one is no new entry, so a stay over several such regions is measured from its start. Leaving the regions of the kind, a halt or a reversal of motion does not end it; only the next entry onto regions of the kind, after overlapping none, starts it again. Where u overlaps such a region from its first observation, it is counted from that observation. Undefined where u has overlapped a region of the kind at no observation so far in the recording; unknown where an unknown occupancy could hide the latest entry, where an interval between consecutive observations since the entry is longer than step, or where a yaw rate since the entry is missing. Not denoted: which region of the kind u entered or occupies now, whether u is on one now, the path it took, or whether the change makes a turn, which the caller decides by comparing the value with its own bounds."
    definition := none
    args := [("u", .track), ("kind", .literal ["centre_turn_lane", "turn_lane", "intersection"])]
    params := [⟨"step", .second⟩]
    body := .quantity body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.heading_change_since_entry_into_kind
