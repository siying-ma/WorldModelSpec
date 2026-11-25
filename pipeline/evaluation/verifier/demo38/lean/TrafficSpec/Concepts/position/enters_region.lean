/-
  drv.position.enters_region — The road user enters the region: its footprint comes to overlap the region at the observation, having not overlapped it at the observation before (rel.occupies at both observations). An event at the observation at which it becomes true; it holds there only, not while the road user stays in the region. Unknown where the road user has no observation before (its recording begins at that observation) or where its occupancy of the region is unobserved at either observation. Not denoted: the whole body being inside the region, the carrier or direction it came from, its speed, or leaving the region.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    its footprint comes to overlap the region at the observation, having not overlapped it at the observation before: atoms ['rel.occupies'], concepts []

  Written: `rises (rel_occupies u r)` — rel.occupies at the observation (true) and at the one
  before (false); `rises` is Core's edge against the previous observation, which is exactly
  "comes to overlap ..., having not overlapped it at the observation before". No choice was left
  open: no narrowings.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.position.enters_region

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"
def aR : Arg := .var "r"

/-- The footprint overlaps the region (`rel.occupies u r`). -/
def occupies : Formula := .atom "rel_occupies" [aU, aR] []

/-- Entry: the overlap here and not at the observation before (`rises`). `rises` reads the previous
    observation, so it is unknown at the first observation of the recording (no observation before)
    and wherever `rel.occupies` is unknown at either observation; it holds at the entry only, not
    while the road user stays in the region. -/
def body : Formula := .rises occupies

def concept : Concept :=
  { id := "drv.position.enters_region"
    contract := "The road user enters the region: its footprint comes to overlap the region at the observation, having not overlapped it at the observation before (rel.occupies at both observations). An event at the observation at which it becomes true; it holds there only, not while the road user stays in the region. Unknown where the road user has no observation before (its recording begins at that observation) or where its occupancy of the region is unobserved at either observation. Not denoted: the whole body being inside the region, the carrier or direction it came from, its speed, or leaving the region."
    definition := none
    args := [("u", .track), ("r", .region)]
    params := []
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.position.enters_region
