/-
  NRS_484B_227_1_o2 — NRS-484B-227-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): Every vehicle
    s3 (trigger): driven upon a divided highway
    s4 (sibling): must be driven only upon the right-hand roadway
    s5 (obligation): and must not be driven over, across or within any dividing space, barrier or section
    s6 (sibling): or make any left turn, semicircular turn or U-turn,
    s7 (exception): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority.

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['rel.occupies', 'st.roadway', 'st.lane', 'st.highway', 'st.on_way', 'st.median_or_divider'], derived []
    s5: atoms ['rel.occupies', 'st.median_or_divider', 'st.highway', 'st.on_way', 'st.lane', 'st.roadway', 'st.lane_direction', 'prim.region_gap_along', 'st.region_geometry', 'kin.position', 'kin.heading', 'kin.extent', 'st.intersection'], derived []
    s7: atoms ['st.median_or_divider', 'st.intersection', 'rel.occupies', 'st.lane', 'st.roadway'], derived ['drv.motion.turning', 'drv.motion.heading_departs_carrier']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_227_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pSameDirectionTolerance : Term := .param "p.same_direction_tolerance"
def pTurnHeadingCos : Term := .param "p.turn_heading_cos"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    s2: `ru_aggregate x "DEF-NRS-484A-320::vehicle"`.
    s3: a highway `h` on which (`st_on_way`) some median or divider region lies (the divided
        highway), and x's footprint overlaps (`rel_occupies`) a lane, a roadway or a median or
        divider region lying on `h`. `st.highway`, `st.lane`, `st.roadway`, `st.median_or_divider`
        are the kinds of the region quantifiers.
    s7 (lifts_duty): in the applicability, negated: x's footprint overlaps an intersection, or a
        median or divider region carrying the opening attribute (`st_median_or_divider_opening`).
        Since the opening is a property of a median region itself, the obligation's median
        quantifier also carries it, negated, per region (rule 3c).
    s7 (the passage, `inPassage`): x is turning (`drv_motion_turning x` with
        p.yaw_rate_resolution), or its heading lies across the carrier it occupies
        (`acrossCarrier`: `drv_motion_heading_departs_carrier x c` with p.turn_heading_cos and not
        with its negative), the carrier being a lane x overlaps or, where x overlaps no lane, a
        roadway it overlaps (the record states no highway for this carrier, so none is required).
    s5: condition (1), `withinH`, is broken for the selected `h` where x's footprint overlaps a
        median or divider region `d` lying on `h` that carries no opening attribute and
        `since [occ d ∨ inPassage] [throughOpening]` does not hold: the overlap does not continue
        a passage through an opening or at an intersection. The selection of `h` is written
        again as: a median or divider region lies on `h`; its occupancy disjunct (x overlaps a
        lane, a roadway or a median lying on `h`) is implied by x overlapping the median `d`
        lying on `h`, so it is not restated (written out, its lane and roadway leaves could never
        move the obligation, and the gate returned VACUOUS on them).
        Condition (2), `acrossH`, for the same `h`: some median or divider region `d` lying on `h`
        with no opening attribute, some carrier `c2` x occupies now (a lane lying on `h` it
        overlaps, or a roadway lying on `h` it overlaps while it overlaps no lane lying on `h`:
        the lane-first guard `noLaneOnH`), and some lane or roadway `c1` lying on `h` whose
        designated direction is opposed to `c2`'s (`opposed`: the dot product of the two
        `st_lane_direction` vectors, each read normalised by Core, below
        `-p.same_direction_tolerance`) and that x does not overlap now, with
        `since [no intersection or opening overlapped, c1 not overlapped, abreast of d]
               [c1 occupied as a carrier (a lane; a roadway with the lane-first guard), c2 not
                overlapped, abreast of d]`.
        Abreast of `d` (`abreast`): for some lane or roadway `c3` lying on `h`,
        `prim_region_gap_along x d c3` is zero (the primitive reads x's position, heading and
        extent and d's boundary, `st.region_geometry`). The opening/intersection test inside the
        `since` is the s7 formula `throughOpening`. The obligation is: for every highway `h` on
        which a median or divider region lies, neither (1) is broken nor (2).
  No choice beyond the record's was made; no narrowing is declared.
-/

def vH : Arg := .var "h"

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] []

/-- x occupies region `v`. -/
def occ (v : String) : Formula := .atom "rel_occupies" [vX, .var v] []

/-- Region `v` lies on the highway `h`. -/
def onH (v : String) : Formula := .atom "st_on_way" [.var v, vH] []

/-- s3 for the highway `h`: a median or divider region lies on it, and x's footprint overlaps a
    lane, a roadway or a median or divider region lying on it. -/
def onDividedH : Formula :=
  .and (.existsRegion (.lit "median_or_divider") "dv" (onH "dv"))
    (.or (.existsRegion (.lit "lane") "l" (.and (onH "l") (occ "l")))
      (.or (.existsRegion (.lit "roadway") "r" (.and (onH "r") (occ "r")))
        (.existsRegion (.lit "median_or_divider") "mo" (.and (onH "mo") (occ "mo")))))

/-- s7: x's footprint overlaps an intersection, or a median or divider region carrying the
    opening attribute. -/
def throughOpening : Formula :=
  .or (.existsRegion (.lit "intersection") "i" (occ "i"))
    (.existsRegion (.lit "median_or_divider") "o"
      (.and (occ "o") (.atom "st_median_or_divider_opening" [.var "o"] [])))

/-- Applicability: s3 (trigger): driven upon a divided highway; s7 (exception, lifts_duty: negated): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority. -/
def applicability : Formula :=
  .and (.existsRegion (.lit "highway") "h" onDividedH) (.not throughOpening)

/-- Median or divider region `v` carries no opening attribute. -/
def solid (v : String) : Formula := .not (.atom "st_median_or_divider_opening" [.var v] [])

/-- x's heading lies across carrier `v`: it departs from `v`'s direction with p.turn_heading_cos
    and not with its negative (neither along nor against it). -/
def acrossCarrier (v : String) : Formula :=
  .and (.derived "drv_motion_heading_departs_carrier" [vX, .var v] [pTurnHeadingCos])
    (.not (.derived "drv_motion_heading_departs_carrier" [vX, .var v] [.neg pTurnHeadingCos]))

/-- s7: x is in passage: turning, or heading across the carrier it occupies (a lane it overlaps
    or, where it overlaps no lane, a roadway it overlaps). -/
def inPassage : Formula :=
  .or (.derived "drv_motion_turning" [vX] [pYawRateResolution])
    (.or (.existsRegion (.lit "lane") "pl" (.and (occ "pl") (acrossCarrier "pl")))
      (.and (.not (.existsRegion (.lit "lane") "pn" (occ "pn")))
        (.existsRegion (.lit "roadway") "pr" (.and (occ "pr") (acrossCarrier "pr")))))

/-- s5, condition (1) broken for `h`: x's footprint overlaps a median or divider region `d` lying
    on `h` that carries no opening attribute, and the overlap does not continue a passage through
    an opening or at an intersection: not [x overlaps d, or x in passage] SINCE [x overlaps an
    intersection or an opening]. -/
def withinH : Formula :=
  .existsRegion (.lit "median_or_divider") "d"
    (.and (onH "d") (.and (solid "d") (.and (occ "d")
      (.not (.since (.or (occ "d") inPassage) throughOpening)))))

/-- x's footprint overlaps no lane lying on `h` (the lane-first guard), the lane bound as `l`. -/
def noLaneOnH (l : String) : Formula :=
  .not (.existsRegion (.lit "lane") l (.and (onH l) (occ l)))

/-- A component of carrier `v`'s designated direction (read normalised). -/
def dirC (v : String) (k : String) : Term := .measure "st_lane_direction" [.var v, .lit k]

/-- The designated directions of `a` and `b` are opposed: their dot product is below the negative
    of p.same_direction_tolerance. -/
def opposed (a b : String) : Formula :=
  .cmp (.add (.mul (dirC a "x") (dirC b "x")) (.mul (dirC a "y") (dirC b "y")))
    .lt (.neg pSameDirectionTolerance)

/-- The gap between x's body and `d` along carrier `v`'s designated direction is zero. -/
def gapZero (v : String) : Formula :=
  .cmp (.quantity "prim_region_gap_along" [vX, .var "d", .var v] []) .eq zeroMetres

/-- x is abreast of `d`: for some lane or roadway `c3` lying on `h`, the gap along `c3` is zero. -/
def abreast : Formula :=
  .or (.existsRegion (.lit "lane") "c3l" (.and (onH "c3l") (gapZero "c3l")))
    (.existsRegion (.lit "roadway") "c3r" (.and (onH "c3r") (gapZero "c3r")))

/-- The `since` that breaks condition (2), from the earlier carrier `c1` to the present one `c2`;
    `carrier` is x occupying `c1` as a carrier. -/
def crossedSince (c1 c2 : String) (carrier : Formula) : Formula :=
  .since (.and (.not throughOpening) (.and (.not (occ c1)) abreast))
    (.and carrier (.and (.not (occ c2)) abreast))

/-- Some lane or roadway `c1` lying on `h`, opposed to `c2`, not overlapped now, from which x has
    crossed to `c2`. -/
def crossedFrom (c2 : String) : Formula :=
  .or
    (.existsRegion (.lit "lane") "c1l"
      (.and (onH "c1l") (.and (opposed "c1l" c2) (.and (.not (occ "c1l"))
        (crossedSince "c1l" c2 (occ "c1l"))))))
    (.existsRegion (.lit "roadway") "c1r"
      (.and (onH "c1r") (.and (opposed "c1r" c2) (.and (.not (occ "c1r"))
        (crossedSince "c1r" c2 (.and (occ "c1r") (noLaneOnH "l1")))))))

/-- s5, condition (2) broken for `h`: x has been driven across a dividing section `d` of `h` with
    no opening attribute, onto the carrier `c2` it occupies now. -/
def acrossH : Formula :=
  .existsRegion (.lit "median_or_divider") "d"
    (.and (onH "d") (.and (solid "d")
      (.or
        (.existsRegion (.lit "lane") "c2l"
          (.and (onH "c2l") (.and (occ "c2l") (crossedFrom "c2l"))))
        (.existsRegion (.lit "roadway") "c2r"
          (.and (onH "c2r") (.and (occ "c2r") (.and (noLaneOnH "l2") (crossedFrom "c2r"))))))))

/-- Obligation: s5 (obligation): and must not be driven over, across or within any dividing space, barrier or section -/
def obligation : Formula :=
  .not (.existsRegion (.lit "highway") "h"
    (.and (.existsRegion (.lit "median_or_divider") "dv" (onH "dv"))
      (.or withinH acrossH)))

def rule : Rule :=
  { id := "NRS_484B_227_1_o2"
    laws := ["NRS-484B-227-1"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_227_1_o2
