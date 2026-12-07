/-
  NRS_484B_533 — NRS-484B-533

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    w1 (subject): A vehicle
    w2 (obligation): shall not be permitted to stand
    w3 (condition): unattended
    w4 (condition): upon any perceptible grade
    w5 (exception): without stopping the engine
    w6 (exception): and effectively setting the brake thereon
    w7 (exception): and turning the front wheels to the curb or side of the highway

  Elements (span → atoms, derived):
    w1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    w2: atoms [], derived ['drv.motion.standing']
    w3: atoms ['ru.occupant_count'], derived []
    w4: atoms ['st.grade'], derived []
    w5: atoms ['kin.engine_running'], derived []
    w6: atoms ['kin.parking_brake'], derived []
    w7: atoms ['kin.steer_angle', 'prim.region_lateral_offset', 'st.road_edge', 'st.region_geometry', 'st.highway', 'st.on_way', 'rel.occupies'], derived []

  How each is written:
    w1: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    w3: applicability conjunct `ru_occupant_count s = 0` (a zero count).
    w4: applicability conjunct `|st_grade s| > p.grade_resolution`.
    w2: the duty is `¬ drv_motion_standing s` (speed_tolerance p.halt_speed_tolerance).
    w5–w7 (meets_duty, beside the duty): `¬ kin_engine_running s ∧ kin_parking_brake s ∧ wheelsTurned`.
    w7: wheelsTurned is one of two sides, as the record states with signs left positive:
        left  — steer > p.steer_angle_resolution and some road edge e lying on a highway h that s
                occupies has lateral offset > 0 from s, and every road edge e2 lying on h with
                lateral offset < 0 lies no nearer s's body (st_region_geometry_distance) than e;
        right — steer < −p.steer_angle_resolution, mirrored.
        "no opposite-side edge nearer" is written as "every opposite-side edge at a distance ≥ e's".

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_533

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pGradeResolution : Term := .param "p.grade_resolution"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pSteerAngleResolution : Term := .param "p.steer_angle_resolution"

def zeroMetres : Term := .lit Q.zero .metre
def zeroCount : Term := .lit Q.zero .count

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- w3: no person in or on the vehicle. -/
def unattended : Formula := .cmp (.measure "ru_occupant_count" [vS]) .eq zeroCount

/-- w4: a grade whose magnitude stands clear of the source's resolution. -/
def onGrade : Formula := .cmp (.abs (.measure "st_grade" [vS])) .gt pGradeResolution

/-- Applicability: w3 (condition): unattended; w4 (condition): upon any perceptible grade -/
def applicability : Formula := .and unattended onGrade

/-- w2: the vehicle stands. -/
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

/-- w5: the engine stopped. -/
def engineStopped : Formula := .not (.atom "kin_engine_running" [vS] [])

/-- w6: the parking brake set. -/
def brakeSet : Formula := .atom "kin_parking_brake" [vS] []

def steer : Term := .measure "kin_steer_angle" [vS]
def offset (r : String) : Term := .quantity "prim_region_lateral_offset" [vS, .var r] []
def dist (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- A road edge `e` on a highway `h` that `s` occupies, on the side `sideOp` (offset `sideOp` 0),
    with no road edge on `h` on the opposite side (offset `oppOp` 0) nearer `s`'s body. -/
def nearestEdgeOnSide (sideOp oppOp : CmpOp) : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "rel_occupies" [vS, .var "h"] [])
      (.existsRegion (.lit "road_edge") "e"
        (.and (.atom "st_on_way" [.var "e", .var "h"] [])
          (.and (.cmp (offset "e") sideOp zeroMetres)
            (.forallRegion (.lit "road_edge") "e2"
              (.implies
                (.and (.atom "st_on_way" [.var "e2", .var "h"] [])
                  (.cmp (offset "e2") oppOp zeroMetres))
                (.cmp (dist "e2") .ge (dist "e"))))))))

/-- w7: front wheels turned toward the nearest curb or side of the highway (left positive). -/
def wheelsTurned : Formula :=
  .or
    (.and (.cmp steer .gt pSteerAngleResolution) (nearestEdgeOnSide .gt .lt))
    (.and (.cmp steer .lt (.neg pSteerAngleResolution)) (nearestEdgeOnSide .lt .gt))

/-- Obligation: w2 (obligation): shall not be permitted to stand; w5 (exception, meets_duty: beside the duty): without stopping the engine; w6 (exception, meets_duty: beside the duty): and effectively setting the brake thereon; w7 (exception, meets_duty: beside the duty): and turning the front wheels to the curb or side of the highway -/
def obligation : Formula :=
  .or (.not standing) (.and engineStopped (.and brakeSet wheelsTurned))

def rule : Rule :=
  { id := "NRS_484B_533"
    laws := ["NRS-484B-533"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_533
