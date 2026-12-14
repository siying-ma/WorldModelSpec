/-
  drv.position.enters_region — The road user enters the region at the observation: its footprint overlaps the region (rel.occupies) here and did not overlap it at the previous observation, read as a rise of that occupancy. It is an event: true at the observation of entry only, false at the later observations at which the road user stays in the region and at every observation at which it is outside the region, and unknown where the occupancy at the observation or at the one before it is unobserved. Not denoted: being in the region after the entry, crossing a line or a mark, the carrier or way the road user came from, or the direction of its motion.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    its footprint overlaps the region (rel.occupies) here and did not overlap it at the previous observation: atoms ['rel.occupies'], concepts []

  Written as `rises (rel_occupies s r)`: the occupancy here and not at the previous observation.
  No choice was left open: the contract itself names the rise of the occupancy.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.position.enters_region

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aS : Arg := .var "s"
def aR : Arg := .var "r"

/-- The occupancy of the region by the road user: `rel.occupies s r`. -/
def occupies : Formula := .atom "rel_occupies" [aS, aR] []

/-- The entry: the occupancy here and not at the previous observation, its rise. Unknown where the
    occupancy here or at the observation before is unobserved (`rises` propagates the unknowns). -/
def body : Formula := .rises occupies

def concept : Concept :=
  { id := "drv.position.enters_region"
    contract := "The road user enters the region at the observation: its footprint overlaps the region (rel.occupies) here and did not overlap it at the previous observation, read as a rise of that occupancy. It is an event: true at the observation of entry only, false at the later observations at which the road user stays in the region and at every observation at which it is outside the region, and unknown where the occupancy at the observation or at the one before it is unobserved. Not denoted: being in the region after the entry, crossing a line or a mark, the carrier or way the road user came from, or the direction of its motion."
    definition := none
    args := [("s", .track), ("r", .region)]
    params := []
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.position.enters_region
