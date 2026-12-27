/-
  drv.lane.enters_neighbour_lane — Road user u moves from the lane origin into the lane target, the neighbouring lane of the same direction on the given side (left or right) of origin, at the observation: a lane change, read as the event at which u's body first reaches the neighbouring lane. It holds where u's footprint overlaps target here and did not overlap it at the previous observation (drv.position.enters_region), u's footprint overlaps origin here (rel.occupies), target is the side neighbour of origin (st.lane_adjacency), u's footprint overlaps no intersection of the scene (rel.occupies, st.intersection), and u travels along origin: its heading (kin.heading, read normalised) and origin's designated direction (st.lane_direction, read normalised) have a dot product of at least alignment_tolerance, the cosine of the largest angle between the heading and the lane's direction still counted as travelling along the lane. It is an event: true at the observation at which u's body reaches target only, false at the later observations at which u stays on target, and false where any of these conditions fails decidedly; unknown where one of them is unobserved and could change the answer. Not denoted: the onset of u's lateral motion before its body reaches target, whether u completes the move or returns to origin, a move into a lane of the opposite direction, onto a shoulder or a bicycle lane, or between lanes across a junction, the gaps to other road users, or the signal u shows.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    u's footprint overlaps target here and did not overlap it at the previous observation: atoms [], concepts ['drv.position.enters_region']
    u's footprint overlaps origin here: atoms ['rel.occupies', 'st.lane'], concepts []
    target is the side neighbour of origin: atoms ['st.lane_adjacency'], concepts []
    u's footprint overlaps no intersection of the scene: atoms ['rel.occupies', 'st.intersection'], concepts []
    its heading (kin.heading, read normalised) and origin's designated direction (st.lane_direction, read normalised) have a dot product of at least alignment_tolerance: atoms ['kin.heading', 'st.lane_direction'], concepts []

  How each is written:
    - entry into target → `.derived "drv_position_enters_region" [u, target] []`, the accepted
      event (a rise of u's occupancy of target), never a copy of its body.
    - u on origin → `rel_occupies u origin`; st.lane, "the lane origin … the lane target", is the
      kind atom `st_lane` read of origin and of target (no quantifier: both are formals).
    - side neighbour → `st_lane_adjacency origin side target`: target is origin's neighbour on
      `side` (the literal formal fills the side position).
    - no intersection → `forallRegion "intersection" i (¬ rel_occupies u i)`, over every
      intersection of the scene as the contract states; i is anchored through rel_occupies to u.
    - travelling along origin → kin_heading u · st_lane_direction origin (x·x + y·y, both read
      normalised by Core) `≥ alignment_tolerance`.
  The conjunction is three-valued: false where any conjunct is decidedly false, unknown where an
  unobserved conjunct could change it, as the contract says. No choice beyond the contract's words.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.lane.enters_neighbour_lane

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"
def aOrigin : Arg := .var "origin"
def aTarget : Arg := .var "target"
def aSide : Arg := .var "side"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pAlignmentTolerance : Term := .param "alignment_tolerance"

/-- u's body reaches target here: the accepted entry event, with u and target as its formals. -/
def entersTarget : Formula := .derived "drv_position_enters_region" [aU, aTarget] []

/-- u's footprint overlaps origin here. -/
def onOrigin : Formula := .atom "rel_occupies" [aU, aOrigin] []

/-- origin and target are lanes ("the lane origin", "the lane target"). -/
def lanes : Formula := .and (.atom "st_lane" [aOrigin] []) (.atom "st_lane" [aTarget] [])

/-- target is origin's neighbour of the same direction on the side the caller names. -/
def sideNeighbour : Formula := .atom "st_lane_adjacency" [aOrigin, aSide, aTarget] []

/-- u's footprint overlaps no intersection of the scene. -/
def offIntersections : Formula :=
  .forallRegion (.lit "intersection") "i" (.not (.atom "rel_occupies" [aU, .var "i"] []))

/-- The dot product of u's heading and origin's designated direction, both read normalised. -/
def alignment : Term :=
  .add (.mul (.measure "kin_heading" [aU, .lit "x"]) (.measure "st_lane_direction" [aOrigin, .lit "x"]))
       (.mul (.measure "kin_heading" [aU, .lit "y"]) (.measure "st_lane_direction" [aOrigin, .lit "y"]))

/-- u travels along origin: the dot product at least alignment_tolerance. -/
def alongOrigin : Formula := .cmp alignment .ge pAlignmentTolerance

def body : Formula :=
  .and entersTarget
    (.and onOrigin
      (.and lanes
        (.and sideNeighbour
          (.and offIntersections alongOrigin))))

def concept : Concept :=
  { id := "drv.lane.enters_neighbour_lane"
    contract := "Road user u moves from the lane origin into the lane target, the neighbouring lane of the same direction on the given side (left or right) of origin, at the observation: a lane change, read as the event at which u's body first reaches the neighbouring lane. It holds where u's footprint overlaps target here and did not overlap it at the previous observation (drv.position.enters_region), u's footprint overlaps origin here (rel.occupies), target is the side neighbour of origin (st.lane_adjacency), u's footprint overlaps no intersection of the scene (rel.occupies, st.intersection), and u travels along origin: its heading (kin.heading, read normalised) and origin's designated direction (st.lane_direction, read normalised) have a dot product of at least alignment_tolerance, the cosine of the largest angle between the heading and the lane's direction still counted as travelling along the lane. It is an event: true at the observation at which u's body reaches target only, false at the later observations at which u stays on target, and false where any of these conditions fails decidedly; unknown where one of them is unobserved and could change the answer. Not denoted: the onset of u's lateral motion before its body reaches target, whether u completes the move or returns to origin, a move into a lane of the opposite direction, onto a shoulder or a bicycle lane, or between lanes across a junction, the gaps to other road users, or the signal u shows."
    definition := none
    args := [("u", .track), ("origin", .region), ("target", .region), ("side", .literal ["left", "right"])]
    params := [⟨"alignment_tolerance", .ratio⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.lane.enters_neighbour_lane
