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
    e1: atoms ['st.ramp_lane', 'st.lane', 'st.on_way', 'st.lane_connectivity', 'rel.occupies', 'st.controlled_access'], derived []

  How each span is written:
    s1: `ru_subject s` in the applicability; the person is read through the vehicle s (the
        record's agency narrowing).
    class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    o1: a controlled-access region a (`existsRegion controlled_access`) that s enters
        (`drv_position_enters_region s a`, 'onto') or leaves (`drv_position_leaves_region s a`,
        'from'). Applicability: some such region. Obligation, for every controlled-access region a:
        the duty is that s neither enters nor leaves a.
    e1 (meets_duty, beside the duty per region a): s enters a with its footprint on a ramp lane l
        (`existsRegion ramp_lane`) lying on a (`st_on_way l a`, `rel_occupies s l`), or s leaves a
        with its footprint on such a ramp lane l of a, or on a lane m (`existsRegion lane`) that l
        leads into (`st_lane_connectivity l m`, `rel_occupies s m`).
    The obligation re-selects the region as the applicability does (controlled-access kind, entered
    or left by s): the duty's own negation is that selection.

  No choice beyond the record's was needed; no narrowing of this session.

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

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s enters region a at the observation ('onto'). -/
def entersA : Formula := .derived "drv_position_enters_region" [vS, vA] []

/-- s leaves region a at the observation ('from'). -/
def leavesA : Formula := .derived "drv_position_leaves_region" [vS, vA] []

/-- s's footprint overlaps a ramp lane l that lies on a: an entrance of a. -/
def onEntrance : Formula :=
  .existsRegion (.lit "ramp_lane") "l"
    (.and (.atom "st_on_way" [vL, vA] []) (.atom "rel_occupies" [vS, vL] []))

/-- s's footprint overlaps a ramp lane l that lies on a, or a lane m that such an l leads into:
    an exit of a. -/
def onExit : Formula :=
  .existsRegion (.lit "ramp_lane") "l"
    (.and (.atom "st_on_way" [vL, vA] [])
      (.or (.atom "rel_occupies" [vS, vL] [])
        (.existsRegion (.lit "lane") "m"
          (.and (.atom "st_lane_connectivity" [vL, vM] []) (.atom "rel_occupies" [vS, vM] [])))))

/-- Applicability: s, the subject, enters or leaves some controlled-access region a. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "controlled_access") "a" (.or entersA leavesA))

/-- Obligation: o1 (obligation): shall drive a vehicle onto or from any controlled-access roadway; e1 (exception, meets_duty: beside the duty): except at such entrances and exits as are established by public authority -/
def obligation : Formula :=
  .forallRegion (.lit "controlled_access") "a"
    (.or
      -- o1: the duty — s neither enters nor leaves a
      (.not (.or entersA leavesA))
      -- e1: entering at an entrance of a, or leaving at an exit of a
      (.or (.and entersA onEntrance) (.and leavesA onExit)))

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
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_22_050
