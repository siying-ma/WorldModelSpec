/-
  NRS_484B_127_1 — NRS-484B-127-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): The driver of a vehicle
    s2 (obligation): shall not follow another vehicle
    s3 (standard): more closely than is reasonable and prudent, having due regard for the speed of such vehicles and the traffic upon and the condition of the highway.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'st.lane', 'rel.occupies'], derived ['drv.interaction.following']

  How each is written:
    s1: the binder `ego`'s class is ru_aggregate ego "DEF-NRS-484A-320::vehicle".
    s2: `follows L ln` — L of the same aggregate, not the subject (`same`), both occupying the lane
        ln (rel_occupies), and drv_interaction_following ego L ln with p.same_direction_tolerance and
        p.speed_resolution. The applicability is ∃ L ∃ ln:lane (follows L ln); the obligation binds
        the same whole selection again, ∀ L ∀ ln:lane (follows L ln → gap kept).
    s3: the operationalization: the longitudinal rel_surface_gap from ego to L is at least
        h × v_ego + t_pr × max(0, v_ego − v_L) + g0 (max written with `cond`). The headway choice
        "ice, else wet, else low visibility, else dry, and the larger where several hold" is
        written as one bound per condition that holds (ice → h_ice; wet → h_wet; visibility below
        p.reduced_visibility_distance → h_low_visibility; none of them → h_dry), all required:
        since the bound grows with h (a speed is never negative), requiring each is requiring the
        largest, whatever the reading's values. No choice beyond the record's.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_127_1

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadwayDry : Term := .param "p.following_headway_dry"
def pFollowingHeadwayIce : Term := .param "p.following_headway_ice"
def pFollowingHeadwayLowVisibility : Term := .param "p.following_headway_low_visibility"
def pFollowingHeadwayWet : Term := .param "p.following_headway_wet"
def pFollowingStandstillGap : Term := .param "p.following_standstill_gap"
def pPerceptionReactionTime : Term := .param "p.perception_reaction_time"
def pReducedVisibilityDistance : Term := .param "p.reduced_visibility_distance"
def pSameDirectionTolerance : Term := .param "p.same_direction_tolerance"
def pSpeedResolution : Term := .param "p.speed_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- The admitted aggregate DEF-NRS-484A-320::vehicle (s1, and “another vehicle” of s2). -/
def vehicle (x : String) : Formula :=
  .atom "ru_aggregate" [.var x, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := vehicle "ego"

/-- s2: the subject follows `L` in lane `ln` — `L` another vehicle (ru.aggregate, distinct from the
    subject), both occupying the lane (rel.occupies), and drv.interaction.following. The whole
    selection, written once and used by both the applicability and the obligation (rule 3c). -/
def follows (l ln : String) : Formula :=
  .and (vehicle l)
    (.and (.not (.same vEgo (.var l)))
      (.and (.atom "rel_occupies" [vEgo, .var ln] [])
        (.and (.atom "rel_occupies" [.var l, .var ln] [])
          (.derived "drv_interaction_following" [vEgo, .var l, .var ln]
            [pSameDirectionTolerance, pSpeedResolution]))))

/-- Applicability: some vehicle `L` and some lane `ln` (st.lane) such that the subject follows `L` in `ln`. -/
def applicability : Formula :=
  .existsUser "L" (.existsRegion (.lit "lane") "ln" (follows "L" "ln"))

/-- s3: the speeds (kin.speed) of the follower and of the vehicle followed. -/
def speedEgo : Term := .measure "kin_speed" [vEgo]
def speedOf (l : String) : Term := .measure "kin_speed" [.var l]

/-- s3: max(0, v_follower − v_leader), the speed by which the follower closes on the leader. -/
def closing (l : String) : Term :=
  .cond (.cmp (.sub speedEgo (speedOf l)) .gt (.lit Q.zero .metrePerSecond))
    (.sub speedEgo (speedOf l)) (.lit Q.zero .metrePerSecond)

/-- s3: the bound for headway `h`: h × v_follower + t_pr × max(0, v_follower − v_leader) + g0. -/
def bound (h : Term) (l : String) : Term :=
  .add (.add (.mul h speedEgo) (.mul pPerceptionReactionTime (closing l))) pFollowingStandstillGap

/-- s3: the longitudinal surface gap from the subject to `L` (rel.surface_gap, longitudinal). -/
def gap (l : String) : Term := .measure "rel_surface_gap" [vEgo, .var l, .lit "longitudinal"]

/-- s3: the condition of the highway (env.ice_or_snow, env.wet_road, env.visibility). -/
def icy : Formula := .atom "env_ice_or_snow" [] []
def wet : Formula := .atom "env_wet_road" [] []
def lowVisibility : Formula := .cmp (.measure "env_visibility" []) .lt pReducedVisibilityDistance
def clear : Formula := .and (.not icy) (.and (.not wet) (.not lowVisibility))

/-- s3: the gap is at least the bound of every headway whose condition holds, the dry one where
    none does. The bound grows with h (speed is never negative), so this is the bound of the
    larger headway where several conditions hold, as the convention states. -/
def gapKept (l : String) : Formula :=
  .and (.implies icy (.cmp (gap l) .ge (bound pFollowingHeadwayIce l)))
    (.and (.implies wet (.cmp (gap l) .ge (bound pFollowingHeadwayWet l)))
      (.and (.implies lowVisibility (.cmp (gap l) .ge (bound pFollowingHeadwayLowVisibility l)))
        (.implies clear (.cmp (gap l) .ge (bound pFollowingHeadwayDry l)))))

/-- Obligation: s2 (obligation): shall not follow another vehicle; s3 (standard): more closely than is reasonable and prudent, having due regard for the speed of such vehicles and the traffic upon and the condition of the highway. -/
def obligation : Formula :=
  .forallUser "L" (.forallRegion (.lit "lane") "ln" (.implies (follows "L" "ln") (gapKept "L")))

def rule : Rule :=
  { id := "NRS_484B_127_1"
    laws := ["NRS-484B-127-1"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "more closely than is reasonable and prudent, having due regard for the speed of such vehicles and the traffic upon and the condition of the highway"
          concepts := ["env.ice_or_snow", "env.visibility", "env.wet_road", "kin.speed", "rel.surface_gap"]
          params := ["p.following_headway_dry", "p.following_headway_wet", "p.following_headway_ice", "p.following_headway_low_visibility", "p.reduced_visibility_distance", "p.perception_reaction_time", "p.following_standstill_gap"]
          convention := "Time-headway convention (the two-second rule of driver handbooks, lengthened on wet, icy or low-visibility roads) plus a closing-speed term (perception-reaction time times the speed by which the follower closes on the leader) and a standstill gap: the longitudinal surface gap to the vehicle followed (rel.surface_gap, longitudinal) must be at least h × v_follower + t_pr × max(0, v_follower − v_leader) + g0, where h is p.following_headway_ice where env.ice_or_snow holds, else p.following_headway_wet where env.wet_road holds, else p.following_headway_low_visibility where env.visibility is below p.reduced_visibility_distance, else p.following_headway_dry, and the larger where several hold. The speeds of both vehicles enter the bound by their degree; the condition of the highway selects among headways."
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_127_1
