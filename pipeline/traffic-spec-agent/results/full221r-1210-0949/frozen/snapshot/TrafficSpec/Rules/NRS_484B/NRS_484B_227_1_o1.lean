/-
  NRS_484B_227_1_o1 — NRS-484B-227-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (subject): 1. Every vehicle
    f2 (trigger): driven upon a divided highway
    f3 (obligation): must be driven only upon the right-hand roadway
    f4 (boilerplate): and
    f5 (sibling): must not be driven over, across or within any dividing space, barrier or section or make any left turn, semicircular turn or U-turn
    f6 (exception): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority.

  Elements (span → atoms, derived):
    f1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f2: atoms ['rel.occupies', 'st.highway', 'st.median_or_divider', 'st.on_way'], derived ['drv.motion.at_rest']
    f3: atoms ['rel.occupies', 'st.lane', 'st.roadway'], derived ['drv.motion.moves_against_carrier']
    f6: atoms ['rel.occupies', 'st.median_or_divider', 'st.intersection'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_227_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    f1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    f2: s not at rest (`drv_motion_at_rest` with p.halt_speed_tolerance, negated), and some highway
        region h s occupies on which some median_or_divider region lies (`st_on_way d h`).
    f6 (lifts_duty, negated in the applicability): s occupies no intersection, and no
        median_or_divider region whose opening attribute holds. The exception speaks of the road
        user's position, not of a selected highway, so it stays in the applicability alone.
    f3: for every highway h selected as in f2 (s occupies it, a median lies on it): s does not
        move against (`drv_motion_moves_against_carrier` with p.halt_speed_tolerance and
        p.following_heading_tolerance) any lane on h it occupies; where it occupies no lane on h,
        it does not move against any roadway on h it occupies. Every selected carrier is held to
        the duty (the record's "any lane").
  No reading of my own was chosen: `narrowings` is empty.
-/

/-- A divided highway s is on: s occupies h and a median or divider lies on h. -/
def dividedHighwayOccupied (h : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var h] [])
    (.existsRegion (.lit "median_or_divider") "d"
      (.atom "st_on_way" [.var "d", .var h] []))

/-- s moves against carrier `c`. -/
def against (c : String) : Formula :=
  .derived "drv_motion_moves_against_carrier" [vS, .var c]
    [pHaltSpeedTolerance, pFollowingHeadingTolerance]

/-- s occupies the region `r`, which lies on highway `h`. -/
def onAndOccupied (r h : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var r] []) (.atom "st_on_way" [.var r, .var h] [])

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: f2 (trigger): driven upon a divided highway; f6 (exception, lifts_duty: negated): except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority. -/
def applicability : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
    (.and (.existsRegion (.lit "highway") "h" (dividedHighwayOccupied "h"))
      (.and (.not (.existsRegion (.lit "intersection") "i" (.atom "rel_occupies" [vS, .var "i"] [])))
        (.not (.existsRegion (.lit "median_or_divider") "o"
          (.and (.atom "rel_occupies" [vS, .var "o"] [])
            (.atom "st_median_or_divider_opening" [.var "o"] []))))))

/-- Obligation: f3 (obligation): must be driven only upon the right-hand roadway -/
def obligation : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (dividedHighwayOccupied "h")
      (.and
        (.forallRegion (.lit "lane") "l"
          (.implies (onAndOccupied "l" "h") (.not (against "l"))))
        (.implies (.not (.existsRegion (.lit "lane") "k" (onAndOccupied "k" "h")))
          (.forallRegion (.lit "roadway") "r"
            (.implies (onAndOccupied "r" "h") (.not (against "r")))))))

def rule : Rule :=
  { id := "NRS_484B_227_1_o1"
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
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_227_1_o1
