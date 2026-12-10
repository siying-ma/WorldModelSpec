/-
  NRS_484B_267_1b_o2 — NRS-484B-267-1b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    p1 (standard): 1. Upon the immediate approach of
    p2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency
    p3 (trigger): making use of flashing lights meeting the requirements of
    p4 (reference): subsection 3 of NRS 484A.480 [DEF-NRS-484A-480-3]
    p5 (subject): the driver of every other vehicle shall
    p6 (exception): except when otherwise directed by a law enforcement officer
    b1 (sibling): (b) Except as otherwise provided in this paragraph
    b2 (sibling): immediately
    b3 (sibling): drive to a position parallel to, and as close as possible to, the right-hand edge or, if applicable, curb of a highway and clear of any intersection
    b7 (obligation): The driver shall not drive to and stop in a position on a paved shoulder of a highway
    b8 (condition): where lawfully placed signage allows a vehicle described in
    b9 (reference): paragraphs (a) to (f), inclusive, of subsection 4 of NRS 484B.210 [list appended below]
    b10 (condition): to drive on the shoulder
    sup (definitional): 4. The provisions of subparagraph (1) of paragraph (c) of subsection 1 do not apply to: (a) An authorized emergency vehicle described in NRS 484A.480; (b) A vehicle which has been issued a permit to operate as an authorized emergency vehicle pursuant to NRS 484A.490; (c) A traffic incident management vehicle; (d) A tow car; (e) A coroner vehicle; or (f) A public transit motor bus, that is being driven on the paved shoulder of a highway where lawfully placed signage allows that vehicle to use the shoulder in that manner.

  Elements (span → atoms, derived):
    p2: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle'], derived []
    p3: atoms ['sig.warning_lamp'], derived [], borrowing ['p4']
    p5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    p6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    b7: atoms ['st.shoulder', 'st.highway', 'st.on_way', 'rel.occupies', 'dev.human_direction', 'dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.motion.at_rest']
    b8: atoms ['dev.regulatory_sign', 'dev.governs'], derived []
    b10: atoms ['st.shoulder'], derived []

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    p4: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  How each is written:
    p1: `immediateApproach e` — prim_closest_approach_within (e, s, p.siren_warning_horizon) and
        prim_closest_approach_distance (e, s, same horizon) ≤ p.siren_warning_clearance.
    p2, p3 (p4): `emergencyApproach e` — e ≠ s; ru_aggregate DEF-NRS-484A-020::authorized_emergency_vehicle,
        or ru_official_vehicle with kind regulatory_agency; sig_warning_lamp red/flashing/front; p1.
    p5: class of s — ru_aggregate DEF-NRS-484A-320::vehicle.
    p6 (lifts_duty): negated in the applicability — a human_direction device of role police_officer,
        indicating proceed, slow or turn (each of the four turn directions), governing a travel
        region s occupies.
    b7, b8, b10: in the obligation, as the record's applicability/obligation texts place them (the
        skeleton's comment listed b8/b10 under the applicability; the record's obligation and its
        branch_1, compliant without the sign, put the signage in the duty): s at rest
        (drv_motion_at_rest, p.halt_speed_tolerance) occupying a shoulder z, paved, on some highway
        (st_on_way), governed by a regulatory sign of code shoulder_use_permitted; 'drive to' is
        `since (approach e) (approach e ∧ ¬ occupies s z)`, the approach re-selected whole (rule 3c);
        the halt excepted (DEF-NRS-484A-260) by a conflict with traffic (u ≠ s of the traffic aggregate,
        closest approach within p.conflict_horizon to at most p.conflict_clearance), a police officer
        indicating stop, a stop sign, or a signal head showing circular_red or flashing_red, each
        governing a travel region s occupies.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_267_1b_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pSirenWarningClearance : Term := .param "p.siren_warning_clearance"
def pSirenWarningHorizon : Term := .param "p.siren_warning_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- p1 (standard, operationalized): the approach of `e` to `s` is immediate: under constant
    velocities the centres approach within p.siren_warning_horizon, to a closest centre distance at
    most p.siren_warning_clearance. -/
def immediateApproach (e : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [.var e, vS] [pSirenWarningHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [.var e, vS] [pSirenWarningHorizon])
             .le pSirenWarningClearance)

/-- p2, p3 (with p4's borrowed words), p1: road user `e`, other than `s`, an authorized emergency
    vehicle or an official vehicle of kind regulatory_agency, showing a lit flashing red lamp facing
    front, whose approach to `s` is immediate. -/
def emergencyApproach (e : String) : Formula :=
  .and (.not (.same (.var e) vS))
    (.and (.or (.atom "ru_aggregate" [.var e, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
               (.and (.atom "ru_official_vehicle" [.var e] [])
                     (.atom "ru_official_vehicle_kind" [.var e, .lit "regulatory_agency"] [])))
      (.and (.atom "sig_warning_lamp" [.var e, .lit "red", .lit "flashing", .lit "front"] [])
            (immediateApproach e)))

/-- A device `d` governs a travel region the subject occupies. -/
def governsOccupied (d : String) : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "dev_governs" [.var d, .var "r"] []) (.atom "rel_occupies" [vS, .var "r"] []))

/-- p6 (exception, lifts_duty): a police officer governing a travel region `s` occupies directs it
    otherwise (proceed, slow or turn). -/
def otherwiseDirected : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.and (.or (.atom "dev_human_direction_indication" [.var "d", .lit "proceed"] [])
             (.or (.atom "dev_human_direction_indication" [.var "d", .lit "slow"] [])
             (.or (.atom "dev_human_direction_indication" [.var "d", .lit "turn(left)"] [])
             (.or (.atom "dev_human_direction_indication" [.var "d", .lit "turn(right)"] [])
             (.or (.atom "dev_human_direction_indication" [.var "d", .lit "turn(straight)"] [])
                  (.atom "dev_human_direction_indication" [.var "d", .lit "turn(u_turn)"] []))))))
            (governsOccupied "d")))

/-- Applicability: p2, p3 (p4 borrowed), p1: some road user e other than s, an authorized emergency
    vehicle or an official vehicle of a regulatory agency, shows a lit flashing red front lamp and
    approaches s immediately; p6 (exception, lifts_duty: negated). The shoulder-use signage (b8,
    b10) is placed in the obligation, as the record's applicability and obligation state it. -/
def applicability : Formula :=
  .and (.existsUser "e" (emergencyApproach "e")) (.not otherwiseDirected)

/-- b7 ('drive to'): the immediate approach of some e has held at every observation since one at
    which it held and s's footprint did not overlap z. -/
def droveTo (z : String) : Formula :=
  .existsUser "e"
    (.since (emergencyApproach "e")
            (.and (emergencyApproach "e") (.not (.atom "rel_occupies" [vS, .var z] []))))

/-- b7, DEF-NRS-484A-260: the halt is excepted — a conflict with other traffic, the directions of a
    police officer (stop), or an official traffic-control device instructing a halt (stop sign,
    signal head showing circular_red or flashing_red) governing a travel region s occupies. -/
def haltExcepted : Formula :=
  .or (.existsUser "u"
        (.and (.not (.same (.var "u") vS))
          (.and (.atom "ru_aggregate" [.var "u", .lit "DEF-NRS-484A-285::traffic"] [])
            (.and (.derived "prim_closest_approach_within" [.var "u", vS] [pConflictHorizon])
                  (.cmp (.quantity "prim_closest_approach_distance" [.var "u", vS] [pConflictHorizon])
                        .le pConflictClearance)))))
  (.or (.existsDevice (.lit "human_direction") "d"
         (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
           (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
                 (governsOccupied "d"))))
  (.or (.existsDevice (.lit "stop_sign") "d" (governsOccupied "d"))
       (.existsDevice (.lit "traffic_signal") "d"
         (.and (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "circular_red"] [])
                    (.atom "dev_traffic_signal_shows" [.var "d", .lit "flashing_red"] []))
               (governsOccupied "d")))))

/-- Obligation: p1 (standard), b7, b8, b10: s is not at rest, having driven to it during the
    immediate approach, on a paved shoulder z of a highway that a shoulder_use_permitted regulatory
    sign governs, unless the halt is excepted as DEF-NRS-484A-260 states. -/
def obligation : Formula :=
  .not
    (.and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.and (.existsRegion (.lit "shoulder") "z"
              (.and (.atom "rel_occupies" [vS, .var "z"] [])
                (.and (.atom "st_shoulder_paved" [.var "z"] [])
                  (.and (.existsRegion (.lit "highway") "h" (.atom "st_on_way" [.var "z", .var "h"] []))
                    (.and (.existsDevice (.lit "regulatory_sign") "g"
                            (.and (.atom "dev_regulatory_sign_code" [.var "g", .lit "shoulder_use_permitted"] [])
                                  (.atom "dev_governs" [.var "g", .var "z"] [])))
                          (droveTo "z"))))))
            (.not haltExcepted)))

def rule : Rule :=
  { id := "NRS_484B_267_1b_o2"
    laws := ["NRS-484B-267-1b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "immediate approach"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.siren_warning_horizon", "p.siren_warning_clearance"]
          convention := "an emergency vehicle's approach is immediate where, under constant velocities, it approaches the subject within the time other road users need to perceive it and clear its path (p.siren_warning_horizon) to a closest centre distance within which the paths conflict (p.siren_warning_clearance)"
          surrogate := false } ]
    residues := ["The words name the classes (paragraphs (a) to (f) of NRS 484B.210(4)) that the shoulder signage allows; no atom reads which classes a sign's legend names independently of a road user that meets it, so the rule reads every shoulder_use_permitted sign as such signage and does not check its classes.", "The appended list of NRS 484B.210(4) only names the classes the signage allows (authorized emergency vehicles, permit holders, traffic incident management vehicles, tow cars, coroner vehicles, public transit motor buses); the rule does not check them against the sign's legend, as stated on the reference span."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_267_1b_o2
