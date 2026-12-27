/-
  LVMC_11_12_080_B — LVMC-11-12-080-B

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): (B) The driver of any motor truck
    s2 (subject): or vehicle drawing another vehicle
    s3 (condition): when traveling upon a roadway
    s4 (standard): whenever conditions permit
    s5 (obligation): shall leave sufficient space
    s6 (standard): so that an overtaking vehicle may enter and occupy such space without danger
    s7 (boilerplate): (C)

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-305::truck'], derived []
    s2: atoms ['ru.vehicle_combination', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['rel.occupies', 'st.roadway'], derived ['drv.motion.at_rest']
    s5: atoms ['rel.surface_gap'], derived ['drv.interaction.follows']

  How each is written:
    s1: `ru_aggregate s "DEF-NRS-484A-305::truck"`.
    s2: `ru_vehicle_combination s` and `ru_aggregate s "DEF-NRS-484A-320::vehicle"`; the class of s
        is s1 or s2.
    s3: some roadway region s occupies (`existsRegion roadway`, `rel_occupies`), and
        `not drv_motion_at_rest s` with p.halt_speed_tolerance.
    s4: for each road user v, `holdsFor .time p.space_opening_time s (drv_interaction_follows s v)`:
        the window behind includes the judged observation, so it also states that s follows v here.
    s5/s6: then the longitudinal component of `rel_surface_gap s v` is at least
        p.overtaking_vehicle_length + kin_speed s * p.overtaking_reentry_headway. With no such v,
        the universal is met.
  Choices: none beyond the record; the "follows here" of the obligation is carried by the window,
  which contains the judged observation.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_12_080_B

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pOvertakingReentryHeadway : Term := .param "p.overtaking_reentry_headway"
def pOvertakingVehicleLength : Term := .param "p.overtaking_vehicle_length"
def pSpaceOpeningTime : Term := .param "p.space_opening_time"

def zeroMetres : Term := .lit Q.zero .metre

/-- The road user ahead, bound by the obligation's quantifier. -/
def vV : Arg := .var "v"

/-- s1: a member of the truck aggregate (DEF-NRS-484A-305::truck). -/
def isTruck : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-305::truck"] []

/-- s2: a vehicle drawing another vehicle, tracked as one combination, of the vehicle aggregate. -/
def isDrawingCombination : Formula :=
  .and (.atom "ru_vehicle_combination" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-305::truck, ru.vehicle_combination -/
def clsS : Formula := .or isTruck isDrawingCombination

/-- s3: s's footprint overlaps a roadway. -/
def onRoadway : Formula :=
  .existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vS, .var "r"] [])

/-- s3: s is not at rest (it travels). -/
def traveling : Formula :=
  .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- Applicability: s3 (condition): when traveling upon a roadway -/
def applicability : Formula := .and onRoadway traveling

/-- s5: s follows v here (v immediately ahead in s's lane). -/
def followsV : Formula := .derived "drv_interaction_follows" [vS, vV] [pFollowingHeadingTolerance]

/-- s4: conditions permit: s has followed the same v at every observation of the opening window
    behind the judged one (the window includes the judged observation). -/
def conditionsPermit : Formula := .holdsFor .time pSpaceOpeningTime "s" followsV

/-- s5/s6: the longitudinal surface gap from s to v is at least an overtaking vehicle's length plus
    s's speed times the re-entry headway. -/
def sufficientSpace : Formula :=
  .cmp (.measure "rel_surface_gap" [vS, vV, .lit "longitudinal"]) .ge
       (.add pOvertakingVehicleLength (.mul (.measure "kin_speed" [vS]) pOvertakingReentryHeadway))

/-- Obligation: s4 (standard): whenever conditions permit; s5 (obligation): shall leave sufficient space; s6 (standard): so that an overtaking vehicle may enter and occupy such space without danger -/
def obligation : Formula :=
  .forallUser "v" (.implies conditionsPermit sufficientSpace)

def rule : Rule :=
  { id := "LVMC_11_12_080_B"
    laws := ["LVMC-11-12-080-B"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "whenever conditions permit"
          concepts := ["drv.interaction.follows"]
          params := ["p.space_opening_time", "p.following_heading_tolerance"]
          convention := "opportunity convention: conditions permit the space to be left where s has followed the same road user at every observation of a time window behind the judged one (Formula.holdsFor .time p.space_opening_time), long enough to drop back and open the space; a road user that has just cut in ahead leaves no such opportunity"
          surrogate := false }
      , { standard := "sufficient space so that an overtaking vehicle may enter and occupy such space without danger"
          concepts := ["kin.speed", "rel.surface_gap"]
          params := ["p.overtaking_vehicle_length", "p.overtaking_reentry_headway"]
          convention := "re-entry space convention: the longitudinal gap ahead of s (rel.surface_gap) is at least the length of an overtaking passenger vehicle plus s's speed (kin.speed) times a re-entry headway covering a safe gap in front of s and behind the vehicle ahead; s's speed enters the bound by degree"
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_12_080_B
