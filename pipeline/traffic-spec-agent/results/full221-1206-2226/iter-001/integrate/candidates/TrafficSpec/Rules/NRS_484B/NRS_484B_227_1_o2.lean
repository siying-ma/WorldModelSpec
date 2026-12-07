/-
  NRS_484B_227_1_o2 — NRS-484B-227-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    subj (subject): 1. Every vehicle
    t (trigger): driven upon a divided highway
    o1 (sibling): must be driven only upon the right-hand roadway
    o2 (obligation): and must not be driven over, across or within any dividing space, barrier or section or make any left turn, semicircular turn or U-turn
    ex (exception): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority

  Elements (span → atoms, derived):
    subj: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t: atoms ['rel.occupies', 'st.highway', 'st.on_way', 'st.median_or_divider', 'st.roadway'], derived []
    o2: atoms ['rel.occupies', 'st.median_or_divider', 'st.on_way', 'st.lane', 'st.roadway', 'kin.heading', 'st.lane_direction'], derived ['drv.motion.at_rest']
    ex: atoms ['rel.occupies', 'st.median_or_divider', 'st.intersection'], derived []

  How each span is written:
    subj: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    t: some highway region h whose region s occupies, on which (st_on_way) a median or divider lies
       and two distinct roadways lie (`divided h`).
    o2: the obligation re-selects h exactly as the applicability does (every highway s occupies
       that is divided), and at each such h requires
       (a) no median or divider lying on h is occupied by s; and
       (b) where s is not at rest (drv.motion.at_rest with p.halt_speed_tolerance), for every lane
           and for every roadway c lying on h that s occupies, with dot = heading·direction and
           cross = direction × heading (z component, left positive):
           not (dot < p.following_heading_tolerance and cross > 0)   — left turn under way
           and not (dot < −p.following_heading_tolerance)           — semicircular / U-turn.
       Heading and direction are read through their normalised components (`x`, `y`).
    ex (meets_duty): beside the duty, `.or duty exception`: s occupies some intersection, or some
       median or divider whose opening attribute is true — as the record states it, without
       requiring that region to lie on h.

  No choice beyond the record's own narrowings was made.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_227_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre
def zeroRatio : Term := .lit Q.zero .ratio

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Region `r` lies on the highway `h`. -/
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []

/-- `s`'s footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

/-- `h` is a divided highway: a median or divider and two distinct roadways lie on it. -/
def divided (h : String) : Formula :=
  .and
    (.existsRegion (.lit "median_or_divider") "md" (onWay "md" h))
    (.existsRegion (.lit "roadway") "r1"
      (.existsRegion (.lit "roadway") "r2"
        (.and (onWay "r1" h) (.and (onWay "r2" h) (.not (.same (.var "r1") (.var "r2")))))))

/-- The highway `h` is the one the applicability selects: s occupies it and it is divided. -/
def selected (h : String) : Formula := .and (occ h) (divided h)

/-- Applicability: t (trigger): driven upon a divided highway -/
def applicability : Formula :=
  .existsRegion (.lit "highway") "h" (selected "h")

/-- Heading components of `s`, direction components of carrier `c`. -/
def hx : Term := .measure "kin_heading" [vS, .lit "x"]
def hy : Term := .measure "kin_heading" [vS, .lit "y"]
def dx (c : String) : Term := .measure "st_lane_direction" [.var c, .lit "x"]
def dy (c : String) : Term := .measure "st_lane_direction" [.var c, .lit "y"]

/-- heading · direction of `c`. -/
def dot (c : String) : Term := .add (.mul hx (dx c)) (.mul hy (dy c))
/-- direction of `c` × heading (positive: heading turned to the left of the direction). -/
def cross (c : String) : Term := .sub (.mul (dx c) hy) (.mul (dy c) hx)

/-- The heading is neither turned left of `c`'s direction beyond the same-way bound nor opposed to it. -/
def noTurnOn (c : String) : Formula :=
  .and
    (.not (.and (.cmp (dot c) .lt pFollowingHeadingTolerance) (.cmp (cross c) .gt zeroRatio)))
    (.not (.cmp (dot c) .lt (.neg pFollowingHeadingTolerance)))

/-- (a) no median or divider lying on `h` is occupied. -/
def offMedian (h : String) : Formula :=
  .forallRegion (.lit "median_or_divider") "m" (.implies (onWay "m" h) (.not (occ "m")))

/-- (b) moving, s makes no left, semicircular or U-turn on a lane or roadway lying on `h`. -/
def noTurn (h : String) : Formula :=
  .implies (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
    (.and
      (.forallRegion (.lit "lane") "c" (.implies (.and (onWay "c" h) (occ "c")) (noTurnOn "c")))
      (.forallRegion (.lit "roadway") "w" (.implies (.and (onWay "w" h) (occ "w")) (noTurnOn "w"))))

/-- The duty at every selected highway. -/
def duty : Formula :=
  .forallRegion (.lit "highway") "h" (.implies (selected "h") (.and (offMedian "h") (noTurn "h")))

/-- ex (meets_duty): through an opening of a median or divider, or at an intersection. -/
def exception : Formula :=
  .or
    (.existsRegion (.lit "intersection") "i" (occ "i"))
    (.existsRegion (.lit "median_or_divider") "o"
      (.and (.atom "st_median_or_divider_opening" [.var "o"] []) (occ "o")))

/-- Obligation: o2 (obligation): and must not be driven over, across or within any dividing space, barrier or section or make any left turn, semicircular turn or U-turn; ex (exception, meets_duty: beside the duty): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority -/
def obligation : Formula := .or duty exception

def rule : Rule :=
  { id := "NRS_484B_227_1_o2"
    laws := ["NRS-484B-227-1"]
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

end TrafficSpec.Rules.NRS_484B_227_1_o2
