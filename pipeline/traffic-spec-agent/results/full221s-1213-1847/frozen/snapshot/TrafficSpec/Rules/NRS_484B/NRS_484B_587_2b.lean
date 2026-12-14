/-
  NRS_484B_587_2b — NRS-484B-587-2b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (exception): 2. Except if required by an emergency
    s2 (exception): or as otherwise authorized by subsection 3 [(3) appended below],
    s3 (subject): a person
    s4 (condition): shall not drive
    s5 (subject): a vehicle
    s6 (condition): on a controlled-access highway:
    s7 (obligation): (b) Across any solid white line that separates an entrance or exit lane from a marked traffic lane.
    s9 (exception): 3. A person driving a vehicle
    s10 (reference): described in paragraphs (a) to (f), inclusive, of subsection 4 of NRS 484B.210
    s11 (exception): may drive that vehicle on a paved shoulder of a controlled-access highway where lawfully placed signage allows that vehicle to use the shoulder in that manner.
    s12 (reference): 4. The provisions of subparagraph (1) of paragraph (c) of subsection 1 do not apply to:
    s13 (exception): (a) An authorized emergency vehicle described in NRS 484A.480;
    s14 (exception): (b) A vehicle which has been issued a permit to operate as an authorized emergency vehicle pursuant to NRS 484A.490;
    s15 (exception): (c) A traffic incident management vehicle;
    s16 (exception): (d) A tow car;
    s17 (exception): (e) A coroner vehicle;
    s18 (exception): or (f) A public transit motor bus,
    s19 (exception): that is being driven on the paved shoulder of a highway where lawfully placed signage allows that vehicle to use the shoulder in that manner.

  Elements (span → atoms, derived):
    s2: atoms ['dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.shoulder'], derived []
    s3: atoms ['ru.subject'], derived []
    s4: atoms [], derived ['drv.lane.enters_neighbour_lane']
    s5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s6: atoms ['rel.occupies', 'st.controlled_access'], derived []
    s7: atoms ['rel.occupies', 'st.lane', 'st.ramp_lane', 'st.lane_adjacency', 'st.lane_marking'], derived ['drv.lane.enters_neighbour_lane']
    s9: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle', 'ru.aggregate=DEF-NRS-484A-280::tow_car', 'ru.aggregate=DEF-NRS-484A-030::bus', 'ru.transit_bus'], derived [], borrowing ['s10']
    s11: atoms ['rel.occupies', 'st.shoulder', 'st.controlled_access', 'dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold'], derived []
    s13: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle'], derived []
    s15: atoms ['ru.official_vehicle'], derived []
    s16: atoms ['ru.aggregate=DEF-NRS-484A-280::tow_car'], derived []
    s17: atoms ['ru.official_vehicle'], derived []
    s18: atoms ['ru.aggregate=DEF-NRS-484A-030::bus', 'ru.transit_bus'], derived []
    s19: atoms ['dev.governs', 'dev.regulatory_sign', 'prim.conditions_hold', 'rel.occupies', 'st.shoulder'], derived []

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    s10: NRS-484B-210-1: (a) An authorized emergency vehicle described in NRS 484A.480; (b) A vehicle which has been issued a permit to operate as an authorized emergency vehicle pursuant to NRS 484A.490; (c) A traffic incident management vehicle; (d) A tow car; (e) A coroner vehicle; or (f) A public transit motor bus,

  How each span is written:
    s5 (class): ru_aggregate(s, DEF-NRS-484A-320::vehicle).
    s3: ru_subject(s) in the applicability (agency reading, the record's).
    s6: some controlled_access region the footprint of s overlaps (rel_occupies).
    s1 (lifts_duty): ¬ fact.emergency_at_hand(s) in the applicability.
    s4/s7 (duty): for every lane origin and every lane target (the `lane` quantifier covers ramp
      lanes, which refine it), where exactly one of the two is a ramp lane (st_ramp_lane on each,
      the other being a marked traffic lane: a lane that is no ramp lane), and for side d ∈ {left,
      right} written as two disjuncts, it is not the case that drv_lane_enters_neighbour_lane(s,
      origin, target, d) (tolerance p.following_heading_tolerance) holds with st_lane_adjacency
      (origin, d, target), rel_occupies(s, origin) and origin's d-side marking of type solid or
      double_solid and colour white.
    s2/s9/s10/s11/s13–s19 (meets_duty, beside the duty): s is a listed vehicle — authorized
      emergency vehicle aggregate; fact.emergency_vehicle_permit(s); ru_official_vehicle with kind
      incident_management or coroner; tow_car aggregate; bus aggregate and ru_transit_bus — and its
      footprint overlaps a shoulder (st.shoulder via the quantifier kind) that is paved, governed
      (dev_governs) by a regulatory sign (quantifier kind) of code shoulder_use_permitted whose
      conditions hold for s (prim_conditions_hold).
    s11's "of a controlled-access highway" is not repeated inside the exception: the applicability
      already requires the footprint on a controlled-access region, and no claimed relation ties
      the shoulder to that region.
    s12: residue (the record's).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_587_2b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vO : Arg := .var "origin"
def vT : Arg := .var "target"
def vSh : Arg := .var "sh"
def vG : Arg := .var "g"

def occ (x r : Arg) : Formula := .atom "rel_occupies" [x, r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s6: the vehicle's footprint overlaps a controlled-access region. -/
def onControlledAccess : Formula :=
  .existsRegion (.lit "controlled_access") "ca" (occ vS (.var "ca"))

/-- Applicability: s1 (exception, lifts_duty: negated): 2. Except if required by an emergency; s4 (condition): shall not drive; s6 (condition): on a controlled-access highway: -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and onControlledAccess
      (.not (.fact "fact.emergency_at_hand" [vS])))

/-- s7: the region is an entrance or exit lane. -/
def ramp (r : Arg) : Formula := .atom "st_ramp_lane" [r] []

/-- s7: exactly one of origin and target is an entrance or exit lane, the other a marked traffic lane. -/
def oneRamp : Formula :=
  .or (.and (ramp vO) (.not (ramp vT)))
      (.and (.not (ramp vO)) (ramp vT))

/-- s7: a solid white line (solid or double solid, white) on the given side of origin. -/
def solidWhite (side : String) : Formula :=
  .or (.atom "st_lane_marking" [vO, .lit side, .lit "solid", .lit "white"] [])
      (.atom "st_lane_marking" [vO, .lit side, .lit "double_solid", .lit "white"] [])

/-- s4/s7: the body reaches target, origin's side neighbour, across origin's marking on that side. -/
def crossesOn (side : String) : Formula :=
  .and (.derived "drv_lane_enters_neighbour_lane" [vS, vO, vT, .lit side] [pFollowingHeadingTolerance])
    (.and (.atom "st_lane_adjacency" [vO, .lit side, vT] [])
      (.and (occ vS vO) (solidWhite side)))

/-- s7: the duty: no such crossing between a ramp lane and a traffic lane. -/
def duty : Formula :=
  .forallRegion (.lit "lane") "origin"
    (.forallRegion (.lit "lane") "target"
      (.not (.and oneRamp (.or (crossesOn "left") (crossesOn "right")))))

/-- s9/s10/s13–s18: the vehicles listed in NRS 484B.210(4)(a)–(f). -/
def listedVehicle : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
  (.or (.fact "fact.emergency_vehicle_permit" [vS])
  (.or (.and (.atom "ru_official_vehicle" [vS] [])
             (.or (.atom "ru_official_vehicle_kind" [vS, .lit "incident_management"] [])
                  (.atom "ru_official_vehicle_kind" [vS, .lit "coroner"] [])))
  (.or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-280::tow_car"] [])
       (.and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-030::bus"] [])
             (.atom "ru_transit_bus" [vS] [])))))

/-- s2/s11/s19: the footprint overlaps a paved shoulder governed by a regulatory sign
    `shoulder_use_permitted` whose conditions hold for s. -/
def onSignedShoulder : Formula :=
  .existsRegion (.lit "shoulder") "sh"
    (.and (occ vS vSh)
      (.and (.atom "st_shoulder_paved" [vSh] [])
        (.existsDevice (.lit "regulatory_sign") "g"
          (.and (.atom "dev_regulatory_sign_code" [vG, .lit "shoulder_use_permitted"] [])
            (.and (.atom "dev_governs" [vG, vSh] [])
              (.derived "prim_conditions_hold" [vG, vS] []))))))

def exception : Formula := .and listedVehicle onSignedShoulder

/-- Obligation: s2 (exception, meets_duty: beside the duty): or as otherwise authorized by subsection 3 [(3) appended below],; s7 (obligation): (b) Across any solid white line that separates an entrance or exit lane from a marked traffic lane.; s9 (exception, meets_duty: beside the duty): 3. A person driving a vehicle; s11 (exception, meets_duty: beside the duty): may drive that vehicle on a paved shoulder of a controlled-access highway where lawfully placed signage allows that vehicle to use the shoulder in that manner.; s13 (exception, meets_duty: beside the duty): (a) An authorized emergency vehicle described in NRS 484A.480;; s14 (exception, meets_duty: beside the duty): (b) A vehicle which has been issued a permit to operate as an authorized emergency vehicle pursuant to NRS 484A.490;; s15 (exception, meets_duty: beside the duty): (c) A traffic incident management vehicle;; s16 (exception, meets_duty: beside the duty): (d) A tow car;; s17 (exception, meets_duty: beside the duty): (e) A coroner vehicle;; s18 (exception, meets_duty: beside the duty): or (f) A public transit motor bus,; s19 (exception, meets_duty: beside the duty): that is being driven on the paved shoulder of a highway where lawfully placed signage allows that vehicle to use the shoulder in that manner. -/
def obligation : Formula := .or duty exception

def rule : Rule :=
  { id := "NRS_484B_587_2b"
    laws := ["NRS-484B-587-2b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := ["fact.emergency_at_hand", "fact.emergency_vehicle_permit"]
    operationalizations := []
    residues := ["The words introduce the list appended from NRS 484B.210(4) and lift a limit of another section (passing upon the right, NRS 484B.210(1)(c)(1)); they are appended here only as the list subsection 3 borrows and say nothing on crossing a solid white line on a controlled-access highway."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_587_2b
