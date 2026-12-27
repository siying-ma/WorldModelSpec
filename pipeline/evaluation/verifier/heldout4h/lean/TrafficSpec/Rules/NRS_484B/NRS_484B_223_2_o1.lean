/-
  NRS_484B_223_2_o1 — NRS-484B-223-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 2.
    s2 (trigger): Upon a highway which has been divided into three clearly marked lanes,
    s3 (subject): a vehicle
    s4 (obligation): must not be driven in the extreme left lane at any time.
    s5 (sibling): A vehicle
    s6 (sibling): on such a highway
    s7 (sibling): must not be driven in the center lane
    s8 (boilerplate): except:
    s9 (sibling): (a) When overtaking and passing another vehicle
    s10 (sibling): where the highway is clearly visible
    s11 (sibling): and the center lane is clear of traffic for a safe distance;
    s12 (sibling): (b) In preparation for a left turn;
    s13 (boilerplate): or
    s14 (sibling): (c) When the center lane is allocated exclusively to traffic moving in the direction in which the vehicle is proceeding
    s15 (sibling): and a sign is posted to give notice of such allocation.

  Elements (span → atoms, derived):
    s2: atoms ['st.highway', 'st.on_way', 'rel.occupies', 'st.lane', 'st.lane_marking', 'prim.region_gap_along'], derived []
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['prim.region_lateral_offset', 'rel.occupies', 'st.lane'], derived ['drv.motion.at_rest']

  How each span is written:
    One selection `place h c a b d` is stated once and read twice: the applicability is "some
    highway h, lane c and lanes a, b, d satisfy it"; the obligation is "for every h, c, a, b, d that
    satisfy it, s is not driven in a" (rule 3c: the whole selection restated).
    s2: h is a highway (quantifier kind `highway`); c is a lane (kind `lane`) s occupies
      (rel.occupies), lying on h (st.on_way), in which s's reference point lies
      (prim.region_lateral_offset of c equal to zero). a, b, d are lanes lying on h, each abreast of
      s's body along c's direction (prim.region_gap_along(s, ·, c) equal to zero), strictly ordered
      by their lateral offsets from s (a > b > d, left positive: a leftmost, so pairwise distinct);
      every lane lying on h abreast of s's body along c is one of them (`same`): exactly three, by
      structure, no count literal. Clearly marked: the side a shares with b and the side b shares
      with d each carry a painted marking (st.lane_marking type broken, solid, double_solid,
      solid_broken or dotted), read on the left lane's record of its right side (the shared side as
      the lane to its left records it).
    s3: class of s, the vehicle aggregate (ru.aggregate).
    s4: driven in the extreme left lane: s not at rest (drv.motion.at_rest, p.halt_speed_tolerance)
      while its reference point lies in a (lateral offset zero) and b and d both lie to its right
      (lateral offsets negative). "at any time": no exception, judged at every observation.
  No narrowing is declared: every choice above is the record's own wording.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_223_2_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The admitted aggregate of the node's claim (s3). -/
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"

/-- Footprint overlap (rel.occupies). -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []
/-- Region `r` lies on way `h` (st.on_way). -/
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []

/-- The signed lateral offset of region `r` from s (prim.region_lateral_offset, left positive). -/
def off (r : String) : Term := .quantity "prim_region_lateral_offset" [vS, .var r] []

/-- s's reference point lies in region `r`: its lateral offset is zero. -/
def refIn (r : String) : Formula := .cmp (off r) .eq zeroMetres

/-- Region `r` lies abreast of s's body along carrier `c`'s direction (prim.region_gap_along zero). -/
def abreast (r c : String) : Formula :=
  .cmp (.quantity "prim_region_gap_along" [vS, .var r, .var c] []) .eq zeroMetres

/-- The right side of lane `r` carries a painted marking (st.lane_marking). -/
def paintedRight (r : String) : Formula :=
  .or (.atom "st_lane_marking" [.var r, .lit "right", .lit "broken"] [])
   (.or (.atom "st_lane_marking" [.var r, .lit "right", .lit "solid"] [])
    (.or (.atom "st_lane_marking" [.var r, .lit "right", .lit "double_solid"] [])
     (.or (.atom "st_lane_marking" [.var r, .lit "right", .lit "solid_broken"] [])
          (.atom "st_lane_marking" [.var r, .lit "right", .lit "dotted"] []))))

/-- s2: exactly three lanes a, b, d (left to right) lying on `h` are abreast of s's body along
    carrier `c`, and the sides they share are painted. -/
def threeLanes (h c a b d : String) : Formula :=
  .and (onWay a h)
   (.and (onWay b h)
    (.and (onWay d h)
     (.and (abreast a c)
      (.and (abreast b c)
       (.and (abreast d c)
        (.and (.cmp (off a) .gt (off b))
         (.and (.cmp (off b) .gt (off d))
          (.and (.forallRegion (.lit "lane") "e"
                   (.implies (.and (onWay "e" h) (abreast "e" c))
                     (.or (.same (.var "e") (.var a))
                       (.or (.same (.var "e") (.var b)) (.same (.var "e") (.var d))))))
           (.and (paintedRight a) (paintedRight b))))))))))

/-- s2: s is on lane `c` lying on highway `h`, its reference point in `c`, and the three lanes
    a, b, d of h lie abreast of it. -/
def place (h c a b d : String) : Formula :=
  .and (occ c) (.and (onWay c h) (.and (refIn c) (threeLanes h c a b d)))

/-- s4: s is driven in the extreme left lane `a` of the three: not at rest, its reference point in
    `a`, and `b` and `d` both to its right. -/
def drivenLeft (a b d : String) : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
   (.and (refIn a)
    (.and (.cmp (off b) .lt zeroMetres) (.cmp (off d) .lt zeroMetres)))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit aggVehicle] []

/-- Applicability: s2 (trigger): Upon a highway which has been divided into three clearly marked lanes, -/
def applicability : Formula :=
  .existsRegion (.lit "highway") "h"
   (.existsRegion (.lit "lane") "c"
    (.existsRegion (.lit "lane") "a"
     (.existsRegion (.lit "lane") "b"
      (.existsRegion (.lit "lane") "d" (place "h" "c" "a" "b" "d")))))

/-- Obligation: s4 (obligation): must not be driven in the extreme left lane at any time. -/
def obligation : Formula :=
  .forallRegion (.lit "highway") "h"
   (.forallRegion (.lit "lane") "c"
    (.forallRegion (.lit "lane") "a"
     (.forallRegion (.lit "lane") "b"
      (.forallRegion (.lit "lane") "d"
        (.implies (place "h" "c" "a" "b" "d") (.not (drivenLeft "a" "b" "d")))))))

def rule : Rule :=
  { id := "NRS_484B_223_2_o1"
    laws := ["NRS-484B-223-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_223_2_o1
