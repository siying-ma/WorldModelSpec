/-
  LVMC_11_48_060 — LVMC-11-48-060

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (condition): Streets
    f2 (condition): other than truck routes
    f3 (obligation): shall not be used
    f4 (trigger): as through routes from one truck route to another
    f5 (exception): unless pick-up, delivery or essential use is required enroute

  Elements (span → atoms, derived):
    f1: atoms ['rel.occupies', 'st.travel_region', 'st.intersection', 'st.highway', 'st.on_way'], derived []
    f2: atoms ['dev.regulatory_sign', 'dev.governs'], derived []
    f3: atoms ['ru.aggregate=DEF-NRS-484A-305::truck', 'rel.occupies'], derived []
    f4: atoms ['dev.regulatory_sign', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.on_way', 'st.highway'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_48_060

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.

  f2 / f4 (truck route): a travel region `r` is a truck route where some regulatory sign of code
    `truck_route` governs it (`truckRoute r`: `dev_regulatory_sign` as the device quantifier's kind,
    `dev_regulatory_sign_code … truck_route`, `dev_governs`). `onTruckRoute` is s's footprint
    overlapping such a region (`rel_occupies`).
  f4 (through route from one truck route to another): `fromOtherRoute t2` holds where s overlaps a
    truck-route travel region t1 lying on a highway h1 (`st_on_way`) on which t2 does not lie.
    `stretch t2` is `since (¬onTruckRoute ∧ ¬fact.call_due_enroute) (fromOtherRoute t2)`: an
    observation at which s was on such a t1, and at every later one up to here s overlapped no
    truck-route region and the source declared no call due en route (f5, lifts_duty, so it sits in
    the applicability, negated, at every observation of the stretch). `since` is non-strict and the
    language has no "previous observation": at the arrival `onTruckRoute` holds, so `stretch t2` is
    false there unless s also overlaps a truck route t1 on another highway at the arrival itself;
    `rises (¬ stretch t2)` therefore reads the stretch as it stood at the previous observation.
    The arrival itself is `rises onTruckRoute` with s overlapping t2, a truck-route travel region.
  f1 / f2 / f3 (street other than a truck route, used by the truck): `street` holds where s
    overlaps a travel region u that is no intersection (no intersection region s overlaps is u),
    that no truck_route sign governs, and that lies on a highway. The obligation re-reads the same
    stretch (every observation since s last overlapped a truck-route region, the arrival excluded)
    as `since (¬onTruckRoute) (street ∧ ¬onTruckRoute)`, again taken at the previous observation by
    `rises (¬ …)`, and forbids it.
  f3 (class): s is a DEF-NRS-484A-305::truck (`ru_aggregate`).
-/

/-- Region `r` is governed by a regulatory sign of code truck_route. -/
def truckRoute (r : String) : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_regulatory_sign_code" [.var "d", .lit "truck_route"] [])
          (.atom "dev_governs" [.var "d", .var r] []))

/-- s's footprint overlaps a truck-route travel region. -/
def onTruckRoute : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] []) (truckRoute "r"))

/-- s overlaps a truck-route travel region t1 lying on a highway h1 on which t2 does not lie. -/
def fromOtherRoute (t2 : String) : Formula :=
  .existsRegion (.lit "travel_region") "t1"
    (.and (.and (.atom "rel_occupies" [vS, .var "t1"] []) (truckRoute "t1"))
          (.existsRegion (.lit "highway") "h1"
            (.and (.atom "st_on_way" [.var "t1", .var "h1"] [])
                  (.not (.atom "st_on_way" [.var t2, .var "h1"] [])))))

/-- Since s was last on such a t1: on no truck route, and no call declared due en route (f5). -/
def stretch (t2 : String) : Formula :=
  .since (.and (.not onTruckRoute) (.not (.fact "fact.call_due_enroute" [vS])))
         (fromOtherRoute t2)

/-- s overlaps a street other than a truck route: a travel region that is no intersection, that no
    truck_route sign governs, lying on a highway. -/
def street : Formula :=
  .existsRegion (.lit "travel_region") "u"
    (.and (.and (.and (.atom "rel_occupies" [vS, .var "u"] [])
                      (.not (.existsRegion (.lit "intersection") "i"
                        (.and (.atom "rel_occupies" [vS, .var "i"] []) (.same (.var "i") (.var "u"))))))
                (.not (truckRoute "u")))
          (.existsRegion (.lit "highway") "h"
            (.atom "st_on_way" [.var "u", .var "h"] [])))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-305::truck -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-305::truck"] []

/-- Applicability: f1 (condition): Streets; f2 (condition): other than truck routes; f4 (trigger): as through routes from one truck route to another; f5 (exception, lifts_duty: negated): unless pick-up, delivery or essential use is required enroute -/
def applicability : Formula :=
  .and (.rises onTruckRoute)
    (.existsRegion (.lit "travel_region") "t2"
      (.and (.and (.atom "rel_occupies" [vS, .var "t2"] []) (truckRoute "t2"))
            (.rises (.not (stretch "t2")))))

/-- Obligation: f3 (obligation): shall not be used -/
def obligation : Formula :=
  .not (.rises (.not (.since (.not onTruckRoute) (.and street (.not onTruckRoute)))))

def rule : Rule :=
  { id := "LVMC_11_48_060"
    laws := ["LVMC-11-48-060"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := ["fact.call_due_enroute"]
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_48_060
