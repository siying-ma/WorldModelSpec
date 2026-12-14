/-
  NRS_484D_100_1 — NRS-484D-100-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (subject): 1. Every vehicle
    b2 (condition): upon a highway
    b3 (condition): of this State
    b4 (reference): subject to exceptions with respect to parked vehicles as stated in chapters 484A to 484E, inclusive, of NRS
    b5 (obligation): must display lighted lamps and illuminating devices as respectively required in this chapter for different classes of vehicles
    b7 (condition): (a) At any time from one-half hour after sunset to one-half hour before sunrise
    b8 (condition): (b) At any other time when, because of insufficient light or unfavorable atmospheric conditions,
    b9 (condition): persons and vehicles on the highway are not clearly discernible at a distance of 1,000 feet ahead
    b11 (condition): and (c) When directed by an official traffic control device

  Elements (span → atoms, derived):
    b1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b2: atoms ['rel.occupies', 'st.highway'], derived []
    b5: atoms ['sig.headlamp', 'sig.position_lamp'], derived []
    b7: atoms ['env.darkness'], derived []
    b8: atoms ['env.darkness', 'env.visibility'], derived []
    b9: atoms ['env.visibility'], derived []
    b11: atoms ['dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region'], derived []

  Compositions (span → node, as, map):
    b4: NRS_484D_165_3 as exception map {'s': 's'}

  Literals the text states (each written through its Units constructor):
    b9: 1000 ft — 1,000 feet

  Written:
    b1: ru_aggregate(s, DEF-NRS-484A-320::vehicle) as the class of s.
    b2: some region of kind highway that s occupies (rel_occupies).
    b7/b8: env_darkness; b8/b9: env_visibility < 1,000 ft (Units.feet 1000).
    b11: some regulatory_sign d with code lamps_on, prim_conditions_hold(d, s), governing
         (dev_governs) some travel_region r s occupies (rel_occupies).
    b4: .not (.ruleApplies "NRS_484D_165_3" [s ↦ s]) in the applicability.
    b5: sig_headlamp(s) ∈ {low_beam, high_beam} or sig_position_lamp(s).
  No choice beyond the record's was made; no narrowing of my own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484D_100_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-- b9: the literal 1,000 feet, through its Units constructor. -/
def thousandFeet : Term := .lit (Units.feet 1000) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- b2: s's footprint overlaps a highway region. -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- b7 / b8 (insufficient light): env.darkness. -/
def dark : Formula := .atom "env_darkness" [] []

/-- b8 / b9 (unfavorable atmospheric conditions): visibility below the literal 1,000 feet. -/
def poorVisibility : Formula := .cmp (.measure "env_visibility" []) .lt thousandFeet

/-- b11: a regulatory sign of code lamps_on, its conditions holding for s, governing a travel
    region s's footprint overlaps. -/
def lampsOnSign : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_regulatory_sign_code" [.var "d", .lit "lamps_on"] [])
      (.and (.derived "prim_conditions_hold" [.var "d", vS] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- Applicability: b2 upon a highway; b7/b8/b9/b11 the three times; b4 the parked-vehicle
    exception (NRS_484D_165_3, as exception). -/
def applicability : Formula :=
  .and onHighway
    (.and (.or dark (.or poorVisibility lampsOnSign))
      (.not (.ruleApplies "NRS_484D_165_3" [("s", "s")])))

/-- Obligation: b5 — lit lamps displayed: headlamps at low or high beam, or position lamps lit. -/
def obligation : Formula :=
  .or (.atom "sig_headlamp" [vS, .lit "low_beam"] [])
    (.or (.atom "sig_headlamp" [vS, .lit "high_beam"] [])
      (.atom "sig_position_lamp" [vS] []))

def rule : Rule :=
  { id := "NRS_484D_100_1"
    laws := ["NRS-484D-100-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["Every highway a scene of this corpus holds is read as a highway of the State whose law the corpus is; the duty is the same whether or not the words are stated."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484D_100_1
