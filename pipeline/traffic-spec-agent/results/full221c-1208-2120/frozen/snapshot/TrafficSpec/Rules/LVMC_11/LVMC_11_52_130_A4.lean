/-
  LVMC_11_52_130_A4 — LVMC-11-52-130-A4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (subject): (A) No person
    a2 (obligation): shall stop, stand or park
    a3 (subject): a vehicle
    a4 (exception): except when necessary to avoid conflict with other traffic
    a5 (exception): in compliance with law
    a6 (exception): or the directions of a police officer or a traffic control device
    a7 (boilerplate): in any of the following places
    p1 (condition): (4) Within the following distances of any fire hydrant
    p2 (condition): whether or not the location is posted with a sign
    p3 (condition): whether or not the adjacent curb or roadway surface is painted red
    p4 (condition): and whether the location is on public or private property
    p5 (condition): (a) At a location where parallel parking is permitted
    p6 (condition): fifteen feet
    p7 (condition): (b) At a location where angle parking is permitted
    p8 (condition): or no parking is permitted
    p9 (condition): twenty feet

  Elements (span → atoms, derived):
    a1: atoms ['ru.subject'], derived []
    a2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    a3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.occupies', 'st.highway', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    a6: atoms ['dev.human_direction', 'dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'rel.occupies', 'st.travel_region', 'st.entrance_of', 'st.stop_line', 'st.crosswalk', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    p1: atoms ['st.fire_hydrant', 'st.region_geometry'], derived []
    p5: atoms ['dev.regulatory_sign', 'dev.governs', 'dev.governs_parking_space', 'st.parking_space', 'st.curb_zone', 'rel.occupies', 'st.travel_region'], derived []
    p6: atoms ['st.region_geometry'], derived []
    p7: atoms ['dev.governs_parking_space', 'dev.regulatory_sign', 'rel.occupies', 'st.parking_space'], derived []
    p8: atoms ['dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold', 'st.curb_zone', 'rel.occupies', 'st.travel_region'], derived []
    p9: atoms ['st.region_geometry'], derived []

  How each span is written:
    a1/a3  the binder `s`, class `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`: the
           judged road user, a vehicle (read through its controlled motion, the node's narrowing).
    a2     obligation: not (at rest or standing), both with p.halt_speed_tolerance.
    p1     some region of kind fire_hydrant whose ground distance (st_region_geometry_distance)
           from the subject's body is at most the bound p5/p7/p8 select.
    p5     `parallelHere` := not (angleHere or noParkingHere) — the record's complement reading.
    p6/p9  the bound `Term.cond parallelHere 15 ft 20 ft`: decided where both selections agree.
    p7     `angleHere`: a parking space the subject overlaps that an angle_parking regulatory sign
           governs (dev_governs_parking_space), or whose angle_marking is true.
    p8     `noParkingHere`: a no_parking / no_standing / no_stopping regulatory sign whose
           conditions hold for the subject governing a travel region the subject overlaps, or a
           curb zone the subject overlaps of kind no_parking / no_stopping / fire_lane or colour red.
    a4     (lifts_duty, negated in the applicability) some other road user of the traffic aggregate
           occupying a highway region, in the subject's path ahead, the surface gap at most
           p.queue_standstill_gap.
    a5     (lifts_duty, negated) `requiredBy .halt "s"`.
    a6     (lifts_duty, negated) (i) a police_officer human direction indicating stop governing a
           travel region the subject occupies; (ii) a stop sign, or a traffic signal showing
           circular_red, a red arrow or flashing_red, governing a travel region the subject
           occupies, the subject within p.stop_point_tolerance of a stop line or crosswalk marking
           that carrier's entrance, or, where no stop line and no crosswalk marks it, of the
           intersection the carrier enters, the subject not in that intersection; (iii) a railway
           signal or gate with lights flashing or gate lowering/down governing a travel region the
           subject occupies, the subject on no level crossing.
    p2-p4  residues (the node's).

  Literals the text states (each written through its Units constructor):
    p6: 15 ft — fifteen feet
    p9: 20 ft — twenty feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A4

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- p6: fifteen feet; p9: twenty feet. -/
def fifteenFeet : Term := .lit (Units.feet 15) .metre
def twentyFeet : Term := .lit (Units.feet 20) .metre

def v (n : String) : Arg := .var n
def lit (n : String) : Arg := .lit n

def occ (x r : String) : Formula := .atom "rel_occupies" [v x, v r] []
def governs (d r : String) : Formula := .atom "dev_governs" [v d, v r] []
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, v r]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, lit "DEF-NRS-484A-320::vehicle"] [])

-- p7: angle parking is permitted at the subject's location.
def angleHere : Formula :=
  .existsRegion (lit "parking_space") "ps"
    (.and (occ "s" "ps")
      (.or
        (.existsDevice (lit "regulatory_sign") "ad"
          (.and (.atom "dev_regulatory_sign_code" [v "ad", lit "angle_parking"] [])
                (.atom "dev_governs_parking_space" [v "ad", v "ps"] [])))
        (.atom "st_parking_space_angle_marking" [v "ps"] [])))

-- p8: no parking is permitted at the subject's location.
def noParkingHere : Formula :=
  .or
    (.existsDevice (lit "regulatory_sign") "nd"
      (.and
        (.or (.atom "dev_regulatory_sign_code" [v "nd", lit "no_parking"] [])
          (.or (.atom "dev_regulatory_sign_code" [v "nd", lit "no_standing"] [])
               (.atom "dev_regulatory_sign_code" [v "nd", lit "no_stopping"] [])))
        (.and (.derived "prim_conditions_hold" [v "nd", vS] [])
          (.existsRegion (lit "travel_region") "nr"
            (.and (occ "s" "nr") (governs "nd" "nr"))))))
    (.existsRegion (lit "curb_zone") "cz"
      (.and (occ "s" "cz")
        (.or
          (.or (.atom "st_curb_zone_kind" [v "cz", lit "no_parking"] [])
            (.or (.atom "st_curb_zone_kind" [v "cz", lit "no_stopping"] [])
                 (.atom "st_curb_zone_kind" [v "cz", lit "fire_lane"] [])))
          (.atom "st_curb_zone_colour" [v "cz", lit "red"] []))))

-- p5: parallel parking is permitted: neither p7 nor p8 at the subject's location.
def parallelHere : Formula := .not (.or angleHere noParkingHere)

-- p1, p6, p9: some fire hydrant within the distance the location selects.
def hydrantNear : Formula :=
  .existsRegion (lit "fire_hydrant") "h"
    (.cmp (distTo "h") .le (.cond parallelHere fifteenFeet twentyFeet))

-- a4: another road user of the traffic, on a highway, in the subject's path ahead within the
-- standstill gap.
def avoidConflict : Formula :=
  .existsUser "o"
    (.and (.not (.same (v "o") vS))
      (.and (.atom "ru_aggregate" [v "o", lit "DEF-NRS-484A-285::traffic"] [])
        (.and (.existsRegion (lit "highway") "hw" (occ "o" "hw"))
          (.and (.derived "drv_interaction_in_path_ahead" [vS, v "o"] [])
                (.cmp (.measure "rel_surface_gap" [vS, v "o"]) .le pQueueStandstillGap)))))

-- a5: some rule of the library requires the subject to halt here.
def requiredHalt : Formula := .requiredBy .halt "s"

-- a6 (i): a police officer governing a travel region the subject occupies directs stop.
def policeStop : Formula :=
  .existsDevice (lit "human_direction") "pd"
    (.and (.atom "dev_human_direction_role" [v "pd", lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [v "pd", lit "stop"] [])
        (.existsRegion (lit "travel_region") "pr"
          (.and (occ "s" "pr") (governs "pd" "pr")))))

/-- A traffic signal head displays a red indication requiring a halt. -/
def redShown (d : String) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [v d, lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [v d, lit "flashing_red"] [])
      (.or (.atom "dev_traffic_signal_shows" [v d, lit "red_arrow(left)"] [])
        (.or (.atom "dev_traffic_signal_shows" [v d, lit "red_arrow(right)"] [])
          (.or (.atom "dev_traffic_signal_shows" [v d, lit "red_arrow(straight)"] [])
               (.atom "dev_traffic_signal_shows" [v d, lit "red_arrow(u_turn)"] [])))))

/-- The subject is at the place carrier `c`'s entrance requires a halt: within the stop-point
    tolerance of a stop line or a crosswalk marking that entrance, or, where none marks it, of the
    intersection the carrier enters, its footprint not in that intersection. -/
def haltPlace (c : String) : Formula :=
  .or
    (.existsRegion (lit "stop_line") "sl"
      (.and (.atom "st_entrance_of" [v "sl", v c] [])
            (.cmp (distTo "sl") .le pStopPointTolerance)))
    (.or
      (.existsRegion (lit "crosswalk") "cw"
        (.and (.atom "st_entrance_of" [v "cw", v c] [])
              (.cmp (distTo "cw") .le pStopPointTolerance)))
      (.and (.not (.existsRegion (lit "stop_line") "sl2" (.atom "st_entrance_of" [v "sl2", v c] [])))
        (.and (.not (.existsRegion (lit "crosswalk") "cw2" (.atom "st_entrance_of" [v "cw2", v c] [])))
          (.existsRegion (lit "intersection") "ix"
            (.and (.atom "st_lane_enters" [v c, v "ix"] [])
              (.and (.cmp (distTo "ix") .le pStopPointTolerance)
                    (.not (occ "s" "ix"))))))))

-- a6 (ii): a stop sign, or a red traffic signal, governing a carrier the subject occupies, the
-- subject at the place the carrier's entrance requires the halt.
def deviceStop : Formula :=
  .existsRegion (lit "travel_region") "c"
    (.and (occ "s" "c")
      (.and
        (.or (.existsDevice (lit "stop_sign") "sd" (governs "sd" "c"))
             (.existsDevice (lit "traffic_signal") "td"
               (.and (redShown "td") (governs "td" "c"))))
        (haltPlace "c")))

-- a6 (iii): an active railway signal or gate governing a carrier the subject occupies, the
-- subject not on the level crossing.
def railwayStop : Formula :=
  .and
    (.existsDevice (lit "railway_signal_or_gate") "rd"
      (.and
        (.or (.atom "dev_railway_signal_or_gate_lights" [v "rd", lit "flashing"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [v "rd", lit "lowering"] [])
               (.atom "dev_railway_signal_or_gate_gate" [v "rd", lit "down"] [])))
        (.existsRegion (lit "travel_region") "rr"
          (.and (occ "s" "rr") (governs "rd" "rr")))))
    (.not (.existsRegion (lit "railway_crossing") "xc" (occ "s" "xc")))

def directedHalt : Formula := .or policeStop (.or deviceStop railwayStop)

/-- Applicability: a4 (exception, lifts_duty: negated): except when necessary to avoid conflict with other traffic; a5 (exception, lifts_duty: negated): in compliance with law; a6 (exception, lifts_duty: negated): or the directions of a police officer or a traffic control device; p1 (condition): (4) Within the following distances of any fire hydrant; p2 (condition): whether or not the location is posted with a sign; p3 (condition): whether or not the adjacent curb or roadway surface is painted red; p4 (condition): and whether the location is on public or private property; p5 (condition): (a) At a location where parallel parking is permitted; p6 (condition): fifteen feet; p7 (condition): (b) At a location where angle parking is permitted; p8 (condition): or no parking is permitted; p9 (condition): twenty feet -/
def applicability : Formula :=
  .and hydrantNear
    (.and (.not avoidConflict)
      (.and (.not requiredHalt) (.not directedHalt)))

/-- Obligation: a2 (obligation): shall stop, stand or park -/
def obligation : Formula :=
  .not (.or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
            (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]))

def rule : Rule :=
  { id := "LVMC_11_52_130_A4"
    laws := ["LVMC-11-52-130-A4"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The distances bind whether or not a sign is posted; no posting is required, so the duty is the same either way.", "The distances bind whether or not the curb or roadway is painted red; a red curb only changes which figure applies through span p8, and the presence of the hydrant alone engages the duty.", "The distances bind on public and private property alike; no atom of the rule reads ownership of the ground, and the duty is the same either way."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_130_A4
