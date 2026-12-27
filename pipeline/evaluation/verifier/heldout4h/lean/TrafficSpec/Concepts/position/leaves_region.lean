/-
  drv.position.leaves_region — The road user leaves the region at the observation: its footprint does not overlap the region (rel.occupies) here and overlapped it at the previous observation, read as a rise of the absence of that occupancy. It is an event: true at the observation of leaving only, false at the later observations at which the road user stays outside the region and at every observation at which its footprint overlaps the region, and unknown where the occupancy at the observation or at the one before it is unobserved. Not denoted: entering the region, crossing a line or a mark, the region or way the road user goes to, or the direction of its motion.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    its footprint does not overlap the region (rel.occupies) here and overlapped it at the previous observation: atoms ['rel.occupies'], concepts []

  Written as `rises (not (rel_occupies s r))`: the contract's own reading, "a rise of the absence of
  that occupancy". No choice was left open; no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.position.leaves_region

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aS : Arg := .var "s"
def aR : Arg := .var "r"

/-- Leaving: the absence of the occupancy `rel_occupies s r` rises — absent here, present at the
    previous observation. `rises` is false where the absence held before too (staying outside) and
    false where the occupancy holds here; unknown where either occupancy is unobserved. -/
def body : Formula := .rises (.not (.atom "rel_occupies" [aS, aR] []))

def concept : Concept :=
  { id := "drv.position.leaves_region"
    contract := "The road user leaves the region at the observation: its footprint does not overlap the region (rel.occupies) here and overlapped it at the previous observation, read as a rise of the absence of that occupancy. It is an event: true at the observation of leaving only, false at the later observations at which the road user stays outside the region and at every observation at which its footprint overlaps the region, and unknown where the occupancy at the observation or at the one before it is unobserved. Not denoted: entering the region, crossing a line or a mark, the region or way the road user goes to, or the direction of its motion."
    definition := none
    args := [("s", .track), ("r", .region)]
    params := []
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.position.leaves_region
