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

  How each span is written:
    w1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` is the class of `s`.
    w3: `ru_occupant_count s = 0` (no person in or on the vehicle).
    w4: `|st_grade s| > p.grade_resolution`.
    w2: `drv_motion_standing s` (speed_tolerance p.halt_speed_tolerance); a vehicle not standing
        complies (`.or (.not standing) secured`).
    w5, w6, w7 (meets_duty, conjoined as the record states "all of the following"):
        engine off (`kin_engine_running` false), parking brake set (`kin_parking_brake` true), and
        wheels turned to the curb: some highway `h` that `s` occupies (`rel_occupies s h`,
        quantifier kind `highway` = st.highway) and some road edge `e` (quantifier kind
        `road_edge` = st.road_edge) lying on it (`st_on_way e h`) such that either
        steer > p.steer_angle_resolution and e's lateral offset > 0 (left), or
        steer < −p.steer_angle_resolution and e's lateral offset < 0 (right); and no road edge `e2`
        on `h` with an offset of the opposite sign lies strictly nearer s's body
        (`st_region_geometry_distance s e2 < st_region_geometry_distance s e`).
        The sign equality is written as the two sign cases, each with the magnitude bound, which
        is the record's "magnitude exceeds the resolution and its sign equals the offset's sign".
        An edge whose offset is zero (s's reference point inside it) has no sign and is no `e`.
        Edges equally near on both sides: turning toward either complies (the record's "no ...
        nearer" is strict).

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
def zeroDegrees : Term := .lit Q.zero .degree

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- w3: unattended — no person in or on the vehicle. -/
def unattended : Formula := .cmp (.measure "ru_occupant_count" [vS]) .eq zeroCount

/-- w4: upon any perceptible grade — the slope's magnitude exceeds the source's resolution. -/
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
def offsetOf (r : String) : Term := .quantity "prim_region_lateral_offset" [vS, .var r] []
def distOf (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- No road edge `e2` on highway `h` whose offset from `s` has sign `op` (versus zero) lies nearer
    s's body than `e`. -/
def noNearerOpposite (h e : String) (op : CmpOp) : Formula :=
  .not (.existsRegion (.lit "road_edge") "e2"
    (.and (.atom "st_on_way" [.var "e2", .var h] [])
      (.and (.cmp (offsetOf "e2") op zeroMetres)
        (.cmp (distOf "e2") .lt (distOf e)))))

/-- w7: the front wheels turned toward the nearest curb or edge of the highway s occupies. -/
def wheelsTurned : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "rel_occupies" [vS, .var "h"] [])
      (.existsRegion (.lit "road_edge") "e"
        (.and (.atom "st_on_way" [.var "e", .var "h"] [])
          (.or
            (.and (.cmp steer .gt pSteerAngleResolution)
              (.and (.cmp (offsetOf "e") .gt zeroMetres)
                (noNearerOpposite "h" "e" .lt)))
            (.and (.cmp steer .lt (.neg pSteerAngleResolution))
              (.and (.cmp (offsetOf "e") .lt zeroMetres)
                (noNearerOpposite "h" "e" .gt)))))))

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
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_533
