/-
  drv.lane.lane_departure_onset — The observation at which road user u begins to move from lane from into lane to, where to is the left or right neighbouring lane of the same direction of from (st.lane_adjacency): u's footprint overlaps to at this observation and did not at the observation before (rel.occupies of to became true here), while it overlaps from at this observation. It holds at that observation only. Not denoted: the completion of the movement; its side, which a caller reads from st.lane_adjacency; a lane that from leads into (st.lane_connectivity) — a lane ahead on the same line is no neighbour; a turn signal; whether the movement is safe; a movement that leaves from and enters to between two consecutive observations, which this concept does not recognize at the trace's sampling.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    to is the left or right neighbouring lane of the same direction of from (st.lane_adjacency): atoms ['st.lane_adjacency', 'st.lane'], concepts []
    u's footprint overlaps to at this observation and did not at the observation before (rel.occupies of to became true here), while it overlaps from at this observation: atoms ['rel.occupies'], concepts []

  How each element is written:
    - "to is the left or right neighbouring lane of the same direction of from": both formals are
      lanes (`st_lane` on each), and `st_lane_adjacency from left to` or `st_lane_adjacency from
      right to` (the side is not denoted; the caller reads it from `st.lane_adjacency`). A lane that
      `from` leads into is not read: adjacency, not connectivity.
    - "u's footprint overlaps to at this observation and did not at the observation before":
      `rises (rel_occupies u to)` — true here, false at the observation before; at the first
      observation of a trace it is not decided.
    - "while it overlaps from at this observation": `rel_occupies u from`, at the same observation.
  Choices the contract left open: none. The words fix every conjunct and the instant it is read at.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.lane.lane_departure_onset

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"
def aFrom : Arg := .var "from"
def aTo : Arg := .var "to"

/-- `from` and `to` are lanes (`st.lane`), and `to` is `from`'s left or right neighbour of the
    same direction (`st.lane_adjacency`, read from `from`). -/
def neighbours : Formula :=
  .and (.atom "st_lane" [aFrom] [])
    (.and (.atom "st_lane" [aTo] [])
      (.or (.atom "st_lane_adjacency" [aFrom, .lit "left", aTo] [])
           (.atom "st_lane_adjacency" [aFrom, .lit "right", aTo] [])))

/-- u's footprint overlaps `to` here and did not at the observation before (`rises`), while it
    overlaps `from` here (`rel.occupies`). -/
def onset : Formula :=
  .and (.rises (.atom "rel_occupies" [aU, aTo] []))
       (.atom "rel_occupies" [aU, aFrom] [])

def body : Formula := .and neighbours onset

def concept : Concept :=
  { id := "drv.lane.lane_departure_onset"
    contract := "The observation at which road user u begins to move from lane from into lane to, where to is the left or right neighbouring lane of the same direction of from (st.lane_adjacency): u's footprint overlaps to at this observation and did not at the observation before (rel.occupies of to became true here), while it overlaps from at this observation. It holds at that observation only. Not denoted: the completion of the movement; its side, which a caller reads from st.lane_adjacency; a lane that from leads into (st.lane_connectivity) — a lane ahead on the same line is no neighbour; a turn signal; whether the movement is safe; a movement that leaves from and enters to between two consecutive observations, which this concept does not recognize at the trace's sampling."
    definition := none
    args := [("u", .track), ("from", .region), ("to", .region)]
    params := []
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.lane.lane_departure_onset
