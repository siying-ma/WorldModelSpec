/-
  NRS_484B_113_2 — NRS-484B-113-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    z1 (subject): The driver of a vehicle
    z2 (boilerplate): 2.
    z3 (obligation): Shall not back
    z9 (condition): into an intersection
    z4 (condition): on or over a crosswalk
    z5 (condition): or around a
    z6 (condition): street
    z7 (condition): corner
    z8 (boilerplate): and

  Elements (span → atoms, derived):
    z1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    z3: atoms [], derived ['drv.motion.reversing']
    z9: atoms ['st.intersection', 'rel.occupies'], derived ['drv.position.enters_region']
    z4: atoms ['st.crosswalk', 'rel.occupies'], derived []
    z5: atoms ['kin.yaw_rate'], derived []
    z7: atoms ['st.intersection', 'rel.occupies'], derived []

  How each span is written:
    z1  the class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    z3  backing: `drv_motion_reversing s` with `p.halt_speed_tolerance` as its speed tolerance.
    z9  into an intersection: some intersection `r` that `s` occupies (rel.occupies, the anchor) and
        enters at this observation (`drv_position_enters_region s r`).
    z4  on or over a crosswalk: some crosswalk `c` that `s`'s footprint overlaps (rel.occupies).
    z5/z6/z7  around a street corner: the scene within city limits (asm.within_city_limits, z6),
        some intersection `r` that `s` occupies (the corner, z7), and |kin.yaw_rate s| above
        `p.yaw_rate_resolution` (turning, z5).
    Applicability: the class, and `s` occupying some intersection or some crosswalk (the record's
    applicability). Obligation: not (reversing and (z9 or z4 or z5-z7)).
  No choice beyond the record's own narrowings was needed.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_113_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- `s`'s footprint overlaps some intersection. -/
def onIntersection : Formula :=
  .existsRegion (.lit "intersection") "r" (.atom "rel_occupies" [vS, .var "r"] [])

/-- `s`'s footprint overlaps some crosswalk (z4). -/
def onCrosswalk : Formula :=
  .existsRegion (.lit "crosswalk") "c" (.atom "rel_occupies" [vS, .var "c"] [])

/-- Applicability: z9 (condition): into an intersection; z4 (condition): on or over a crosswalk; z5 (condition): or around a; z6 (condition): street; z7 (condition): corner -/
def applicability : Formula := .or onIntersection onCrosswalk

/-- z3: `s` reversing. -/
def reversing : Formula := .derived "drv_motion_reversing" [vS] [pHaltSpeedTolerance]

/-- z9: `s` enters an intersection at this observation. -/
def intoIntersection : Formula :=
  .existsRegion (.lit "intersection") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
          (.derived "drv_position_enters_region" [vS, .var "r"] []))

/-- z5–z7: within a city, `s` on an intersection (the corner) while turning. -/
def aroundCorner : Formula :=
  .and (.asm "asm.within_city_limits")
    (.and onIntersection
          (.cmp (.abs (.measure "kin_yaw_rate" [vS])) .gt pYawRateResolution))

/-- Obligation: z3 (obligation): Shall not back -/
def obligation : Formula :=
  .not (.and reversing (.or intoIntersection (.or onCrosswalk aroundCorner)))

def rule : Rule :=
  { id := "NRS_484B_113_2"
    laws := ["NRS-484B-113-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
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
