/-
  LVMC_11_52_060 — LVMC-11-52-060

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (condition): In no case
    s2 (subject): shall any part of any vehicle, part of the load of such vehicle or trailer attached to such vehicle
    s3 (obligation): project into the street more than fifteen feet measured on a line at right angles to the curb

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.aggregate=DEF-LVMC-11-02-170::trailer', 'kin.extent'], derived []
    s3: atoms ['kin.position', 'kin.heading', 'kin.extent', 'st.road_edge', 'st.region_geometry', 'st.highway', 'st.on_way', 'st.lane', 'st.lane_direction'], derived ['drv.motion.at_rest']

  Literals the text states (each written through its Units constructor):
    s3: 15 ft — fifteen feet

  How each span is written:
    s1 — a residue (the node's): no formula.
    s2 — the class of `s`: membership of either admitted aggregate (`ru_aggregate` with the
         aggregate id), joined by `or`. "any part of the vehicle / its load / its trailer" is the
         tracked outline, read through `kin_extent` (full length and width) in the reach below.
    s3 — applicability: `s` at rest (`drv_motion_at_rest`, `p.halt_speed_tolerance`) and some road
         edge `e` lying on a highway (`st_on_way` to a `highway` region) whose ground distance from
         s's body (`st_region_geometry_distance`) is at most `p.curb_standing_reach` and is no
         greater than that of any road edge of the scene (the nearest).
         obligation: for that same selection of `e` (written again in full), some highway `h` that
         `e` lies on and some lane `c` lying on `h` nearest s's body among the lanes of `h` give a
         reach R at most fifteen feet, where, with u the lane's direction (`st_lane_direction`,
         normalised), r0 the edge's reference point and q the lane's (`st_region_geometry`),
         σ = +1 where cross(q − r0, u) > 0 and −1 otherwise,
         R = σ·cross(P − r0, u) + (L/2)|cross(H, u)| + (W/2)|dot(H, u)|.
         To avoid a literal other than the text's, the comparison is written doubled:
         2σ·cross(P − r0, u) + L|cross(H, u)| + W|dot(H, u)| ≤ 15 ft + 15 ft (L, W the full
         extents `kin_extent`, which are twice the half-extents).
         The choice of h and c is existential (the record: violated where R exceeds 15 ft for
         every such choice of c); the nearest edge is quantified universally, so where two edges
         are equally near, the duty is judged from each.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_060

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCurbStandingReach : Term := .param "p.curb_standing_reach"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's literal: fifteen feet. -/
def fifteenFeet : Term := .lit (Units.feet 15) .metre

/-- Ground distance from s's body outline to region `r`. -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- A component of a region's reference point. -/
def refPt (r : String) (k : String) : Term := .measure "st_region_geometry" [.var r, .lit k]

/-- A component of a lane's designated direction (normalised). -/
def dirOf (c : String) (k : String) : Term := .measure "st_lane_direction" [.var c, .lit k]

/-- A component of s's position and heading (normalised). -/
def posS (k : String) : Term := .measure "kin_position" [vS, .lit k]
def hdgS (k : String) : Term := .measure "kin_heading" [vS, .lit k]

/-- s's full length and width. -/
def lengthS : Term := .measure "kin_extent" [vS, .lit "length"]
def widthS : Term := .measure "kin_extent" [vS, .lit "width"]

/-- cross(a, b) = a.x·b.y − a.y·b.x. -/
def cross (ax ay bx bY : Term) : Term := .sub (.mul ax bY) (.mul ay bx)

/-- cross(P − r0, u), P the position of s, r0 the reference point of edge `e`, u the direction of lane `c`. -/
def crossPU (e c : String) : Term :=
  cross (.sub (posS "x") (refPt e "x")) (.sub (posS "y") (refPt e "y")) (dirOf c "x") (dirOf c "y")

/-- cross(q − r0, u), q the reference point of lane `c`: the street side of the curb line. -/
def crossQU (e c : String) : Term :=
  cross (.sub (refPt c "x") (refPt e "x")) (.sub (refPt c "y") (refPt e "y")) (dirOf c "x") (dirOf c "y")

/-- σ·cross(P − r0, u): the signed offset of s's reference point from the curb line toward the street. -/
def signedOffset (e c : String) : Term :=
  .cond (.cmp (crossQU e c) .gt zeroMetres) (crossPU e c) (.neg (crossPU e c))

/-- Twice the reach R of s's outline beyond the curb line of `e`, at right angles to the axis of `c`. -/
def twiceReach (e c : String) : Term :=
  .add (.add (signedOffset e c) (signedOffset e c))
    (.add (.mul lengthS (.abs (cross (hdgS "x") (hdgS "y") (dirOf c "x") (dirOf c "y"))))
          (.mul widthS (.abs (.add (.mul (hdgS "x") (dirOf c "x")) (.mul (hdgS "y") (dirOf c "y"))))))

/-- The selection of the curb s stands at: road edge `e` lies on some highway, lies within
    `p.curb_standing_reach` of s's body, and no road edge of the scene is nearer. -/
def curbOf (e : String) : Formula :=
  .and (.existsRegion (.lit "highway") "h0" (.atom "st_on_way" [.var e, .var "h0"] []))
    (.and (.cmp (distTo e) .le pCurbStandingReach)
      (.forallRegion (.lit "road_edge") "e2" (.cmp (distTo e) .le (distTo "e2"))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle, ru.aggregate=DEF-LVMC-11-02-170::trailer -/
def clsS : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])
      (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-170::trailer"] [])

/-- Applicability: s at rest, standing at its nearest road edge (s3's narrowing, the record's). -/
def applicability : Formula :=
  .and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.existsRegion (.lit "road_edge") "e" (curbOf "e"))

/-- Lane `c` lies on highway `h` and no lane of `h` is nearer s's body. -/
def nearestLaneOf (c h : String) : Formula :=
  .and (.atom "st_on_way" [.var c, .var h] [])
    (.forallRegion (.lit "lane") "c2"
      (.implies (.atom "st_on_way" [.var "c2", .var h] []) (.cmp (distTo c) .le (distTo "c2"))))

/-- Obligation: s3 (obligation): project into the street more than fifteen feet measured on a line at right angles to the curb -/
def obligation : Formula :=
  .forallRegion (.lit "road_edge") "e"
    (.implies (curbOf "e")
      (.existsRegion (.lit "highway") "h"
        (.and (.atom "st_on_way" [.var "e", .var "h"] [])
          (.existsRegion (.lit "lane") "c"
            (.and (nearestLaneOf "c" "h")
              (.cmp (twiceReach "e" "c") .le (.add fifteenFeet fifteenFeet)))))))

def rule : Rule :=
  { id := "LVMC_11_52_060"
    laws := ["LVMC-11-52-060"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["'In no case' states that no exception relieves the duty; the duty is the same with or without these words."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_060
