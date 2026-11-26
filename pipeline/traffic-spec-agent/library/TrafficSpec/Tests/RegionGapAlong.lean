import TrafficSpec.Core.Evidence.Builders
import TrafficSpec.Core.Evidence.Certificate
import TrafficSpec.Core.Evidence.TraceLint
import TrafficSpec.Core.Runtime.Manifest
import TrafficSpec.Core.Language.RuleEval
namespace TrafficSpec.Tests.RegionGapAlong
open TrafficSpec Units TrafficSpec.Semantics

-- ---------------------------------------------------------------------------------------------
-- `prim_region_gap_along`: road user 1 (half-length 2 m, half-width 1 m), region 3, carrier 2.
-- Coordinates in metres or centimetres, +x east, +y north.
-- ---------------------------------------------------------------------------------------------
def m (n : Int) : Q := metres n
def cm (n : Int) : Q := centimetres n
def east : Vec := Build.east
def body (p h : Vec) : RoadUser :=
  { track := 1, classes := some [.motorVehicle], kin := { position := some p, heading := some h, extent := some (m 2, m 1, m 1) } }
def carrier (id : RegionId) (dir : Vec) : Structure :=
  Build.lane id [(m (-200), m (-200)), (m 200, m (-200)), (m 200, m 200), (m (-200), m 200)] dir
def place (poly : List Vec) : Structure := Build.region 3 .stopLine poly
def gapIn (sts : List Structure) (u : RoadUser) : QR :=
  (Primitives.prim_region_gap_along (Primitives.Ctx.mk' [{ t := 0, users := [u], structures := sts }] {}) 1 3 2)[0]!
def gap (p h dir : Vec) (poly : List Vec) : QR := gapIn [carrier 2 dir, place poly] (body p h)
def isGap (r : QR) (q : Q) : Bool := match r with | .ok v => Q.eq v q | .error _ => false
def isWhy (r : QR) (w : UnknownReason) : Bool := match r with | .error e => e == w | .ok _ => false
def same (a b : QR) : Bool :=
  match a, b with | .ok x, .ok y => Q.eq x y | .error e, .error e' => e == e' | _, _ => false

-- a bar across the way, x from 90 to 90.2
def bar : List Vec := [(m 90, m (-9)), (cm 9020, m (-9)), (cm 9020, m 6), (m 90, m 6)]
-- abreast of the region reads zero, however far across the direction it lies
#guard isGap (gap (cm 9010, m 0) east east bar) Q.zero
#guard isGap (gap (cm 9010, m 150) east east bar) Q.zero
#guard isGap (gap (m 89, m (-180)) east east bar) Q.zero
-- ahead: the near edge minus the body's front; behind: the body's rear minus the far edge
#guard isGap (gap (m 85, m 0) east east bar) (m 3)
#guard isGap (gap (m 95, m 0) east east bar) (cm 280)
-- no lateral bound: the same gap far to the side
#guard isGap (gap (m 85, m 150) east east bar) (m 3)
-- touching intervals read zero; a body interval inside the region's reads zero, never negative
#guard isGap (gap (m 88, m 0) east east bar) Q.zero
#guard isGap (gap (cm 9220, m 0) east east bar) Q.zero
def wide : List Vec := [(m 0, m 20), (m 180, m 20), (m 180, m 30), (m 0, m 30)]
#guard isGap (gap (m 85, m 0) east east wide) Q.zero

-- ---------------------------------------------------------------------------------------------
-- The heading places the body only: the axis is the carrier's direction.
-- ---------------------------------------------------------------------------------------------
-- at 90° to the carrier the body covers [x − 1, x + 1] on it
#guard isGap (gap (m 85, m 0) Build.north east bar) (m 4)
#guard isGap (gap (m 85, m 0) Build.south east bar) (m 4)
-- at 45° it covers (2 + 1)/√2 either side, Core's micrometre-rounded root
#guard match gap (m 85, m 0) (Q.ofInt 1, Q.ofInt 1) east bar with
  | .ok v => Q.lt (cm 287) v && Q.lt v (cm 288)
  | .error _ => false
-- the same east-heading body on a north carrier: its north interval [y − 1, y + 1]
def northBar : List Vec := [(m 0, m 5), (m 180, m 5), (m 180, m 6), (m 0, m 6)]
#guard isGap (gap (m 85, cm (-150)) east Build.north northBar) (cm 550)
#guard isGap (gap (m 85, cm (-150)) Build.north Build.north northBar) (cm 450)

-- ---------------------------------------------------------------------------------------------
-- The direction's sense and scale, and the boundary's start vertex, orientation and shape
-- ---------------------------------------------------------------------------------------------
def spots : List Vec := [(m 85, m 0), (m 95, m 0), (cm 9010, m 150), (m 88, m (-3))]
#guard spots.all fun p => same (gap p east Build.west bar) (gap p east east bar)
#guard [Q.ofInt 3, Q.mk' 1 1000, Q.ofInt 250].all fun k =>
  spots.all fun p => same (gap p east (Build.scale east k) bar) (gap p east east bar) &&
    same (gap p east (Build.scale Build.west k) bar) (gap p east east bar)
-- a bow tie with the bar's vertices, and the bar reversed or rotated: the bar's value
def bowTie : List Vec := [(m 90, m (-9)), (cm 9020, m 6), (cm 9020, m (-9)), (m 90, m 6)]
#guard [bowTie, bar.reverse, bar.drop 2 ++ bar.take 2].all fun poly =>
  spots.all fun p => same (gap p east east poly) (gap p east east bar)
-- a two-vertex boundary and a single vertex are measured by their vertices
#guard isGap (gap (m 85, m 0) east east [(m 90, m (-9)), (m 90, m 6)]) (m 3)
#guard isGap (gap (m 85, m 0) east east [(m 91, m 40)]) (m 4)

-- ---------------------------------------------------------------------------------------------
-- Unknown, each by its own atom
-- ---------------------------------------------------------------------------------------------
def ahead : Vec := (m 85, m 0)
-- a region with a reference point only, an empty boundary, or none in the scene
#guard isWhy (gapIn [carrier 2 east, { id := 3, kind := .stopLine, position := some (m 90, m 0) }] (body ahead east))
  (.absentAtom "st_region_geometry")
#guard isWhy (gap ahead east east []) (.absentAtom "st_region_geometry")
#guard isWhy (gapIn [carrier 2 east] (body ahead east)) (.absentAtom "st_region_geometry")
-- a carrier with no direction, a zero direction, or no carrier
#guard isWhy (gapIn [{ carrier 2 east with lane := none }, place bar] (body ahead east)) (.absentAtom "st_lane_direction")
#guard isWhy (gap ahead east (Q.zero, Q.zero) bar) (.absentAtom "st_lane_direction")
#guard isWhy (gapIn [place bar] (body ahead east)) (.absentAtom "st_lane_direction")
-- the road user's position, heading (a zero vector included) and extent
#guard isWhy (gapIn [carrier 2 east, place bar] { body ahead east with kin := { (body ahead east).kin with position := none } })
  (.absentAtom "kin_position")
#guard isWhy (gapIn [carrier 2 east, place bar] { body ahead east with kin := { (body ahead east).kin with heading := none } })
  (.absentAtom "kin_heading")
#guard isWhy (gap ahead (Q.zero, Q.zero) east bar) (.absentAtom "kin_heading")
#guard isWhy (gapIn [carrier 2 east, place bar] { body ahead east with kin := { (body ahead east).kin with extent := none } })
  (.absentAtom "kin_extent")

-- ---------------------------------------------------------------------------------------------
-- Registration: dispatch, region argument kinds, unit, atoms read
-- ---------------------------------------------------------------------------------------------
def ctx : Primitives.Ctx := Primitives.Ctx.mk' [{ t := 0, users := [body ahead east], structures := [carrier 2 east, place bar] }] {}
#guard match Primitives.evalQ "prim_region_gap_along" ctx [.v 1, .v 3, .v 2] [] with
  | .ok a => a.size == 1 && isGap a[0]! (m 3)
  | .error _ => false
#guard match Primitives.evalQ "prim_region_gap_along" ctx [.v 1, .v 3] [] with
  | .error e => e == .malformed "arity prim_region_gap_along"
  | .ok _ => false
#guard TraceLint.regionArgKinds.lookup ("prim_region_gap_along", 2) = some (some TraceLint.directionKinds)
#guard TraceLint.regionArgKinds.lookup ("prim_region_gap_along", 1) = some none
#guard Dimensions.ofPrimitive.lookup "prim_region_gap_along" = some (some ⟨1, 0, 0, 0⟩, [])
def X : Arg := .var "x"
def gapTerm : Term := .quantity "prim_region_gap_along" [X, .var "r", .var "l"] []
#guard let ids := formulaAtomIds [.cmp gapTerm .ge (.param "p.gap")]
  ["kin.position", "kin.heading", "kin.extent", "st.lane_direction", "st.region_geometry"].all ids.contains
def env : DimEnv := DimCheck.envOf { params := [{ name := "p.gap", value := m 3, unit := .metre }] } []
#guard (DimCheck.termDim env gapTerm).toOption == some Dim.length

end TrafficSpec.Tests.RegionGapAlong
