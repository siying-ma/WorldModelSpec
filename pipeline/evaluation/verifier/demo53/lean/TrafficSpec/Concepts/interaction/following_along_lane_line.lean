/-
  drv.interaction.following_along_lane_line — Road user x travels behind road user y along one line of lanes at an observation. It holds where x follows y in a lane both occupy (drv.interaction.following with the formal direction_tolerance), or where their headings are aligned, the cosine of the angle between them above the formal direction_tolerance (rel.same_direction), y lies ahead of x in x's frame (rel.bearing, longitudinal component positive), and x's footprint overlaps a lane l and y's footprint a lane m (rel.occupies, st.lane) such that l leads into m (st.lane_connectivity), directly or through one lane k between them (l leads into k and k leads into m). It is false where x does not follow y in a lane both occupy and, besides, the headings are not aligned, y does not lie ahead of x in x's frame, or no lane x's footprint overlaps leads into a lane y's footprint overlaps, directly or through one lane between them; unknown where a relation that could decide it is not observed. A state at one observation; it does not require y to be the nearest road user ahead of x, and it says nothing of the gap between them, which the caller bounds. Not denoted: a road user in a lane beside x's that no lane x's footprint overlaps leads into, an oncoming road user, or a road user whose lanes are reached from the lanes x's footprint overlaps only through two or more lanes between them.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    x follows y in a lane both occupy (drv.interaction.following with the formal direction_tolerance): atoms [], concepts ['drv.interaction.following']
    their headings are aligned, the cosine of the angle between them above the formal direction_tolerance (rel.same_direction): atoms ['rel.same_direction'], concepts []
    y lies ahead of x in x's frame (rel.bearing, longitudinal component positive): atoms ['rel.bearing'], concepts []
    x's footprint overlaps a lane l and y's footprint a lane m (rel.occupies, st.lane): atoms ['rel.occupies', 'st.lane'], concepts []
    l leads into m (st.lane_connectivity), directly or through one lane k between them (l leads into k and k leads into m): atoms ['st.lane_connectivity', 'st.lane'], concepts []

  No magnitude below is this file's own: parameters are formals the caller fills.

  The writing:
    inLane    := drv_interaction_following(x, y; direction_tolerance)
    aligned   := rel_same_direction(x, y; direction_tolerance)
    ahead     := rel_bearing(x, y, "ahead")      (longitudinal component of y from x positive)
    connected := st_lane_connectivity(l, m)
                 ∨ ∃ lane k. st_lane_connectivity(l, k) ∧ st_lane_connectivity(k, m)
    alongLine := ∃ lane l. rel_occupies(x, l) ∧ ∃ lane m. rel_occupies(y, m) ∧ connected
    body      := inLane ∨ (aligned ∧ ahead ∧ alongLine)
  The region quantifiers range over kind `lane` (st.lane); each of l and m is anchored by its
  overlap with x or y, written first; k is reached from l through the recorded successor list.
  Three-valued: the disjunction is true where either side is, false where both are, unknown
  otherwise, which is the contract's "false where … and, besides, …; unknown where a relation that
  could decide it is not observed". No narrowing: every choice above is the contract's words.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.interaction.following_along_lane_line

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aX : Arg := .var "x"
def aY : Arg := .var "y"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pDirectionTolerance : Term := .param "direction_tolerance"

/-- "x follows y in a lane both occupy (drv.interaction.following with the formal
    direction_tolerance)": the accepted concept, called with x, y and this concept's tolerance. -/
def inLane : Formula := .derived "drv_interaction_following" [aX, aY] [pDirectionTolerance]

/-- "their headings are aligned, the cosine of the angle between them above the formal
    direction_tolerance (rel.same_direction)". -/
def aligned : Formula := .atom "rel_same_direction" [aX, aY] [pDirectionTolerance]

/-- "y lies ahead of x in x's frame (rel.bearing, longitudinal component positive)". -/
def ahead : Formula := .atom "rel_bearing" [aX, aY, .lit "ahead"] []

/-- "l leads into m (st.lane_connectivity)". -/
def leads (a b : String) : Formula := .atom "st_lane_connectivity" [.var a, .var b] []

/-- "l leads into m …, directly or through one lane k between them (l leads into k and k leads
    into m)": k ranges over the lanes of the scene (st.lane). -/
def connected : Formula :=
  .or (leads "l" "m")
      (.existsRegion (.lit "lane") "k" (.and (leads "l" "k") (leads "k" "m")))

/-- "x's footprint overlaps a lane l and y's footprint a lane m (rel.occupies, st.lane) such that"
    they are connected; each quantifier's anchoring overlap written first. -/
def alongLine : Formula :=
  .existsRegion (.lit "lane") "l"
    (.and (.atom "rel_occupies" [aX, .var "l"] [])
      (.existsRegion (.lit "lane") "m"
        (.and (.atom "rel_occupies" [aY, .var "m"] []) connected)))

/-- "It holds where x follows y in a lane both occupy …, or where their headings are aligned …,
    y lies ahead of x …, and x's footprint overlaps a lane l and y's footprint a lane m … such
    that l leads into m …". -/
def body : Formula :=
  .or inLane (.and aligned (.and ahead alongLine))

def concept : Concept :=
  { id := "drv.interaction.following_along_lane_line"
    contract := "Road user x travels behind road user y along one line of lanes at an observation. It holds where x follows y in a lane both occupy (drv.interaction.following with the formal direction_tolerance), or where their headings are aligned, the cosine of the angle between them above the formal direction_tolerance (rel.same_direction), y lies ahead of x in x's frame (rel.bearing, longitudinal component positive), and x's footprint overlaps a lane l and y's footprint a lane m (rel.occupies, st.lane) such that l leads into m (st.lane_connectivity), directly or through one lane k between them (l leads into k and k leads into m). It is false where x does not follow y in a lane both occupy and, besides, the headings are not aligned, y does not lie ahead of x in x's frame, or no lane x's footprint overlaps leads into a lane y's footprint overlaps, directly or through one lane between them; unknown where a relation that could decide it is not observed. A state at one observation; it does not require y to be the nearest road user ahead of x, and it says nothing of the gap between them, which the caller bounds. Not denoted: a road user in a lane beside x's that no lane x's footprint overlaps leads into, an oncoming road user, or a road user whose lanes are reached from the lanes x's footprint overlaps only through two or more lanes between them."
    definition := none
    args := [("x", .track), ("y", .track)]
    params := [⟨"direction_tolerance", .ratio⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.interaction.following_along_lane_line
