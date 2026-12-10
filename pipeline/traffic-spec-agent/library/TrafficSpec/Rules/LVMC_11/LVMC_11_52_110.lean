/-
  LVMC_11_52_110 — LVMC-11-52-110

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (subject): No person driving or in charge of a motor vehicle
    g2 (obligation): shall permit it to stand
    g3 (condition): unattended
    g4 (condition): within the City
    g5 (condition): without first stopping the engine
    g6 (condition): and effectively setting the brake thereon
    g7 (boilerplate): and
    g8 (condition): when standing upon any grade
    g9 (condition): turning the front wheels to the curb or side of the highway

  Elements (span → atoms, derived):
    g1: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    g2: atoms [], derived ['drv.motion.standing']
    g3: atoms ['ru.occupant_count'], derived []
    g5: atoms ['kin.engine_running'], derived []
    g6: atoms ['kin.parking_brake'], derived []
    g8: atoms ['st.grade'], derived []
    g9: atoms ['kin.steer_angle', 'prim.region_lateral_offset', 'rel.occupies', 'st.highway', 'st.on_way', 'st.region_geometry', 'st.road_edge'], derived []

  How each span is written:
    g1: the class of `s`, `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
    g2: in the applicability, `drv_motion_standing s` with p.halt_speed_tolerance.
    g3: in the applicability, `ru_occupant_count s = 0`.
    g4: in the applicability, the declared assumption `asm.within_city_limits`.
    g5: in the obligation, `¬ kin_engine_running s`.
    g6: in the obligation, `kin_parking_brake s`.
    g8: in the obligation, the antecedent `|st_grade s| > p.grade_resolution` of the steering duty.
    g9: in the obligation, the consequent: some road edge `e` lying on (`st_on_way`) a highway `h`
        that `s` occupies (`rel_occupies`), nearer to `s` (`st_region_geometry_distance`, the
        st.region_geometry accessor) than or as near as every road edge lying on a highway `s`
        occupies, and the steering angle turned toward `e`'s side: `prim_region_lateral_offset s e`
        positive (left) with the steer angle above p.steer_angle_resolution, or negative (right)
        with it below −p.steer_angle_resolution.
  Choices: the steering angle is read with the same sign convention as the lateral offset (left
  positive), so "turned toward the edge" is the signs agreeing; "nearer" is the ground distance
  from s's outline that st.region_geometry gives.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_110

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pGradeResolution : Term := .param "p.grade_resolution"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pSteerAngleResolution : Term := .param "p.steer_angle_resolution"

def zeroMetres : Term := .lit Q.zero .metre
def zeroCount : Term := .lit Q.zero .count

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- g2: standing. -/
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

/-- g3: unattended, no person in the vehicle. -/
def unattended : Formula := .cmp (.measure "ru_occupant_count" [vS]) .eq zeroCount

/-- Applicability: g2 standing, g3 unattended, g4 within the City. -/
def applicability : Formula :=
  .and standing (.and unattended (.asm "asm.within_city_limits"))

/-- g5: the engine stopped. -/
def engineStopped : Formula := .not (.atom "kin_engine_running" [vS] [])

/-- g6: the parking brake set. -/
def brakeSet : Formula := .atom "kin_parking_brake" [vS] []

/-- g8: standing upon a grade. -/
def onGrade : Formula := .cmp (.abs (.measure "st_grade" [vS])) .gt pGradeResolution

/-- A road edge `e` lies on a highway `s`'s footprint overlaps. -/
def edgeOnOccupiedHighway (hv e : String) : Formula :=
  .existsRegion (.lit "highway") hv
    (.and (.atom "rel_occupies" [vS, .var hv] []) (.atom "st_on_way" [.var e, .var hv] []))

/-- Distance from `s`'s outline to road edge `e`. -/
def edgeDistance (e : String) : Term := .measure "st_region_geometry_distance" [vS, .var e]

/-- `e` is the nearer road edge: no road edge on an occupied highway is closer. -/
def nearest (e : String) : Formula :=
  .forallRegion (.lit "road_edge") "e2"
    (.implies (edgeOnOccupiedHighway "h2" "e2")
      (.cmp (edgeDistance e) .le (edgeDistance "e2")))

def steer : Term := .measure "kin_steer_angle" [vS]
def offset (e : String) : Term := .quantity "prim_region_lateral_offset" [vS, .var e] []

/-- g9: front wheels turned to the side of the nearer road edge of the highway. -/
def wheelsToCurb : Formula :=
  .existsRegion (.lit "road_edge") "e"
    (.and (edgeOnOccupiedHighway "h" "e")
      (.and (nearest "e")
        (.or (.and (.cmp (offset "e") .gt zeroMetres) (.cmp steer .gt pSteerAngleResolution))
             (.and (.cmp (offset "e") .lt zeroMetres) (.cmp steer .lt (.neg pSteerAngleResolution))))))

/-- Obligation: g5, g6, and g8 → g9. -/
def obligation : Formula :=
  .and engineStopped (.and brakeSet (.implies onGrade wheelsToCurb))

def rule : Rule :=
  { id := "LVMC_11_52_110"
    laws := ["LVMC-11-52-110"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_110
