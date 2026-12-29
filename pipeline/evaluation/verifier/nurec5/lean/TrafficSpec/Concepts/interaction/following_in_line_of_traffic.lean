/-
  drv.interaction.following_in_line_of_traffic — Road user x travels behind road user y in y's line of traffic at an observation, however many lane regions the map cuts that line into. It holds where x travels behind y along one line of lanes (drv.interaction.following_along_lane_line with the formal direction_tolerance), or where all of the following hold: their headings are aligned, the cosine of the angle between them above the formal direction_tolerance (rel.same_direction); y lies ahead of x in x's frame (rel.bearing, longitudinal component positive); and x's footprint overlaps a lane l and y's footprint a lane m (rel.occupies, st.lane) such that l and m lie on one public way (st.on_way, st.highway), the cosine of the angle between their designated directions (st.lane_direction, both read normalised) is above direction_tolerance, and l and m have the same ordinal in the carriageway for that direction (st.lane_adjacency ordinal), l and m being the same lane or different lane regions of one line. It is false where x does not travel behind y along one line of lanes and, besides, the headings are not aligned, or y does not lie ahead of x in x's frame, or no lane x's footprint overlaps and lane y's footprint overlaps lie on one way with aligned directions and the same ordinal; unknown where a relation, a direction or an ordinal that could decide it is not observed. A state at one observation; it does not require y to be the nearest road user ahead of x, and it says nothing of the gap between them, which the caller bounds. Not denoted: a road user in a lane of another ordinal of x's way that no lane x's footprint overlaps leads into, directly or through one lane between them; a road user on another way; an oncoming road user or one in a lane of the opposite direction; an overtaking.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    x travels behind y along one line of lanes (drv.interaction.following_along_lane_line with the formal direction_tolerance): atoms [], concepts ['drv.interaction.following_along_lane_line']
    their headings are aligned, the cosine of the angle between them above the formal direction_tolerance (rel.same_direction): atoms ['rel.same_direction'], concepts []
    y lies ahead of x in x's frame (rel.bearing, longitudinal component positive): atoms ['rel.bearing'], concepts []
    x's footprint overlaps a lane l and y's footprint a lane m (rel.occupies, st.lane): atoms ['rel.occupies', 'st.lane'], concepts []
    l and m lie on one public way (st.on_way, st.highway): atoms ['st.on_way', 'st.highway'], concepts []
    the cosine of the angle between their designated directions (st.lane_direction, both read normalised) is above direction_tolerance: atoms ['st.lane_direction'], concepts []
    l and m have the same ordinal in the carriageway for that direction (st.lane_adjacency ordinal): atoms ['st.lane_adjacency'], concepts []

  No magnitude below is this file's own: parameters are formals the caller fills.

  The writing:
    followLine     := drv_interaction_following_along_lane_line(x, y; direction_tolerance)
    aligned        := rel_same_direction(x, y; direction_tolerance)
    yAhead         := rel_bearing(x, y, ahead)          -- longitudinal component positive
    sameLineLanes  := ∃ lane l. rel_occupies(x, l) ∧ ∃ lane m. rel_occupies(y, m)
                        ∧ (∃ highway h. st_on_way(l, h) ∧ st_on_way(m, h))
                        ∧ dir(l)·dir(m) > direction_tolerance   -- st_lane_direction, read normalised
                        ∧ ordinal(l) = ordinal(m)                -- st_lane_adjacency ordinal
    body           := followLine ∨ (aligned ∧ yAhead ∧ sameLineLanes)
  Kleene connectives and quantifiers throughout: unknown where a relation, a direction or an
  ordinal that could decide it is not observed. The lane quantifiers are anchored to x and y by
  rel_occupies, the way quantifier by st_on_way on the anchored lanes. No choice was left open:
  no narrowing.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.interaction.following_in_line_of_traffic

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aX : Arg := .var "x"
def aY : Arg := .var "y"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pDirectionTolerance : Term := .param "direction_tolerance"

/-- x travels behind y along one line of lanes (the accepted concept, with direction_tolerance). -/
def followingLine : Formula :=
  .derived "drv_interaction_following_along_lane_line" [aX, aY] [pDirectionTolerance]

/-- Their headings are aligned (rel.same_direction, with direction_tolerance). -/
def aligned : Formula := .atom "rel_same_direction" [aX, aY] [pDirectionTolerance]

/-- y lies ahead of x in x's frame (rel.bearing, longitudinal component positive). -/
def yAhead : Formula := .atom "rel_bearing" [aX, aY, .lit "ahead"] []

/-- A component of a lane's designated direction, read normalised. -/
def dir (l : String) (k : String) : Term := .measure "st_lane_direction" [.var l, .lit k]

/-- The cosine of the angle between the designated directions of l and m above direction_tolerance. -/
def directionsAligned : Formula :=
  .cmp (.add (.mul (dir "l" "x") (dir "m" "x")) (.mul (dir "l" "y") (dir "m" "y"))) .gt pDirectionTolerance

/-- l and m have the same ordinal in the carriageway (st.lane_adjacency ordinal). -/
def sameOrdinal : Formula :=
  .cmp (.measure "st_lane_adjacency" [.var "l", .lit "ordinal"]) .eq
       (.measure "st_lane_adjacency" [.var "m", .lit "ordinal"])

/-- l and m lie on one public way (st.on_way, st.highway). -/
def oneWay : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "st_on_way" [.var "l", .var "h"] []) (.atom "st_on_way" [.var "m", .var "h"] []))

/-- x's footprint overlaps a lane l and y's a lane m, on one way, aligned directions, same ordinal. -/
def sameLineLanes : Formula :=
  .existsRegion (.lit "lane") "l"
    (.and (.atom "rel_occupies" [aX, .var "l"] [])
      (.existsRegion (.lit "lane") "m"
        (.and (.atom "rel_occupies" [aY, .var "m"] [])
          (.and oneWay (.and directionsAligned sameOrdinal)))))

def body : Formula := .or followingLine (.and aligned (.and yAhead sameLineLanes))

def concept : Concept :=
  { id := "drv.interaction.following_in_line_of_traffic"
    contract := "Road user x travels behind road user y in y's line of traffic at an observation, however many lane regions the map cuts that line into. It holds where x travels behind y along one line of lanes (drv.interaction.following_along_lane_line with the formal direction_tolerance), or where all of the following hold: their headings are aligned, the cosine of the angle between them above the formal direction_tolerance (rel.same_direction); y lies ahead of x in x's frame (rel.bearing, longitudinal component positive); and x's footprint overlaps a lane l and y's footprint a lane m (rel.occupies, st.lane) such that l and m lie on one public way (st.on_way, st.highway), the cosine of the angle between their designated directions (st.lane_direction, both read normalised) is above direction_tolerance, and l and m have the same ordinal in the carriageway for that direction (st.lane_adjacency ordinal), l and m being the same lane or different lane regions of one line. It is false where x does not travel behind y along one line of lanes and, besides, the headings are not aligned, or y does not lie ahead of x in x's frame, or no lane x's footprint overlaps and lane y's footprint overlaps lie on one way with aligned directions and the same ordinal; unknown where a relation, a direction or an ordinal that could decide it is not observed. A state at one observation; it does not require y to be the nearest road user ahead of x, and it says nothing of the gap between them, which the caller bounds. Not denoted: a road user in a lane of another ordinal of x's way that no lane x's footprint overlaps leads into, directly or through one lane between them; a road user on another way; an oncoming road user or one in a lane of the opposite direction; an overtaking."
    definition := none
    args := [("x", .track), ("y", .track)]
    params := [⟨"direction_tolerance", .ratio⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.interaction.following_in_line_of_traffic
