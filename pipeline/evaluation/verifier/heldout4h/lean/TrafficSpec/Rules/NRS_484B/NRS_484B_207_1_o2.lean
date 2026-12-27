/-
  NRS_484B_207_1_o2 — NRS-484B-207-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): The driver of a vehicle
    s3 (trigger): overtaking another vehicle proceeding in the same direction
    s4 (sibling): shall pass to the left thereof
    s5 (sibling): at a safe distance
    s6 (obligation): and shall not again drive to the right side of the highway
    s7 (standard): until safely clear of the overtaken vehicle.

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.bearing'], derived ['drv.interaction.passes_alongside']
    s6: atoms ['rel.occupies', 'st.lane'], derived ['drv.position.enters_region']

  How each is written:
    s2: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the record's observable
        reading of "driver" is the plan's and is not restated).
    s3: some road user `v` other than `s`, of the same aggregate, such that at some observation of
        the window of p.pass_manoeuvre_time behind (`onceWithin .time`, the judged observation
        included) `s` passes alongside `v` (drv.interaction.passes_alongside s v, with
        p.following_heading_tolerance as the heading tolerance and p.halt_speed_tolerance as the
        speed resolution) with `v` on `s`'s right at that same observation (the Boolean reading
        `rel_bearing s v "right"`, the lateral component of v's bearing from s negative).
    s6: at the judged observation `s` enters a lane `r` (drv.position.enters_region s r, `r`
        bound by `existsRegion (.lit "lane")`) whose footprint `v` overlaps (rel_occupies v r).
    s7: the obligation restates the whole selection of `v` and of the lane for every such `v`
        (`forallUser`), and requires that `v` lies wholly behind `s` along `s`'s heading
        (drv.interaction.wholly_behind v s) and that the distance between the bodies
        (rel_surface_gap s v, read without a component: the distance) is at least v's speed
        (kin_speed v) times p.overtaking_reentry_headway.

  No choice beyond the record was needed: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_207_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The overtaken road user and the lane it occupies (quantifier variables). -/
def vV : Arg := .var "v"
def vR : Arg := .var "r"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pOvertakingReentryHeadway : Term := .param "p.overtaking_reentry_headway"
def pPassManoeuvreTime : Term := .param "p.pass_manoeuvre_time"

def vehicleAggregate : String := "DEF-NRS-484A-320::vehicle"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit vehicleAggregate] []

/-- s3: `s` passes alongside `v` with `v` on its right, at the same observation. -/
def passesOnLeft : Formula :=
  .and (.derived "drv_interaction_passes_alongside" [vS, vV]
          [pFollowingHeadingTolerance, pHaltSpeedTolerance])
       (.atom "rel_bearing" [vS, vV, .lit "right"] [])

/-- s3: that pass at the observation or within p.pass_manoeuvre_time behind it. -/
def overtook : Formula :=
  .onceWithin .time pPassManoeuvreTime "s" passesOnLeft

/-- s6: `s` enters, here, a lane that `v` occupies. -/
def entersOvertakenLane : Formula :=
  .existsRegion (.lit "lane") "r"
    (.and (.derived "drv_position_enters_region" [vS, vR] [])
          (.atom "rel_occupies" [vV, vR] []))

/-- The selection of the overtaken vehicle `v` (s3, s6). -/
def selection : Formula :=
  .and (.not (.same vS vV))
    (.and (.atom "ru_aggregate" [vV, .lit vehicleAggregate] [])
      (.and overtook entersOvertakenLane))

/-- s7: safely clear of `v`: wholly behind `s`, with a body gap of at least v's speed times the
    re-entry headway. -/
def safelyClear : Formula :=
  .and (.derived "drv_interaction_wholly_behind" [vV, vS] [])
       (.cmp (.measure "rel_surface_gap" [vS, vV]) .ge
             (.mul (.measure "kin_speed" [vV]) pOvertakingReentryHeadway))

/-- Applicability: s3 (trigger): overtaking another vehicle proceeding in the same direction;
    s6: the return into the overtaken vehicle's lane. -/
def applicability : Formula := .existsUser "v" selection

/-- Obligation: s6 (obligation): and shall not again drive to the right side of the highway; s7 (standard): until safely clear of the overtaken vehicle. -/
def obligation : Formula := .forallUser "v" (.implies selection safelyClear)

def rule : Rule :=
  { id := "NRS_484B_207_1_o2"
    laws := ["NRS-484B-207-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "until safely clear of the overtaken vehicle"
          concepts := ["drv.interaction.wholly_behind", "kin.speed", "rel.surface_gap"]
          params := ["p.overtaking_reentry_headway"]
          convention := "overtaking re-entry headway: the subject is safely clear where the overtaken vehicle lies wholly behind it along its heading (drv.interaction.wholly_behind of the overtaken vehicle and the subject) with a gap between the bodies (rel.surface_gap) of at least the overtaken vehicle's speed (kin.speed) times p.overtaking_reentry_headway, the time headway left behind a re-entering vehicle; the bound moves with the overtaken vehicle's speed"
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_207_1_o2
