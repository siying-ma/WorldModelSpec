/-
  LVMC_11_18_020 — LVMC-11-18-020

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (definitional): The City Traffic Engineer is authorized to mark and maintain with yellow paint or road buttons crosswalks approximately twelve feet in width at intersections in the vicinity of schools where in the opinion of the City Traffic Engineer crossing the roadway by schoolchildren is unsafe
    d2 (definitional): The City Traffic Engineer, if necessary, is further authorized to mark and maintain with a distinguishing color or road buttons upon the pavement or by signs erected along the curb in a conspicuous manner, the words "School-Xing," not less than one hundred feet in advance of each crosswalk established
    b1 (boilerplate): and
    o1 (obligation): it shall be unlawful for the operator of any vehicle to drive into a crosswalk
    t1 (trigger): where there is displayed a sign with the words "School-Xing,"
    c1 (condition): when there is in the crosswalk upon the side of the roadway on which said vehicle is coming
    c2 (condition): any person
    c3 (condition): attempting to cross the street

  Elements (span → atoms, derived):
    o1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'st.crosswalk', 'rel.occupies'], derived ['drv.position.enters_region']
    t1: atoms ['dev.zone_sign', 'dev.governs', 'st.entrance_of', 'st.travel_region', 'rel.occupies'], derived []
    c1: atoms ['rel.occupies', 'st.crosswalk', 'st.travel_region', 'st.lane_direction'], derived []
    c2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c3: atoms ['rel.occupies'], derived []

  How each span is written:
    class of s (o1 'any vehicle'): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    t1: the selection of (d, c, w), `selection` below: a device d of kind zone_sign
        (`existsDevice "zone_sign"`) whose `dev_zone_sign_kind` is school_crossing and which is not
        an end sign (`not dev_zone_sign_end`), governing (`dev_governs d c`) a travel region c
        (`existsRegion "travel_region"`) that s occupies (`rel_occupies s c`), and a crosswalk w
        (`existsRegion "crosswalk"`) recorded as marking c's entrance (`st_entrance_of w c`).
        The applicability is that some such (d, c, w) exists.
    o1: for every such (d, c, w) — the obligation re-states the applicability's whole selection
        (hard rule 3c) — s does not enter w (`drv_position_enters_region s w`) while a person is
        there (below).
    c1/c2/c3: some road user p, not s (`not (same p s)`), not a member of
        DEF-NRS-484A-320::vehicle (`not ru_aggregate p …`), occupies w (`rel_occupies p w`), and
        occupies a travel region l (`rel_occupies p l`) whose designated direction has a positive
        dot product with c's (`st_lane_direction` x/y components:
        lx·cx + ly·cy > 0).
    No choice beyond the record's: the record states the selection, the quantifiers (every such
    crosswalk) and the dot-product reading of the side.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_18_020

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

def vD : Arg := .var "d"
def vC : Arg := .var "c"
def vW : Arg := .var "w"
def vP : Arg := .var "p"
def vL : Arg := .var "l"

def vehicleAgg : Arg := .lit "DEF-NRS-484A-320::vehicle"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, vehicleAgg] []

/-- t1: the School-Xing sign d (zone sign of kind school_crossing, not an end sign) governs the
    carrier c that s occupies, and the crosswalk w is recorded as marking c's entrance. -/
def selection : Formula :=
  .and (.atom "dev_zone_sign_kind" [vD, .lit "school_crossing"] [])
    (.and (.not (.atom "dev_zone_sign_end" [vD] []))
      (.and (.atom "dev_governs" [vD, vC] [])
        (.and (.atom "rel_occupies" [vS, vC] [])
          (.atom "st_entrance_of" [vW, vC] []))))

/-- The selection under its quantifiers: some School-Xing sign d, travel region c, crosswalk w. -/
def existsSelection : Formula :=
  .existsDevice (.lit "zone_sign") "d"
    (.existsRegion (.lit "travel_region") "c"
      (.existsRegion (.lit "crosswalk") "w" selection))

/-- c1: the dot product of l's designated direction with c's is positive. -/
def sameSide : Formula :=
  .cmp
    (.add (.mul (.measure "st_lane_direction" [vL, .lit "x"]) (.measure "st_lane_direction" [vC, .lit "x"]))
          (.mul (.measure "st_lane_direction" [vL, .lit "y"]) (.measure "st_lane_direction" [vC, .lit "y"])))
    .gt (.lit Q.zero .ratio)

/-- c1/c2/c3: some person p (a road user other than s, not a vehicle) occupies w and a travel
    region l on the side of the roadway on which s is coming. -/
def personInCrosswalk : Formula :=
  .existsUser "p"
    (.and (.not (.same vP vS))
      (.and (.not (.atom "ru_aggregate" [vP, vehicleAgg] []))
        (.and (.atom "rel_occupies" [vP, vW] [])
          (.existsRegion (.lit "travel_region") "l"
            (.and (.atom "rel_occupies" [vP, vL] []) sameSide)))))

/-- Applicability: t1 (trigger): where there is displayed a sign with the words "School-Xing," -/
def applicability : Formula := existsSelection

/-- Obligation: o1 (obligation): it shall be unlawful for the operator of any vehicle to drive into
    a crosswalk [c1–c3: when a person attempting to cross is in it on the vehicle's side], for every
    crosswalk the applicability selects. -/
def obligation : Formula :=
  .forallDevice (.lit "zone_sign") "d"
    (.forallRegion (.lit "travel_region") "c"
      (.forallRegion (.lit "crosswalk") "w"
        (.implies selection
          (.not (.and (.derived "drv_position_enters_region" [vS, vW] []) personInCrosswalk)))))

def rule : Rule :=
  { id := "LVMC_11_18_020"
    laws := ["LVMC-11-18-020"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["Authorization to the City Traffic Engineer to mark school crosswalks: it imposes no duty on a road user and decides nothing the rule reads; the crosswalk's presence on the road is read in o1 and t1.", "Authorization to the City Traffic Engineer to mark or sign the words School-Xing in advance of each such crosswalk: no duty on a road user; the sign the duty turns on is read in t1, and the placement distance governs the engineer, not the driver."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_18_020
