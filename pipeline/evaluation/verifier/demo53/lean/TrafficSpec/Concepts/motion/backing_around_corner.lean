/-
  drv.motion.backing_around_corner — Road user x backs around a corner of intersection region j: in one continuous reverse movement its path passes from a stretch of one way that meets at j into a stretch of a different way that meets at j, the two ways adjoining at a corner of j. Ways are highway regions (st.highway) on which j lies (st.on_way); a stretch of a way is a lane or roadway lying on that way (st.lane, st.roadway, st.on_way). It holds at an observation where, for two different ways w1 and w2 on which j lies, x's footprint overlaps a lane or roadway lying on w2 and overlaps no lane or roadway lying on w1 (rel.occupies), and x has been backing (drv.motion.backing with the formal speed_tolerance) at every observation since an observation at which its footprint overlapped a lane or roadway lying on w1 and no lane or roadway lying on w2, that observation included. The reverse movement is the run of observations at which x is backing; it begins at the observation at which x became backing, or at the first observation of the trace where x is backing there. The act is recognized at the observation at which these conditions become true together. The concept holds from that observation at every later observation while x keeps backing and still overlaps a stretch of w2 and none of w1; it ends when x stops backing or leaves those stretches. Conduct before the reverse movement began is not counted: a stretch overlapped before x became backing does not start the movement, and history before the recording is not counted. False where x is not backing, or where in the current reverse movement x has not overlapped a stretch of one way of j alone and then a stretch of a different way of j alone; unknown where a velocity, heading, occupancy, region kind or on-way relation that could decide it is not observed. Not denoted: backing along one way, or across j from one leg to the opposite leg of the same way; a course adjustment within j that does not carry x from one way's stretch to another's; a forward turn; whether the ways are streets, which the caller states; the angle x turns through.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    x has been backing (drv.motion.backing with the formal speed_tolerance) at every observation since an observation: atoms [], concepts ['drv.motion.backing']
    Ways are highway regions (st.highway) on which j lies (st.on_way): atoms ['st.highway', 'st.on_way'], concepts []
    a stretch of a way is a lane or roadway lying on that way (st.lane, st.roadway, st.on_way): atoms ['st.lane', 'st.roadway', 'st.on_way'], concepts []
    x's footprint overlaps a lane or roadway lying on w2 and overlaps no lane or roadway lying on w1 (rel.occupies): atoms ['rel.occupies', 'st.lane', 'st.roadway'], concepts []

  No magnitude below is this file's own: parameters are formals the caller fills.

  The writing:
    backing        := drv_motion_backing(x; speed_tolerance)
    onStretchOf w  := (∃ lane s. occupies(x, s) ∧ on_way(s, w)) ∨ (∃ roadway s. occupies(x, s) ∧ on_way(s, w))
    aloneOn wa wb  := onStretchOf wa ∧ ¬ onStretchOf wb
    body := ∃ highway w1. ∃ highway w2. on_way(j, w1) ∧ on_way(j, w2) ∧ ¬ same(w1, w2)
              ∧ aloneOn w2 w1
              ∧ since(backing, aloneOn w1 w2 ∧ backing)
  `since φ ψ` is ψ here, or φ here and `since` at the observation before (Temporal.sinceAll):
  ψ at some observation of the recording and φ at every later one up to and including the judged
  one. With backing as φ and backing conjoined to ψ, x has backed at every observation from the
  one on w1's stretch alone to the judged one, "that observation included": the starting
  observation lies in the current run of backing, so a stretch overlapped before x became
  backing does not start the movement, and the recording's first observation bounds the search.
  The concept then holds at every observation while x keeps backing and stays on a stretch of w2
  alone, and fails as soon as either ends, as the contract's extent says. A carrier lying on both
  ways counts toward both, so overlapping it is never "alone" on either: the contract's words.
  Unknowns propagate from the occupancy, the kinds the quantifiers read, the on-way relation and
  the velocity and heading drv.motion.backing reads. No narrowing: every choice above is the
  contract's words.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.backing_around_corner

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aX : Arg := .var "x"
def aJ : Arg := .var "j"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pSpeedTolerance : Term := .param "speed_tolerance"

/-- "x has been backing (drv.motion.backing with the formal speed_tolerance)". -/
def backing : Formula := .derived "drv_motion_backing" [aX] [pSpeedTolerance]

/-- "a stretch of a way is a lane or roadway lying on that way": x's footprint overlaps a lane
    lying on way `w`, or a roadway lying on `w` (`s` is the stretch). -/
def onStretchOf (w s : String) : Formula :=
  .or
    (.existsRegion (.lit "lane") s
      (.and (.atom "rel_occupies" [aX, .var s] []) (.atom "st_on_way" [.var s, .var w] [])))
    (.existsRegion (.lit "roadway") s
      (.and (.atom "rel_occupies" [aX, .var s] []) (.atom "st_on_way" [.var s, .var w] [])))

/-- "x's footprint overlaps a lane or roadway lying on `wa` and overlaps no lane or roadway lying
    on `wb`". -/
def aloneOn (wa wb : String) : Formula :=
  .and (onStretchOf wa "s") (.not (onStretchOf wb "s"))

/-- "x has been backing ... at every observation since an observation at which its footprint
    overlapped a lane or roadway lying on w1 and no lane or roadway lying on w2, that observation
    included": `since` (ψ here, or φ here and `since` at the observation before) with backing as
    the held formula, so the run of backing reaches the judged observation. -/
def sinceStartOnW1 : Formula := .since backing (.and (aloneOn "w1" "w2") backing)

/-- "for two different ways w1 and w2 on which j lies" (ways are highway regions), "x's footprint
    overlaps a lane or roadway lying on w2 and overlaps no lane or roadway lying on w1", and the
    backing run since x was on a stretch of w1 alone. -/
def body : Formula :=
  .existsRegion (.lit "highway") "w1"
    (.existsRegion (.lit "highway") "w2"
      (.and (.atom "st_on_way" [aJ, .var "w1"] [])
        (.and (.atom "st_on_way" [aJ, .var "w2"] [])
          (.and (.not (.same (.var "w1") (.var "w2")))
            (.and (aloneOn "w2" "w1") sinceStartOnW1)))))

def concept : Concept :=
  { id := "drv.motion.backing_around_corner"
    contract := "Road user x backs around a corner of intersection region j: in one continuous reverse movement its path passes from a stretch of one way that meets at j into a stretch of a different way that meets at j, the two ways adjoining at a corner of j. Ways are highway regions (st.highway) on which j lies (st.on_way); a stretch of a way is a lane or roadway lying on that way (st.lane, st.roadway, st.on_way). It holds at an observation where, for two different ways w1 and w2 on which j lies, x's footprint overlaps a lane or roadway lying on w2 and overlaps no lane or roadway lying on w1 (rel.occupies), and x has been backing (drv.motion.backing with the formal speed_tolerance) at every observation since an observation at which its footprint overlapped a lane or roadway lying on w1 and no lane or roadway lying on w2, that observation included. The reverse movement is the run of observations at which x is backing; it begins at the observation at which x became backing, or at the first observation of the trace where x is backing there. The act is recognized at the observation at which these conditions become true together. The concept holds from that observation at every later observation while x keeps backing and still overlaps a stretch of w2 and none of w1; it ends when x stops backing or leaves those stretches. Conduct before the reverse movement began is not counted: a stretch overlapped before x became backing does not start the movement, and history before the recording is not counted. False where x is not backing, or where in the current reverse movement x has not overlapped a stretch of one way of j alone and then a stretch of a different way of j alone; unknown where a velocity, heading, occupancy, region kind or on-way relation that could decide it is not observed. Not denoted: backing along one way, or across j from one leg to the opposite leg of the same way; a course adjustment within j that does not carry x from one way's stretch to another's; a forward turn; whether the ways are streets, which the caller states; the angle x turns through."
    definition := none
    args := [("x", .track), ("j", .region)]
    params := [⟨"speed_tolerance", .metrePerSecond⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.motion.backing_around_corner
