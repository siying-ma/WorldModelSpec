/-
  NRS_484B_267_1b_o2 — NRS-484B-267-1b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (standard): 1. Upon the immediate approach of
    a2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency,
    a3 (trigger): making use of flashing lights
    a4 (reference): meeting the requirements of subsection 3 of NRS 484A.480 [DEF-NRS-484A-480-3],
    a5 (subject): the driver of every other vehicle shall,
    a6 (exception): except when otherwise directed by a law enforcement officer:
    a7 (sibling): (b) Except as otherwise provided in this paragraph,
    a8 (sibling): immediately drive to a position parallel to, and as close as possible to, the right-hand edge or, if applicable, curb of a highway and clear of any intersection.
    b1 (subject): The driver
    b2 (obligation): shall not drive to and stop in a position
    b3 (condition): on a paved shoulder of a highway
    b4 (condition): where lawfully placed signage allows a vehicle described in paragraphs (a) to (f), inclusive, of subsection 4 of NRS 484B.210 [list appended below] to drive on the shoulder.
    b5 (definitional): 4. The provisions of subparagraph (1) of paragraph (c) of subsection 1 do not apply to:
    b6 (definitional): (a) An authorized emergency vehicle described in NRS 484A.480; (b) A vehicle which has been issued a permit to operate as an authorized emergency vehicle pursuant to NRS 484A.490; (c) A traffic incident management vehicle; (d) A tow car; (e) A coroner vehicle; or (f) A public transit motor bus, that is being driven on the paved shoulder of a highway where lawfully placed signage allows that vehicle to use the shoulder in that manner.

  Elements (span → atoms, derived):
    a2: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle'], derived []
    a3: atoms ['sig.warning_lamp'], derived [], borrowing ['a4']
    a5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    b1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b2: atoms ['rel.occupies', 'dev.governs', 'dev.human_direction', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'st.travel_region', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.motion.at_rest', 'drv.position.enters_region', 'drv.interaction.in_path_ahead']
    b3: atoms ['st.shoulder', 'st.on_way', 'st.highway', 'rel.occupies'], derived []
    b4: atoms ['dev.regulatory_sign', 'dev.governs', 'st.shoulder'], derived []
    b5: atoms ['st.shoulder', 'dev.regulatory_sign'], derived []
    b6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.aggregate=DEF-NRS-484A-280::tow_car', 'ru.aggregate=DEF-NRS-484A-030::bus', 'st.shoulder', 'dev.regulatory_sign', 'dev.governs'], derived []

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    a4: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  How each span is written:
    a5/b1: the class of s is `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    a1/a2/a3/a4: `immediateApproach` — some road user e other than s, of the authorized emergency
      vehicle aggregate or an `ru_official_vehicle` of kind regulatory_agency, showing a lit warning
      lamp red, flashing, facing front (`sig_warning_lamp e red flashing front`), whose centre and
      s's approach each other within p.siren_warning_horizon (`prim_closest_approach_within e s`)
      to a closest-approach distance below p.siren_warning_clearance (the operationalization).
      `onApproach` is that event at the observation or at some observation within p.pull_over_time
      behind it (`onceWithin .time p.pull_over_time s`), as the record's applicability states.
    a6 (lifts_duty): negated in the applicability — no `human_direction` device of role
      police_officer governs a `travel_region` s occupies.
    b3/b4 (+ b5/b6, which identify the signage the condition reads and impose nothing): the
      selected region r is a `shoulder`, paved, lying on (`st_on_way`) some `highway`, governed by
      a `regulatory_sign` of code shoulder_use_permitted, with s's footprint on it. The record's
      applicability does not select the shoulder; its obligation does, so the selection is written
      in the obligation alone (branch_1: no sign → compliant, as the record plans).
    b2: s is not at rest (`drv_motion_at_rest`, p.halt_speed_tolerance) on such an r where s entered
      r (`drv_position_enters_region`) at an observation at which `onApproach` held, and has occupied
      r at every observation since (`since (rel_occupies s r) (enters ∧ onApproach)`); except a
      halt necessary to avoid conflict with other traffic (a road user o ≠ s of the traffic
      aggregate in s's path ahead, `drv_interaction_in_path_ahead s o`, with `rel_surface_gap s o`
      below p.queue_standstill_gap, or approaching s within p.conflict_horizon to a centre distance
      below p.conflict_clearance), or in compliance with a stop sign, a traffic signal showing
      circular_red, red_arrow(any direction) or flashing_red, or a railway signal or gate with
      lights flashing or gate not up, governing a `travel_region` s occupies.
      The police officer's stop indication the record also lists among the b2 exceptions is not
      written in the obligation: the applicability (a6) already excludes every observation at which
      any police officer's direction governs a travel region s occupies, so that limb could never
      decide a verdict; `dev.human_direction` is carried by a6. (Reported as a doubt.)

  Readings chosen (declared in `narrowings`):
    b2: "a gate not up" is read as a gate whose state is lowering, down or raising; a crossing with
      no gate (gate state `none`) is not a gate not up.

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
def pPullOverTime : Term := .param "p.pull_over_time"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pSirenWarningClearance : Term := .param "p.siren_warning_clearance"
def pSirenWarningHorizon : Term := .param "p.siren_warning_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Conjunction of a list (`tt` for the empty list). -/
def allOf : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (allOf rest)

/-- Disjunction of a list (`ff` for the empty list). -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- a2/a3/a4/a1: road user `e` (≠ s), an authorized emergency vehicle or an official vehicle of a
    regulatory agency, showing a red flashing warning lamp facing front, on its immediate approach
    to s (centres approaching within p.siren_warning_horizon to below p.siren_warning_clearance). -/
def approachBy (e : String) : Formula :=
  let vE : Arg := .var e
  allOf
    [ .not (.same vE vS)
    , .or (.atom "ru_aggregate" [vE, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
          (.and (.atom "ru_official_vehicle" [vE] [])
                (.atom "ru_official_vehicle_kind" [vE, .lit "regulatory_agency"] []))
    , .atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []
    , .derived "prim_closest_approach_within" [vE, vS] [pSirenWarningHorizon]
    , .cmp (.quantity "prim_closest_approach_distance" [vE, vS] [pSirenWarningHorizon])
        .lt pSirenWarningClearance ]

/-- The immediate approach holds at the observation. -/
def immediateApproach : Formula := .existsUser "e" (approachBy "e")

/-- The immediate approach held at the observation or within p.pull_over_time behind it. -/
def onApproach : Formula := .onceWithin .time pPullOverTime "s" immediateApproach

/-- Device `d` governs a travel region s's footprint overlaps. -/
def governsOccupied (d : String) (q : String) : Formula :=
  .existsRegion (.lit "travel_region") q
    (.and (.atom "rel_occupies" [vS, .var q] []) (.atom "dev_governs" [.var d, .var q] []))

/-- a6: a police officer's direction governs a travel region s occupies. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "dp"
    (.and (.atom "dev_human_direction_role" [.var "dp", .lit "police_officer"] [])
          (governsOccupied "dp" "qp"))

/-- Applicability: a1–a4 (the immediate approach, at the observation or within p.pull_over_time
    behind it); a6 (exception, lifts_duty: negated). -/
def applicability : Formula :=
  .and onApproach (.not policeDirection)

/-- b2: a halt necessary to avoid conflict with other traffic. -/
def conflictWithTraffic : Formula :=
  .existsUser "o"
    (allOf
      [ .not (.same (.var "o") vS)
      , .atom "ru_aggregate" [.var "o", .lit "DEF-NRS-484A-285::traffic"] []
      , .or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
                (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .lt pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [.var "o", vS] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [.var "o", vS] [pConflictHorizon])
                  .lt pConflictClearance)) ])

/-- b2: a halt in compliance with the directions of an official traffic-control device governing a
    travel region s occupies. (A police officer's direction is lifted by a6 in the applicability.) -/
def deviceDirection : Formula :=
  anyOf
    [ .existsDevice (.lit "stop_sign") "ds" (governsOccupied "ds" "qs")
    , .existsDevice (.lit "traffic_signal") "dt"
        (.and
          (anyOf
            [ .atom "dev_traffic_signal_shows" [.var "dt", .lit "circular_red"] []
            , .atom "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(left)"] []
            , .atom "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(right)"] []
            , .atom "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(straight)"] []
            , .atom "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(u_turn)"] []
            , .atom "dev_traffic_signal_shows" [.var "dt", .lit "flashing_red"] [] ])
          (governsOccupied "dt" "qt"))
    , .existsDevice (.lit "railway_signal_or_gate") "dr"
        (.and
          (.or (.atom "dev_railway_signal_or_gate_lights" [.var "dr", .lit "flashing"] [])
               (anyOf
                 [ .atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "lowering"] []
                 , .atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "down"] []
                 , .atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "raising"] [] ]))
          (governsOccupied "dr" "qr")) ]

/-- b3/b4/b2: s at rest on a paved shoulder r of a highway governed by a shoulder_use_permitted
    sign, having entered r on or within p.pull_over_time after the immediate approach and occupied
    it since, the halt not excepted. -/
def haltOnSignedShoulder : Formula :=
  .existsRegion (.lit "shoulder") "r"
    (allOf
      [ .atom "st_shoulder_paved" [.var "r"] []
      , .existsRegion (.lit "highway") "h" (.atom "st_on_way" [.var "r", .var "h"] [])
      , .existsDevice (.lit "regulatory_sign") "g"
          (.and (.atom "dev_regulatory_sign_code" [.var "g", .lit "shoulder_use_permitted"] [])
                (.atom "dev_governs" [.var "g", .var "r"] []))
      , .atom "rel_occupies" [vS, .var "r"] []
      , .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
      , .since (.atom "rel_occupies" [vS, .var "r"] [])
          (.and (.derived "drv_position_enters_region" [vS, .var "r"] []) onApproach)
      , .not conflictWithTraffic
      , .not deviceDirection ])

/-- Obligation: a1 (standard): 1. Upon the immediate approach of; b2 (obligation): shall not drive to and stop in a position -/
def obligation : Formula := .not haltOnSignedShoulder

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
          convention := "An emergency vehicle is on its immediate approach where its centre and s's approach each other within p.siren_warning_horizon to below p.siren_warning_clearance."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "b2"
          why := "'a railway signal or gate with ... a gate not up' is read as a gate whose state is lowering, down or raising: a crossing with no gate (gate state none) is not a gate not up."
          kind := "reading" } ]
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_267_1b_o2
