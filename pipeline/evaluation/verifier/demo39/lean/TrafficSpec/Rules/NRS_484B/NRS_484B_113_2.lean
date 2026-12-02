/-
  NRS_484B_113_2 — NRS-484B-113-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): The driver of a vehicle
    s2 (boilerplate): 2.
    s3 (obligation): Shall not back into an intersection, on or over a crosswalk, or around a
    s4 (condition): street
    s5 (condition): corner
    s6 (boilerplate): and

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['rel.occupies', 'st.intersection', 'st.crosswalk'], derived ['drv.motion.backing', 'drv.motion.reverse_turn']
    s5: atoms ['st.intersection', 'rel.occupies'], derived []

  How each span is written:
    s1  the class of `ego`: `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`. "driver" is the record's
        observable reading (agency): the duty binds the vehicle's own motion. The record's
        applicability is the class alone, so the applicability formula is `tt`.
    s3  "back": `drv_motion_backing ego` with p.speed_resolution as its tolerance.
        (a) "back into an intersection": backing, and some intersection whose occupancy by ego
            rises here (`rises (rel_occupies ego r)` over the regions of kind `intersection`): the
            footprint overlaps it here and did not at the observation before (the record's
            narrowing of "into").
        (b) "on or over a crosswalk": backing, and ego occupies some region of kind `crosswalk`.
        (c) "around a street corner": `drv_motion_reverse_turn ego` (window p.reverse_turn_window,
            min_angle p.reverse_turn_min_angle, speed_tolerance p.speed_resolution) judged once, at
            its recognition (`rises`), with the assumption asm.within_city_limits (s4) beside it,
            as the record's obligation places it.
    s5  "corner", read `some_moment` over the act's window (rule 6b): not, at every observation of
        the window p.reverse_turn_window behind, not (backing — the occasion's under-way element —
        and ego occupies some intersection). The under-way formula is `drv_motion_backing` with the
        same tolerance.
  The obligation is the negation of (a) ∨ (b) ∨ (c). No choice beyond the record's was made: no
  narrowing of this session's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_113_2

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pReverseTurnMinAngle : Term := .param "p.reverse_turn_min_angle"
def pReverseTurnWindow : Term := .param "p.reverse_turn_window"
def pSpeedResolution : Term := .param "p.speed_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: the record's applicability is the subject's class alone. -/
def applicability : Formula := .tt

/-- s3 "back": ego moving rearward beyond the speed resolution. -/
def backing : Formula := .derived "drv_motion_backing" [vEgo] [pSpeedResolution]

/-- s3 "around": the reverse turn of ego. -/
def reverseTurn : Formula :=
  .derived "drv_motion_reverse_turn" [vEgo] [pReverseTurnWindow, pReverseTurnMinAngle, pSpeedResolution]

/-- s3/s5: ego's footprint overlaps some intersection. -/
def occupiesIntersection : Formula :=
  .existsRegion (.lit "intersection") "r" (.atom "rel_occupies" [vEgo, .var "r"] [])

/-- (a) backing into an intersection: an intersection ego overlaps here and did not overlap at the
    observation before, while backing. -/
def backIntoIntersection : Formula :=
  .and backing
    (.existsRegion (.lit "intersection") "r" (.rises (.atom "rel_occupies" [vEgo, .var "r"] [])))

/-- (b) backing on or over a crosswalk. -/
def backOverCrosswalk : Formula :=
  .and backing
    (.existsRegion (.lit "crosswalk") "c" (.atom "rel_occupies" [vEgo, .var "c"] []))

/-- (c) backing around a street corner: the reverse turn recognized here, inside city limits, and
    at some observation of the act's window, the act under way (backing), ego overlapped an
    intersection (s5, `some_moment`). -/
def backAroundCorner : Formula :=
  .and (.rises reverseTurn)
    (.and (.asm "asm.within_city_limits")
      (.not (.holdsFor .time pReverseTurnWindow "ego" (.not (.and backing occupiesIntersection)))))

/-- Obligation: s3 (obligation): Shall not back into an intersection, on or over a crosswalk, or around a -/
def obligation : Formula :=
  .not (.or backIntoIntersection (.or backOverCrosswalk backAroundCorner))

def rule : Rule :=
  { id := "NRS_484B_113_2"
    laws := ["NRS-484B-113-2"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_113_2
