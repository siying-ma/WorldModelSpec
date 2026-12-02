/-
  NRS_484B_257_2_o2 — NRS-484B-257-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (exception): Except when traffic is being controlled by a police officer or a traffic-control signal
    s2 (boilerplate): 2.
    s3 (subject): The driver of a vehicle
    s4 (sibling): shall stop in obedience to a stop sign or yield in compliance with a yield sign
    s5 (sibling): in compliance with the manner prescribed in subsection 1 [NRS-484B-257-1]
    s6 (condition): prior to entering an intersection
    s7 (condition): if a stop sign or a yield sign is erected at one or more entrances thereto
    s8 (condition): although not a part of a through highway
    s9 (standard): and shall proceed cautiously
    s10 (obligation): yielding to
    s11 (condition): vehicles not so obligated to stop or yield
    s12 (condition): and which are within the intersection
    s13 (standard): or approaching so closely as to constitute an immediate hazard
    s14 (condition): during the time such driver is moving across or within the intersection

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.traffic_signal', 'dev.inoperative', 'dev.governs', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived []
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s6: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived []
    s7: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived []
    s8: atoms ['st.on_way', 'st.highway', 'dev.governs', 'dev.stop_sign', 'dev.yield_sign', 'st.lane_enters', 'st.travel_region'], derived []
    s10: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.halted']
    s11: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'dev.governs', 'dev.stop_sign', 'dev.yield_sign', 'st.lane_enters', 'rel.occupies', 'st.travel_region'], derived []
    s12: atoms ['rel.occupies', 'st.intersection'], derived []
    s14: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.halted']

  How each is written:
    s3   the binder class: `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`.
    s6, s14  x ranges over the intersections (kind `intersection`), c over the travel regions (kind
         `travel_region`) with `st_lane_enters c x`. The ego occupies x, and has done so at every
         observation since it last occupied its approach carrier c outside x
         (`since (occ ego x) (occ ego c ∧ ¬ occ ego x)`): the stay in x that followed its approach
         through c. "Moving": `¬ drv_motion_halted ego` (speed tolerance `p.speed_resolution`).
    s7   a stop sign or a yield sign governs the ego's own approach carrier c (`dev_governs`), the
         device kinds read by the device quantifiers' kinds `stop_sign` / `yield_sign`.
    s8   every highway h (kind `highway`) x lies on (`st_on_way x h`) has a travel region c2 on h
         (`st_on_way c2 h`) entering x (`st_lane_enters c2 x`) that a stop or yield sign governs.
         c2 is no intersection (`¬ st_intersection c2`): by the contract of `st.lane_enters` an
         intersection is no approach carrier, so this excludes nothing the relation could hold of;
         it is written because Core leaves `st_lane_enters` unknown on a region with no lane
         record, which an intersection never has.
    s1   (lifts_duty, negated) the ego is traffic (`ru_aggregate ego "DEF-NRS-484A-285::traffic"`)
         and either a human direction of role `police_officer` giving an indication (any value of
         `dev_human_direction_indication`) governs c or x, or a traffic signal that is not
         inoperative (`¬ dev_inoperative`) governs c or x. It speaks of the selected regions, so it
         is part of their selection (`selected x c`), carried negated in the applicability and again
         in the obligation for each selected pair.
    s10, s11, s12, s13, s9  the obligation: for every selected pair (x, c) there is no road user o,
         not the ego, a vehicle (`ru_aggregate o "DEF-NRS-484A-320::vehicle"`), with a travel region
         co entering x that no stop or yield sign governs, such that either o occupies x and has
         since it last occupied co outside x (within the intersection, entered through co), or o
         occupies co and not x at a ground distance to x (`st_region_geometry_distance o x`) at most
         its speed (`kin_speed o`) times `p.immediate_hazard_gap` (s13); and whose centre approaches
         the ego's within `p.yield_conflict_horizon` (`prim_closest_approach_within`) at a centre
         distance (`prim_closest_approach_distance`) below `p.yield_conflict_clearance` (s9).

  Choices the text left open: none beyond the record's own narrowings (s3 observable reading, s9
  reading); the "approach through c" / "entered through co" is the record's, written with `since`.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_2_o2

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pImmediateHazardGap : Term := .param "p.immediate_hazard_gap"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pYieldConflictClearance : Term := .param "p.yield_conflict_clearance"
def pYieldConflictHorizon : Term := .param "p.yield_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Aggregate ids the node claims. -/
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggTraffic : String := "DEF-NRS-484A-285::traffic"

/-- Road user `u` occupies region `r`. -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []

/-- Carrier `c` enters intersection `x`. -/
def enters (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []

/-- Device `d` governs region `r`. -/
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []

/-- s7 / s8 / s11: a stop sign or a yield sign governs carrier `c` (`tag` keeps the device
    variables apart). -/
def signGoverns (c tag : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") ("dStop" ++ tag) (governs ("dStop" ++ tag) c))
      (.existsDevice (.lit "yield_sign") ("dYield" ++ tag) (governs ("dYield" ++ tag) c))

/-- s8: x is part of no through highway: every highway x lies on has a carrier on it entering x
    that a stop or yield sign governs. -/
def notThrough (x : String) : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (.atom "st_on_way" [.var x, .var "h"] [])
      (.existsRegion (.lit "travel_region") "c2"
        (.and (.and (.and (.not (.atom "st_intersection" [.var "c2"] [])) (enters "c2" x))
                    (.atom "st_on_way" [.var "c2", .var "h"] []))
              (signGoverns "c2" "Way"))))

/-- The indication a person directing traffic gives: any of its values. -/
def givesIndication (p : String) : Formula :=
  let ind (s : String) : Formula := .atom "dev_human_direction_indication" [.var p, .lit s] []
  .or (.or (.or (ind "stop") (ind "proceed")) (.or (ind "slow") (ind "turn(left)")))
      (.or (.or (ind "turn(right)") (ind "turn(straight)")) (ind "turn(u_turn)"))

/-- s1: traffic is being controlled at x / c by a police officer or by a traffic-control signal
    that is not inoperative. -/
def controlled (x c : String) : Formula :=
  .and (.atom "ru_aggregate" [vEgo, .lit aggTraffic] [])
    (.or
      (.existsDevice (.lit "human_direction") "pol"
        (.and (.and (.atom "dev_human_direction_role" [.var "pol", .lit "police_officer"] [])
                    (givesIndication "pol"))
              (.or (governs "pol" c) (governs "pol" x))))
      (.existsDevice (.lit "traffic_signal") "sig"
        (.and (.not (.atom "dev_inoperative" [.var "sig"] []))
              (.or (governs "sig" c) (governs "sig" x)))))

/-- s6, s14, s7, s8: the ego is in intersection x, during the stay that followed its approach
    through carrier c entering x; a stop or yield sign governs c; x is part of no through highway. -/
def approach (x c : String) : Formula :=
  .and (.and (.and (enters c x) (occ "ego" x))
             (.since (occ "ego" x) (.and (occ "ego" c) (.not (occ "ego" x)))))
       (.and (signGoverns c "Ego") (notThrough x))

/-- The selected pair (x, c), with the s1 exception (lifts_duty) carried negated. -/
def selected (x c : String) : Formula :=
  .and (approach x c) (.not (controlled x c))

/-- s10–s13, s9: road user `o` is a vehicle owed precedence at x that is in conflict with the ego. -/
def hazard (x o : String) : Formula :=
  .and (.and (.not (.same (.var o) vEgo)) (.atom "ru_aggregate" [.var o, .lit aggVehicle] []))
    (.and
      (.existsRegion (.lit "travel_region") "co"
        (.and (.and (enters "co" x) (.not (signGoverns "co" "Other")))
          (.or
            -- s12: within the intersection, entered through co
            (.and (occ o x) (.since (occ o x) (.and (occ o "co") (.not (occ o x)))))
            -- s13: approaching on co so closely as to constitute an immediate hazard
            (.and (.and (occ o "co") (.not (occ o x)))
                  (.cmp (.measure "st_region_geometry_distance" [.var o, .var x]) .le
                        (.mul (.measure "kin_speed" [.var o]) pImmediateHazardGap))))))
      -- s9: the predicted closest approach of the centres
      (.and (.derived "prim_closest_approach_within" [vEgo, .var o] [pYieldConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vEgo, .var o] [pYieldConflictHorizon])
                  .lt pYieldConflictClearance)))

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit aggVehicle] []

/-- Applicability: s1 (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer or a traffic-control signal; s6 (condition): prior to entering an intersection; s7 (condition): if a stop sign or a yield sign is erected at one or more entrances thereto; s8 (condition): although not a part of a through highway; s11 (condition): vehicles not so obligated to stop or yield; s12 (condition): and which are within the intersection; s14 (condition): during the time such driver is moving across or within the intersection -/
def applicability : Formula :=
  .and (.not (.derived "drv_motion_halted" [vEgo] [pSpeedResolution]))
    (.existsRegion (.lit "intersection") "x"
      (.existsRegion (.lit "travel_region") "c" (selected "x" "c")))

/-- Obligation: s9 (standard): and shall proceed cautiously; s10 (obligation): yielding to; s13 (standard): or approaching so closely as to constitute an immediate hazard -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.implies (selected "x" "c")
        (.not (.existsUser "o" (hazard "x" "o")))))

def rule : Rule :=
  { id := "NRS_484B_257_2_o2"
    laws := ["NRS-484B-257-2"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "and shall proceed cautiously"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.yield_conflict_horizon", "p.yield_conflict_clearance"]
          convention := "traffic-conflict technique: the ego proceeds cautiously, yielding, where no vehicle owed precedence has a predicted closest approach of the two centres under constant velocities (prim.closest_approach_within) within the time-to-collision horizon at a centre distance (prim.closest_approach_distance) below the near-contact clearance of passenger-car design vehicles"
          surrogate := false }
      , { standard := "or approaching so closely as to constitute an immediate hazard"
          concepts := ["kin.speed", "rel.occupies", "st.lane_enters", "st.region_geometry"]
          params := ["p.immediate_hazard_gap"]
          convention := "critical headway (gap acceptance): a vehicle on its carrier entering x (rel.occupies, st.lane_enters) is approaching so closely as to constitute an immediate hazard where its ground distance to x (st.region_geometry) is at most its speed (kin.speed) times the critical headway"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_257_2_o2
