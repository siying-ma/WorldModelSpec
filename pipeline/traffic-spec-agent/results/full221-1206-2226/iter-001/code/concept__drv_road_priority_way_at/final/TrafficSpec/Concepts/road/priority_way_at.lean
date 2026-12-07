/-
  drv.road.priority_way_at — At the observation, the way h (a highway region) is the way with priority at the intersection x as the devices show it: x lies on h (st.on_way); no travel region that lies on h and enters x (st.lane_enters) is a yield-controlled carrier (drv.road.yield_controlled_carrier); and at least one travel region that enters x and does not lie on h is one. False where one of these fails decidedly; unknown where a region's way, its entry or a device it depends on is unobserved and could change the answer. Not denoted: a designation of the way recorded anywhere but in its devices, an intersection where every approach or none is yield-controlled, or the alternating priority a steady signal gives.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    x lies on h (st.on_way): atoms ['st.on_way', 'st.highway', 'st.intersection'], concepts []
    no travel region that lies on h and enters x (st.lane_enters) is a yield-controlled carrier (drv.road.yield_controlled_carrier): atoms ['st.lane_enters', 'st.on_way', 'st.travel_region'], concepts ['drv.road.yield_controlled_carrier']
    at least one travel region that enters x and does not lie on h is one: atoms ['st.lane_enters', 'st.on_way', 'st.travel_region'], concepts ['drv.road.yield_controlled_carrier']

  Writing:
    - "the intersection x", "the way h (a highway region)": each a conjunct pinning a quantifier of
      kind intersection / highway to the formal with `same` (the only reading of a region's kind the
      formula language gives), so the body is false where x is decidedly no intersection or h no
      highway.
    - "x lies on h": st_on_way(x, h).
    - "no travel region that lies on h and enters x … is a yield-controlled carrier": every region
      of kind travel_region c with st_on_way(c, h) and st_lane_enters(c, x) satisfies
      not drv_road_yield_controlled_carrier(c). The range is the contract's own (every travel
      region), so the quantifier stays in the concept.
    - "at least one travel region that enters x and does not lie on h is one": some travel region d
      with st_lane_enters(d, x), not st_on_way(d, h), and drv_road_yield_controlled_carrier(d).
    - Narrowing (reading): the travel regions quantified are those other than x (`not (same c x)`).
      x is itself a travel region (an intersection refines the kind) but is no approach into itself,
      and the source never records an entry for an intersection, so without the exclusion x would
      leave both quantifiers unknown whenever its own governance is unobserved.
    The parts are joined by `and`; three-valued connectives give false where one part fails
    decidedly and unknown where an unobserved way, entry or device could change the answer.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.road.priority_way_at

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aX : Arg := .var "x"
def aH : Arg := .var "h"

/-- "the intersection x" (st.intersection): x is of kind intersection, read by pinning an
    intersection quantifier to the formal (`same`). -/
def isIntersection : Formula :=
  .existsRegion (.lit "intersection") "i" (.same (.var "i") aX)

/-- "the way h (a highway region)" (st.highway): h is of kind highway, read the same way. -/
def isHighway : Formula :=
  .existsRegion (.lit "highway") "w" (.same (.var "w") aH)

/-- "x lies on h (st.on_way)". -/
def xOnH : Formula := .atom "st_on_way" [aX, aH] []

/-- "no travel region that lies on h and enters x (st.lane_enters) is a yield-controlled carrier". -/
def noControlledOnH : Formula :=
  .forallRegion (.lit "travel_region") "c"
    (.implies
      (.and (.not (.same (.var "c") aX))
        (.and (.atom "st_on_way" [.var "c", aH] []) (.atom "st_lane_enters" [.var "c", aX] [])))
      (.not (.derived "drv_road_yield_controlled_carrier" [.var "c"] [])))

/-- "at least one travel region that enters x and does not lie on h is one". -/
def someControlledOff : Formula :=
  .existsRegion (.lit "travel_region") "d"
    (.and (.not (.same (.var "d") aX))
    (.and (.atom "st_lane_enters" [.var "d", aX] [])
      (.and (.not (.atom "st_on_way" [.var "d", aH] []))
        (.derived "drv_road_yield_controlled_carrier" [.var "d"] []))))

def body : Formula :=
  .and isIntersection
    (.and isHighway
      (.and xOnH
        (.and noControlledOnH someControlledOff)))

def concept : Concept :=
  { id := "drv.road.priority_way_at"
    contract := "At the observation, the way h (a highway region) is the way with priority at the intersection x as the devices show it: x lies on h (st.on_way); no travel region that lies on h and enters x (st.lane_enters) is a yield-controlled carrier (drv.road.yield_controlled_carrier); and at least one travel region that enters x and does not lie on h is one. False where one of these fails decidedly; unknown where a region's way, its entry or a device it depends on is unobserved and could change the answer. Not denoted: a designation of the way recorded anywhere but in its devices, an intersection where every approach or none is yield-controlled, or the alternating priority a steady signal gives."
    definition := none
    args := [("x", .region), ("h", .region)]
    params := []
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings :=
      [ { span := "travel region that lies on h and enters x"
          why := "x itself is a travel region (an intersection refines it) but no approach into itself; st.lane_enters is never recorded of an intersection, so x is excluded from both quantifiers by `same` rather than left unknown"
          kind := "reading" } ]
    supersedes := none }

end TrafficSpec.Concepts.road.priority_way_at
