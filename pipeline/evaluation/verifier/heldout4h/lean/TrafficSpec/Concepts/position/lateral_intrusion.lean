/-
  drv.position.lateral_intrusion — The distance (m) by which road user u's body reaches across the boundary of region r lying beside it, measured across u's heading: half of u's full width (kin.extent, width) less the magnitude of the lateral offset of r from u's reference point (prim.region_lateral_offset). Positive where the side of u's body, taken as the line parallel to u's heading at half its width from its reference point, lies past r's boundary point nearest the reference point; zero or negative where it stops short, the magnitude of a negative value being the lateral clearance between that side and r. Where u's reference point lies inside r the offset is zero and the value is half u's width. Undefined where the lateral offset is undefined; unknown where u's position, heading or width, or r's boundary, is unobserved. Not denoted: the reach of the body's corners or of its front or rear (the side is read abeam the reference point only), on which side r lies, whether u occupies a lane or which one, or how long u has reached so.

  THE READING (the blueprint's; the session records here, per element, how the contract's words are
  written, and every choice the contract did not dictate).

  Elements (contract words → atoms, concepts):
    half of u's full width (kin.extent, width): atoms ['kin.extent'], concepts []
    the magnitude of the lateral offset of r from u's reference point (prim.region_lateral_offset): atoms ['prim.region_lateral_offset'], concepts []

  Literals the contract states (declared; written through a `Units` constructor):
    2 ratio — geometric constant: the full width that kin.extent reads is divided by it to give the distance from the reference point to the body's side

  Written: `kin_extent u "width"` (the full width) divided by the declared literal 2, less
  `|prim_region_lateral_offset u r|`. The primitive's undefined and unknown cases (position,
  heading, boundary absent) and kin.extent's unknown pass through the arithmetic unchanged. No
  choice was left open: no narrowing.

  No magnitude below is this file's own: parameters are formals the caller fills.
-/
import TrafficSpec.Core.Language.Concept

namespace TrafficSpec.Concepts.position.lateral_intrusion

/-- The formal arguments, as `Arg`s (a literal formal is written `.var` and filled by the caller). -/
def aU : Arg := .var "u"
def aR : Arg := .var "r"

/-- u's full width, as kin.extent reads it (m). -/
def fullWidth : Term := .measure "kin_extent" [aU, .lit "width"]

/-- The declared geometric constant 2 (ratio). -/
def two : Term := .lit (Units.ratio 2 1) .ratio

/-- The signed lateral offset of r from u's reference point (m, left positive). -/
def offset : Term := .quantity "prim_region_lateral_offset" [aU, aR] []

/-- Half u's full width less the magnitude of the lateral offset of r. -/
def body : Term := .sub (.div fullWidth two) (.abs offset)

def concept : Concept :=
  { id := "drv.position.lateral_intrusion"
    contract := "The distance (m) by which road user u's body reaches across the boundary of region r lying beside it, measured across u's heading: half of u's full width (kin.extent, width) less the magnitude of the lateral offset of r from u's reference point (prim.region_lateral_offset). Positive where the side of u's body, taken as the line parallel to u's heading at half its width from its reference point, lies past r's boundary point nearest the reference point; zero or negative where it stops short, the magnitude of a negative value being the lateral clearance between that side and r. Where u's reference point lies inside r the offset is zero and the value is half u's width. Undefined where the lateral offset is undefined; unknown where u's position, heading or width, or r's boundary, is unobserved. Not denoted: the reach of the body's corners or of its front or rear (the side is read abeam the reference point only), on which side r lies, whether u occupies a lane or which one, or how long u has reached so."
    definition := none
    args := [("u", .track), ("r", .region)]
    params := []
    body := .quantity body
    residues := []  -- the record's, verbatim; not yours to change
    narrowings := []  -- one { span := "<words of the contract>", why := "<why>", kind := "reading" } per reading you chose that the contract leaves open, explained in the header
    supersedes := none }

end TrafficSpec.Concepts.position.lateral_intrusion
