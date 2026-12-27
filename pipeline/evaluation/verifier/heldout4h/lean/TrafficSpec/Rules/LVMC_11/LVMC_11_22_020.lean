/-
  LVMC_11_22_020 — LVMC-11-22-020

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    o1 (obligation): It is unlawful for any person to drive or operate a vehicle of any kind or character
    d1 (standard): in a careless or imprudent manner
    c1 (condition): on any highway
    c2 (condition): in the City

  Elements (span → atoms, derived):
    o1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.at_rest']
    c1: atoms ['st.highway', 'rel.occupies'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_22_020

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How the spans are written.
    o1: the subject's class is the admitted aggregate (`ru_aggregate s "DEF-NRS-484A-320::vehicle"`);
        "drive or operate" is the record's observable reading: the vehicle is not at rest
        (`.not (drv_motion_at_rest s p.halt_speed_tolerance)`), in the applicability.
    c1: some region of kind `highway` (the quantifier kind carries st.highway) that the subject's
        footprint occupies (`rel_occupies s h`).
    c2: the declared assumption `asm.within_city_limits`.
    d1: the record's surrogate: no road user `u` other than `s` (`.not (.same s u)`), of any class,
        with `rel_contact s u`, or with `prim_closest_approach_within s u p.conflict_horizon` and
        `prim_closest_approach_distance s u p.conflict_horizon < p.conflict_clearance`.
  No choice beyond the record's: no narrowing is declared.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- o1's observable reading: the vehicle is not at rest, i.e. it is driven. -/
def driven : Formula := .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- c1: the subject's footprint overlaps a highway region. -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- Applicability: c1 (condition): on any highway; c2 (condition): in the City -/
def applicability : Formula :=
  .and (.asm "asm.within_city_limits") (.and driven onHighway)

/-- d1: a collision with, or a serious conflict with, road user `u`. -/
def carelessWith (u : Arg) : Formula :=
  .or (.atom "rel_contact" [vS, u] [])
    (.and (.derived "prim_closest_approach_within" [vS, u] [pConflictHorizon])
      (.cmp (.quantity "prim_closest_approach_distance" [vS, u] [pConflictHorizon]) .lt
        pConflictClearance))

/-- Obligation: o1 (obligation): It is unlawful for any person to drive or operate a vehicle of any kind or character; d1 (standard): in a careless or imprudent manner -/
def obligation : Formula :=
  .not (.existsUser "u" (.and (.not (.same vS (.var "u"))) (carelessWith (.var "u"))))

def rule : Rule :=
  { id := "LVMC_11_22_020"
    laws := ["LVMC-11-22-020"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "careless or imprudent manner"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within", "rel.contact"]
          params := ["p.conflict_horizon", "p.conflict_clearance"]
          convention := "traffic-conflict technique: careless driving is shown by a collision (rel.contact) or by driving into a serious conflict - the subject and another road user approaching, under constant velocities, to a centre distance below the conflict clearance within the time-to-collision horizon"
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_22_020
