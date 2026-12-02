/-
  NRS_484B_600_1a — NRS-484B-600-1a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): It is unlawful for any person to drive or operate a vehicle of any kind or character at:
    s3 (boilerplate): (a)
    s4 (obligation): A rate of speed greater than
    s5 (standard): is reasonable or proper, having due regard for the traffic, surface and width of the highway, the weather and other highway conditions

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.halted']
    s4: atoms ['kin.speed'], derived []

  How each is written:
    s2  class of `ego`: `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`. "drive or operate" (the
        record's observable reading): the applicability is `ego` not at rest,
        `¬ drv_motion_halted(ego; p.speed_resolution)`.
    s4  the rate of speed: `v = kin_speed(ego)`.
    s5  the operationalization (surrogate). The surface deceleration a is selected by a
        `Term.cond`, outermost in every term it enters: p.braking_decel_ice where env_ice_or_snow,
        else p.braking_decel_wet where env_wet_road or env_precipitation, else
        p.following_braking_decel. The stopping distance SD = v·T + v²/(2a) is compared
        multiplied out by 2a (written a + a, a parameter, so no divisor reads an atom):
        2a·SD = (a + a)·v·T + v·v. Five bounds, all conjoined:
          (1) sight: for every st.highway region hs that ego occupies, 2a·SD ≤ (a + a)·st_sight_distance(hs);
          (2) visibility: 2a·SD ≤ (a + a)·env_visibility;
          (3) traffic: for every road user l occupying some st.highway region and followed by ego
              (drv_interaction_following ego l with p.following_heading_tolerance,
              p.speed_resolution), 2a·SD ≤ (a + a)·rel_surface_gap(ego, l) + kin_speed(l)²;
          (4) curve: v·v·st_curvature(ego) ≤ a;
          (5) width: where ego occupies some st.lane region, for some lane r it occupies,
              2·v·e·t (written as a sum of two) ≤ st_lane_width(r) − kin_extent(ego, width).

  Choice the record left open (declared in `narrowings`):
    s5  "the place's sight distance st.sight_distance(ego)": the sight-distance atom is a
        region's record, not a road user's; "the place" is read as every st.highway region ego's
        footprint overlaps (rel_occupies), each bounding SD; where ego occupies no highway
        region, the sight bound imposes nothing.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_600_1a

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pBrakingDecelIce : Term := .param "p.braking_decel_ice"
def pBrakingDecelWet : Term := .param "p.braking_decel_wet"
def pFollowingBrakingDecel : Term := .param "p.following_braking_decel"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pLaneKeepingHeadingError : Term := .param "p.lane_keeping_heading_error"
def pMinTimeToLineCrossing : Term := .param "p.min_time_to_line_crossing"
def pPerceptionReactionTime : Term := .param "p.perception_reaction_time"
def pSpeedResolution : Term := .param "p.speed_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s2: ego is driven — not at rest (drv.motion.halted false). -/
def egoHalted : Formula := .derived "drv_motion_halted" [vEgo] [pSpeedResolution]

/-- Applicability: s2 "drive or operate", read through the vehicle's motion. -/
def applicability : Formula := .not egoHalted

/-- s4: the rate of speed. -/
def speed : Term := .measure "kin_speed" [vEgo]

/-- Surface condition atoms. -/
def iceOrSnow : Formula := .atom "env_ice_or_snow" [] []
def wetOrPrecipitation : Formula :=
  .or (.atom "env_wet_road" [] []) (.atom "env_precipitation" [] [])

/-- The surface deceleration selection, outermost: `f a` with a the deceleration the surface supplies. -/
def bySurface (f : Term → Term) : Term :=
  .cond iceOrSnow (f pBrakingDecelIce)
    (.cond wetOrPrecipitation (f pBrakingDecelWet) (f pFollowingBrakingDecel))

/-- 2a. -/
def twice (a : Term) : Term := .add a a

/-- 2a · SD(v, a) = 2a·v·T + v². -/
def stopping2a (a : Term) : Term :=
  .add (.mul (.mul (twice a) speed) pPerceptionReactionTime) (.mul speed speed)

/-- (1) Sight distance of every highway region ego occupies. -/
def sightBound : Formula :=
  .forallRegion (.lit "highway") "hs"
    (.implies (.atom "rel_occupies" [vEgo, .var "hs"] [])
      (.cmp (bySurface stopping2a) .le
        (bySurface fun a => .mul (twice a) (.measure "st_sight_distance" [.var "hs"]))))

/-- (2) Visibility distance. -/
def visibilityBound : Formula :=
  .cmp (bySurface stopping2a) .le
    (bySurface fun a => .mul (twice a) (.measure "env_visibility" []))

/-- (3) Traffic: every road user using a highway that ego follows. -/
def trafficBound : Formula :=
  .forallUser "l"
    (.implies
      (.and (.existsRegion (.lit "highway") "hl" (.atom "rel_occupies" [.var "l", .var "hl"] []))
            (.derived "drv_interaction_following" [vEgo, .var "l"]
              [pFollowingHeadingTolerance, pSpeedResolution]))
      (.cmp (bySurface stopping2a) .le
        (bySurface fun a =>
          .add (.mul (twice a) (.measure "rel_surface_gap" [vEgo, .var "l"]))
               (.mul (.measure "kin_speed" [.var "l"]) (.measure "kin_speed" [.var "l"])))))

/-- (4) Curve: lateral acceleration v²·κ at most the surface deceleration. -/
def curveBound : Formula :=
  .cmp (.mul (.mul speed speed) (.measure "st_curvature" [vEgo])) .le (bySurface id)

/-- Lateral drift over the time-to-line-crossing: v·e·t. -/
def drift : Term := .mul (.mul speed pLaneKeepingHeadingError) pMinTimeToLineCrossing

/-- (5) Width: where ego occupies a lane, for some lane it occupies, 2·drift ≤ lane width − ego width. -/
def widthBound : Formula :=
  .implies (.existsRegion (.lit "lane") "r" (.atom "rel_occupies" [vEgo, .var "r"] []))
    (.existsRegion (.lit "lane") "r"
      (.and (.atom "rel_occupies" [vEgo, .var "r"] [])
        (.cmp (.add drift drift) .le
          (.sub (.measure "st_lane_width" [.var "r"]) (.measure "kin_extent" [vEgo, .lit "width"])))))

/-- Obligation: s4 (obligation): A rate of speed greater than; s5 (standard): is reasonable or proper, having due regard for the traffic, surface and width of the highway, the weather and other highway conditions -/
def obligation : Formula :=
  .and sightBound (.and visibilityBound (.and trafficBound (.and curveBound widthBound)))

def rule : Rule :=
  { id := "NRS_484B_600_1a"
    laws := ["NRS-484B-600-1a"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "a rate of speed no greater than is reasonable or proper, having due regard for the traffic, surface and width of the highway, the weather and other highway conditions"
          concepts := ["drv.interaction.following", "env.ice_or_snow", "env.precipitation", "env.visibility", "env.wet_road", "kin.extent", "kin.speed", "rel.occupies", "rel.surface_gap", "st.curvature", "st.highway", "st.lane", "st.lane_width", "st.sight_distance"]
          params := ["p.perception_reaction_time", "p.following_braking_decel", "p.braking_decel_wet", "p.braking_decel_ice", "p.lane_keeping_heading_error", "p.min_time_to_line_crossing", "p.following_heading_tolerance", "p.speed_resolution"]
          convention := "Stopping-distance model of highway design (AASHTO Green Book): the subject's stopping distance at its speed v is SD = v·p.perception_reaction_time + v²/(2·a), with the deceleration a the surface supplies selected by the surface condition (p.braking_decel_ice where env.ice_or_snow, else p.braking_decel_wet where env.wet_road or env.precipitation, else p.following_braking_decel); each bound below is written multiplied out, with the selection outermost, so that no divisor reads an atom. Surface and weather: the selection of a, and SD at most env.visibility. Other highway conditions: SD at most the place's sight distance st.sight_distance(ego), and the point-mass curve model v²·st.curvature(ego) at most the same surface acceleration a. Traffic: for every road user l using a highway (rel.occupies l of an st.highway region; DEF-NRS-484A-285 reads \"pedestrians, ridden or herded animals, vehicles and other conveyances either singly or together using any highway for purposes of travel\", so whatever its class, any road user so placed is read, and no class condition is added) that ego follows (drv.interaction.following ego l with p.following_heading_tolerance and p.speed_resolution), SD at most rel.surface_gap(ego, l) plus l's own braking distance kin.speed(l)²/(2·a) (the gap model of a following vehicle that must stop behind a braking leader). Width: time-to-line-crossing lane-keeping model: where ego occupies a lane, for some lane r it occupies, v·p.lane_keeping_heading_error·p.min_time_to_line_crossing is at most half of st.lane_width(r) less ego's width (kin.extent width); where it occupies no lane this bound imposes nothing. Each measured magnitude enters its bound, so the bound moves with the degree of each factor."
          surrogate := true } ]
    residues := []
    narrowings :=
      [ { span := "s5"
          why := "\"the place's sight distance\" (st.sight_distance, a region's record): read as the sight distance recorded for every st.highway region the subject's footprint overlaps, each bounding the stopping distance; where the subject occupies no highway region the sight bound imposes nothing."
          kind := "reading" } ]
    surrogate := true
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_600_1a
