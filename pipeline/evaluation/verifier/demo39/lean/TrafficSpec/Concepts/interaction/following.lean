/-
  drv.interaction.following — Road user f follows road user l at the observation: there is a lane (st.lane) that the footprints of both f and l overlap (rel.occupies), and in that lane all of the following hold. l is ahead of f along the lane's designated direction (st.lane_direction): the displacement from f's reference point (kin.position) to l's has a positive component along that direction. Their headings are aligned (rel.same_direction with heading_tolerance, the cosine of the largest angle between the headings still counted as aligned). f moves at a speed (kin.speed) above speed_tolerance (the source's speed resolution). No third road user of the scene, whatever its class, whose footprint overlaps that same lane has its reference point (kin.position) ahead of f's and behind l's along that lane's designated direction. Where f and l both overlap several lanes, f follows l when all of this holds for one of them: a lane along whose own direction l is not ahead of f, or in which a third road user stands between them, is not such a lane. Where the lane has no designated direction, whether l is ahead of f in it is unknown. Not denoted: the gap between them or whether it is adequate (a caller compares rel.surface_gap with its own bound); a road user ahead in another lane; a road user travelling in the opposite direction; f at rest behind l in a queue; a third road user that does not overlap the lane f and l share, wherever it lies along the road.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    there is a lane (st.lane) that the footprints of both f and l overlap (rel.occupies): atoms ['st.lane', 'rel.occupies'], concepts []
    l is ahead of f along the lane's designated direction (st.lane_direction): the displacement from f's reference point (kin.position) to l's has a positive component along that direction: atoms ['st.lane_direction', 'kin.position'], concepts []
    Their headings are aligned (rel.same_direction with heading_tolerance: atoms ['rel.same_direction'], concepts []
    f moves at a speed (kin.speed) above speed_tolerance: atoms ['kin.speed'], concepts []
    No third road user of the scene, whatever its class, whose footprint overlaps that same lane has its reference point (kin.position) ahead of f's and behind l's along that lane's designated direction: atoms ['rel.occupies', 'kin.position', 'st.lane_direction'], concepts []

  Written: one region quantifier `existsRegion lane r` binds the lane; inside it, in one
  conjunction, f and l each overlap r (rel_occupies), l is ahead of f along r's own direction
  (the dot product of the displacement kin_position(l) − kin_position(f) with st_lane_direction(r)
  is > 0), rel_same_direction(f, l; heading_tolerance), kin_speed(f) > speed_tolerance (strict: at
  the tolerance f is at rest), and for every road user u of the scene (whatever its class) it is
  not the case that u overlaps r and lies strictly ahead of f and strictly behind l along r's
  direction. f and l fail one of those strict comparisons, so quantifying over every road user and
  over every other one agree. Every condition reads the one bound lane, so a lane in which one
  fails cannot be completed by another. A lane with no direction leaves the ahead test unknown.
  No choice was left open: no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.interaction.following

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aF : Arg := .var "f"
def aL : Arg := .var "l"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pHeadingTolerance : Term := .param "heading_tolerance"
def pSpeedTolerance : Term := .param "speed_tolerance"

/-- The lane the body's quantifier binds, and the third road user's variable. -/
def rLane : Arg := .var "r"
def aU : Arg := .var "u"

/-- Zero, the bound of the strict component comparisons. -/
def zero : Term := .lit (Units.metres 0) .metre

/-- A component of a road user's reference point (kin.position). -/
def pos (a : Arg) (k : String) : Term := .measure "kin_position" [a, .lit k]

/-- A component of the bound lane's designated direction (st.lane_direction), read normalised. -/
def dir (k : String) : Term := .measure "st_lane_direction" [rLane, .lit k]

/-- `b` is ahead of `a` along the bound lane's designated direction: the displacement from `a`'s
    reference point to `b`'s has a positive component along that direction (unknown where the lane
    has no direction). -/
def aheadAlongLane (a b : Arg) : Formula :=
  .cmp (.add (.mul (.sub (pos b "x") (pos a "x")) (dir "x"))
             (.mul (.sub (pos b "y") (pos a "y")) (dir "y")))
       .gt zero

/-- The footprint of a road user overlaps the bound lane (rel.occupies). -/
def occupiesLane (a : Arg) : Formula := .atom "rel_occupies" [a, rLane] []

/-- Their headings are aligned (rel.same_direction with heading_tolerance). -/
def aligned : Formula := .atom "rel_same_direction" [aF, aL] [pHeadingTolerance]

/-- f moves at a speed above speed_tolerance: strict, at the tolerance f is at rest. -/
def fMoving : Formula := .cmp (.measure "kin_speed" [aF]) .gt pSpeedTolerance

/-- No road user of the scene, whatever its class, overlapping the bound lane has its reference
    point ahead of f's and behind l's along the lane's direction. f and l themselves fail one of
    the strict comparisons, so the quantifier ranges over every road user. -/
def noneBetween : Formula :=
  .forallUser "u" (.not (.and (occupiesLane aU) (.and (aheadAlongLane aF aU) (aheadAlongLane aU aL))))

/-- Some lane both footprints overlap in which every condition holds together. -/
def body : Formula :=
  .existsRegion (.lit "lane") "r"
    (.and (occupiesLane aF)
      (.and (occupiesLane aL)
        (.and (aheadAlongLane aF aL)
          (.and aligned
            (.and fMoving noneBetween)))))

def concept : Concept :=
  { id := "drv.interaction.following"
    contract := "Road user f follows road user l at the observation: there is a lane (st.lane) that the footprints of both f and l overlap (rel.occupies), and in that lane all of the following hold. l is ahead of f along the lane's designated direction (st.lane_direction): the displacement from f's reference point (kin.position) to l's has a positive component along that direction. Their headings are aligned (rel.same_direction with heading_tolerance, the cosine of the largest angle between the headings still counted as aligned). f moves at a speed (kin.speed) above speed_tolerance (the source's speed resolution). No third road user of the scene, whatever its class, whose footprint overlaps that same lane has its reference point (kin.position) ahead of f's and behind l's along that lane's designated direction. Where f and l both overlap several lanes, f follows l when all of this holds for one of them: a lane along whose own direction l is not ahead of f, or in which a third road user stands between them, is not such a lane. Where the lane has no designated direction, whether l is ahead of f in it is unknown. Not denoted: the gap between them or whether it is adequate (a caller compares rel.surface_gap with its own bound); a road user ahead in another lane; a road user travelling in the opposite direction; f at rest behind l in a queue; a third road user that does not overlap the lane f and l share, wherever it lies along the road."
    definition := none
    args := [("f", .track), ("l", .track)]
    params := [⟨"heading_tolerance", .ratio⟩, ⟨"speed_tolerance", .metrePerSecond⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.interaction.following
