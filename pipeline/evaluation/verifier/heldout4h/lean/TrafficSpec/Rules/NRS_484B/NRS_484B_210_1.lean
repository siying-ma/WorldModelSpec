/-
  NRS_484B_210_1 — NRS-484B-210-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (subject): 1. The driver of a vehicle
    t2 (obligation): may overtake and pass upon the right of another vehicle only under the following conditions:
    t3 (exception): (a) When the driver of the vehicle overtaken is making or signaling to make a left turn.
    t4 (exception): (b) Upon a highway with unobstructed pavement which is not occupied by parked vehicles
    t5 (exception): and which is of sufficient width for two or more lines of moving vehicles in each direction.
    t6 (exception): (c) Upon a highway with unobstructed pavement which is not marked as a traffic lane and which is not occupied by parked vehicles,
    t7 (boilerplate): if the vehicle that is overtaking and passing another vehicle:
    t8 (boilerplate): (1) Except as otherwise provided in subsection 4 [(4) appended below],
    t9 (exception): does not travel more than 200 feet in the section of pavement not marked as a traffic lane;
    t10 (exception): or (2) While being driven in the section of pavement not marked as a traffic lane,
    t11 (exception): does not travel through an intersection or past any private way that is used to enter or exit the highway.
    t12 (exception): (d) Upon any highway on which traffic is restricted to one direction of movement,
    t13 (exception): where the highway is free from obstructions and of sufficient width for two or more lines of moving vehicles.
    t14 (boilerplate): 4. The provisions of subparagraph (1) of paragraph (c) of subsection 1 do not apply to:
    t15 (exception): (a) An authorized emergency vehicle described in NRS 484A.480;
    t16 (exception): (b) A vehicle which has been issued a permit to operate as an authorized emergency vehicle pursuant to NRS 484A.490;
    t17 (exception): (c) A traffic incident management vehicle;
    t18 (exception): (d) A tow car;
    t19 (exception): (e) A coroner vehicle;
    t20 (exception): or (f) A public transit motor bus,
    t21 (exception): that is being driven on the paved shoulder of a highway where lawfully placed signage allows that vehicle to use the shoulder in that manner.

  Elements (span → atoms, derived):
    t1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.bearing'], derived ['drv.interaction.passes_alongside', 'drv.motion.at_rest']
    t3: atoms ['sig.turn_indicator', 'sig.hand_signal', 'kin.yaw_rate', 'rel.occupies', 'st.intersection'], derived []
    t4: atoms ['st.highway', 'rel.occupies', 'st.lane', 'st.obstruction', 'st.region_geometry', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.standing']
    t5: atoms ['st.lane', 'st.lane_adjacency', 'st.lane_direction', 'st.on_way', 'st.highway'], derived []
    t6: atoms ['st.highway', 'rel.occupies', 'st.shoulder', 'st.roadway', 'st.lane', 'st.obstruction', 'st.region_geometry', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.standing']
    t9: atoms ['kin.path_length', 'rel.occupies', 'st.shoulder', 'st.roadway', 'st.lane'], derived []
    t10: atoms ['rel.occupies', 'st.shoulder', 'st.roadway', 'st.lane'], derived []
    t11: atoms ['rel.occupies', 'st.intersection', 'st.driveway_or_alley_entrance'], derived []
    t12: atoms ['rel.occupies', 'st.one_way_roadway'], derived []
    t13: atoms ['st.obstruction', 'st.region_geometry', 'st.lane', 'st.lane_adjacency', 'rel.occupies'], derived []
    t15: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle'], derived []
    t17: atoms ['ru.official_vehicle'], derived []
    t18: atoms ['ru.aggregate=DEF-NRS-484A-280::tow_car'], derived []
    t19: atoms ['ru.official_vehicle'], derived []
    t20: atoms ['ru.aggregate=DEF-NRS-484A-030::bus', 'ru.transit_bus'], derived []
    t21: atoms ['rel.occupies', 'st.shoulder', 'dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold'], derived []

  Literals the text states (each written through its Units constructor):
    t5: 2 count — two
    t9: 200 ft — 200 feet
    t13: 2 count — two

  How each span is written.
    t1   clsS: ru_aggregate(s, DEF-NRS-484A-320::vehicle).
    t2   `passesOnRight v`: v ≠ s, v a vehicle, v not at rest (drv.motion.at_rest), s passes alongside
         v (drv.interaction.passes_alongside), and v lies to s's left (rel_bearing s v "left": the
         lateral component of v in s's frame positive). The applicability is "some such v"; the
         obligation is "for every such v, (a) or (b) or (c) or (d)" ("only under the following
         conditions"); every exception is meets_duty, so each sits beside the duty in the obligation.
    t3   (a) `leftTurnOf v`: v's turn indicator left, or v's hand signal left, or v occupies an
         intersection while its yaw rate exceeds p.yaw_rate_resolution.
    t4/t5 (b) `condB`: s occupies a lane L lying on a highway h (st_on_way) whose count in its
         direction is at least two; some lane L2 on h has a direction opposed to L's (product of the
         normalised directions negative) and a count of at least two; no standing vehicle occupies L.
    t6   P(s) = `onUnmarkedPavement`: s occupies a highway region and (a paved shoulder, or a roadway
         and no lane). (c) `condC`: P(s), no standing vehicle occupies the shoulder or roadway region
         s occupies, and (1) or (2).
    t9   (1) Term.distanceWhile "s" P(s) ≤ 200 ft, or s is of a class of subsection 4 on a paved
         shoulder a shoulder_use_permitted sign governs, its conditions holding for s (t14–t21).
    t10/t11 (2) not (P(s) since (P(s) and s occupies an intersection or a private entrance of kind
         driveway, private_road or property)).
    t12/t13 (d) `condD`: s occupies a one-way roadway and a lane whose count is at least two.
    t4/t6/t13 "unobstructed pavement" / "free from obstructions": `unobstructed`, no obstruction of
         kind debris, excavation, barrier, stalled_vehicle_wreckage or other, or a bare hose, within
         p.pavement_obstruction_reach of s's body (st_region_geometry_distance).
    t15–t20 `subsection4Class`: authorized emergency vehicle aggregate; fact.emergency_vehicle_permit
         of s; ru_official_vehicle of kind incident_management or coroner; tow car aggregate; bus
         aggregate carrying ru_transit_bus.

  Choices of form (no reading beyond the record's):
    - The unobstructed-pavement condition, common to (b), (c) and (d), is written once:
      (b ∧ U) ∨ (c ∧ U) ∨ (d ∧ U) as U ∧ (b ∨ c ∨ d), the same three-valued function.
    - "no standing vehicle other than s and v" (b) / "other than v" (c): the exclusions are not
      written; s and v are both moving wherever the obligation is read (v is not at rest by the
      applicability, s is faster than v), so neither is standing and the exclusion changes nothing.
    - "on a highway" in P(s) is the subject's footprint overlapping a highway region (rel_occupies,
      st.highway), as the t6 element maps it.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_210_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
def vV : Arg := .var "v"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPavementObstructionReach : Term := .param "p.pavement_obstruction_reach"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"

def zeroRatio : Term := .lit Q.zero .ratio

/-- t5, t13: "two" lines of moving vehicles (count). -/
def twoLines : Term := .lit (Q.ofInt 2) .count
/-- t9: "200 feet". -/
def twoHundredFeet : Term := .lit (Units.feet 200) .metre

def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []
def isVehicle (x : String) : Formula := .atom "ru_aggregate" [.var x, .lit "DEF-NRS-484A-320::vehicle"] []
def standing (x : String) : Formula := .derived "drv_motion_standing" [.var x] [pHaltSpeedTolerance]
def countAtLeastTwo (l : String) : Formula :=
  .cmp (.measure "st_lane_adjacency" [.var l, .lit "count"]) .ge twoLines

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := isVehicle "s"

/-- t2: v is a travelling vehicle that s passes alongside, v lying on s's left (s on v's right). -/
def passesOnRight : Formula :=
  .and (.not (.same vV vS))
    (.and (isVehicle "v")
      (.and (.not (.derived "drv_motion_at_rest" [vV] [pHaltSpeedTolerance]))
        (.and (.derived "drv_interaction_passes_alongside" [vS, vV] [pFollowingHeadingTolerance, pHaltSpeedTolerance])
          (.atom "rel_bearing" [vS, vV, .lit "left"] []))))

/-- Applicability: s passes some vehicle on the right (t2). -/
def applicability : Formula := .existsUser "v" passesOnRight

/-- t3 (a): the overtaken vehicle signals a left turn or is turning left in an intersection. -/
def leftTurnOf : Formula :=
  .or (.atom "sig_turn_indicator" [vV, .lit "left"] [])
    (.or (.atom "sig_hand_signal" [vV, .lit "left"] [])
      (.existsRegion (.lit "intersection") "vi"
        (.and (occ "v" "vi") (.cmp (.measure "kin_yaw_rate" [vV]) .gt pYawRateResolution))))

/-- t4/t6/t13: an obstruction lies on the pavement s travels: of an obstructing kind, within reach. -/
def obstructing (o : String) : Formula :=
  .or (.atom "st_obstruction_kind" [.var o, .lit "debris"] [])
    (.or (.atom "st_obstruction_kind" [.var o, .lit "excavation"] [])
      (.or (.atom "st_obstruction_kind" [.var o, .lit "barrier"] [])
        (.or (.atom "st_obstruction_kind" [.var o, .lit "stalled_vehicle_wreckage"] [])
          (.or (.atom "st_obstruction_kind" [.var o, .lit "other"] [])
            (.and (.atom "st_obstruction_kind" [.var o, .lit "hose"] [])
              (.not (.atom "st_obstruction_protected" [.var o] [])))))))

def unobstructed : Formula :=
  .not (.existsRegion (.lit "obstruction") "o"
    (.and (obstructing "o")
      (.cmp (.measure "st_region_geometry_distance" [vS, .var "o"]) .le pPavementObstructionReach)))

/-- t4/t5 (b). -/
def condB : Formula :=
  .existsRegion (.lit "lane") "bl"
    (.and (occ "s" "bl")
      (.and
        (.existsRegion (.lit "highway") "bh"
          (.and (.atom "st_on_way" [.var "bl", .var "bh"] [])
            (.and (countAtLeastTwo "bl")
              (.existsRegion (.lit "lane") "bo"
                (.and (.atom "st_on_way" [.var "bo", .var "bh"] [])
                  (.and
                    (.cmp
                      (.add
                        (.mul (.measure "st_lane_direction" [.var "bl", .lit "x"])
                              (.measure "st_lane_direction" [.var "bo", .lit "x"]))
                        (.mul (.measure "st_lane_direction" [.var "bl", .lit "y"])
                              (.measure "st_lane_direction" [.var "bo", .lit "y"])))
                      .lt zeroRatio)
                    (countAtLeastTwo "bo")))))))
        (.not (.existsUser "bw"
          (.and (isVehicle "bw") (.and (standing "bw") (occ "bw" "bl")))))))

/-- t6/t9/t10: P(s), s on pavement no lane marks, on a highway: a paved shoulder, or a roadway
    and no lane. -/
def onUnmarkedPavement : Formula :=
  .and (.existsRegion (.lit "highway") "ph" (occ "s" "ph"))
    (.or
      (.existsRegion (.lit "shoulder") "psh"
        (.and (occ "s" "psh") (.atom "st_shoulder_paved" [.var "psh"] [])))
      (.and (.existsRegion (.lit "roadway") "prw" (occ "s" "prw"))
        (.not (.existsRegion (.lit "lane") "pl" (occ "s" "pl")))))

/-- t6: no standing vehicle occupies the shoulder or roadway region s occupies. -/
def noParkedOnPavement : Formula :=
  .not (.existsUser "cw"
    (.and (isVehicle "cw")
      (.and (standing "cw")
        (.or
          (.existsRegion (.lit "shoulder") "csh" (.and (occ "s" "csh") (occ "cw" "csh")))
          (.existsRegion (.lit "roadway") "crw" (.and (occ "s" "crw") (occ "cw" "crw")))))))

/-- t15–t20: a class of subsection 4. -/
def subsection4Class : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
    (.or (.fact "fact.emergency_vehicle_permit" [vS])
      (.or
        (.and (.atom "ru_official_vehicle" [vS] [])
          (.or (.atom "ru_official_vehicle_kind" [vS, .lit "incident_management"] [])
            (.atom "ru_official_vehicle_kind" [vS, .lit "coroner"] [])))
        (.or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-280::tow_car"] [])
          (.and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-030::bus"] [])
            (.atom "ru_transit_bus" [vS] [])))))

/-- t21: s on a paved shoulder governed by a shoulder_use_permitted sign whose conditions hold for s. -/
def onSignedShoulder : Formula :=
  .existsRegion (.lit "shoulder") "ssh"
    (.and (occ "s" "ssh")
      (.and (.atom "st_shoulder_paved" [.var "ssh"] [])
        (.existsDevice (.lit "regulatory_sign") "sd"
          (.and (.atom "dev_governs" [.var "sd", .var "ssh"] [])
            (.and (.atom "dev_regulatory_sign_code" [.var "sd", .lit "shoulder_use_permitted"] [])
              (.derived "prim_conditions_hold" [.var "sd", vS] []))))))

/-- t9 with t14–t21: (c)(1). -/
def condC1 : Formula :=
  .or (.cmp (.distanceWhile "s" onUnmarkedPavement) .le twoHundredFeet)
    (.and subsection4Class onSignedShoulder)

/-- t11: s's footprint on an intersection or a private way's entrance. -/
def throughJunctionOrPrivateWay : Formula :=
  .or (.existsRegion (.lit "intersection") "ji" (occ "s" "ji"))
    (.existsRegion (.lit "driveway_or_alley_entrance") "je"
      (.and (occ "s" "je")
        (.and (.atom "st_driveway_or_alley_entrance_private" [.var "je"] [])
          (.or (.atom "st_driveway_or_alley_entrance_kind" [.var "je", .lit "driveway"] [])
            (.or (.atom "st_driveway_or_alley_entrance_kind" [.var "je", .lit "private_road"] [])
              (.atom "st_driveway_or_alley_entrance_kind" [.var "je", .lit "property"] []))))))

/-- t10/t11: (c)(2). -/
def condC2 : Formula :=
  .not (.since onUnmarkedPavement (.and onUnmarkedPavement throughJunctionOrPrivateWay))

/-- t6 (c). -/
def condC : Formula :=
  .and onUnmarkedPavement (.and noParkedOnPavement (.or condC1 condC2))

/-- t12/t13 (d). -/
def condD : Formula :=
  .and (.existsRegion (.lit "one_way_roadway") "dow" (occ "s" "dow"))
    (.existsRegion (.lit "lane") "dl" (.and (occ "s" "dl") (countAtLeastTwo "dl")))

/-- Obligation: for every vehicle s passes on the right, (a), or the pavement unobstructed and
    (b), (c) or (d). -/
def obligation : Formula :=
  .forallUser "v"
    (.implies passesOnRight
      (.or leftTurnOf (.and unobstructed (.or condB (.or condC condD)))))

def rule : Rule :=
  { id := "NRS_484B_210_1"
    laws := ["NRS-484B-210-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := ["fact.emergency_vehicle_permit"]
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_210_1
