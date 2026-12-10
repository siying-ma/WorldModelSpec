/-
  NRS_484B_627_2 — NRS-484B-627-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (subject): 2. A person
    a2 (obligation): shall not bring a vehicle to a complete stop
    a3 (condition): upon a roadway
    a4 (standard): so as to impede or block the normal and reasonable movement
    a5 (condition): of traffic
    a6 (standard): unless the stop is necessary
    a7 (exception): for safe operation
    a8 (exception): or in compliance with law.

  Elements (span → atoms, derived):
    a1: atoms ['ru.subject'], derived []
    a2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'kin.speed', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'rel.surface_gap', 'dev.governs', 'dev.human_direction', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead', 'drv.position.halted_short_of_entrance_mark']
    a3: atoms ['rel.occupies', 'st.roadway'], derived []
    a5: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    a7: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']

  How each span is written:
    a1/a2 subject: binder s, class ru_aggregate DEF-NRS-484A-320::vehicle; "complete stop" is
      drv_motion_at_rest(s, p.halt_speed_tolerance).
    a1: ru_subject(s) in the applicability.
    a3: applicability — s's footprint overlaps some roadway region (rel_occupies, kind roadway).
    a4/a5: some road user t ≠ s of the traffic aggregate has s in its path ahead
      (drv_interaction_in_path_ahead(t, s)) with rel_surface_gap(t, s) (the distance) at most
      kin_speed(t) · p.following_time_headway_dry + p.queue_standstill_gap.
    Duty: ¬(at rest ∧ impedes).
    a6/a7 (meets_duty, beside the duty): some road user u ≠ s with closest approach within
      p.conflict_horizon at a centre distance below p.conflict_clearance, or u in s's path ahead
      at surface gap at most p.queue_standstill_gap.
    a2 definition exceptions (beside the duty): a police officer's stop direction governing a
      travel region s overlaps; s halted at the stopping place of an approach carrier c into an
      intersection x (st_lane_enters, drv_position_halted_short_of_entrance_mark; rel_occupies(s, c)
      ties c to s) with a stop sign governing c or a signal head governing c showing circular_red,
      red_arrow (any direction, each spelled) or flashing_red; a railway signal or gate governing a
      travel region s overlaps with lights flashing or gate lowering or down.
    a8 (meets_duty): requiredBy halt s.
  No choice beyond the record: no narrowing of my own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_627_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pFollowingTimeHeadwayDry : Term := .param "p.following_time_headway_dry"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def atom (n : String) (args : List Arg) : Formula := .atom n args []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"]

/-- Applicability: a1 (subject): s is the road user judged; a3 (condition): upon a roadway — s's
    footprint overlaps a roadway. -/
def applicability : Formula :=
  .and (atom "ru_subject" [vS])
    (.existsRegion (.lit "roadway") "r" (atom "rel_occupies" [vS, .var "r"]))

/-- a2: "bring a vehicle to a complete stop" — s at rest (drv.motion.at_rest). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- a4/a5: a traffic road user t, not s, has s in its path ahead with the surface gap at most
    t's speed times the following headway plus the standstill gap. -/
def impedes : Formula :=
  .existsUser "t"
    (.and (.not (.same (.var "t") vS))
      (.and (atom "ru_aggregate" [.var "t", .lit "DEF-NRS-484A-285::traffic"])
        (.and (.derived "drv_interaction_in_path_ahead" [.var "t", vS] [])
          (.cmp (.measure "rel_surface_gap" [.var "t", vS]) .le
            (.add (.mul (.measure "kin_speed" [.var "t"]) pFollowingTimeHeadwayDry) pQueueStandstillGap)))))

/-- The duty: not at rest while impeding traffic. -/
def duty : Formula := .not (.and atRest impedes)

/-- a6/a7 (and the definition's conflict exception): a serious conflict with some road user u, or
    u in s's path ahead at queue spacing. -/
def necessary : Formula :=
  .existsUser "u"
    (.and (.not (.same (.var "u") vS))
      (.or
        (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon]) .lt
            pConflictClearance))
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
          (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap))))

/-- Definition's "directions of a police officer": a police officer's stop direction governing a
    travel region s overlaps. -/
def policeStop : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (atom "dev_human_direction_role" [.var "d", .lit "police_officer"])
      (.and (atom "dev_human_direction_indication" [.var "d", .lit "stop"])
        (.existsRegion (.lit "travel_region") "r"
          (.and (atom "dev_governs" [.var "d", .var "r"]) (atom "rel_occupies" [vS, .var "r"])))))

/-- A traffic signal head governing carrier `c` displays a stop indication. -/
def signalStop : Formula :=
  .existsDevice (.lit "traffic_signal") "g"
    (.and (atom "dev_governs" [.var "g", .var "c"])
      (.or (atom "dev_traffic_signal_shows" [.var "g", .lit "circular_red"])
        (.or (atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(left)"])
          (.or (atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(right)"])
            (.or (atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(straight)"])
              (.or (atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(u_turn)"])
                (atom "dev_traffic_signal_shows" [.var "g", .lit "flashing_red"])))))))

/-- Definition's "official traffic-control device" at an intersection approach: s at rest at the
    stopping place of carrier c into intersection x, c governed by a stop sign or by a signal head
    showing red. -/
def deviceStop : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (.and (atom "rel_occupies" [vS, .var "c"])
        (.and (atom "st_lane_enters" [.var "c", .var "x"])
          (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
                  [pHaltSpeedTolerance, pStopPointTolerance])
            (.or
              (.existsDevice (.lit "stop_sign") "e" (atom "dev_governs" [.var "e", .var "c"]))
              signalStop)))))

/-- A railway signal or gate governing a travel region s overlaps shows lights flashing or its
    gate lowering or down. -/
def railStop : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "k"
    (.and
      (.or (atom "dev_railway_signal_or_gate_lights" [.var "k", .lit "flashing"])
        (.or (atom "dev_railway_signal_or_gate_gate" [.var "k", .lit "lowering"])
          (atom "dev_railway_signal_or_gate_gate" [.var "k", .lit "down"])))
      (.existsRegion (.lit "travel_region") "q"
        (.and (atom "dev_governs" [.var "k", .var "q"]) (atom "rel_occupies" [vS, .var "q"]))))

/-- a8: "in compliance with law" — some rule of the library requires s to halt here. -/
def requiredHalt : Formula := .requiredBy .halt "s"

/-- Obligation: a2 (obligation): shall not bring a vehicle to a complete stop; a4 (standard): so as to impede or block the normal and reasonable movement; a6 (standard): unless the stop is necessary; a7 (exception, meets_duty: beside the duty): for safe operation; a8 (exception, meets_duty: beside the duty): or in compliance with law. -/
def obligation : Formula :=
  .or duty (.or necessary (.or policeStop (.or deviceStop (.or railStop requiredHalt))))

def rule : Rule :=
  { id := "NRS_484B_627_2"
    laws := ["NRS-484B-627-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "impede or block the normal and reasonable movement"
          concepts := ["drv.interaction.in_path_ahead", "kin.speed", "rel.surface_gap"]
          params := ["p.following_time_headway_dry", "p.queue_standstill_gap"]
          convention := "The halted vehicle impedes or blocks a traffic road user t where it lies in t's path ahead (drv.interaction.in_path_ahead(t, s)) and the surface gap between them is at most t's speed times p.following_time_headway_dry plus p.queue_standstill_gap: t, at its speed, reaches the halted vehicle within the following headway, or is held at standstill spacing behind it. The bound grows with t's speed."
          surrogate := false }
      , { standard := "necessary"
          concepts := ["drv.interaction.in_path_ahead", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.surface_gap"]
          params := ["p.conflict_horizon", "p.conflict_clearance", "p.queue_standstill_gap"]
          convention := "Traffic-conflict technique: a halt is necessary where, without it, s would be in a serious conflict with another road user (closest approach within p.conflict_horizon below p.conflict_clearance), or where a road user in s's path ahead holds it at the standstill spacing of queued vehicles (p.queue_standstill_gap)."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_627_2
