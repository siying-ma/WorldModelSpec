/-
  drv.lane.enters_adjacent_lane — The road user's footprint comes to overlap the lane `to`, the neighbouring lane of the same direction on side `side` of the lane `from` (st.lane_adjacency): at the observation it occupies `to` (rel.occupies), and at the observation before it occupied `from` and not `to`. An event at the observation at which it becomes true; it holds there only. Not denoted: a lane change completed (the road user may still straddle both lanes), a move into a lane of the opposite direction, or any signal.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the neighbouring lane of the same direction on side `side` of the lane `from` (st.lane_adjacency): atoms ['st.lane_adjacency'], concepts []
    it occupies `to` (rel.occupies): atoms ['rel.occupies'], concepts []

  No magnitude below is this file's own: parameters are formals the caller fills.

  How the words are written:
    - "`to`, the neighbouring lane of the same direction on side `side` of the lane `from`":
      `st_lane_adjacency [from, side, to]` (lane `to` is `from`'s neighbour on side `side`),
      read at the judged observation.
    - "at the observation it occupies `to`": `rel_occupies [u, to]` at the judged observation.
    - "at the observation before it occupied `from` and not `to`": the language has no
      previous-observation operator, but `rises χ` is χ here and ¬χ at the observation before.
      With χ := occupies(u, to) ∨ ¬occupies(u, from), ¬χ at the observation before is exactly
      occupies(u, from) ∧ ¬occupies(u, to) there; χ here is implied by occupies(u, to) here.
      So the conjunction occupies(u, to) ∧ rises χ is exactly the contract's two conditions,
      and holds at the observation of the event only (an event).
    - Nothing is said of leaving `from` (the road user may still straddle both lanes), of
      signals, or of lanes of the opposite direction (st_lane_adjacency names same-direction
      neighbours only).
  No choice beyond the contract's words was made: no narrowing.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.lane.enters_adjacent_lane

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"
def aFrom : Arg := .var "from"
def aTo : Arg := .var "to"
def aSide : Arg := .var "side"

/-- `to` is `from`'s neighbouring lane of the same direction on side `side`. -/
def adjacent : Formula := .atom "st_lane_adjacency" [aFrom, aSide, aTo] []
def occTo : Formula := .atom "rel_occupies" [aU, aTo] []
def occFrom : Formula := .atom "rel_occupies" [aU, aFrom] []

/-- Occupies `to` here; at the observation before, occupied `from` and not `to`. -/
def body : Formula :=
  .and adjacent (.and occTo (.rises (.or occTo (.not occFrom))))

def concept : Concept :=
  { id := "drv.lane.enters_adjacent_lane"
    contract := "The road user's footprint comes to overlap the lane `to`, the neighbouring lane of the same direction on side `side` of the lane `from` (st.lane_adjacency): at the observation it occupies `to` (rel.occupies), and at the observation before it occupied `from` and not `to`. An event at the observation at which it becomes true; it holds there only. Not denoted: a lane change completed (the road user may still straddle both lanes), a move into a lane of the opposite direction, or any signal."
    definition := none
    args := [("u", .track), ("from", .region), ("to", .region), ("side", .literal ["left", "right"])]
    params := []
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.lane.enters_adjacent_lane
