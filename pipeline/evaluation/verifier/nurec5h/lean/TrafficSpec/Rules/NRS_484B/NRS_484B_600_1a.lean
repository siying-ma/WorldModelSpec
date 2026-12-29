/-
  NRS_484B_600_1a — NRS-484B-600-1a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): 1. It is unlawful for any person to drive or operate a vehicle of any kind or character
    s2 (boilerplate): at:
    s3 (obligation): (a) A rate of speed greater than
    s4 (standard): is reasonable or proper, having due regard for
    s5 (condition): the traffic,
    s6 (standard): surface and width of the highway, the weather and other highway conditions.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['kin.speed'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.occupies', 'st.highway', 'rel.surface_gap'], derived ['drv.interaction.following']

  How each is written.
    s1: the class of x is `ru_aggregate x "DEF-NRS-484A-320::vehicle"`; 'drive or operate' is the
        record's observable reading (the vehicle's own motion), so the rule is judged on x's
        kinematics. The applicability is `tt`: the record judges the rule at every observation of
        a vehicle; the traffic of s5 is no trigger but the domain of the traffic bound (4) below,
        which a scene with no such road user meets.
    s3: v = `kin_speed x`; every bound below is a bound on v, so 'greater than' the reasonable
        speed is any bound failing.
    s4 + s5 (traffic, time-headway model): for every road user y, not x, of the traffic aggregate
        (`ru_aggregate y "DEF-NRS-484A-285::traffic"`), whose footprint overlaps some highway
        (`existsRegion highway h, rel_occupies y h`) and that x follows
        (`drv_interaction_following x y` with p.same_direction_tolerance), the surface gap
        (`rel_surface_gap x y`, the distance, no component) is at least v times the headway the
        surface selects (Term.cond: ice/snow → ice, else wet road or precipitation → wet, else dry).
    s6 (stopping): the stopping distance (`drv_motion_stopping_distance x` with
        p.basic_speed_reaction_time and a deceleration the surface selects) is a Term.cond over
        three calls, each with constant parameters. It is at most `env_visibility` and, for every
        lane l x's footprint overlaps (`rel_occupies x l`), at most `st_sight_distance l` (the
        record's own reading of 'the sight distance at x').
    s6 (curve): v · v · `st_curvature x` ≤ p.basic_speed_lateral_accel.
    s6 (width): not read (the record's narrowing); no bound reads a lane's or x's width, so a
        vehicle at rest meets every bound.

  No choice beyond the record's was made: no narrowing of this session's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_600_1a

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- Quantifier variables. -/
def vY : Arg := .var "y"
def vH : Arg := .var "h"
def vL : Arg := .var "l"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pBasicSpeedDecelDry : Term := .param "p.basic_speed_decel_dry"
def pBasicSpeedDecelIce : Term := .param "p.basic_speed_decel_ice"
def pBasicSpeedDecelWet : Term := .param "p.basic_speed_decel_wet"
def pBasicSpeedLateralAccel : Term := .param "p.basic_speed_lateral_accel"
def pBasicSpeedReactionTime : Term := .param "p.basic_speed_reaction_time"
def pFollowingHeadwayDry : Term := .param "p.following_headway_dry"
def pFollowingHeadwayIce : Term := .param "p.following_headway_ice"
def pFollowingHeadwayWet : Term := .param "p.following_headway_wet"
def pSameDirectionTolerance : Term := .param "p.same_direction_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Surface conditions (s6 'surface', 'the weather'). -/
def iceOrSnow : Formula := .atom "env_ice_or_snow" [] []
def wetOrPrecipitation : Formula :=
  .or (.atom "env_wet_road" [] []) (.atom "env_precipitation" [] [])

/-- The measurement tolerance of a recorded speed. -/
def pSpeedMeasurementTolerance : Term := .param "p.speed_measurement_tolerance"

def zeroSpeed : Term := .lit Q.zero .metrePerSecond
def two : Term := .lit (Units.ratio 2 1) .ratio

/-- s3: x's rate of speed, less p.speed_measurement_tolerance and never below zero: every bound
    below is checked on the lowest speed the recorded speed allows. -/
def speedX : Term :=
  .cond (.cmp (.measure "kin_speed" [vX]) .gt pSpeedMeasurementTolerance)
    (.sub (.measure "kin_speed" [vX]) pSpeedMeasurementTolerance) zeroSpeed

/-- s6 stopping model: the stopping distance at speedX under a deceleration: speedX times the
    reaction time plus speedX squared divided by twice the deceleration. -/
def stoppingAt (decel : Term) : Term :=
  .add (.mul speedX pBasicSpeedReactionTime) (.div (.mul speedX speedX) (.mul two decel))

/-- s6: the stopping distance under the deceleration the surface selects. -/
def stopping : Term :=
  .cond iceOrSnow (stoppingAt pBasicSpeedDecelIce)
    (.cond wetOrPrecipitation (stoppingAt pBasicSpeedDecelWet) (stoppingAt pBasicSpeedDecelDry))

/-- s4: the time headway the surface selects. -/
def headway : Term :=
  .cond iceOrSnow pFollowingHeadwayIce
    (.cond wetOrPrecipitation pFollowingHeadwayWet pFollowingHeadwayDry)

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: judged at every observation of a vehicle (the record's applicability); the
    traffic of s5 is the domain of the traffic bound in the obligation. -/
def applicability : Formula := .tt

/-- s6 (1, visibility): stopping distance at most the visibility distance. -/
def stoppingVisibility : Formula :=
  .cmp stopping .le (.measure "env_visibility" [])

/-- s6 (2, curve): speed squared times the curvature at x at most the lateral bound. -/
def curveBound : Formula :=
  .cmp (.mul (.mul speedX speedX) (.measure "st_curvature" [vX])) .le pBasicSpeedLateralAccel

/-- s6 (1, sight): at every lane x's footprint overlaps, the stopping distance is at most the
    lane's sight distance. -/
def laneBounds : Formula :=
  .forallRegion (.lit "lane") "l"
    (.implies (.atom "rel_occupies" [vX, vL] [])
      (.cmp stopping .le (.measure "st_sight_distance" [vL])))

/-- s4 + s5 (3, traffic): every road user of the traffic aggregate on a highway that x follows
    is at a surface gap of at least the speed times the selected headway. -/
def trafficBound : Formula :=
  .forallUser "y"
    (.implies
      (.and (.not (.same vX vY))
        (.and (.atom "ru_aggregate" [vY, .lit "DEF-NRS-484A-285::traffic"] [])
          (.and (.existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vY, vH] []))
            (.derived "drv_interaction_following" [vX, vY] [pSameDirectionTolerance]))))
      (.cmp (.measure "rel_surface_gap" [vX, vY]) .ge (.mul speedX headway)))

/-- Obligation: s3 (obligation): (a) A rate of speed greater than; s4 (standard): is reasonable or proper, having due regard for; s6 (standard): surface and width of the highway, the weather and other highway conditions. -/
def obligation : Formula :=
  .and stoppingVisibility (.and curveBound (.and laneBounds trafficBound))

def rule : Rule :=
  { id := "NRS_484B_600_1a"
    laws := ["NRS-484B-600-1a"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "reasonable or proper, having due regard for (the traffic)"
          concepts := ["drv.interaction.following", "env.ice_or_snow", "env.precipitation", "env.wet_road", "kin.speed", "rel.surface_gap"]
          params := ["p.following_headway_dry", "p.following_headway_wet", "p.following_headway_ice", "p.same_direction_tolerance"]
          convention := "Time-headway model (two-second rule and its wet and icy multiples): a speed is reasonable or proper for the traffic where, for every road user y of the traffic aggregate on a highway that x follows (drv.interaction.following with p.same_direction_tolerance), rel.surface_gap(x, y) is at least x's speed (kin.speed) times the headway the surface selects: p.following_headway_ice where env.ice_or_snow holds, else p.following_headway_wet where env.wet_road or env.precipitation holds, else p.following_headway_dry (a Term.cond, decided wherever every selection decides it alike). The gap and the speed enter the bound, so it moves with the degree of the traffic's closeness. The standard is the whole duty: surrogate; the bounds of s6 are joined to this one by 'and'."
          surrogate := true }
      , { standard := "surface and width of the highway, the weather and other highway conditions"
          concepts := ["drv.motion.stopping_distance", "env.ice_or_snow", "env.precipitation", "env.visibility", "env.wet_road", "kin.speed", "rel.occupies", "st.curvature", "st.lane", "st.sight_distance"]
          params := ["p.basic_speed_reaction_time", "p.basic_speed_decel_dry", "p.basic_speed_decel_wet", "p.basic_speed_decel_ice", "p.basic_speed_lateral_accel"]
          convention := "Stopping-sight-distance model (AASHTO Green Book): the stopping distance at x's speed (drv.motion.stopping_distance with p.basic_speed_reaction_time and a deceleration the surface selects: p.basic_speed_decel_ice where env.ice_or_snow holds, else p.basic_speed_decel_wet where env.wet_road or env.precipitation holds, else p.basic_speed_decel_dry) is at most the visibility distance (env.visibility) and at most the sight distance (st.sight_distance) of every lane x's footprint overlaps (rel.occupies, st.lane). Curve side-friction model: speed squared times st.curvature at x is at most p.basic_speed_lateral_accel. Each bound is a bound on the speed: at rest every one holds, and each moves with the degree of its factor; each surface selection is a Term.cond, decided wherever every selection decides it alike. Surrogate, joined by 'and' to the bound of s4."
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- the record's own narrowings (the sight distance read per lane among them) are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_600_1a
