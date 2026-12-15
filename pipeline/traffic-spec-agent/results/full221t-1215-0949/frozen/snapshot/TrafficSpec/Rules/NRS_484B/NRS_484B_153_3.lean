/-
  NRS_484B_153_3 — NRS-484B-153-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 3.
    s2 (subject): A person
    s3 (obligation): shall not leave open a door on the side
    s4 (subject): of a vehicle
    s5 (condition): which is closest to passing traffic
    s6 (standard): longer than is necessary for immediate loading or unloading of passengers or cargo

  Elements (span → atoms, derived):
    s2: atoms ['ru.subject'], derived []
    s3: atoms ['sig.door_open'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['sig.door_open'], derived []

  Writing:
    s4: binder class ru_aggregate(s, "DEF-NRS-484A-320::vehicle").
    s2: ru_subject(s) in the applicability (the judged road user; agency reading is the record's).
    s3+s5: sig_door_open(s, "traffic") — the traffic-side door open — in the applicability.
    s6: obligation sinceRise(sig_door_open(s, traffic)) ≤ p.door_open_loading_time; sinceRise is
        counted on the observation instants (kin.time). Time before the recording is not counted.
    No choice beyond the record's was made.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_153_3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDoorOpenLoadingTime : Term := .param "p.door_open_loading_time"

def zeroMetres : Term := .lit Q.zero .metre

/-- s3 + s5: a door of `s` open on the side closest to passing traffic (sig.door_open, side traffic). -/
def trafficDoorOpen : Formula := .atom "sig_door_open" [vS, .lit "traffic"] []

/-- Class of `s` (s4): ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s2 (the judged road user, ru.subject) and s5 (condition): the door on the side
    closest to passing traffic is open at the observation. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] []) trafficDoorOpen

/-- Obligation: s3 + s6: the time since the traffic-side door last became open (Term.sinceRise,
    counted on kin.time) is at most p.door_open_loading_time. -/
def obligation : Formula :=
  .cmp (.sinceRise trafficDoorOpen) .le pDoorOpenLoadingTime

def rule : Rule :=
  { id := "NRS_484B_153_3"
    laws := ["NRS-484B-153-3"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "longer than is necessary for immediate loading or unloading of passengers or cargo"
          concepts := ["kin.time", "sig.door_open"]
          params := ["p.door_open_loading_time"]
          convention := "loading dwell: the time the traffic-side door has stayed open since it was last opened (Term.sinceRise of the traffic-side door open, counted on kin.time) is at most the time a person needs for the immediate loading or unloading of passengers or of hand-carried cargo through one door; the length of the opening enters by degree."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_153_3
