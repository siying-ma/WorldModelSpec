/-
  drv.road.priority_way_at — At the observation, the way h (a highway region) is the way with priority at the intersection x as the devices show it: x lies on h (st.on_way); an approach into x being a travel region other than an intersection that enters x (st.lane_enters), and an approach of h being one that lies on h (st.on_way), at least one approach of h enters x; no approach of h into x is a yield-controlled carrier (drv.road.yield_controlled_carrier); and at least one approach into x that does not lie on h is one. False where one of these fails decidedly, so false where h has no approach into x and where every approach into x is yield-controlled; unknown where a region's way, its entry or a device it depends on is unobserved and could change the answer. Not denoted: a designation of the way recorded anywhere but in its devices, an intersection where every approach or none is yield-controlled, or the alternating priority a steady signal gives.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    x lies on h (st.on_way): atoms ['st.on_way', 'st.highway', 'st.intersection'], concepts []
    an approach into x being a travel region other than an intersection that enters x (st.lane_enters): atoms ['st.travel_region', 'st.intersection', 'st.lane_enters'], concepts []
    at least one approach of h enters x: atoms ['st.lane_enters', 'st.on_way'], concepts []
    no approach of h into x is a yield-controlled carrier (drv.road.yield_controlled_carrier): atoms ['st.on_way', 'st.lane_enters', 'dev.governs'], concepts ['drv.road.yield_controlled_carrier']
    at least one approach into x that does not lie on h is one: atoms ['st.on_way', 'st.lane_enters', 'dev.governs'], concepts ['drv.road.yield_controlled_carrier']

  How they are written:
  - x on h: `st_intersection x`, `st_highway h`, `st_on_way x h` (the kinds the element reads).
  - an approach c into x: `st_travel_region c`, `¬ st_intersection c`, `st_lane_enters c x`;
    of h: also `st_on_way c h`. Each quantifier ranges over regions of kind `travel_region`
    (the contract's range), anchored to x through `st_lane_enters c x`.
  - some approach of h: `∃ a. approachOfH a`.
  - none of h's yield-controlled: `∀ b. approachOfH b → ¬ drv_road_yield_controlled_carrier b`.
  - some other yield-controlled: `∃ o. approach o ∧ ¬ st_on_way o h ∧ drv_road_yield_controlled_carrier o`.
  - dev.governs is read only through the called concept.
  Kleene connectives give the unknowns the contract names. No choice was left open.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.road.priority_way_at

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aX : Arg := .var "x"
def aH : Arg := .var "h"

/-- x is an intersection, h a highway, and x lies on h. -/
def xOnH : Formula :=
  .and (.atom "st_intersection" [aX] [])
    (.and (.atom "st_highway" [aH] [])
      (.atom "st_on_way" [aX, aH] []))

/-- `c` is an approach into x: a travel region, not an intersection, entering x. -/
def approach (c : Arg) : Formula :=
  .and (.atom "st_travel_region" [c] [])
    (.and (.not (.atom "st_intersection" [c] []))
      (.atom "st_lane_enters" [c, aX] []))

/-- `c` is an approach of h into x: an approach into x that lies on h. -/
def approachOfH (c : Arg) : Formula :=
  .and (approach c) (.atom "st_on_way" [c, aH] [])

/-- `c` is a yield-controlled carrier (the accepted concept, called). -/
def yieldControlled (c : Arg) : Formula :=
  .derived "drv_road_yield_controlled_carrier" [c] []

/-- At least one approach of h enters x. -/
def someApproachOfH : Formula :=
  .existsRegion (.lit "travel_region") "a" (approachOfH (.var "a"))

/-- No approach of h into x is yield-controlled. -/
def noApproachOfHYields : Formula :=
  .forallRegion (.lit "travel_region") "b"
    (.implies (approachOfH (.var "b")) (.not (yieldControlled (.var "b"))))

/-- At least one approach into x that does not lie on h is yield-controlled. -/
def someOtherApproachYields : Formula :=
  .existsRegion (.lit "travel_region") "o"
    (.and (approach (.var "o"))
      (.and (.not (.atom "st_on_way" [.var "o", aH] []))
        (yieldControlled (.var "o"))))

def body : Formula :=
  .and xOnH (.and someApproachOfH (.and noApproachOfHYields someOtherApproachYields))

def concept : Concept :=
  { id := "drv.road.priority_way_at"
    contract := "At the observation, the way h (a highway region) is the way with priority at the intersection x as the devices show it: x lies on h (st.on_way); an approach into x being a travel region other than an intersection that enters x (st.lane_enters), and an approach of h being one that lies on h (st.on_way), at least one approach of h enters x; no approach of h into x is a yield-controlled carrier (drv.road.yield_controlled_carrier); and at least one approach into x that does not lie on h is one. False where one of these fails decidedly, so false where h has no approach into x and where every approach into x is yield-controlled; unknown where a region's way, its entry or a device it depends on is unobserved and could change the answer. Not denoted: a designation of the way recorded anywhere but in its devices, an intersection where every approach or none is yield-controlled, or the alternating priority a steady signal gives."
    definition := none
    args := [("x", .region), ("h", .region)]
    params := []
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.road.priority_way_at
