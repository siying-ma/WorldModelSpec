/-
  drv.road.opposed_directions — Carriers a and b have opposite designated directions at the observation: the cosine of the angle between their designated directions (st.lane_direction, each read normalised) is below the negative of opposition_tolerance, the cosine of the largest angle off exactly opposed at which two directions still count as opposite (a ratio between -1 and 1). It is computed as the sum of the products of the two directions' x components and y components, compared with the negative of opposition_tolerance. Unknown where either carrier has no designated direction. Not denoted: the headings or the motion of road users on the carriers (rel.oncoming); whether the carriers lie on one way or enter one intersection, which a caller states with its own relations; carriers that meet at an angle, which are not opposite.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    their designated directions (st.lane_direction, each read normalised): atoms ['st.lane_direction'], concepts []

  Writing: each carrier's direction is read through `st_lane_direction [r, "x"|"y"]` (Core reads
  it normalised to a unit vector); the cosine is `ax·bx + ay·by`, compared `lt` with
  `-opposition_tolerance`: "below" is read as strictly below, the comparison the contract states.
  An absent direction leaves the product unknown, so the concept is unknown there, as the contract
  says. No choice beyond the contract's words was needed; no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.road.opposed_directions

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aA : Arg := .var "a"
def aB : Arg := .var "b"

/-- The formal parameters, as `Term`s; no value of any of them lives in this file. -/
def pOppositionTolerance : Term := .param "opposition_tolerance"

/-- A component (`"x"` or `"y"`) of a carrier's designated direction, read normalised. -/
def dir (r : Arg) (k : String) : Term := .measure "st_lane_direction" [r, .lit k]

/-- The cosine of the angle between the two designated directions: the sum of the products of
    their x components and of their y components. -/
def cosine : Term :=
  .add (.mul (dir aA "x") (dir aB "x")) (.mul (dir aA "y") (dir aB "y"))

/-- The cosine is below the negative of `opposition_tolerance` (strictly, as "below" says). Either
    direction absent leaves a factor unknown, so the comparison is unknown there. -/
def body : Formula := .cmp cosine .lt (.neg pOppositionTolerance)

def concept : Concept :=
  { id := "drv.road.opposed_directions"
    contract := "Carriers a and b have opposite designated directions at the observation: the cosine of the angle between their designated directions (st.lane_direction, each read normalised) is below the negative of opposition_tolerance, the cosine of the largest angle off exactly opposed at which two directions still count as opposite (a ratio between -1 and 1). It is computed as the sum of the products of the two directions' x components and y components, compared with the negative of opposition_tolerance. Unknown where either carrier has no designated direction. Not denoted: the headings or the motion of road users on the carriers (rel.oncoming); whether the carriers lie on one way or enter one intersection, which a caller states with its own relations; carriers that meet at an angle, which are not opposite."
    definition := none
    args := [("a", .region), ("b", .region)]
    params := [⟨"opposition_tolerance", .ratio⟩]
    body := .formula body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.road.opposed_directions
