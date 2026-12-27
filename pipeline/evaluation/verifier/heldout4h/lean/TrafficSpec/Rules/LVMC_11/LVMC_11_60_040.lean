/-
  LVMC_11_60_040 — LVMC-11-60-040

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (subject): The operator of a taxicab
    t2 (obligation): shall not stand or park
    t3 (subject): such vehicle
    t4 (condition): upon any
    t5 (condition): street
    t6 (exception): at any place other than in a taxicab stand
    t7 (condition): so designated as provided herein
    t8 (exception): This provision shall not prevent the operator of a taxicab from temporarily stopping in accordance with other stopping or parking regulations at any place for the purpose of and while actually engaged in the expeditious loading or unloading of passengers

  Elements (span → atoms, derived):
    t1: atoms ['ru.aggregate=DEF-LVMC-11-02-140::taxicab'], derived []
    t2: atoms [], derived ['drv.motion.standing']
    t3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t4: atoms ['rel.occupies', 'st.highway'], derived []
    t6: atoms ['rel.occupies', 'st.curb_zone'], derived []
    t7: atoms ['st.curb_zone'], derived []

  How each is written:
    t1: the class of `s`, `ru_aggregate s "DEF-LVMC-11-02-140::taxicab"` (the operator read through
        the taxicab's own motion: the record's observable reading).
    t3: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, conjoined into the applicability, as the
        record's applicability states ("a taxicab …, a vehicle, …").
    t4: some region of kind `highway` whose overlap with s's footprint is `rel_occupies`.
    t5: the assumption `asm.within_city_limits`, in the applicability.
    t2: `.not (drv_motion_standing s p.halt_speed_tolerance)`: the concept carries the definition's
        exception for a halt while receiving or discharging passengers (an open door).
    t6/t7 (meets_duty): beside the duty, `.or`: some curb zone s's footprint overlaps
        (`rel_occupies`) whose recorded kind is `taxicab_stand` (`st_curb_zone_kind`), the
        designation read from the source's record (the record's observable reading).
    t8: the node's residue; no formula.

  No choice left open by the record; no narrowing of my own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_60_040

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-LVMC-11-02-140::taxicab -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-140::taxicab"] []

/-- t3: such vehicle — the vehicle aggregate. -/
def isVehicle : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- t4: upon any street — s's footprint overlaps a highway region. -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- Applicability: t3; t4 (condition): upon any; t5 (condition): street (asm.within_city_limits) -/
def applicability : Formula :=
  .and isVehicle (.and onHighway (.asm "asm.within_city_limits"))

/-- t2: stand or park — drv.motion.standing. -/
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

/-- t6/t7: in a taxicab stand so designated — a curb zone s occupies, recorded of kind taxicab_stand. -/
def inTaxicabStand : Formula :=
  .existsRegion (.lit "curb_zone") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
          (.atom "st_curb_zone_kind" [.var "c", .lit "taxicab_stand"] []))

/-- Obligation: t2 (obligation): shall not stand or park; t6 (exception, meets_duty: beside the duty): at any place other than in a taxicab stand; t8 (exception, meets_duty): carried as the node's residue -/
def obligation : Formula := .or (.not standing) inTaxicabStand

def rule : Rule :=
  { id := "LVMC_11_60_040"
    laws := ["LVMC-11-60-040"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations := []
    residues := ["the sentence protects a temporary halt while actually engaged in loading or unloading passengers; the prohibited conduct, standing or parking, already excludes by its definitions a halt while actually engaged in receiving or discharging passengers (read through an open door), so no halt the duty reaches is one the sentence would protect, and the duty is the same whether or not its words hold"]
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_60_040
