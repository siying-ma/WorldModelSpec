/-
  LVMC_11_52_130_A7 — LVMC-11-52-130-A7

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
    p1 (condition): (7) In front of or within five feet of a public or private driveway
    p2 (exception): provided, however, that this provision does not apply to the parking of a vehicle in or near a private driveway
    p3 (exception): by a person who owns or is in control of that driveway, or who is a family member or invitee of the person so owning or controlling the driveway
    p4 (exception): (B) The provisions of Paragraphs (1) and (7) of Subsection (A) of this Section do not apply to a United States Postal Service vehicle
    p5 (exception): while it is being operated on official business

  Elements (span → atoms, derived):
    a1: atoms ['ru.subject'], derived []
    a2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    a3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.occupies', 'st.highway', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    a6: atoms ['dev.human_direction', 'dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'rel.occupies', 'st.travel_region', 'st.entrance_of', 'st.stop_line', 'st.crosswalk', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    p1: atoms ['st.driveway_or_alley_entrance', 'st.region_geometry', 'rel.occupies', 'st.travel_region', 'prim.region_gap_along'], derived []
    p2: atoms ['st.driveway_or_alley_entrance'], derived ['drv.motion.at_rest']
    p4: atoms ['ru.official_vehicle'], derived []

  Literals the text states (each written through its Units constructor):
    p1: 5 ft — five feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    a3: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    a1: `ru_subject s` in the applicability; the record's observable reading (agency) is the plan's.
    p1: some region `e` of kind driveway_or_alley_entrance whose kind is driveway, private_road or
        property (alley left out; the private attribute is not read for the place), and either the
        ground distance `st_region_geometry_distance s e` is at most five feet (`Units.feet 5`), or
        the subject occupies a travel region `lc` along whose designated direction its body is
        abreast of `e` (`prim_region_gap_along s e lc` at most zero) with the ground distance at most
        p.curbside_frontage_reach.
    p2/p3: inside the same quantifier over `e` (the exception speaks of the selected entrance): not
        (`e` recorded private, the fact fact.private_way_owner_or_invitee declared of `s` and `e`, and
        the subject at rest — the record's reading of "the parking of a vehicle").
    p4/p5: not (`ru_official_vehicle s`, its kind postal, and fact.on_official_business of `s`).
    a4: not (some other road user `o` of the aggregate DEF-NRS-484A-285::traffic occupying a region
        of kind highway, in the subject's path ahead (drv.interaction.in_path_ahead s o), with
        `rel_surface_gap s o` at most p.queue_standstill_gap).
    a5: not `requiredBy .halt "s"`.
    a6: not one of three limbs: (i) a human_direction device of role police_officer indicating stop
        that governs a travel region the subject occupies; (ii) on a travel region `ls` the subject
        occupies, a stop sign governing it, or a traffic signal governing it showing circular_red,
        flashing_red or a red arrow of any direction, the subject's body within
        p.stop_point_tolerance of a stop line or a crosswalk marking `ls`'s entrance, or, where no
        stop line and no crosswalk marks it, of the intersection `ls` enters while not occupying that
        intersection; (iii) a railway signal or gate governing a travel region the subject occupies
        with lights flashing or gate lowering or down, the subject occupying no railway crossing.
        "not in it" is read of the intersection of the unmarked limb, as the record places it.
    a2: the obligation is not (drv.motion.at_rest or drv.motion.standing), both at
        p.halt_speed_tolerance.
  No narrowing is chosen: every span is written as the record maps it.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A7

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCurbsideFrontageReach : Term := .param "p.curbside_frontage_reach"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- A Boolean atom with no tolerance parameter. -/
def atm (name : String) (args : List Arg) : Formula := .atom name args []

/-- p1's literal: five feet. -/
def fiveFeet : Term := .lit (Units.feet 5) .metre

/-- a2 / p2: the subject at rest; a2: the subject standing. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

/-- The ground distance from the subject's body to region `r`. -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := atm "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"]

/-- p1: the entrance `e` is a driveway (public or private), a private road or a property entrance. -/
def drivewayKind : Formula :=
  .or (atm "st_driveway_or_alley_entrance_kind" [.var "e", .lit "driveway"])
    (.or (atm "st_driveway_or_alley_entrance_kind" [.var "e", .lit "private_road"])
         (atm "st_driveway_or_alley_entrance_kind" [.var "e", .lit "property"]))

/-- p1: within five feet of `e`, or in front of it (abreast along a travel region the subject
    occupies, within the curbside frontage reach). -/
def frontOrNear : Formula :=
  .or (.cmp (distTo "e") .le fiveFeet)
    (.existsRegion (.lit "travel_region") "lc"
      (.and (atm "rel_occupies" [vS, .var "lc"])
        (.and (.cmp (.quantity "prim_region_gap_along" [vS, .var "e", .var "lc"] []) .le zeroMetres)
              (.cmp (distTo "e") .le pCurbsideFrontageReach))))

/-- p2/p3: the halt at `e` recorded private by its owner, controller, a family member or invitee. -/
def ownerParking : Formula :=
  .and (atm "st_driveway_or_alley_entrance_private" [.var "e"])
    (.and (.fact "fact.private_way_owner_or_invitee" [vS, .var "e"]) atRest)

/-- p1 with p2/p3 for the same entrance. -/
def place : Formula :=
  .existsRegion (.lit "driveway_or_alley_entrance") "e"
    (.and drivewayKind (.and frontOrNear (.not ownerParking)))

/-- p4/p5: a postal vehicle operated on official business. -/
def postalOnBusiness : Formula :=
  .and (atm "ru_official_vehicle" [vS])
    (.and (atm "ru_official_vehicle_kind" [vS, .lit "postal"])
          (.fact "fact.on_official_business" [vS]))

/-- a4: another road user of the traffic, on a highway, in the subject's path ahead within the
    standstill gap. -/
def trafficConflict : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
        (.and (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap)
          (.and (atm "ru_aggregate" [.var "o", .lit "DEF-NRS-484A-285::traffic"])
                (.existsRegion (.lit "highway") "h" (atm "rel_occupies" [.var "o", .var "h"]))))))

/-- a5: some rule of the library requires the subject to halt. -/
def lawRequiresHalt : Formula := .requiredBy .halt "s"

/-- a6 (i): a police officer directing the subject to stop on a travel region it occupies. -/
def policeDirects : Formula :=
  .existsRegion (.lit "travel_region") "rp"
    (.and (atm "rel_occupies" [vS, .var "rp"])
      (.existsDevice (.lit "human_direction") "dp"
        (.and (atm "dev_governs" [.var "dp", .var "rp"])
          (.and (atm "dev_human_direction_role" [.var "dp", .lit "police_officer"])
                (atm "dev_human_direction_indication" [.var "dp", .lit "stop"])))))

/-- a6 (ii): a red, red-arrow or flashing-red indication of signal `dt`. -/
def redShown : Formula :=
  .or (atm "dev_traffic_signal_shows" [.var "dt", .lit "circular_red"])
    (.or (atm "dev_traffic_signal_shows" [.var "dt", .lit "flashing_red"])
      (.or (atm "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(left)"])
        (.or (atm "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(right)"])
          (.or (atm "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(straight)"])
               (atm "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(u_turn)"])))))

/-- a6 (ii): a stop sign, or a signal showing red, governing carrier `ls`. -/
def haltDevice : Formula :=
  .or (.existsDevice (.lit "stop_sign") "ds" (atm "dev_governs" [.var "ds", .var "ls"]))
      (.existsDevice (.lit "traffic_signal") "dt"
        (.and (atm "dev_governs" [.var "dt", .var "ls"]) redShown))

/-- a6 (ii): the subject at the stop point of carrier `ls`: within the tolerance of a stop line or
    crosswalk marking its entrance, or, with no such mark, of the intersection it enters, not in it. -/
def atStopPoint : Formula :=
  .or
    (.or (.existsRegion (.lit "stop_line") "ml"
           (.and (atm "st_entrance_of" [.var "ml", .var "ls"])
                 (.cmp (distTo "ml") .le pStopPointTolerance)))
         (.existsRegion (.lit "crosswalk") "mc"
           (.and (atm "st_entrance_of" [.var "mc", .var "ls"])
                 (.cmp (distTo "mc") .le pStopPointTolerance))))
    (.and (.not (.existsRegion (.lit "stop_line") "nl" (atm "st_entrance_of" [.var "nl", .var "ls"])))
      (.and (.not (.existsRegion (.lit "crosswalk") "nc" (atm "st_entrance_of" [.var "nc", .var "ls"])))
        (.existsRegion (.lit "intersection") "ii"
          (.and (atm "st_lane_enters" [.var "ls", .var "ii"])
            (.and (.cmp (distTo "ii") .le pStopPointTolerance)
                  (.not (atm "rel_occupies" [vS, .var "ii"])))))))

def deviceDirects : Formula :=
  .existsRegion (.lit "travel_region") "ls"
    (.and (atm "rel_occupies" [vS, .var "ls"]) (.and haltDevice atStopPoint))

/-- a6 (iii): an active railway signal or gate governing a carrier the subject occupies, the subject
    not on the crossing. -/
def railwayDirects : Formula :=
  .and
    (.existsRegion (.lit "travel_region") "lr"
      (.and (atm "rel_occupies" [vS, .var "lr"])
        (.existsDevice (.lit "railway_signal_or_gate") "dr"
          (.and (atm "dev_governs" [.var "dr", .var "lr"])
            (.or (atm "dev_railway_signal_or_gate_lights" [.var "dr", .lit "flashing"])
              (.or (atm "dev_railway_signal_or_gate_gate" [.var "dr", .lit "lowering"])
                   (atm "dev_railway_signal_or_gate_gate" [.var "dr", .lit "down"])))))))
    (.not (.existsRegion (.lit "railway_crossing") "rx" (atm "rel_occupies" [vS, .var "rx"])))

def directed : Formula := .or policeDirects (.or deviceDirects railwayDirects)

/-- Applicability: a4 (exception, lifts_duty: negated): except when necessary to avoid conflict with other traffic; a5 (exception, lifts_duty: negated): in compliance with law; a6 (exception, lifts_duty: negated): or the directions of a police officer or a traffic control device; p1 (condition): (7) In front of or within five feet of a public or private driveway; p2 (exception, lifts_duty: negated): provided, however, that this provision does not apply to the parking of a vehicle in or near a private driveway; p3 (exception, lifts_duty: negated): by a person who owns or is in control of that driveway, or who is a family member or invitee of the person so owning or controlling the driveway; p4 (exception, lifts_duty: negated): (B) The provisions of Paragraphs (1) and (7) of Subsection (A) of this Section do not apply to a United States Postal Service vehicle; p5 (exception, lifts_duty: negated): while it is being operated on official business -/
def applicability : Formula :=
  .and (atm "ru_subject" [vS])
    (.and place
      (.and (.not postalOnBusiness)
        (.and (.not trafficConflict)
          (.and (.not lawRequiresHalt) (.not directed)))))

/-- Obligation: a2 (obligation): shall stop, stand or park -/
def obligation : Formula := .not (.or atRest standing)

def rule : Rule :=
  { id := "LVMC_11_52_130_A7"
    laws := ["LVMC-11-52-130-A7"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := ["fact.private_way_owner_or_invitee", "fact.on_official_business"]
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_52_130_A7
