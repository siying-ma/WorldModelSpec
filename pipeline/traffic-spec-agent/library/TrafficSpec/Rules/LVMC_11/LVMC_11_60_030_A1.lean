/-
  LVMC_11_60_030_A1 — LVMC-11-60-030-A1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (subject): (A) The operator of a bus
    a2 (subject): other than a tour bus
    a3 (obligation): shall: (1) Not stand or park
    a4 (subject): such vehicle
    a5 (condition): upon any
    a6 (condition): street
    a7 (exception): at any place other than a bus stop, bus stand
    a8 (exception): or the origin or destination point for the route to which such vehicle is assigned
    a9 (condition): which has been designated in accordance with
    a10 (reference): Section 11.60.010 [DEF-LVMC-11-60-010] of this Chapter

  Elements (span → atoms, derived):
    a1: atoms ['ru.aggregate=DEF-NRS-484A-030::bus'], derived []
    a2: atoms ['ru.aggregate=DEF-LVMC-11-02-150::tour_bus'], derived []
    a3: atoms [], derived ['drv.motion.standing']
    a4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a5: atoms ['rel.occupies', 'st.highway', 'st.travel_region'], derived []
    a7: atoms ['rel.occupies', 'st.curb_zone'], derived []
    a9: atoms ['st.curb_zone'], derived [], borrowing ['a10']

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    a10: DEF-LVMC-11-60-010: every such bus stop, bus stand, taxicab stand, other stand or origin or destination point shall be designated by appropriate signs

  How each is written:
    a1: class of s = ru_aggregate s "DEF-NRS-484A-030::bus".
    a2: applicability conjunct, not ru_aggregate s "DEF-LVMC-11-02-150::tour_bus".
    a4: applicability conjunct, ru_aggregate s "DEF-NRS-484A-320::vehicle".
    a5/a6: some highway region h with rel_occupies s h, and asm.within_city_limits (a street is a
      highway inside a city).
    a3: obligation duty, not drv_motion_standing s (p.halt_speed_tolerance).
    a7/a9: meets_duty, beside the duty: some curb_zone z with rel_occupies s z and kind bus_stop
      or bus_stand (the designation read from the zone's recorded kind).
    a8: meets_duty, beside the duty: some travel_region r with rel_occupies s r and
      fact.route_terminus_at_region [s, r] declared.
  No choice beyond the record's was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_60_030_A1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s` (a1): ru.aggregate=DEF-NRS-484A-030::bus -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-030::bus"] []

/-- a2: not a tour bus. -/
def notTourBus : Formula :=
  .not (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-150::tour_bus"] [])

/-- a4: such vehicle — the vehicle aggregate for the same road user. -/
def isVehicle : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- a5: upon any street — the footprint of `s` overlaps a highway region. -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- Applicability: a2, a4, a5 (condition): upon any; a6 (condition): street (asm.within_city_limits) -/
def applicability : Formula :=
  .and notTourBus
    (.and isVehicle
      (.and onHighway (.asm "asm.within_city_limits")))

/-- a3: stand or park, read as standing (drv.motion.standing). -/
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

/-- a7 + a9: the footprint of `s` overlaps a curb zone designated a bus stop or a bus stand. -/
def atBusStopOrStand : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (.atom "rel_occupies" [vS, .var "z"] [])
      (.or (.atom "st_curb_zone_kind" [.var "z", .lit "bus_stop"] [])
           (.atom "st_curb_zone_kind" [.var "z", .lit "bus_stand"] [])))

/-- a8: the source declares the travel region `s` occupies an origin or destination point of
    its assigned route. -/
def atRouteTerminus : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.fact "fact.route_terminus_at_region" [vS, .var "r"]))

/-- Obligation: a3 (obligation): shall: (1) Not stand or park; a7 (exception, meets_duty: beside the duty): at any place other than a bus stop, bus stand; a8 (exception, meets_duty: beside the duty): or the origin or destination point for the route to which such vehicle is assigned -/
def obligation : Formula :=
  .or (.not standing) (.or atBusStopOrStand atRouteTerminus)

def rule : Rule :=
  { id := "LVMC_11_60_030_A1"
    laws := ["LVMC-11-60-030-A1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := ["fact.route_terminus_at_region"]
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_60_030_A1
