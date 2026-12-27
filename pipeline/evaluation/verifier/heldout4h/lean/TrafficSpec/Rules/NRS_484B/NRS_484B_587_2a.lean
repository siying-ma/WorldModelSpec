/-
  NRS_484B_587_2a — NRS-484B-587-2a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (exception): 2. Except if required by an emergency
    s2 (exception): or as otherwise authorized by subsection 3 [(3) appended below],
    s3 (subject): a person
    s4 (condition): shall not drive
    s5 (subject): a vehicle
    s6 (condition): on a controlled-access highway:
    s7 (obligation): (a) Upon any portion of the highway that lies outside of a marked traffic lane or marked entrance or exit lane;
    s8 (boilerplate): or
    s9 (exception): 3. A person driving a vehicle
    s10 (reference): described in paragraphs (a) to (f), inclusive, of subsection 4 of NRS 484B.210 [list appended below]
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
    s4: atoms [], derived ['drv.motion.at_rest']
    s5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s6: atoms ['rel.occupies', 'st.controlled_access'], derived []
    s7: atoms ['rel.occupies', 'st.shoulder', 'st.median_or_divider', 'st.lane', 'st.ramp_lane', 'st.lane_marking'], derived []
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

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_587_2a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    s5 / class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s3: `ru_subject s` in the applicability (the person read through the vehicle's motion).
    s6: some region of kind `controlled_access` the footprint of s overlaps (`rel_occupies`).
    s1 (lifts_duty): `.not (.fact "fact.emergency_at_hand" [s])` in the applicability.
    s4: `drv_motion_at_rest s` within `p.halt_speed_tolerance` (the duty: not driving = at rest).
    s7: outside a marked lane = s overlaps a shoulder, or a median or divider, or overlaps no lane
        (quantifier over `lane`, which covers ramp lanes) and no ramp lane that `st_lane_marking`
        records as marked with a painted type (broken, solid, double_solid, solid_broken, dotted)
        on its left or right side. The words' two limbs are written apart: a marked traffic lane
        is a lane that is no ramp lane (`st_ramp_lane` negated), a marked entrance or exit lane a
        ramp lane; their union is every marked lane, ramp lanes included, so no lane is excluded.
    s2/s9-s19 (meets_duty, beside the duty): s is a listed vehicle — the authorized emergency
        vehicle aggregate; the declared permit fact; an official vehicle of kind
        incident_management or coroner; the tow car aggregate; the bus aggregate and a transit
        bus — and s overlaps some shoulder, every shoulder it overlaps is paved and governed by a
        regulatory sign of code shoulder_use_permitted whose conditions hold for s, and it overlaps
        no median or divider.
    Case outside_marked_lane (requires halt): shown = at rest; when = outside a marked lane and
        not the subsection 3 exception.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s6: the footprint of s is on a controlled-access region. -/
def onControlledAccess : Formula :=
  .existsRegion (.lit "controlled_access") "ca" (.atom "rel_occupies" [vS, .var "ca"] [])

/-- Applicability: s1 (exception, lifts_duty: negated): 2. Except if required by an emergency; s4 (condition): shall not drive; s6 (condition): on a controlled-access highway: -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and onControlledAccess
      (.not (.fact "fact.emergency_at_hand" [vS])))

/-- s7: a lane region `l` is marked: a painted type on its left or right side. -/
def marked (l : String) : Formula :=
  let types := ["broken", "solid", "double_solid", "solid_broken", "dotted"]
  let leaves := (["left", "right"].flatMap fun sd =>
    types.map fun ty => Formula.atom "st_lane_marking" [.var l, .lit sd, .lit ty] [])
  leaves.foldr (fun φ acc => .or φ acc) .ff

def onShoulder : Formula :=
  .existsRegion (.lit "shoulder") "sh" (.atom "rel_occupies" [vS, .var "sh"] [])

def onMedian : Formula :=
  .existsRegion (.lit "median_or_divider") "md" (.atom "rel_occupies" [vS, .var "md"] [])

/-- s7: a marked traffic lane (a lane that is no entrance or exit lane) or a marked entrance or
    exit lane (a ramp lane) under the footprint; together every marked lane, ramp lanes included. -/
def onMarkedLane : Formula :=
  .or
    (.existsRegion (.lit "lane") "l"
      (.and (.atom "rel_occupies" [vS, .var "l"] [])
        (.and (.not (.atom "st_ramp_lane" [.var "l"] [])) (marked "l"))))
    (.existsRegion (.lit "ramp_lane") "rl" (.and (.atom "rel_occupies" [vS, .var "rl"] []) (marked "rl")))

/-- s7: the footprint of s lies on a portion outside a marked traffic, entrance or exit lane. -/
def outsideMarkedLane : Formula :=
  .or onShoulder (.or onMedian (.not onMarkedLane))

/-- s9/s10/s13–s18: the vehicles listed in NRS 484B.210(4). -/
def listedVehicle : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
  (.or (.fact "fact.emergency_vehicle_permit" [vS])
  (.or (.and (.atom "ru_official_vehicle" [vS] [])
             (.or (.atom "ru_official_vehicle_kind" [vS, .lit "incident_management"] [])
                  (.atom "ru_official_vehicle_kind" [vS, .lit "coroner"] [])))
  (.or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-280::tow_car"] [])
       (.and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-030::bus"] [])
             (.atom "ru_transit_bus" [vS] [])))))

/-- s2/s11/s19: every shoulder s overlaps is paved and signed shoulder_use_permitted for s. -/
def signedShoulderUse : Formula :=
  .and onShoulder
    (.and
      (.forallRegion (.lit "shoulder") "sh2"
        (.implies (.atom "rel_occupies" [vS, .var "sh2"] [])
          (.and (.atom "st_shoulder_paved" [.var "sh2"] [])
            (.existsDevice (.lit "regulatory_sign") "d"
              (.and (.atom "dev_regulatory_sign_code" [.var "d", .lit "shoulder_use_permitted"] [])
                (.and (.atom "dev_governs" [.var "d", .var "sh2"] [])
                  (.derived "prim_conditions_hold" [.var "d", vS] [])))))))
      (.not onMedian))

/-- The subsection 3 exception (meets the duty). -/
def subsection3 : Formula := .and listedVehicle signedShoulderUse

def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Obligation: s2 (exception, meets_duty: beside the duty): or as otherwise authorized by subsection 3 [(3) appended below],; s7 (obligation): (a) Upon any portion of the highway that lies outside of a marked traffic lane or marked entrance or exit lane;; s9 (exception, meets_duty: beside the duty): 3. A person driving a vehicle; s11 (exception, meets_duty: beside the duty): may drive that vehicle on a paved shoulder of a controlled-access highway where lawfully placed signage allows that vehicle to use the shoulder in that manner.; s13 (exception, meets_duty: beside the duty): (a) An authorized emergency vehicle described in NRS 484A.480;; s14 (exception, meets_duty: beside the duty): (b) A vehicle which has been issued a permit to operate as an authorized emergency vehicle pursuant to NRS 484A.490;; s15 (exception, meets_duty: beside the duty): (c) A traffic incident management vehicle;; s16 (exception, meets_duty: beside the duty): (d) A tow car;; s17 (exception, meets_duty: beside the duty): (e) A coroner vehicle;; s18 (exception, meets_duty: beside the duty): or (f) A public transit motor bus,; s19 (exception, meets_duty: beside the duty): that is being driven on the paved shoulder of a highway where lawfully placed signage allows that vehicle to use the shoulder in that manner. -/
def obligation : Formula :=
  .or (.not outsideMarkedLane) (.or atRest subsection3)

def rule : Rule :=
  { id := "NRS_484B_587_2a"
    laws := ["NRS-484B-587-2a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "outside_marked_lane"
          kind := .requires .halt
          shown := atRest
          when := .and outsideMarkedLane (.not subsection3) } ]
    assumptions := []
    intentions := []
    facts := ["fact.emergency_at_hand", "fact.emergency_vehicle_permit"]
    operationalizations := []
    residues := ["The words introduce the list appended from NRS 484B.210(4) and lift a limit of another section (passing upon the right, NRS 484B.210(1)(c)(1)); they are appended here only as the list subsection 3 borrows and say nothing on driving outside a marked lane of a controlled-access highway."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_587_2a
