/-
  NRS_484B_227_1_o1 — NRS-484B-227-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): Every vehicle
    s3 (trigger): driven upon a divided highway
    s4 (obligation): must be driven only upon the right-hand roadway
    s5 (sibling): and must not be driven over, across or within any dividing space, barrier or section
    s6 (sibling): or make any left turn, semicircular turn or U-turn,
    s7 (exception): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority.

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['rel.occupies', 'st.roadway', 'st.lane', 'st.highway', 'st.on_way', 'st.median_or_divider', 'st.lane_direction', 'prim.region_gap_along', 'st.region_geometry', 'kin.position', 'kin.heading', 'kin.extent'], derived []
    s4: atoms ['st.lane_direction', 'st.lane', 'st.roadway', 'st.shoulder', 'st.sidewalk', 'st.highway', 'st.on_way', 'st.median_or_divider', 'rel.occupies', 'prim.region_gap_along', 'st.region_geometry', 'kin.position', 'kin.heading', 'kin.extent'], derived ['drv.motion.speed_along_carrier', 'drv.motion.halted']
    s7: atoms ['st.median_or_divider', 'st.intersection', 'rel.occupies', 'st.lane', 'st.roadway'], derived ['drv.motion.turning', 'drv.motion.heading_departs_carrier']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_227_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pSameDirectionTolerance : Term := .param "p.same_direction_tolerance"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pTurnHeadingCos : Term := .param "p.turn_heading_cos"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    s2: `ru_aggregate x "DEF-NRS-484A-320::vehicle"`.
    s3: a `highway` region h is divided where x is (`dividedHere h`) when (a) some
        `median_or_divider` region m lies on h (`st_on_way m h`); (b) some two carriers c1, c2,
        each a `lane` or a `roadway` lying on h, carry opposed designated directions: the dot
        product of their directions as `st_lane_direction` reads them normalised (the cosine of
        the angle between them, as the contract frames the normalised read) is below
        `-p.same_direction_tolerance`; (c) for some `lane` or `roadway` c3 lying on h, the gap
        `prim_region_gap_along x m c3` is zero (x abreast of that m; it reads kin.position,
        kin.heading, kin.extent and m's boundary, st.region_geometry). x is upon h where its
        footprint overlaps h itself (`rel_occupies x h`), whatever part of the width it is on.
    s7 (lifts_duty, negated in the applicability): `.since inPassage atOpening`. `atOpening`: x's
        footprint overlaps an `intersection`, or a `median_or_divider` region carrying the opening
        attribute (`st_median_or_divider_opening`). `since` holds where `atOpening` holds at the
        observation, or held at an earlier one and `inPassage` has held at every observation after
        it up to and including this one. `inPassage`: `drv_motion_turning x` with
        p.yaw_rate_resolution, or x's heading lies across a carrier it occupies:
        `drv_motion_heading_departs_carrier x c` with p.turn_heading_cos and not with
        `-p.turn_heading_cos`, for some `lane` c x occupies, or, where x occupies no lane, for some
        `roadway` c it occupies. The record does not tie the opening, the intersection or the
        passage carrier to h; neither does the formula. The exception speaks of x, not of the selected carrier, so it stays in the
        applicability alone (rule 3c).
    s4: "lies on a divided highway" is `onDivided`: lies on a highway h with `dividedHere h`,
        the applicability's three conditions written again in full.
        The record's four conditions, in its order. (1) where x is not at rest
        (`drv_motion_halted x` with p.speed_resolution false), x's footprint overlaps some `lane`
        or some `roadway` lying on a divided highway (written in full); (2) for every `shoulder` s
        that x's footprint overlaps and that lies on a divided highway (written again in full), x
        is at rest: `drv_motion_halted x` with p.speed_resolution; (3) likewise for every
        `sidewalk` w; (4) for every carrier c that x occupies and that lies on a divided highway
        (the applicability's selection, written again in full): a lane — every lane x occupies; a
        roadway only where x occupies no lane (st.lane_direction's guard) —
        `drv_motion_speed_along_carrier x c` is not below `-p.speed_resolution`.
  No choice beyond the record's was made.
-/

/-- x's footprint overlaps region `v`. -/
def occ (v : String) : Formula := .atom "rel_occupies" [vX, .var v] []

/-- Region `r` lies on way `h`. -/
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []

/-- Some carrier `v`, a lane or a roadway lying on way `h`, for which `φ` holds. -/
def carrierOn (v h : String) (φ : Formula) : Formula :=
  .or (.existsRegion (.lit "lane") v (.and (onWay v h) φ))
      (.existsRegion (.lit "roadway") v (.and (onWay v h) φ))

/-- A component of carrier `c`'s designated direction, read normalised. -/
def dirComp (c k : String) : Term := .measure "st_lane_direction" [.var c, .lit k]

/-- The cosine of the angle between the designated directions of `a` and `b`: the dot product
    of the two normalised directions. -/
def dirCos (a b : String) : Term :=
  .add (.mul (dirComp a "x") (dirComp b "x")) (.mul (dirComp a "y") (dirComp b "y"))

/-- s3 (b): two lanes or roadways lying on `h` carry opposed designated directions. -/
def opposedOn (h : String) : Formula :=
  carrierOn "c1" h (carrierOn "c2" h (.cmp (dirCos "c1" "c2") .lt (.neg pSameDirectionTolerance)))

/-- s3 (c): x is abreast of `m`: along the designated direction of some lane or roadway lying on
    `h`, the gap between x's body and `m` is zero. -/
def abreastOf (m h : String) : Formula :=
  carrierOn "c3" h
    (.cmp (.quantity "prim_region_gap_along" [vX, .var m, .var "c3"] []) .eq zeroMetres)

/-- s3: highway `h` is divided where x is: (a) a median or divider region m lies on h, (b) two
    carriers on h carry opposed directions, (c) x is abreast of that m. -/
def dividedHere (h : String) : Formula :=
  .existsRegion (.lit "median_or_divider") "m"
    (.and (onWay "m" h) (.and (opposedOn h) (abreastOf "m" h)))

/-- Region `c` lies on a divided highway: a highway h divided where x is. -/
def onDivided (c : String) : Formula :=
  .existsRegion (.lit "highway") "h" (.and (onWay c "h") (dividedHere "h"))

/-- A carrier of kind `k` that x occupies, lying on a divided highway. -/
def onDividedCarrier (k : String) : Formula :=
  .existsRegion (.lit k) "c" (.and (occ "c") (onDivided "c"))

/-- s7: x's footprint overlaps an intersection, or a median or divider region carrying the opening
    attribute. -/
def atOpening : Formula :=
  .or (.existsRegion (.lit "intersection") "i" (occ "i"))
      (.existsRegion (.lit "median_or_divider") "o"
         (.and (occ "o") (.atom "st_median_or_divider_opening" [.var "o"] [])))

/-- s7: x's heading lies across carrier `c`, neither along nor against its direction. -/
def acrossCarrier (c : String) : Formula :=
  .and (.derived "drv_motion_heading_departs_carrier" [vX, .var c] [pTurnHeadingCos])
       (.not (.derived "drv_motion_heading_departs_carrier" [vX, .var c] [.neg pTurnHeadingCos]))

/-- s7: x is in passage: turning, or its heading across the carrier it occupies (a lane; a
    roadway only where it occupies no lane). -/
def inPassage : Formula :=
  .or (.derived "drv_motion_turning" [vX] [pYawRateResolution])
    (.or (.existsRegion (.lit "lane") "l" (.and (occ "l") (acrossCarrier "l")))
         (.and (.not (.existsRegion (.lit "lane") "l" (occ "l")))
               (.existsRegion (.lit "roadway") "r" (.and (occ "r") (acrossCarrier "r")))))

/-- s7: x passes through an opening or at an intersection: at one here, or at one earlier and in
    passage at every observation since. -/
def throughOpening : Formula := .since inPassage atOpening

/-- x's signed speed along carrier `c`'s designated direction is not below `-p.speed_resolution`. -/
def alongCarrier (c : String) : Formula :=
  .cmp (.quantity "drv_motion_speed_along_carrier" [vX, .var c] []) .ge (.neg pSpeedResolution)

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s3 (trigger): driven upon a divided highway; s7 (exception, lifts_duty: negated): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority. -/
def applicability : Formula :=
  .and (.existsRegion (.lit "highway") "h" (.and (occ "h") (dividedHere "h")))
    (.not throughOpening)

/-- x at rest. -/
def halted : Formula := .derived "drv_motion_halted" [vX] [pSpeedResolution]

/-- Obligation: s4 (obligation): must be driven only upon the right-hand roadway -/
def obligation : Formula :=
  .and
    -- (1) not at rest: upon a lane or roadway of the divided highway
    (.implies (.not halted) (.or (onDividedCarrier "lane") (onDividedCarrier "roadway")))
    (.and
      -- (2) on a shoulder of the divided highway: at rest
      (.forallRegion (.lit "shoulder") "s"
        (.implies (.and (occ "s") (onDivided "s")) halted))
      (.and
        -- (3) on a sidewalk of the divided highway: at rest
        (.forallRegion (.lit "sidewalk") "w"
          (.implies (.and (occ "w") (onDivided "w")) halted))
        -- (4) along the designated direction of each carrier occupied, lane first
        (.and
          (.forallRegion (.lit "lane") "c"
            (.implies (.and (occ "c") (onDivided "c")) (alongCarrier "c")))
          (.forallRegion (.lit "roadway") "c"
            (.implies
              (.and (.and (occ "c") (onDivided "c"))
                    (.not (.existsRegion (.lit "lane") "l" (occ "l"))))
              (alongCarrier "c"))))))

def rule : Rule :=
  { id := "NRS_484B_227_1_o1"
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

end TrafficSpec.Rules.NRS_484B_227_1_o1
