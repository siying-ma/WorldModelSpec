/-
  LVMC_11_22_050 — LVMC-11-22-050

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): No person
    o1 (obligation): shall drive a vehicle onto or from any controlled-access roadway
    e1 (exception): except at such entrances and exits as are established by public authority

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    o1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'st.controlled_access', 'rel.occupies'], derived ['drv.position.enters_region', 'drv.position.leaves_region']
    e1: atoms ['st.ramp_lane', 'st.on_way', 'st.lane_connectivity', 'rel.occupies', 'st.controlled_access'], derived []

  How each span is written:
    s1: `ru_subject s` in the class of `s` (the judged road user), beside its aggregate.
    o1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` is the class of `s`. 'onto or from any
        controlled-access roadway' selects, in the applicability, some region `a` of kind
        `controlled_access` that `s` enters (`drv_position_enters_region s a`) or leaves
        (`drv_position_leaves_region s a`) at the observation; both concepts read `rel.occupies`.
        The obligation repeats that whole selection for every such region `a` (rule 3c): the duty
        is that `s` neither enters nor leaves `a`.
    e1 (meets_duty): written beside the duty, `.or duty exception`. 'such entrances' = at an entry,
        `s`'s footprint overlaps (`rel_occupies`) a region `l` of kind `ramp_lane` lying on `a`
        (`st_on_way l a`); 'such exits' = at a leaving, `s`'s footprint overlaps such a lane `l`, or
        a lane `m` that `l` leads into (`st_lane_connectivity l m`, `rel_occupies s m`). `m` ranges
        over regions of kind `lane` (the kind that `st.lane_connectivity`'s endpoints are, refining
        kinds included); no other condition on `m` is added.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_22_050

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

def vA : Arg := .var "a"
def vL : Arg := .var "l"
def vM : Arg := .var "m"

/-- Class of `s`: ru.subject (s1), ru.aggregate=DEF-NRS-484A-320::vehicle (o1). -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- `s` enters region `a` at the observation (o1 'onto'). -/
def entersA : Formula := .derived "drv_position_enters_region" [vS, vA] []

/-- `s` leaves region `a` at the observation (o1 'from'). -/
def leavesA : Formula := .derived "drv_position_leaves_region" [vS, vA] []

/-- o1: `s` drives onto or from controlled-access region `a`. -/
def drivesOntoOrFrom : Formula := .or entersA leavesA

/-- Applicability: o1's selection — some controlled-access region `s` enters or leaves here. -/
def applicability : Formula :=
  .existsRegion (.lit "controlled_access") "a" drivesOntoOrFrom

/-- e1, entrance: `s`'s footprint overlaps a ramp lane `l` lying on `a`. -/
def atEntrance : Formula :=
  .existsRegion (.lit "ramp_lane") "l"
    (.and (.atom "st_on_way" [vL, vA] []) (.atom "rel_occupies" [vS, vL] []))

/-- e1, exit: `s`'s footprint overlaps a ramp lane `l` lying on `a`, or a lane `m` that `l` leads into. -/
def atExit : Formula :=
  .existsRegion (.lit "ramp_lane") "l"
    (.and (.atom "st_on_way" [vL, vA] [])
      (.or (.atom "rel_occupies" [vS, vL] [])
        (.existsRegion (.lit "lane") "m"
          (.and (.atom "st_lane_connectivity" [vL, vM] []) (.atom "rel_occupies" [vS, vM] [])))))

/-- e1 (meets_duty): the entry is at such an entrance, or the leaving at such an exit. -/
def exception : Formula :=
  .or (.and entersA atEntrance) (.and leavesA atExit)

/-- Obligation: for every controlled-access region `a` (the applicability's whole selection), o1's
    duty — `s` drives neither onto nor from `a` — or e1's exception beside it. -/
def obligation : Formula :=
  .forallRegion (.lit "controlled_access") "a"
    (.or (.not drivesOntoOrFrom) exception)

def rule : Rule :=
  { id := "LVMC_11_22_050"
    laws := ["LVMC-11-22-050"]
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
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_22_050
