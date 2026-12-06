/-
  drv.motion.u_turn — Road user u has turned on a highway "so as to proceed in the opposite direction, whether accomplished by one continuous movement or not": over the window of length window behind the observation, the magnitude of its heading change (prim.heading_change, to either side, the yaw integrated through every forward and backing movement) lies between min_angle and max_angle, the band around a reversal of direction, and its footprint overlaps a highway region (st.highway, rel.occupies) at the observation; a heading change below min_angle is a turn onto a crossing direction, one beyond max_angle a loop past the reversal. The act began within the window behind the observation at which it is recognized; it is recognized at the observation at which the heading change over the window first lies in the band (the concept rises there); it holds at every later observation at which the heading change over the window still lies in the band, and ends when it leaves the band; no conduct before the window is read. Not denoted: the place of the turn beyond the highway, a turn signal, or the gear selected.

  Based on the posted definition `DEF-NRS-484B-077`: the contract above is this record's reading
  of it, not its text.

  The posted text (the definition's words; the concept denotes its contract):
    “U-turn” means the turning of a vehicle upon a highway so as to proceed in the opposite direction, whether accomplished by one continuous movement or not.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the magnitude of its heading change (prim.heading_change, to either side, the yaw integrated through every forward and backing movement): atoms ['prim.heading_change'], concepts []
    its footprint overlaps a highway region (st.highway, rel.occupies): atoms ['st.highway', 'rel.occupies'], concepts []

  No magnitude below is this file's own: parameters are formals the caller fills.

  How the body writes it:
    - the heading change is `prim_heading_change u window` (a `Term.quantity`), its magnitude
      `Term.abs` of it, so a reversal to the left or to the right counts alike; the primitive
      integrates the yaw rate over every observation in the window whatever the gear, so a turn in
      several forward and backing movements sums to its whole change;
    - the band is `min_angle ≤ |change| ≤ max_angle` (narrowing: the edges are in the band);
    - "its footprint overlaps a highway region" is `existsRegion highway r (rel_occupies u r)`:
      the quantifier's kind `highway` is st.highway, the region it binds is anchored to u by
      rel.occupies;
    - the act's extent is the state itself: the body holds at every observation at which the
      change over the window lies in the band and u is on a highway, so it rises at the first such
      observation and ends when the change leaves the band; nothing before the window is read
      (the primitive reads only the window, and is unknown where the window is truncated).
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.u_turn

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pWindow : Term := .param "window"
def pMinAngle : Term := .param "min_angle"
def pMaxAngle : Term := .param "max_angle"

/-- The signed heading change of u over the window of length `window` behind the observation,
    integrated from its yaw rate through every forward and backing movement. -/
def headingChange : Term := .quantity "prim_heading_change" [aU] [pWindow]

/-- Its magnitude, to either side. -/
def turned : Term := .abs headingChange

/-- The magnitude lies in the band around a reversal, edges included. -/
def inBand : Formula :=
  .and (.cmp turned .ge pMinAngle) (.cmp turned .le pMaxAngle)

/-- The footprint of u overlaps a highway region at the observation. -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "r" (.atom "rel_occupies" [aU, .var "r"] [])

def body : Formula := .and inBand onHighway

def concept : Concept :=
  { id := "drv.motion.u_turn"
    contract := "Road user u has turned on a highway \"so as to proceed in the opposite direction, whether accomplished by one continuous movement or not\": over the window of length window behind the observation, the magnitude of its heading change (prim.heading_change, to either side, the yaw integrated through every forward and backing movement) lies between min_angle and max_angle, the band around a reversal of direction, and its footprint overlaps a highway region (st.highway, rel.occupies) at the observation; a heading change below min_angle is a turn onto a crossing direction, one beyond max_angle a loop past the reversal. The act began within the window behind the observation at which it is recognized; it is recognized at the observation at which the heading change over the window first lies in the band (the concept rises there); it holds at every later observation at which the heading change over the window still lies in the band, and ends when it leaves the band; no conduct before the window is read. Not denoted: the place of the turn beyond the highway, a turn signal, or the gear selected."
    definition := some "DEF-NRS-484B-077"
    args := [("u", .track)]
    params := [⟨"window", .second⟩, ⟨"min_angle", .degree⟩, ⟨"max_angle", .degree⟩]
    body := .formula body
    residues := ["The class of the road user is the caller's: the concept takes any track and the calling rule states the vehicle class with its admitted aggregate."]  -- the record's, verbatim; not yours to change
    narrowings := [
      { span := "lies between min_angle and max_angle"
        why := "The contract does not say whether the band's edges belong to it; the body takes the closed band (min_angle ≤ |change| ≤ max_angle), so a change of exactly min_angle or max_angle counts as a reversal."
        kind := "reading" } ]
    supersedes := none }

end TrafficSpec.Concepts.motion.u_turn
