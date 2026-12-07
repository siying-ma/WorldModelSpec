/-
  NRS_484B_477_2 — NRS-484B-477-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    u1 (subject): 2. A person
    u2 (obligation): shall not stop, stand or park
    u3 (subject): a vehicle
    u4 (condition): within an alley
    u5 (condition): in such position as to block
    u6 (condition): the driveway or entrance to any abutting property

  Elements (span → atoms, derived):
    u1: atoms ['ru.subject'], derived []
    u2: atoms ['rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'st.intersection'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead', 'drv.position.halted_short_of_entrance_mark']
    u3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    u4: atoms ['rel.occupies', 'st.alley'], derived []
    u5: atoms ['rel.occupies', 'prim.region_gap_along', 'st.region_geometry', 'st.travel_region'], derived []
    u6: atoms ['st.driveway_or_alley_entrance', 'st.region_geometry'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_477_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pCurbsideFrontageReach : Term := .param "p.curbside_frontage_reach"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    u1/u3: the class of s — s is the judged road user (ru_subject) and a member of the admitted
      aggregate DEF-NRS-484A-320::vehicle (ru_aggregate), never expanded into classes.
    u4: some alley region (existsRegion "alley") s's footprint overlaps (rel_occupies).
    u6: some region of kind driveway_or_alley_entrance e whose kind attribute is driveway,
      private_road or property (an entrance of kind alley is left out, as the record states).
    u5: s blocks e — s's footprint overlaps e (rel_occupies), or, for some travel region c s's
      footprint overlaps, s's body is abreast of e along c's designated direction
      (prim_region_gap_along of e along c equal to zero; unknown where c has no direction, which is
      how "a carrier with a designated direction" is carried) and the ground distance between s's
      body and e (st_region_geometry_distance) is at most p.curbside_frontage_reach. Existential
      over c, as the record states ("along any one of them").
    u2: s is not at rest (drv_motion_at_rest, p.halt_speed_tolerance), or one of the excepted halts
      holds: (a) some road user o other than s in s's path ahead (drv_interaction_in_path_ahead)
      with the surface gap (rel_surface_gap, distance read) at most p.queue_standstill_gap, or
      approaching s within p.conflict_horizon (prim_closest_approach_within) to a closest-approach
      centre distance below p.conflict_clearance (prim_closest_approach_distance); (b) a
      human_direction device of role police_officer and indication stop governing a travel region
      s's footprint overlaps; (c) s halted at the stopping place of its approach through a travel
      region c into an intersection x (drv_position_halted_short_of_entrance_mark,
      p.halt_speed_tolerance, p.stop_point_tolerance) with c governed by a stop sign or by a
      traffic signal showing circular_red, red_arrow (any direction) or flashing_red; or a
      railway signal or gate with lights flashing or gate lowering, down or raising governing a
      travel region s's footprint overlaps.
  No choice beyond the record's was made; no narrowing of this session's own.
-/

def vO : Arg := .var "o"
def vE : Arg := .var "e"
def vC : Arg := .var "c"
def vX : Arg := .var "x"
def vA : Arg := .var "a"
def vD : Arg := .var "d"
def vR : Arg := .var "r"

def occ (u r : Arg) : Formula := .atom "rel_occupies" [u, r] []
def governs (d r : Arg) : Formula := .atom "dev_governs" [d, r] []

/-- Class of `s`: ru.subject (u1) and ru.aggregate=DEF-NRS-484A-320::vehicle (u3) -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- u4: s's footprint overlaps an alley. -/
def withinAlley : Formula :=
  .existsRegion (.lit "alley") "a" (occ vS vA)

/-- u6: e is an entrance to abutting property (kind driveway, private_road or property). -/
def entranceToProperty : Formula :=
  .or (.atom "st_driveway_or_alley_entrance_kind" [vE, .lit "driveway"] [])
    (.or (.atom "st_driveway_or_alley_entrance_kind" [vE, .lit "private_road"] [])
      (.atom "st_driveway_or_alley_entrance_kind" [vE, .lit "property"] []))

/-- u5: s's body stands across e's frontage. -/
def blocks : Formula :=
  .or (occ vS vE)
    (.existsRegion (.lit "travel_region") "c"
      (.and (occ vS vC)
        (.and (.cmp (.quantity "prim_region_gap_along" [vS, vE, vC] []) .eq zeroMetres)
          (.cmp (.measure "st_region_geometry_distance" [vS, vE]) .le pCurbsideFrontageReach))))

/-- Applicability: u4 (condition): within an alley; u5 (condition): in such position as to block; u6 (condition): the driveway or entrance to any abutting property -/
def applicability : Formula :=
  .and withinAlley
    (.existsRegion (.lit "driveway_or_alley_entrance") "e" (.and entranceToProperty blocks))

/-- u2: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Exception (a): necessary to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "o"
    (.and (.not (.same vO vS))
      (.or
        (.and (.derived "drv_interaction_in_path_ahead" [vS, vO] [])
          (.cmp (.measure "rel_surface_gap" [vS, vO]) .le pQueueStandstillGap))
        (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon]) .lt
            pConflictClearance))))

/-- Exception (b): in compliance with the directions of a police officer. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [vD, .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r" (.and (governs vD vR) (occ vS vR)))))

/-- A traffic signal displaying a red indication. -/
def signalRed : Formula :=
  .or (.atom "dev_traffic_signal_shows" [vD, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] [])
      (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(left)"] [])
        (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(right)"] [])
          (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(straight)"] [])
            (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(u_turn)"] [])))))

/-- Exception (c), at an intersection approach: halted at the stopping place of a carrier governed
    by a stop sign or a red signal. -/
def deviceAtApproach : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.existsRegion (.lit "intersection") "x"
      (.and
        (.derived "drv_position_halted_short_of_entrance_mark" [vS, vC, vX]
          [pHaltSpeedTolerance, pStopPointTolerance])
        (.or (.existsDevice (.lit "stop_sign") "d" (governs vD vC))
          (.existsDevice (.lit "traffic_signal") "d" (.and (governs vD vC) signalRed)))))

/-- Exception (c), at a level crossing: an active railway signal or gate governing a travel region
    s's footprint overlaps. -/
def railwayDevice : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "d"
    (.and
      (.or (.atom "dev_railway_signal_or_gate_lights" [vD, .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "lowering"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "down"] [])
            (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "raising"] []))))
      (.existsRegion (.lit "travel_region") "r" (.and (governs vD vR) (occ vS vR))))

/-- Obligation: u2 (obligation): shall not stop, stand or park -/
def obligation : Formula :=
  .or (.not atRest)
    (.or avoidConflict (.or policeDirection (.or deviceAtApproach railwayDevice)))

def rule : Rule :=
  { id := "NRS_484B_477_2"
    laws := ["NRS-484B-477-2"]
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

end TrafficSpec.Rules.NRS_484B_477_2
