/-
  NRS_484D_400_5 — NRS-484D-400-5

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (subject): 5. An authorized emergency vehicle
    g2 (condition): may be equipped with a siren, whistle or bell
    g3 (condition): capable of emitting sound audible under normal conditions from a distance of not less than 500 feet
    g4 (obligation): but the siren must not be used
    g5 (exception): except when the vehicle is operated in response to an emergency call
    g6 (exception): or in the immediate pursuit of an actual or suspected violator of the law
    g7 (exception): in which event the driver of the vehicle may sound the siren
    g8 (exception): to warn pedestrians and other drivers of his or her approach
    g9 (subject): A driver of an emergency vehicle
    g10 (permission): may operate the vehicle’s warning lamps without sounding the siren

  Elements (span → atoms, derived):
    g1: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle'], derived []
    g2: atoms ['sig.siren'], derived []
    g4: atoms ['sig.siren'], derived []
    g7: atoms ['sig.siren'], derived []
    g9: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle'], derived []
    g10: atoms ['sig.warning_lamp', 'sig.siren'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484D_400_5

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    g1, g9: `ru_aggregate s "DEF-NRS-484A-020::authorized_emergency_vehicle"`, written as the
      applicability (the record's applicability states exactly this) with the binder's class
      `.tt`, so that a road user outside the aggregate is outside the applicability and the
      `outside` controls of the two permits cases are exercised (with the atom in the class and
      a `.tt` applicability no witness can hold the class and fail the applicability);
      the driver is read through the vehicle's conduct (the record's observable reading).
    g2: the device is read only through its sounding (`sig_siren`), as the record maps it; being
      equipped is no observed act and only permitted, so the applicability adds nothing beyond
      the class (`.tt`).
    g3, g8: residues (the node's).
    g4: the duty: `sig_siren s` does not hold.
    g5, g6, g7 (meets_duty): beside the duty, `.fact "fact.emergency_call_response" [s]` or
      `.fact "fact.pursuit_of_violator" [s]`: in that event the sounding is compliant. Where the
      siren sounds and neither fact is declared, the disjunction is unknown, as the record states.
      Case `siren_on_call_or_pursuit` (permits): when either fact holds, shown the siren sounding.
    g10: case `warning_lamps_without_siren` (permits): shown a lit warning lamp with the siren
      silent. "warning lamps" names no colour, so a lit lamp of any colour is written as the
      disjunction of `sig_warning_lamp s <colour>` over the four colours the atom admits (one
      leaf; the atom requires a colour argument). The lamp lit with the siren silent already meets
      the duty of g4, so the permission adds nothing to the obligation.
-/

def aevId : String := "DEF-NRS-484A-020::authorized_emergency_vehicle"

def siren : Formula := .atom "sig_siren" [vS] []

def onCallOrPursuit : Formula :=
  .or (.fact "fact.emergency_call_response" [vS]) (.fact "fact.pursuit_of_violator" [vS])

/-- A warning lamp of `s` lit, whatever its colour. -/
def warningLampLit : Formula :=
  .or (.atom "sig_warning_lamp" [vS, .lit "red"] [])
    (.or (.atom "sig_warning_lamp" [vS, .lit "blue"] [])
      (.or (.atom "sig_warning_lamp" [vS, .lit "amber"] [])
        (.atom "sig_warning_lamp" [vS, .lit "white"] [])))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle -/
def clsS : Formula := .tt

/-- Applicability: g2 (condition): may be equipped with a siren, whistle or bell; g3 (condition): capable of emitting sound audible under normal conditions from a distance of not less than 500 feet.
    g2 is read through the sounding only (in the obligation); g3 is a residue. The applicability is
    the record's: s is an authorized emergency vehicle. -/
def applicability : Formula := .atom "ru_aggregate" [vS, .lit aevId] []

/-- Obligation: g4 (obligation): but the siren must not be used; g5 (exception, meets_duty: beside the duty): except when the vehicle is operated in response to an emergency call; g6 (exception, meets_duty: beside the duty): or in the immediate pursuit of an actual or suspected violator of the law; g7 (exception, meets_duty: beside the duty): in which event the driver of the vehicle may sound the siren; g8 (exception, meets_duty: beside the duty): to warn pedestrians and other drivers of his or her approach -/
def obligation : Formula := .or (.not siren) onCallOrPursuit

def cases : List RuleCase :=
  [ { name := "siren_on_call_or_pursuit", kind := .permits, shown := siren, when := onCallOrPursuit }
  , { name := "warning_lamps_without_siren", kind := .permits
      shown := .and warningLampLit (.not siren), when := .tt } ]

def rule : Rule :=
  { id := "NRS_484D_400_5"
    laws := ["NRS-484D-400-5"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases := cases
    assumptions := []
    intentions := []
    facts := ["fact.emergency_call_response", "fact.pursuit_of_violator"]
    operationalizations := []
    residues := ["The audible range describes the device the vehicle may be equipped with; the restriction on using the siren binds its use whatever range the device has, so the duty is the same whether or not the device meets that range.", "The warning of pedestrians and other drivers is what a sounding siren gives whoever is about; the permission in the event of an emergency call or a pursuit does not depend on anyone being present, so the duty is the same whether or not the words hold."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484D_400_5
