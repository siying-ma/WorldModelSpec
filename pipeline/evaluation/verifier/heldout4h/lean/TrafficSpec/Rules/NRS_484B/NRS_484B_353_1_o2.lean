/-
  NRS_484B_353_1_o2 — NRS-484B-353-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (boilerplate): 1.
    a2 (boilerplate): Except as otherwise provided in subsection 2
    a3 (subject): the driver of any vehicle
    a4 (condition): when meeting or overtaking, from either direction
    a5 (condition): any school bus
    a6 (condition): equipped with signs and signals required by law
    a7 (condition): which has stopped to receive or discharge any pupil
    a8 (condition): and is displaying a flashing red light signal visible from the front and rear
    a9 (sibling): shall bring the vehicle to an
    a10 (sibling): immediate stop
    a11 (obligation): and shall not attempt to overtake or proceed past the school bus
    a12 (condition): until the flashing red signal ceases operation
    a13 (boilerplate): 2.
    a14 (exception): The driver of a vehicle upon a divided highway need not stop upon meeting or passing a school bus which is positioned in the other roadway
    a15 (exception): The driver of a vehicle need not stop upon meeting or passing a school bus where traffic is controlled by a traffic officer

  Elements (span → atoms, derived):
    a3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a4: atoms ['rel.bearing', 'rel.occupies', 'st.on_way', 'st.highway', 'st.travel_region'], derived ['drv.interaction.ahead_within_travel_time']
    a5: atoms ['ru.aggregate=DEF-NRS-484A-230::school_bus'], derived []
    a6: atoms ['sig.warning_lamp'], derived []
    a7: atoms [], derived ['drv.motion.at_rest']
    a8: atoms ['sig.warning_lamp'], derived []
    a11: atoms ['rel.bearing'], derived ['drv.motion.at_rest', 'drv.interaction.passes_alongside', 'drv.interaction.passes_oncoming']
    a12: atoms ['sig.warning_lamp'], derived []
    a14: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.aggregate=DEF-NRS-484A-230::school_bus', 'st.median_or_divider', 'st.roadway', 'st.on_way', 'st.highway', 'rel.occupies'], derived ['drv.interaction.ahead_within_travel_time']
    a15: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.aggregate=DEF-NRS-484A-230::school_bus', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.governs', 'st.travel_region', 'rel.occupies'], derived []

  How each span is written:
    One `selection h b` (highway h, school bus b) is stated once and read twice: the applicability
    is "some h and some b satisfy it" (with a15 negated beside it); the obligation is "for every h
    and b that satisfy it, the duty" (the record's "for every such b").
    a3: the class of s (vehicle aggregate).
    a4: s occupies a travel region lying on h (rel.occupies, st.on_way, st.travel_region, h of kind
      highway); b lies ahead of s along s's heading (rel.bearing "ahead": longitudinal component
      above zero),
      part of b's situation; s came up to b: drv.interaction.ahead_within_travel_time(s, b,
      p.incident_approach_time) at the observation that starts the `since`.
    a5: ru.aggregate b DEF-NRS-484A-230::school_bus.
    a6/a8/a12: b shows a lit red flashing warning lamp facing front and one facing rear
      (sig.warning_lamp with colour, mode and facing); its ceasing ends b's situation.
    a7: b at rest (drv.motion.at_rest, p.halt_speed_tolerance), and occupies a travel region lying
      on h.
    b's situation holds at every observation since one at which it held and s came up to b
      (`since sit (sit ∧ ahead_within)`).
    a14 (lifts_duty, part of the selection of b): a median or divider lies on h, and b occupies a
      roadway lying on h that s does not occupy; negated in the selection.
    a15 (lifts_duty, of s, applicability alone): some travel region s, of the traffic aggregate,
      occupies is governed (dev.governs) by a human direction whose role is police_officer.
    a11: (1) where, since s came up to b and with b's situation holding throughout, s was at rest
      at some observation (b's situation holding at every observation since it), s is at rest;
      (2) where s is not at rest, neither drv.interaction.passes_alongside(s, b,
      p.following_heading_tolerance, p.halt_speed_tolerance) nor drv.interaction.passes_oncoming(s,
      b, p.oncoming_heading_tolerance) holds.
  No narrowing is declared: every choice above is the record's own wording.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_353_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pIncidentApproachTime : Term := .param "p.incident_approach_time"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The admitted aggregates of the node's claims. -/
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggSchoolBus : String := "DEF-NRS-484A-230::school_bus"
def aggTraffic : String := "DEF-NRS-484A-285::traffic"

/-- Footprint overlap (rel.occupies). -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []
/-- Region `r` lies on way `h` (st.on_way). -/
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []

/-- drv.motion.at_rest of `u`. -/
def atRest (u : String) : Formula := .derived "drv_motion_at_rest" [.var u] [pHaltSpeedTolerance]

/-- A lit red flashing warning lamp of `b` facing `f` (sig.warning_lamp). -/
def redFlashing (b f : String) : Formula :=
  .atom "sig_warning_lamp" [.var b, .lit "red", .lit "flashing", .lit f] []

/-- b lies ahead of s along s's heading (rel.bearing, longitudinal component positive). -/
def ahead (b : String) : Formula :=
  .atom "rel_bearing" [vS, .var b, .lit "ahead"] []

/-- a4: s occupies a travel region lying on highway `h`. -/
def onRoute (h : String) : Formula :=
  .existsRegion (.lit "travel_region") "rs" (.and (occ "s" "rs") (onWay "rs" h))

/-- b's situation (a4, a5, a7, a8, a12): a school bus occupying a travel region lying on `h`, at
    rest, showing red flashing lamps facing front and rear, lying ahead of s. -/
def situation (h b : String) : Formula :=
  .and (.atom "ru_aggregate" [.var b, .lit aggSchoolBus] [])
   (.and (.existsRegion (.lit "travel_region") "rb" (.and (occ b "rb") (onWay "rb" h)))
    (.and (atRest b)
     (.and (redFlashing b "front")
      (.and (redFlashing b "rear") (ahead b)))))

/-- a4: b's situation has held at every observation since one at which s came up to b. -/
def cameUp (h b : String) : Formula :=
  .since (situation h b)
    (.and (situation h b)
      (.derived "drv_interaction_ahead_within_travel_time" [vS, .var b] [pIncidentApproachTime]))

/-- a14: a median or divider lies on `h`, and b occupies a roadway lying on `h` that s does not. -/
def otherRoadway (h b : String) : Formula :=
  .and (.existsRegion (.lit "median_or_divider") "md" (onWay "md" h))
    (.existsRegion (.lit "roadway") "rw"
      (.and (occ b "rw") (.and (onWay "rw" h) (.not (occ "s" "rw")))))

/-- a15: a police officer's direction governs a travel region s, of the traffic aggregate, occupies. -/
def officerControl : Formula :=
  .existsRegion (.lit "travel_region") "ro"
    (.and (occ "s" "ro")
      (.and (.atom "ru_aggregate" [vS, .lit aggTraffic] [])
        (.existsDevice (.lit "human_direction") "dh"
          (.and (.atom "dev_human_direction_role" [.var "dh", .lit "police_officer"] [])
                (.atom "dev_governs" [.var "dh", .var "ro"] [])))))

/-- The whole selection of highway `h` and school bus `b`, with a14 negated. -/
def selection (h b : String) : Formula :=
  .and (onRoute h) (.and (cameUp h b) (.not (otherRoadway h b)))

/-- a11 (1): s has been at rest at some observation since it came up to b, b's situation holding
    at every observation since. -/
def halted (h b : String) : Formula :=
  .since (situation h b) (.and (situation h b) (.and (atRest "s") (cameUp h b)))

/-- a11 (2): s passes b, alongside or oncoming. -/
def passes (b : String) : Formula :=
  .or (.derived "drv_interaction_passes_alongside" [vS, .var b] [pFollowingHeadingTolerance, pHaltSpeedTolerance])
      (.derived "drv_interaction_passes_oncoming" [vS, .var b] [pOncomingHeadingTolerance])

/-- The duty towards b. -/
def duty (h b : String) : Formula :=
  .and (.implies (halted h b) (atRest "s"))
       (.implies (.not (atRest "s")) (.not (passes b)))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit aggVehicle] []

/-- Applicability: a4 (condition): when meeting or overtaking, from either direction; a5 (condition): any school bus; a6 (condition): equipped with signs and signals required by law; a7 (condition): which has stopped to receive or discharge any pupil; a8 (condition): and is displaying a flashing red light signal visible from the front and rear; a12 (condition): until the flashing red signal ceases operation; a14 (exception, lifts_duty: negated): The driver of a vehicle upon a divided highway need not stop upon meeting or passing a school bus which is positioned in the other roadway; a15 (exception, lifts_duty: negated): The driver of a vehicle need not stop upon meeting or passing a school bus where traffic is controlled by a traffic officer -/
def applicability : Formula :=
  .and (.existsRegion (.lit "highway") "h" (.existsUser "b" (selection "h" "b")))
       (.not officerControl)

/-- Obligation: a11 (obligation): and shall not attempt to overtake or proceed past the school bus -/
def obligation : Formula :=
  .forallRegion (.lit "highway") "h"
    (.forallUser "b" (.implies (selection "h" "b") (duty "h" "b")))

def rule : Rule :=
  { id := "NRS_484B_353_1_o2"
    laws := ["NRS-484B-353-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_353_1_o2
