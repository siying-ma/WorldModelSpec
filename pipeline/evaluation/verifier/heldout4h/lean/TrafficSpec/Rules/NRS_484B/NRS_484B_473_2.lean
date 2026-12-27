/-
  NRS_484B_473_2 — NRS-484B-473-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (trigger): 2. Whenever lights are displayed
    s2 (subject): upon a vehicle
    s3 (condition): lawfully
    s4 (condition): parked
    s5 (condition): at nighttime
    s6 (condition): upon any highway
    s7 (obligation): such lights shall be depressed or dimmed
    s8 (condition): in the event cowl or parking lamps are not used.

  Elements (span → atoms, derived):
    s1: atoms ['sig.headlamp'], derived []
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s5: atoms ['env.darkness'], derived []
    s6: atoms ['rel.occupies', 'st.highway'], derived []
    s7: atoms ['sig.headlamp'], derived []
    s8: atoms ['sig.headlamp'], derived []

  How each is written:
    s2: class `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    s1, s8: `sig_headlamp s low_beam ∨ sig_headlamp s high_beam` (headlamps displayed, not off).
    s3: `lawful (purpose standingOrParking) s` (the record's rule_set).
    s4: `drv_motion_standing s [p.halt_speed_tolerance]` ∨ `holdsFor time
        p.commercial_loading_dwell_time s (drv_motion_at_rest s [p.halt_speed_tolerance])`.
    s5: `env_darkness`.
    s6: some region of kind highway that s occupies (`rel_occupies`).
    s7: `sig_headlamp s low_beam`.
  No choice beyond the record was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_473_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCommercialLoadingDwellTime : Term := .param "p.commercial_loading_dwell_time"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s1, s8: the headlamps displayed (state low_beam or high_beam, i.e. not off): the lights the
    duty concerns, used in place of the cowl or parking lamps. -/
def headlampsDisplayed : Formula :=
  .or (.atom "sig_headlamp" [vS, .lit "low_beam"] [])
      (.atom "sig_headlamp" [vS, .lit "high_beam"] [])

/-- s4: parked — standing (at rest, no door open), or at rest at every observation of the
    window of p.commercial_loading_dwell_time behind (a halt no longer temporary). -/
def parked : Formula :=
  .or (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])
      (.holdsFor .time pCommercialLoadingDwellTime "s"
        (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))

/-- s3: lawfully — s complies with every rule of purpose standing_or_parking engaged for it. -/
def lawfully : Formula := .lawful (.purpose .standingOrParking) "s"

/-- s5: at nighttime — env.darkness. -/
def nighttime : Formula := .atom "env_darkness" [] []

/-- s6: upon any highway — s's footprint overlaps some highway region. -/
def uponHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- Applicability: s1 (trigger): 2. Whenever lights are displayed; s3 (condition): lawfully; s4 (condition): parked; s5 (condition): at nighttime; s6 (condition): upon any highway; s8 (condition): in the event cowl or parking lamps are not used. -/
def applicability : Formula :=
  .and headlampsDisplayed
    (.and parked
      (.and lawfully
        (.and nighttime uponHighway)))

/-- Obligation: s7 (obligation): such lights shall be depressed or dimmed — headlamp state low_beam. -/
def obligation : Formula := .atom "sig_headlamp" [vS, .lit "low_beam"] []

def rule : Rule :=
  { id := "NRS_484B_473_2"
    laws := ["NRS-484B-473-2"]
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

end TrafficSpec.Rules.NRS_484B_473_2
