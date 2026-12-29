/-
  NRS_484B_400_2a — NRS-484B-400-2a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): If the driver of a vehicle
    s2 (trigger): intends to turn
    s3 (trigger): at an intersection
    s4 (boilerplate): and:
    s5 (boilerplate): 2.
    s6 (condition): Both intersecting highways are two-directional:
    s7 (boilerplate): (a)
    s8 (obligation): The approach for a left turn must be made in that portion of the right half of the highway nearest the centerline thereof;

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['st.intersection', 'rel.occupies', 'st.lane_enters', 'st.lane', 'st.roadway', 'st.travel_region'], derived []
    s6: atoms ['st.highway', 'st.on_way', 'st.median_or_divider', 'st.one_way_roadway', 'st.intersection'], derived []
    s8: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.lane', 'st.roadway', 'st.travel_region', 'st.lane_adjacency', 'st.lane_direction', 'st.highway', 'st.on_way', 'st.centre_line', 'st.region_geometry', 'prim.region_lateral_offset', 'prim.region_gap_along', 'kin.position', 'kin.heading', 'kin.extent', 'kin.path_length'], derived []

  How each span is written:
    s1: `ru_aggregate x "DEF-NRS-484A-320::vehicle"` (the record's observable reading: the vehicle's
        conduct, whoever drives it).
    s2+s3: an intersection j (quantifier over `intersection`) that x enters here —
        `rises (rel_occupies x j)`: its footprint overlaps j here and did not at the observation
        before — with `intent int.turn_left x j` declared at this observation.
    s6: j lies on two distinct highways (`st_on_way j h1`, `st_on_way j h2`, `not (same h1 h2)`), and
        every highway h j lies on is two-directional: no `median_or_divider` and no `one_way_roadway`
        lies on h (`st_on_way m h`, `st_on_way w h`).
    s8: the obligation selects j again with the applicability's whole selection (entry, intention,
        two-directional highways) and reads, through `since`, the observation before the entry:
        `since (rel_occupies x j) (not (rel_occupies x j) ∧ portion ∧ stretch)` holds exactly where
        `portion ∧ stretch` held at the last observation before x's continuing occupancy of j began,
        i.e. the observation before the entry.
        The centre line read through a carrier c (`rightHalf c`): the centre lines cl
        (`centre_line`) lying (`st_on_way cl h`) on a highway h that c lies on (`st_on_way c h`) and
        abreast of x along c (`prim_region_gap_along x cl c` = 0 m; the primitive reads x's position,
        heading and extent, cl's boundary and c's designated direction); of them the nearest, whose
        `abs (prim_region_lateral_offset x cl)` is `le` that of every such abreast centre line. For
        every nearest one, x does not occupy it (`rel_occupies x cl` false) and it lies on x's left
        (`prim_region_lateral_offset x cl` > 0 m). Where no centre line is recorded abreast of x
        along c, it is undefined through c (`definedWhen`): unknown, never compliant.
        (A) `portion`, at the observation before the entry:
        (1) some approach carrier c of j that x occupies — over `travel_region`, taken lane first:
            `rel_occupies x c ∧ st_lane_enters c j ∧ (st_lane c ∨ (st_roadway c ∧ no lane x occupies
            enters j))`; a shoulder or bicycle lane or path is neither `st_lane` nor `st_roadway`, so
            it is no carrier of the portion;
        (2) every lane l x occupies that enters j has `st_lane_adjacency` ordinal 1, written as the
            record states it: no lane n is l's neighbour of the same direction on its left
            (`st_lane_adjacency l left n` false for every lane n); it is unknown where neither the
            neighbour nor the ordinal is observed;
        (3) for every approach carrier c of (1), `rightHalf c`.
        (B) `stretch`, also at the observation before the entry: no observation t, back through
        observations at which x occupied no intersection (`since`, whose left operand is "x occupies
        no intersection" — `forallRegion intersection i (not (rel_occupies x i))` — and whose right
        operand requires the same at t), from which x occupies j at some observation within
        `p.turn_approach_distance` of path ahead (`within .path … "x"`, the path window read from
        `kin_path_length`), at which x was not in the portion (`portion'`): (2') every lane x
        occupies has no left neighbour of its direction, and (3') `rightHalf c` for every position
        carrier c — every lane x occupies, or, only where x occupies no lane, every roadway it
        occupies. `since` reads only the recording, so the stretch is cut at the trace's first
        observation. The record's "where x occupied a lane or a roadway" is not written as a
        separate guard: where x occupies neither, (2') and (3') range over nothing and hold, so the
        guard decides nothing the formula does not already decide.
        The duty is owed through every carrier: (2), (3), (2') and (3') are universal over them.
    No choice beyond the record's: the record fixes the observations judged, the carriers (lane
    first), the ordinal, the nearest centre line abreast of x and the side read across x's heading.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_400_2a

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pTurnApproachDistance : Term := .param "p.turn_approach_distance"

def zeroMetres : Term := .lit Q.zero .metre

def vJ : Arg := .var "j"

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] []

/-- x's footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vX, .var r] []

/-- Carrier `c` enters the intersection j. -/
def enters (c : String) : Formula := .atom "st_lane_enters" [.var c, vJ] []

/-- s3: x enters j here (its footprint overlaps j here and did not at the observation before). -/
def entersJ : Formula := .rises (occ "j")

/-- s2: the declared intention to turn left at j, current here. -/
def intendsLeft : Formula := .intent "int.turn_left" vX vJ

/-- s6: j lies on two distinct highways, and every highway j lies on is two-directional: no median
    or divider and no one-way roadway lies on it. -/
def bothTwoDirectional : Formula :=
  .and
    (.existsRegion (.lit "highway") "h1"
      (.existsRegion (.lit "highway") "h2"
        (.and (.atom "st_on_way" [vJ, .var "h1"] [])
          (.and (.atom "st_on_way" [vJ, .var "h2"] [])
            (.not (.same (.var "h1") (.var "h2")))))))
    (.forallRegion (.lit "highway") "h"
      (.implies (.atom "st_on_way" [vJ, .var "h"] [])
        (.and
          (.forallRegion (.lit "median_or_divider") "m"
            (.not (.atom "st_on_way" [.var "m", .var "h"] [])))
          (.forallRegion (.lit "one_way_roadway") "w"
            (.not (.atom "st_on_way" [.var "w", .var "h"] []))))))

/-- The whole selection of j: x enters it here, intends to turn left at it, and it joins
    two-directional highways only. -/
def selection : Formula := .and entersJ (.and intendsLeft bothTwoDirectional)

/-- Some lane x occupies enters j. -/
def occupiesLaneEnteringJ : Formula :=
  .existsRegion (.lit "lane") "l0" (.and (occ "l0") (enters "l0"))

/-- `c` is an approach carrier of j x occupies, taken lane first. -/
def approachCarrier (c : String) : Formula :=
  .and (occ c)
    (.and (enters c)
      (.or (.atom "st_lane" [.var c] [])
        (.and (.atom "st_roadway" [.var c] []) (.not occupiesLaneEnteringJ))))

/-- Centre line `cl` lies on a highway `h` that carrier `c` lies on, and is abreast of x along `c`:
    the intervals x's body and cl's boundary cover on c's designated direction share a point. -/
def centreAbreast (c h cl : String) : Formula :=
  .and (.atom "st_on_way" [.var c, .var h] [])
    (.and (.atom "st_on_way" [.var cl, .var h] [])
      (.cmp (.quantity "prim_region_gap_along" [vX, .var cl, .var c] []) .eq zeroMetres))

/-- Centre line `cl` lies on some highway carrier `c` lies on and is abreast of x along `c`. -/
def abreast (c h cl : String) : Formula :=
  .existsRegion (.lit "highway") h (centreAbreast c h cl)

/-- The lateral offset of region `r` from x (m, left positive). -/
def offset (r : String) : Term := .quantity "prim_region_lateral_offset" [vX, .var r] []

/-- `cl` is the nearest centre line abreast of x along `c`: abreast, and its lateral offset's
    magnitude no greater than that of every centre line abreast of x along `c`. -/
def nearest (c cl : String) : Formula :=
  .and (abreast c ("hn_" ++ c) cl)
    (.forallRegion (.lit "centre_line") ("clo_" ++ c)
      (.implies (abreast c ("ho_" ++ c) ("clo_" ++ c))
        (.cmp (.abs (offset cl)) .le (.abs (offset ("clo_" ++ c))))))

/-- s8: through carrier `c`, x's body lies wholly on the right of the nearest centre line abreast of
    it (x does not occupy it, and it lies on x's left); undefined where none is recorded abreast. -/
def rightHalf (c : String) : Formula :=
  .definedWhen
    (.existsRegion (.lit "centre_line") ("cla_" ++ c) (abreast c ("ha_" ++ c) ("cla_" ++ c)))
    (.forallRegion (.lit "centre_line") ("cln_" ++ c)
      (.implies (nearest c ("cln_" ++ c))
        (.and (.not (occ ("cln_" ++ c)))
          (.cmp (offset ("cln_" ++ c)) .gt zeroMetres))))

/-- s8 (A): x in the portion of the right half of its approach highway nearest the centre line. -/
def portion : Formula :=
  .and
    -- (1) an approach carrier of j, lane first
    (.existsRegion (.lit "travel_region") "c" (approachCarrier "c"))
    (.and
      -- (2) every lane x occupies that enters j is the lane of ordinal 1: the first from the left,
      --     no lane of its direction lying beside it on its left
      (.forallRegion (.lit "lane") "l"
        (.implies (.and (occ "l") (enters "l"))
          (.forallRegion (.lit "lane") "n"
            (.not (.atom "st_lane_adjacency" [.var "l", .lit "left", .var "n"] [])))))
      -- (3) through every approach carrier, x's body lies wholly in the right half of the highway
      (.forallRegion (.lit "travel_region") "c2"
        (.implies (approachCarrier "c2") (rightHalf "c2"))))

/-- `c` is a position carrier of x: a lane x occupies, or, only where x occupies no lane, a roadway
    x occupies. -/
def positionCarrier (c : String) : Formula :=
  .and (occ c)
    (.or (.atom "st_lane" [.var c] [])
      (.and (.atom "st_roadway" [.var c] [])
        (.not (.existsRegion (.lit "lane") "l3" (occ "l3")))))

/-- s8 (B): x in the portion at an observation of the approach stretch: (2') every lane x occupies
    has no left neighbour of its direction, and (3') x lies wholly in the right half through every
    position carrier. -/
def portionAlong : Formula :=
  .and
    (.forallRegion (.lit "lane") "l2"
      (.implies (occ "l2")
        (.forallRegion (.lit "lane") "n2"
          (.not (.atom "st_lane_adjacency" [.var "l2", .lit "left", .var "n2"] [])))))
    (.forallRegion (.lit "travel_region") "c3"
      (.implies (positionCarrier "c3") (rightHalf "c3")))

/-- x occupies no intersection. -/
def noIntersection : Formula :=
  .forallRegion (.lit "intersection") "i" (.not (occ "i"))

/-- s8 (B): read at the observation before the entry: no observation of the approach stretch — back
    through observations at which x occupied no intersection, from which x occupies j within
    p.turn_approach_distance of path ahead — at which x was not in the portion. -/
def stretch : Formula :=
  .not (.since noIntersection
    (.and noIntersection
      (.and (.within .path pTurnApproachDistance "x" (occ "j")) (.not portionAlong))))

/-- Applicability: s2 (trigger): intends to turn; s3 (trigger): at an intersection; s6 (condition): Both intersecting highways are two-directional: -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "j" selection

/-- Obligation: s8 (obligation): The approach for a left turn must be made in that portion of the right half of the highway nearest the centerline thereof;
    read at the observation before the entry into j, and over the approach stretch behind it. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "j"
    (.implies selection
      (.since (occ "j") (.and (.not (occ "j")) (.and portion stretch))))

def rule : Rule :=
  { id := "NRS_484B_400_2a"
    laws := ["NRS-484B-400-2a"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.turn_left"]
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_400_2a
