/-
  LVMC_11_52_070 — LVMC-11-52-070

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (condition): The City Traffic Engineer shall determine upon what streets angle parking shall be permitted
    s2 (condition): and shall provide signage or other markings to indicate where such parking is permitted
    s3 (trigger): Where angle parking is permitted
    s4 (subject): no person
    s5 (obligation): shall stand or park
    s6 (subject): a vehicle
    s7 (exception): unless the front of the vehicle is pointed toward the direction of lawful traffic movement

  Elements (span → atoms, derived):
    s1: atoms ['dev.regulatory_sign', 'st.parking_space'], derived []
    s2: atoms ['dev.regulatory_sign', 'dev.governs_parking_space', 'st.parking_space'], derived []
    s3: atoms ['rel.occupies', 'st.parking_space', 'dev.regulatory_sign', 'dev.governs_parking_space'], derived []
    s4: atoms ['ru.subject'], derived []
    s5: atoms [], derived ['drv.motion.standing']
    s6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s7: atoms ['kin.heading', 'st.lane_direction', 'st.lane', 'st.region_geometry'], derived []

  How each is written:
    s6: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the admitted aggregate whole.
    s4: `ru_subject s` in the applicability: the person is read through the vehicle it judges.
    s1/s2/s3: some parking space `p` (quantifier over kind `parking_space`) that `s` occupies
      (`rel_occupies s p`) and where angle parking is permitted: its `angle_marking` is true
      ("other markings"), or some regulatory sign `d` (quantifier over kind `regulatory_sign`) of code
      `angle_parking` governs it (`dev_governs_parking_space d p`, "signage"). The engineer's
      determination and the officialness of the sign or marking are presumed from them, as the
      record's observable readings state.
    s5: "stand or park" is `drv_motion_standing s` with `p.halt_speed_tolerance`.
    s7 (meets_duty, beside the duty): at least one lane `l` (quantifier over kind `lane`) lies within
      `p.angle_parking_lane_reach` of the body of `s` (`st_region_geometry_distance s l`), and for
      every such lane the dot product of the normalised heading (`kin_heading s x/y`) and the
      normalised lane direction (`st_lane_direction l x/y`) is positive.
    Obligation: `¬ standing ∨ exception`.

  No choice left open by the record: no narrowing of this file's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_070

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables: the parking space, the sign, the lane. -/
def vP : Arg := .var "p"
def vD : Arg := .var "d"
def vL : Arg := .var "l"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pAngleParkingLaneReach : Term := .param "p.angle_parking_lane_reach"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre
def zeroRatio : Term := .lit Q.zero .ratio

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s2 "signage": an angle_parking regulatory sign governing the space `p`. -/
def angleSignGoverns : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_regulatory_sign_code" [vD, .lit "angle_parking"] [])
          (.atom "dev_governs_parking_space" [vD, vP] []))

/-- s3: angle parking is permitted at `p` — its angle marking, or an angle_parking sign governs it. -/
def angleParkingPermitted : Formula :=
  .or (.atom "st_parking_space_angle_marking" [vP] []) angleSignGoverns

/-- Applicability: s1 (condition): The City Traffic Engineer shall determine upon what streets angle parking shall be permitted; s2 (condition): and shall provide signage or other markings to indicate where such parking is permitted; s3 (trigger): Where angle parking is permitted -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "parking_space") "p"
      (.and (.atom "rel_occupies" [vS, vP] []) angleParkingPermitted))

/-- s5: stand or park. -/
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

/-- s7: lane `l` lies within reach of the body of `s`. -/
def laneNear : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, vL]) .le pAngleParkingLaneReach

/-- s7: the heading of `s` has a positive component along the direction of lane `l`. -/
def frontToward : Formula :=
  .cmp (.add (.mul (.measure "kin_heading" [vS, .lit "x"]) (.measure "st_lane_direction" [vL, .lit "x"]))
             (.mul (.measure "kin_heading" [vS, .lit "y"]) (.measure "st_lane_direction" [vL, .lit "y"])))
    .gt zeroRatio

/-- s7: the front points toward the direction of lawful traffic movement. -/
def exceptionS7 : Formula :=
  .and (.existsRegion (.lit "lane") "l" laneNear)
       (.forallRegion (.lit "lane") "l" (.implies laneNear frontToward))

/-- Obligation: s5 (obligation): shall stand or park; s7 (exception, meets_duty: beside the duty): unless the front of the vehicle is pointed toward the direction of lawful traffic movement -/
def obligation : Formula := .or (.not standing) exceptionS7

def rule : Rule :=
  { id := "LVMC_11_52_070"
    laws := ["LVMC-11-52-070"]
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
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_070
