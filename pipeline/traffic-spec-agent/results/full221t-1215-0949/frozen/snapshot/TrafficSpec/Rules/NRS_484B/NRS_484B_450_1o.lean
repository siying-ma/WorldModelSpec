/-
  NRS_484B_450_1o — NRS-484B-450-1o

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (boilerplate): 1.
    s1 (subject): A person
    o1 (obligation): shall not stop, stand or park
    s2 (subject): a vehicle
    e1 (exception): except when necessary to avoid conflict with other traffic
    e2 (exception): or in compliance with law
    e3 (exception): or the directions of a police officer
    e4 (exception): or official traffic-control device
    b2 (boilerplate): in any of the following places:
    t1 (trigger): (o) At any place where official traffic-control devices prohibit stopping, standing or parking

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    o1: atoms [], derived ['drv.motion.at_rest']
    e1: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    e3: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    e4: atoms ['dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    t1: atoms ['dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region', 'st.curb_zone', 'sig.door_open', 'kin.time'], derived ['drv.motion.standing', 'drv.motion.at_rest']

  How each span is written:
    s1, s2: binder class `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
    t1: applicability is the disjunction of the prohibiting places: a regulatory sign of code
      no_stopping / no_standing / no_parking whose conditions hold for s (prim_conditions_hold) and
      that governs a travel region s occupies, or a curb zone of kind no_stopping / no_parking s
      occupies. The obligation restates each place selection (rule 3c).
    o1 with t1: per place, the halt it forbids: stopping → ¬drv.motion.at_rest; standing →
      ¬drv.motion.standing; parking → ¬(at_rest ∧ ¬(sig_door_open ∧ sinceRise(at_rest) ≤
      p.commercial_loading_dwell_time)), the time since rest read through `Term.sinceRise` (kin.time).
    e1–e4 (meets_duty) are disjoined beside the duty:
      e1: some other road user of the traffic aggregate in s's path ahead with rel_surface_gap (the
        distance read) ≤ p.queue_standstill_gap, or closest approach within p.conflict_horizon at a
        centre distance < p.conflict_clearance.
      e2: `.requiredBy .halt "s"`.
      e3: a human_direction device, role police_officer, indication stop, governing a travel region
        s occupies.
      e4: a travel region l s occupies that enters intersection i, with the lane-first guard of
        st.lane_enters (l is a lane, or no lane s occupies enters i — required by the gate), a stop
        sign or a signal head showing circular_red, red_arrow(any direction), flashing_red or
        circular_yellow governing l, s not occupying i, and s within p.stop_point_tolerance of a stop
        line or crosswalk recorded as marking l, or, where no stop line or crosswalk is recorded as
        marking l, of i.
  No choice beyond the record was made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1o

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCommercialLoadingDwellTime : Term := .param "p.commercial_loading_dwell_time"
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def v (n : String) : Arg := .var n
def spell (s : String) : Arg := .lit s

/-- Disjunction of a list (`ff` when empty). -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- Conjunction of a list (`tt` when empty). -/
def allOf : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (allOf rest)

/-- s1, s2: the subject, a member of the vehicle aggregate. -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, spell "DEF-NRS-484A-320::vehicle"] [])

/-- o1: s at rest (drv.motion.at_rest within p.halt_speed_tolerance). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- t1: s standing (drv.motion.standing): at rest with no door open. -/
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

/-- t1: a regulatory sign of `code`, whose conditions hold now for s, governs a travel region s's
    footprint overlaps. -/
def signProhibits (code : String) : Formula :=
  .existsDevice (spell "regulatory_sign") "d"
    (allOf
      [ .atom "dev_regulatory_sign_code" [v "d", spell code] []
      , .existsRegion (spell "travel_region") "r"
          (.and (.atom "rel_occupies" [vS, v "r"] []) (.atom "dev_governs" [v "d", v "r"] []))
      , .derived "prim_conditions_hold" [v "d", vS] [] ])

/-- t1: a curb zone of `kind` s's footprint overlaps. -/
def curbProhibits (kind : String) : Formula :=
  .existsRegion (spell "curb_zone") "z"
    (.and (.atom "rel_occupies" [vS, v "z"] []) (.atom "st_curb_zone_kind" [v "z", spell kind] []))

def noStoppingHere : Formula := .or (signProhibits "no_stopping") (curbProhibits "no_stopping")
def noStandingHere : Formula := signProhibits "no_standing"
def noParkingHere : Formula := .or (signProhibits "no_parking") (curbProhibits "no_parking")

/-- Applicability (t1): a prohibiting sign or curb zone at s's place. -/
def applicability : Formula := anyOf [noStoppingHere, noStandingHere, noParkingHere]

/-- t1, parking (DEF-NRS-484A-155): a halt, except one with a door open (sig.door_open) whose time
    since s came to rest (Term.sinceRise, read on kin.time) is at most the loading dwell time. -/
def parked : Formula :=
  .and atRest
    (.not (.and (.atom "sig_door_open" [vS] [])
                (.cmp (.sinceRise atRest) .le pCommercialLoadingDwellTime)))

/-- o1 with t1: none of the halts a prohibiting device of s's place forbids. -/
def duty : Formula :=
  allOf
    [ .implies noStoppingHere (.not atRest)
    , .implies noStandingHere (.not standing)
    , .implies noParkingHere (.not parked) ]

/-- e1: some member of traffic other than s lies in s's path ahead within the queue standstill gap,
    or approaches s within the conflict horizon to a centre distance below the conflict clearance. -/
def avoidConflict : Formula :=
  .existsUser "o"
    (allOf
      [ .not (.same (v "o") vS)
      , .atom "ru_aggregate" [v "o", spell "DEF-NRS-484A-285::traffic"] []
      , .or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, v "o"] [])
                (.cmp (.measure "rel_surface_gap" [vS, v "o"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, v "o"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, v "o"] [pConflictHorizon]) .lt pConflictClearance)) ])

/-- e2: some rule of the library requires s to halt here. -/
def requiredByLaw : Formula := .requiredBy .halt "s"

/-- e3: a police officer's stop direction governs a travel region s occupies. -/
def officerStop : Formula :=
  .existsDevice (spell "human_direction") "h"
    (allOf
      [ .atom "dev_human_direction_role" [v "h", spell "police_officer"] []
      , .atom "dev_human_direction_indication" [v "h", spell "stop"] []
      , .existsRegion (spell "travel_region") "q"
          (.and (.atom "rel_occupies" [vS, v "q"] []) (.atom "dev_governs" [v "h", v "q"] [])) ])

/-- e4: a device governing carrier `l` that instructs a halt: a stop sign, or a signal head showing
    circular red, a red arrow, flashing red or circular yellow. -/
def haltDevice : Formula :=
  .or
    (.existsDevice (spell "stop_sign") "g" (.atom "dev_governs" [v "g", v "l"] []))
    (.existsDevice (spell "traffic_signal") "g"
      (.and (.atom "dev_governs" [v "g", v "l"] [])
            (anyOf ([ "circular_red", "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)"
                    , "red_arrow(u_turn)", "flashing_red", "circular_yellow" ].map fun (k : String) =>
                      Formula.atom "dev_traffic_signal_shows" [v "g", spell k] []))))

/-- e4: s's body within the stop-point tolerance of a stop line or crosswalk recorded as marking
    carrier `l`'s entrance, or, where the marks are observed and none is recorded, of intersection `i`. -/
def atStopPoint : Formula :=
  anyOf
    [ .existsRegion (spell "stop_line") "m"
        (.and (.atom "st_entrance_of" [v "m", v "l"] [])
              (.cmp (.measure "st_region_geometry_distance" [vS, v "m"]) .le pStopPointTolerance))
    , .existsRegion (spell "crosswalk") "c"
        (.and (.atom "st_entrance_of" [v "c", v "l"] [])
              (.cmp (.measure "st_region_geometry_distance" [vS, v "c"]) .le pStopPointTolerance))
    , allOf
        [ .forallRegion (spell "stop_line") "m" (.not (.atom "st_entrance_of" [v "m", v "l"] []))
        , .forallRegion (spell "crosswalk") "c" (.not (.atom "st_entrance_of" [v "c", v "l"] []))
        , .cmp (.measure "st_region_geometry_distance" [vS, v "i"]) .le pStopPointTolerance ] ]

/-- e4: s halted in compliance with a device: on an approach carrier entering an intersection that
    such a device governs, outside the intersection, at the stop point. -/
def deviceCompliance : Formula :=
  .existsRegion (spell "travel_region") "l"
    (.and (.atom "rel_occupies" [vS, v "l"] [])
      (.existsRegion (spell "intersection") "i"
        (allOf
          [ .atom "st_lane_enters" [v "l", v "i"] []
          , .or (.atom "st_lane" [v "l"] [])
                (.not (.existsRegion (spell "lane") "k"
                  (.and (.atom "rel_occupies" [vS, v "k"] []) (.atom "st_lane_enters" [v "k", v "i"] []))))
          , haltDevice
          , .not (.atom "rel_occupies" [vS, v "i"] [])
          , atStopPoint ])))

/-- Obligation: the duty, or one of the meets_duty exceptions e1–e4 beside it. -/
def obligation : Formula :=
  anyOf [duty, avoidConflict, requiredByLaw, officerStop, deviceCompliance]

def rule : Rule :=
  { id := "NRS_484B_450_1o"
    laws := ["NRS-484B-450-1o"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_450_1o
