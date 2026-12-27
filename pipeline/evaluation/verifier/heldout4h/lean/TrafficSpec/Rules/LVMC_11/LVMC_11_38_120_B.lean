/-
  LVMC_11_38_120_B — LVMC-11-38-120-B

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    r1 (boilerplate): (B)
    r2 (reference): The lights required by this Section [DEF-LVMC-11-38-120-A]
    r3 (obligation): shall be burning
    r4 (boilerplate): whenever
    r5 (subject): such vehicles
    r6 (trigger): are in motion
    r7 (condition): during the period from one-half hour after sunset to one-half hour before sunrise
    r8 (boilerplate): and at any other time when
    r9 (condition): due to insufficient light or unfavorable atmospheric conditions
    r10 (condition): persons and vehicles on the streets are not clearly discernible at a distance of at least five hundred feet ahead

  Elements (span → atoms, derived):
    r3: atoms ['sig.headlamp', 'sig.position_lamp'], derived [], borrowing ['r2']
    r5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    r6: atoms [], derived ['drv.motion.at_rest']
    r7: atoms ['env.darkness'], derived []
    r9: atoms ['env.darkness', 'env.visibility'], derived []
    r10: atoms ['env.visibility'], derived []

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    r2: DEF-LVMC-11-38-120-A: at least one lighted headlamp capable of showing a white light visible at least three hundred feet in the direction in which the same are proceeding, and one tail lamp mounted on the rear which, when lighted, shall emit a red light plainly visible from at least five hundred feet to the rear

  Literals the text states (each written through its Units constructor):
    r10: 500 ft — five hundred feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_38_120_B

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    r5: the subject is a member of the admitted aggregate DEF-NRS-484A-320::vehicle (ru_aggregate).
    r6: "in motion" is the negation of drv.motion.at_rest at p.halt_speed_tolerance.
    r7/r9 (insufficient light): env_darkness, whose boundary relative to sunset/sunrise is the
        reading's parameter (not this file's).
    r9/r10 (unfavorable atmospheric conditions; not discernible at 500 ft): env_visibility strictly
        below the literal five hundred feet. "at least five hundred feet" is not discernible
        at 500 ft, i.e. visibility < 500 ft.
    The two time conditions ("during the period … and at any other time when …") are joined by `or`.
    r3 (borrowing r2): a headlamp burning is sig_headlamp low_beam or high_beam; the tail lamp
        burning is sig_position_lamp. Both are required (`and`).
  No choice beyond the record's mapping was made; no narrowing is declared.
-/

/-- Five hundred feet (r10), the text's literal. -/
def fiveHundredFeet : Term := .lit (Units.feet 500) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- r6: in motion — not at rest. -/
def inMotion : Formula := .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- r7, r9: insufficient light. -/
def dark : Formula := .atom "env_darkness" [] []

/-- r9, r10: visibility below five hundred feet. -/
def poorVisibility : Formula := .cmp (.measure "env_visibility" []) .lt fiveHundredFeet

/-- Applicability: r6 (trigger): are in motion; r7 (condition): during the period from one-half hour after sunset to one-half hour before sunrise; r9 (condition): due to insufficient light or unfavorable atmospheric conditions; r10 (condition): persons and vehicles on the streets are not clearly discernible at a distance of at least five hundred feet ahead -/
def applicability : Formula := .and inMotion (.or dark poorVisibility)

/-- r3/r2: a lighted headlamp. -/
def headlampBurning : Formula :=
  .or (.atom "sig_headlamp" [vS, .lit "low_beam"] []) (.atom "sig_headlamp" [vS, .lit "high_beam"] [])

/-- r3/r2: a lighted tail lamp. -/
def tailLampBurning : Formula := .atom "sig_position_lamp" [vS] []

/-- Obligation: r3 (obligation): shall be burning -/
def obligation : Formula := .and headlampBurning tailLampBurning

def rule : Rule :=
  { id := "LVMC_11_38_120_B"
    laws := ["LVMC-11-38-120-B"]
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
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_38_120_B
