/-
  LVMC_11_22_090_o2 — LVMC-11-22-090

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (sibling): No person
    s2 (sibling): shall open the door
    s3 (sibling): of a motor vehicle
    s4 (sibling): on the side available to moving traffic
    s5 (sibling): unless and until it is reasonably safe to do so
    s6 (subject): nor shall any person
    s7 (obligation): leave a door open
    s8 (condition): upon the side
    s9 (subject): of a vehicle
    s10 (condition): available to moving traffic
    s11 (standard): for a period of time longer than necessary to load or unload passengers

  Elements (span → atoms, derived):
    s6: atoms ['ru.subject'], derived []
    s7: atoms ['sig.door_open'], derived []
    s8: atoms ['sig.door_open'], derived []
    s9: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s10: atoms ['sig.door_open'], derived []

  How each is written:
    s6: `ru_subject s` in the applicability (the vehicle judged is the ego; the person is read
        through the vehicle, as the record's own agency narrowing states).
    s9: binder class `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s8, s10: `sig_door_open s "traffic"` at the judged observation, in the applicability.
    s7 + s11: obligation `¬ holdsFor time p.door_open_passenger_time s (sig_door_open s "traffic")`:
        violated where the traffic-side door has been open at every observation of the window of
        that length behind; compliant where it was closed at some observation of it or the window
        has not elapsed since the first observation (the record's obligation, verbatim).
  No reading of my own was chosen: `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_22_090_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDoorOpenPassengerTime : Term := .param "p.door_open_passenger_time"

def zeroMetres : Term := .lit Q.zero .metre

/-- s7, s8, s10: a door of `s` open on the side available to moving traffic (sig.door_open, side
    `traffic`). -/
def trafficDoorOpen : Formula := .atom "sig_door_open" [vS, .lit "traffic"] []

/-- s9: Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s6 (the subject judged, ru.subject); s8, s10 (condition): a door open upon the
    side available to moving traffic. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] []) trafficDoorOpen

/-- Obligation: s7 (leave a door open) with s11 (longer than necessary to load or unload
    passengers, operationalized by p.door_open_passenger_time): the traffic-side door has not
    been open at every observation of the window of that length behind. -/
def obligation : Formula :=
  .not (.holdsFor .time pDoorOpenPassengerTime "s" trafficDoorOpen)

def rule : Rule :=
  { id := "LVMC_11_22_090_o2"
    laws := ["LVMC-11-22-090"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "longer than necessary to load or unload passengers"
          concepts := ["sig.door_open"]
          params := ["p.door_open_passenger_time"]
          convention := "passenger boarding and alighting time: a traffic-side door continuously open for longer than the time a passenger needs to board or alight with belongings is open longer than necessary"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_22_090_o2
