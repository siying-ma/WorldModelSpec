/-
  LVMC_11_60_030_A5 — LVMC-11-60-030-A5

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): (A) The operator of a bus
    s2 (subject): other than a tour bus
    s3 (obligation): shall: (5) Not stand or park a bus
    s4 (condition): at a bus stop
    s5 (condition): or an origin or destination point
    s6 (condition): for a period of time longer than has been designated for such bus stop or origin or destination point
    s7 (reference): in accordance with Section 11.60.010 [DEF-LVMC-11-60-010]

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-030::bus'], derived []
    s2: atoms ['ru.aggregate=DEF-LVMC-11-02-150::tour_bus'], derived []
    s3: atoms ['ru.aggregate=DEF-NRS-484A-030::bus'], derived ['drv.motion.standing']
    s4: atoms ['rel.occupies', 'st.curb_zone', 'st.travel_region'], derived []
    s6: atoms ['dev.zone_sign', 'dev.regulatory_sign', 'dev.governs', 'rel.occupies', 'st.travel_region', 'kin.time'], derived ['drv.motion.standing'], borrowing ['s7']

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    s7: DEF-LVMC-11-60-010: he may designate the length of time that a bus may stand or park at each

  How each span is written:
    s1: the binder class `ru_aggregate s "DEF-NRS-484A-030::bus"`.
    s2: `.not (ru_aggregate s "DEF-LVMC-11-02-150::tour_bus")` in the applicability.
    s4: a curb zone `r` (existsRegion curb_zone) of kind bus_stop (st_curb_zone_kind) whose
        footprint overlap by `s` is observed (rel_occupies s r).
    s5: a region `r` the fact fact.route_terminus_at_region declares for (s, r), of kind curb
        zone or travel region (the applicability's "curb zone or travel region"), occupied by `s`.
        Written as two region quantifiers, one per kind.
    s6: the designated period is the duration limit (dev_zone_sign_duration_limit, s) of a zone
        sign or a regulatory sign (two device quantifiers) that governs (dev_governs) a travel region
        `t` that `s` occupies at the same observation; a sign "states a limit" where its limit is
        a decided non-negative time. The period stood is `Term.sinceRise` (the kin.time elapsed)
        of "s standing and occupying r"; violated where s stands at r now and that time exceeds
        the limit.
    s3: drv.motion.standing s with p.halt_speed_tolerance.
    The obligation repeats the whole selection of r (bus stop, or declared terminus of either kind)
    and of the sign (3c).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_60_030_A5

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre
def zeroSeconds : Term := .lit Q.zero .second

def vR : Arg := .var "r"
def vT : Arg := .var "t"
def vD : Arg := .var "d"

/-- s1: the subject is a bus. -/
def isBus : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-030::bus"] []

/-- s2: the subject is a tour bus (excluded). -/
def isTourBus : Formula := .atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-150::tour_bus"] []

/-- s3: the subject is standing (DEF-NRS-484A-250, parking being a standing). -/
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

def occupiesR : Formula := .atom "rel_occupies" [vS, vR] []

/-- s5: the source declares `r` an origin or destination point of the route `s` serves. -/
def terminusR : Formula := .fact "fact.route_terminus_at_region" [vS, vR]

/-- s4/s5: the selected region `r` (bound by the caller's quantifier) and the body `φ` on it:
    a bus_stop curb zone `s` occupies, or a curb zone or travel region `s` occupies that the source
    declares a terminus of its route. -/
def atStopOrPoint (φ : Formula) : Formula :=
  .or (.existsRegion (.lit "curb_zone") "r"
        (.and occupiesR (.and (.atom "st_curb_zone_kind" [vR, .lit "bus_stop"] []) φ)))
    (.or (.existsRegion (.lit "curb_zone") "r" (.and occupiesR (.and terminusR φ)))
         (.existsRegion (.lit "travel_region") "r" (.and occupiesR (.and terminusR φ))))

/-- s6: the duration limit of sign `d`. -/
def limitD : Term := .measure "dev_zone_sign_duration_limit" [vD]

/-- s6: sign `d` governs a travel region `s` occupies at this observation. -/
def governsOccupied : Formula :=
  .existsRegion (.lit "travel_region") "t"
    (.and (.atom "rel_occupies" [vS, vT] []) (.atom "dev_governs" [vD, vT] []))

/-- s6: some zone sign or regulatory sign stating a duration limit governs a travel region `s`
    occupies, and `φ` holds of it. -/
def signLimit (φ : Formula) : Formula :=
  let body : Formula := .and governsOccupied (.and (.cmp limitD .ge zeroSeconds) φ)
  .or (.existsDevice (.lit "zone_sign") "d" body)
      (.existsDevice (.lit "regulatory_sign") "d" body)

/-- s3+s6: `s` stands at `r` now and has stood there continuously for longer than `d`'s limit. -/
def overstay : Formula :=
  let here : Formula := .and standing occupiesR
  .and here (.cmp (.sinceRise here) .gt limitD)

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-030::bus -/
def clsS : Formula := isBus

/-- Applicability: s4 (condition): at a bus stop; s5 (condition): or an origin or destination point; s6 (condition): for a period of time longer than has been designated for such bus stop or origin or destination point -/
def applicability : Formula :=
  .and (.not isTourBus) (.and (atStopOrPoint .tt) (signLimit .tt))

/-- Obligation: s3 (obligation): shall: (5) Not stand or park a bus -/
def obligation : Formula :=
  .not (atStopOrPoint (signLimit overstay))

def rule : Rule :=
  { id := "LVMC_11_60_030_A5"
    laws := ["LVMC-11-60-030-A5"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := ["fact.route_terminus_at_region"]
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_60_030_A5
