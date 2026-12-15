/-
  LVMC_11_30_070_B — LVMC-11-30-070-B

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (subject): (B) No pedestrian
    e2 (obligation): shall cross a roadway
    e3 (exception): other than in a marked crosswalk or within an unmarked crosswalk
    e4 (condition): in any business district

  Elements (span → atoms, derived):
    e1: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    e2: atoms ['rel.occupies', 'st.roadway', 'st.lane'], derived ['drv.motion.moves_along_carrier']
    e3: atoms ['rel.occupies', 'st.crosswalk'], derived []

  How each is written:
    e1: the class of `s` is `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
    e4: the declared assumption `asm.in_business_district`, conjoined into the applicability.
    e2: "crossing" as the record reads it: s occupies some roadway (existsRegion roadway r,
        rel_occupies s r) and, for every lane l it occupies, s does not move along l
        (drv_motion_moves_along_carrier s l with p.halt_speed_tolerance and
        p.pedestrian_along_way_tolerance, negated). The lane quantifier is conjoined beside the
        roadway one (each lane anchored by s's own occupancy of it), as the record states "each
        st.lane it occupies" without tying the lane to the roadway. A pedestrian on the roadway
        occupying no lane is crossing (the universal is vacuous) — the record's reading.
    e3 (meets_duty): the obligation, s occupies some crosswalk (existsRegion crosswalk c,
        rel_occupies s c); the marked attribute is not read since both forms are allowed.
        The duty itself (not to cross) is the applicability, so the obligation is the exception
        alone: crossing within a crosswalk complies.

  No choice beyond the record's was made; no narrowing of this session's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_30_070_B

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianAlongWayTolerance : Term := .param "p.pedestrian_along_way_tolerance"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- e2: s occupies a roadway. -/
def onRoadway : Formula :=
  .existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vS, .var "r"] [])

/-- e2: s moves along no lane it occupies. -/
def alongNoLane : Formula :=
  .forallRegion (.lit "lane") "l"
    (.implies (.atom "rel_occupies" [vS, .var "l"] [])
      (.not (.derived "drv_motion_moves_along_carrier" [vS, .var "l"]
        [pHaltSpeedTolerance, pPedestrianAlongWayTolerance])))

/-- Applicability: e4 (condition): in any business district; e2: s is crossing a roadway. -/
def applicability : Formula :=
  .and (.asm "asm.in_business_district") (.and onRoadway alongNoLane)

/-- Obligation: e2 (obligation): shall cross a roadway; e3 (exception, meets_duty: beside the duty):
    other than in a marked crosswalk or within an unmarked crosswalk — s occupies a crosswalk. -/
def obligation : Formula :=
  .existsRegion (.lit "crosswalk") "c" (.atom "rel_occupies" [vS, .var "c"] [])

def rule : Rule :=
  { id := "LVMC_11_30_070_B"
    laws := ["LVMC-11-30-070-B"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.in_business_district"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_30_070_B
