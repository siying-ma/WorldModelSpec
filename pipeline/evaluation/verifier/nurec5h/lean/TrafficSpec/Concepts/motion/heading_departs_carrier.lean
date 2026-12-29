/-
  drv.motion.heading_departs_carrier — Road user x points away from the designated direction of travel of region r at an observation: the angle between the direction its body points (kin.heading) and r's designated direction (st.lane_direction), both read normalised as their contracts state, is wider than the angle whose cosine is the formal departure_cosine. It holds where the cosine of that angle, the dot product of the two normalised vectors, is below departure_cosine; it is false where that cosine is at least departure_cosine; it is unknown where the heading or the direction is not observed (a zero vector included) or r carries no direction. Every angle wider than the bound still denotes a departure, up to pointing exactly against r's direction. It gives no side: to which hand x points is the caller's, read through drv.motion.heading_across_carrier. A state at one observation; it does not establish that x occupies r, which the caller states. Not denoted: the direction of x's motion (its velocity; a road user backing moves against its heading), its rate of turning (kin.yaw_rate), the curvature of the road, or a lateral offset within the lane.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    the direction its body points (kin.heading): atoms ['kin.heading'], concepts []
    r's designated direction (st.lane_direction): atoms ['st.lane_direction'], concepts []

  No magnitude below is this file's own: parameters are formals the caller fills.

  The writing:
    body := d·|d| < c·|c|·(h·h)·(e·e),  d = h·e, h = kin_heading(x), e = st_lane_direction(r),
            c = departure_cosine
  t ↦ t·|t| is strictly increasing, so the comparison is d/(|h|·|e|) < c: the cosine of the angle
  between the two directions, below the bound, for every sign of c and of the cosine. It is false
  where the cosine is at least c, and unknown where a component of either vector is unknown (an
  unobserved heading or direction, a zero vector, a region carrying no direction).

  Narrowing (reading): the contract names the cosine "the dot product of the two normalised
  vectors". The vectors as read are the unit vectors scaled by a factor in [1, 1 + 2·10⁻⁶); the
  body divides out their lengths, so it compares the cosine of the angle itself, which the
  contract's first sentence bounds ("wider than the angle whose cosine is departure_cosine"), and
  which equals the dot product of the read vectors exactly where they read as unit vectors (an
  axis-aligned direction) and to within that factor elsewhere. This is the writing the library's
  accepted concept drv.lane.leaving_into_adjacent_lane uses for the same cosine.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.motion.heading_departs_carrier

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aX : Arg := .var "x"
def aR : Arg := .var "r"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pDepartureCosine : Term := .param "departure_cosine"

/-- x's heading component `k` (kin.heading, read normalised). -/
def hd (k : String) : Term := .measure "kin_heading" [aX, .lit k]
/-- r's designated direction component `k` (st.lane_direction, read normalised). -/
def dir (k : String) : Term := .measure "st_lane_direction" [aR, .lit k]

/-- d = h·e. -/
def dotHE : Term := .add (.mul (hd "x") (dir "x")) (.mul (hd "y") (dir "y"))
/-- h·h. -/
def normH : Term := .add (.mul (hd "x") (hd "x")) (.mul (hd "y") (hd "y"))
/-- e·e. -/
def normE : Term := .add (.mul (dir "x") (dir "x")) (.mul (dir "y") (dir "y"))

/-- "the cosine of that angle ... is below departure_cosine":
    d·|d| < c·|c|·(h·h)·(e·e), equivalent to d/(|h|·|e|) < c (t ↦ t·|t| strictly increasing).
    Unknown wherever a component of the heading or the direction is unknown (a zero vector, or a
    region carrying no direction, included). -/
def body : Formula :=
  .cmp (.mul dotHE (.abs dotHE)) .lt
       (.mul (.mul (.mul pDepartureCosine (.abs pDepartureCosine)) normH) normE)

def concept : Concept :=
  { id := "drv.motion.heading_departs_carrier"
    contract := "Road user x points away from the designated direction of travel of region r at an observation: the angle between the direction its body points (kin.heading) and r's designated direction (st.lane_direction), both read normalised as their contracts state, is wider than the angle whose cosine is the formal departure_cosine. It holds where the cosine of that angle, the dot product of the two normalised vectors, is below departure_cosine; it is false where that cosine is at least departure_cosine; it is unknown where the heading or the direction is not observed (a zero vector included) or r carries no direction. Every angle wider than the bound still denotes a departure, up to pointing exactly against r's direction. It gives no side: to which hand x points is the caller's, read through drv.motion.heading_across_carrier. A state at one observation; it does not establish that x occupies r, which the caller states. Not denoted: the direction of x's motion (its velocity; a road user backing moves against its heading), its rate of turning (kin.yaw_rate), the curvature of the road, or a lateral offset within the lane."
    definition := none
    args := [("x", .track), ("r", .region)]
    params := [⟨"departure_cosine", .ratio⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings :=
      [ { span := "the cosine of that angle, the dot product of the two normalised vectors"
          why := "the body compares the cosine of the angle itself (the dot product divided by the lengths of the vectors as read, written as d·|d| < c·|c|·(h·h)·(e·e)); the vectors read normalised are unit vectors scaled by a factor below 1 + 2·10⁻⁶, so this equals their dot product exactly for an axis-aligned direction and to within that factor elsewhere, and it is the angle the contract's first sentence bounds"
          kind := "reading" } ]
    supersedes := none }

end TrafficSpec.Concepts.motion.heading_departs_carrier
