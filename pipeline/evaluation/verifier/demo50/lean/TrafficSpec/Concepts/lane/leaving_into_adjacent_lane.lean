/-
  drv.lane.leaving_into_adjacent_lane — Road user x begins to move from lane l into lane m, a neighbouring lane of l of the same direction, at an observation. It holds where m is the left or the right neighbour of l (st.lane_adjacency), x's footprint overlaps m here and did not overlap m at the observation before (rel.occupies on m became true here), x's footprint overlapped l at the observation before (rel.occupies), whether or not it still overlaps l here, x's footprint overlaps no intersection of the scene here (rel.occupies, st.intersection), and x travels along l: the cosine of the angle between x's heading (kin.heading) here and l's designated direction (st.lane_direction), both read normalised, exceeds the formal along_cosine. It holds only at the observation at which the overlap with m begins, not at later observations while x straddles the two lanes or occupies m; it is false at the first observation of the trace, which has no observation before it. False where m is no neighbour of l, where x does not overlap m here or already overlapped it at the observation before, where x did not overlap l at the observation before, where x overlaps an intersection here, or where the cosine is at most along_cosine; unknown where an adjacency, an occupancy, the heading or the direction that could decide it is not observed. Not denoted: a move into a lane ahead or behind on the same line (st.lane_connectivity) or across a junction; a move onto a shoulder, a bicycle lane or a lane of the opposite direction; a move into m by a road user whose footprint did not overlap l at the observation before (one coming from a shoulder or from another lane); a road user turning across or crossing the lanes, or passing through an intersection; the drift within l before x's footprint reaches m; a turn signal.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    m is the left or the right neighbour of l (st.lane_adjacency): atoms ['st.lane_adjacency', 'st.lane'], concepts []
    x's footprint overlaps m here and did not overlap m at the observation before (rel.occupies on m became true here): atoms ['rel.occupies'], concepts []
    x's footprint overlapped l at the observation before (rel.occupies), whether or not it still overlaps l here: atoms ['rel.occupies', 'st.lane'], concepts []
    x's footprint overlaps no intersection of the scene here (rel.occupies, st.intersection): atoms ['rel.occupies', 'st.intersection'], concepts []
    the cosine of the angle between x's heading (kin.heading) here and l's designated direction (st.lane_direction), both read normalised, exceeds the formal along_cosine: atoms ['kin.heading', 'st.lane_direction'], concepts []

  No magnitude below is this file's own: parameters are formals the caller fills.

  The writing:
    adjacent := st_lane(l) ∧ st_lane(m) ∧ (st_lane_adjacency(l, left, m) ∨ st_lane_adjacency(l, right, m))
    entersM  := rises(rel_occupies(x, m))
    fromL    := (rel_occupies(x, l) ∧ ¬rises(rel_occupies(x, l))) ∨ rises(¬rel_occupies(x, l))
    outside  := ¬ ∃ intersection i. rel_occupies(x, i)
    along    := d·|d| > c·|c|·(h·h)·(e·e),  d = h·e, h = kin_heading(x), e = st_lane_direction(l),
                c = along_cosine
    body     := adjacent ∧ entersM ∧ fromL ∧ outside ∧ along
  fromL reads the occupancy of l at the observation before through `rises`: where x overlaps l
  here, "not newly begun" means it overlapped l before; where it does not, "ceased here" means it
  did. At the first observation entersM is false, so the body is false there. The quantifier over
  intersections ranges over every intersection of the scene, as the contract states; i is
  anchored by its overlap with x. No narrowing: every choice above is the record's.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.lane.leaving_into_adjacent_lane

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aX : Arg := .var "x"
def aL : Arg := .var "l"
def aM : Arg := .var "m"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pAlongCosine : Term := .param "along_cosine"

/-- x's footprint overlaps region `r` (rel.occupies). -/
def occ (r : Arg) : Formula := .atom "rel_occupies" [aX, r] []

/-- "m is the left or the right neighbour of l (st.lane_adjacency)": both regions lanes (st.lane),
    m recorded or inferred as l's left or right neighbour of the same direction. -/
def adjacent : Formula :=
  .and (.atom "st_lane" [aL] [])
    (.and (.atom "st_lane" [aM] [])
      (.or (.atom "st_lane_adjacency" [aL, .lit "left", aM] [])
           (.atom "st_lane_adjacency" [aL, .lit "right", aM] [])))

/-- "x's footprint overlaps m here and did not overlap m at the observation before (rel.occupies on
    m became true here)": false at the first observation of the trace. -/
def entersM : Formula := .rises (occ aM)

/-- "x's footprint overlapped l at the observation before (rel.occupies), whether or not it still
    overlaps l here": overlapping l here without having newly begun to, or having ceased to
    overlap l here. -/
def fromL : Formula :=
  .or (.and (occ aL) (.not (.rises (occ aL))))
      (.rises (.not (occ aL)))

/-- "x's footprint overlaps no intersection of the scene here (rel.occupies, st.intersection)". -/
def outsideIntersection : Formula :=
  .not (.existsRegion (.lit "intersection") "i" (.atom "rel_occupies" [aX, .var "i"] []))

/-- x's heading component `k` here (kin.heading, read normalised). -/
def hd (k : String) : Term := .measure "kin_heading" [aX, .lit k]
/-- l's designated direction component `k` (st.lane_direction, read normalised). -/
def dir (k : String) : Term := .measure "st_lane_direction" [aL, .lit k]

/-- d = h·e. -/
def dotHE : Term := .add (.mul (hd "x") (dir "x")) (.mul (hd "y") (dir "y"))
/-- h·h. -/
def normH : Term := .add (.mul (hd "x") (hd "x")) (.mul (hd "y") (hd "y"))
/-- e·e. -/
def normE : Term := .add (.mul (dir "x") (dir "x")) (.mul (dir "y") (dir "y"))

/-- "the cosine of the angle between x's heading (kin.heading) here and l's designated direction
    (st.lane_direction), both read normalised, exceeds the formal along_cosine":
    d·|d| > c·|c|·(h·h)·(e·e), equivalent to cos > c (t ↦ t·|t| strictly increasing). -/
def alongL : Formula :=
  .cmp (.mul dotHE (.abs dotHE)) .gt
       (.mul (.mul (.mul pAlongCosine (.abs pAlongCosine)) normH) normE)

/-- "It holds where" every element holds here. -/
def body : Formula :=
  .and adjacent (.and entersM (.and fromL (.and outsideIntersection alongL)))

def concept : Concept :=
  { id := "drv.lane.leaving_into_adjacent_lane"
    contract := "Road user x begins to move from lane l into lane m, a neighbouring lane of l of the same direction, at an observation. It holds where m is the left or the right neighbour of l (st.lane_adjacency), x's footprint overlaps m here and did not overlap m at the observation before (rel.occupies on m became true here), x's footprint overlapped l at the observation before (rel.occupies), whether or not it still overlaps l here, x's footprint overlaps no intersection of the scene here (rel.occupies, st.intersection), and x travels along l: the cosine of the angle between x's heading (kin.heading) here and l's designated direction (st.lane_direction), both read normalised, exceeds the formal along_cosine. It holds only at the observation at which the overlap with m begins, not at later observations while x straddles the two lanes or occupies m; it is false at the first observation of the trace, which has no observation before it. False where m is no neighbour of l, where x does not overlap m here or already overlapped it at the observation before, where x did not overlap l at the observation before, where x overlaps an intersection here, or where the cosine is at most along_cosine; unknown where an adjacency, an occupancy, the heading or the direction that could decide it is not observed. Not denoted: a move into a lane ahead or behind on the same line (st.lane_connectivity) or across a junction; a move onto a shoulder, a bicycle lane or a lane of the opposite direction; a move into m by a road user whose footprint did not overlap l at the observation before (one coming from a shoulder or from another lane); a road user turning across or crossing the lanes, or passing through an intersection; the drift within l before x's footprint reaches m; a turn signal."
    definition := none
    args := [("x", .track), ("l", .region), ("m", .region)]
    params := [⟨"along_cosine", .ratio⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.lane.leaving_into_adjacent_lane
