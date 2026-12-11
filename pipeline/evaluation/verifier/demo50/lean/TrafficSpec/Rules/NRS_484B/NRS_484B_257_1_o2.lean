/-
  NRS_484B_257_1_o2 — NRS-484B-257-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (exception): Except when traffic is being controlled by a police officer or a traffic-control signal:
    s2 (boilerplate): 1.
    s3 (trigger): When proper signs have been erected,
    s4 (subject): the driver of a vehicle
    s5 (sibling): shall stop or yield at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, then at the point nearest the intersection where the driver has a view of approaching traffic on the through highway.
    s6 (condition): After having stopped or, in the event of a yield sign, slowed or stopped,
    s7 (obligation): the driver shall yield the right-of-way to other vehicles
    s8 (condition): which have entered the intersection from such through highway
    s9 (standard): or which are approaching so closely on such through highway as to constitute an immediate hazard
    s10 (condition): during the time such driver is moving across or within the intersection.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.traffic_signal', 'dev.inoperative', 'dev.governs', 'st.lane_enters', 'st.intersection'], derived []
    s3: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters', 'st.intersection', 'st.travel_region', 'st.lane', 'rel.occupies'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s7: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'prim.closest_approach_time', 'kin.speed'], derived ['drv.motion.halted', 'drv.motion.slowing', 'drv.motion.stopping_distance']
    s8: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.on_way', 'st.highway', 'dev.governs', 'dev.stop_sign', 'dev.yield_sign', 'st.travel_region', 'st.lane'], derived []
    s10: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.halted']

  How each is written:
    s4  — the class of x: `ru_aggregate x DEF-NRS-484A-320::vehicle`.
    s3  — `selection j c1`: j an intersection, c1 a travel region (lanes first: c1 is a lane, or x
          occupies no lane entering j, `approachGuard`); x occupies j now and has occupied j
          continuously `since` an observation at which it occupied c1, c1 entering j
          (`st_lane_enters`) under the guard; a stop sign or a yield sign governs c1 (`signed`).
    s1  — lifts_duty, part of the selection of (j, c1) because it speaks of c1 or j: x is traffic
          (`ru_aggregate x DEF-NRS-484A-285::traffic`) and a human_direction device with role
          police_officer, or a traffic_signal that is not inoperative, governs c1 or j; negated in
          `selection`, so its region part (`controlledAt`: the device governing c1 or j) is
          carried into the obligation's re-selection as well (rule 3c). The conjunct "x is
          traffic" speaks of the road user, not of the region, and stays in the applicability
          alone: every DEF-NRS-484A-320::vehicle is DEF-NRS-484A-285::traffic in the reading, so
          the two selections denote the same (j, c1) for every road user of x's class.
    s10 — x occupies j (in `selection`) and is not at rest (`drv_motion_halted x` false), in the
          applicability; the obligation's violation states both again.
    s8/s9 — `other y j c1`: y is not x, is a DEF-NRS-484A-320::vehicle, and some travel region c2
          enters j (lanes first for y), lies on a highway h that c1 does not lie on, and is governed
          by no stop sign and no yield sign (`throughCarrier`); and either y occupies j now and has
          continuously since occupying c2 (s8), or y occupies c2 and its closest approach to x under
          constant velocities falls within p.yield_conflict_horizon at a centre distance below
          p.yield_conflict_centre_distance (s9, the operationalization).
    s7  — obligation: for every intersection j and carrier c1 selected as in the applicability,
          and every such y: not (x occupies j, x is not at rest, the conflict with y holds, and
          x can no longer stop short of it, `cannotStop y`): kin_speed x times
          prim_closest_approach_time (x, y; p.yield_conflict_horizon) is at most `stopDistance`,
          a `Term.cond` on drv_motion_slowing x (p.decel_resolution, p.speed_resolution): where
          slowing, kin_speed x squared divided by twice p.basic_speed_decel_dry (written as the
          parameter added to itself, no literal); otherwise drv_motion_stopping_distance x
          (p.basic_speed_reaction_time, p.basic_speed_decel_dry). The `cond` leaves the
          comparison decided where whether x is slowing is unknown and both distances decide it
          alike.
    s6  — residue (the node's).

  Choices the record left open: the carrier quantifiers range over `travel_region`, which holds
  the intersection j itself; j is excluded as its own carrier (`.not (.same c j)` in `enters`),
  since an intersection is no approach segment and carries no entrance record (`st.lane_enters`
  would otherwise be unknown on it). No narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pBasicSpeedDecelDry : Term := .param "p.basic_speed_decel_dry"
def pBasicSpeedReactionTime : Term := .param "p.basic_speed_reaction_time"
def pDecelResolution : Term := .param "p.decel_resolution"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pYieldConflictCentreDistance : Term := .param "p.yield_conflict_centre_distance"
def pYieldConflictHorizon : Term := .param "p.yield_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Road user `a` occupies region `r`. -/
def occ (a r : String) : Formula := .atom "rel_occupies" [.var a, .var r] []
/-- Carrier `c` enters intersection `j`: `c` is not `j` itself (an intersection is no approach
    carrier of itself, and carries no entrance record), and `st_lane_enters c j`. -/
def enters (c j : String) : Formula :=
  .and (.not (.same (.var c) (.var j))) (.atom "st_lane_enters" [.var c, .var j] [])
/-- Device `d` governs region `r`. -/
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
/-- Region `r` lies on highway `h`. -/
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []

/-- x at rest (drv.motion.halted at the reading's speed resolution). -/
def halted : Formula := .derived "drv_motion_halted" [vX] [pSpeedResolution]

/-- Lanes first: carrier `c` is a lane, or road user `who` occupies no lane entering `j`. -/
def approachGuard (who c j laneVar : String) : Formula :=
  .or (.atom "st_lane" [.var c] [])
      (.not (.existsRegion (.lit "lane") laneVar (.and (occ who laneVar) (enters laneVar j))))

/-- s3: a stop sign or a yield sign governs carrier `c`. -/
def signed (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "ds" (governs "ds" c))
      (.existsDevice (.lit "yield_sign") "dy" (governs "dy" c))

/-- s1, the region part: a police officer, or a traffic-control signal that is not inoperative,
    governs carrier `c` or intersection `j`. -/
def controlledAt (c j : String) : Formula :=
  .or (.existsDevice (.lit "human_direction") "dp"
         (.and (.atom "dev_human_direction_role" [.var "dp", .lit "police_officer"] [])
               (.or (governs "dp" c) (governs "dp" j))))
      (.existsDevice (.lit "traffic_signal") "dt"
         (.and (.not (.atom "dev_inoperative" [.var "dt"] []))
               (.or (governs "dt" c) (governs "dt" j))))

/-- s1 whole: x's traffic (`DEF-NRS-484A-285::traffic`, x included) is controlled there. -/
def controlled (c j : String) : Formula :=
  .and (.atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-285::traffic"] []) (controlledAt c j)

/-- s3 with s1 negated: x occupies `j` continuously since entering it from carrier `c1`, which a
    stop or yield sign governs, and `exc` (s1) does not hold there. -/
def selectionWith (exc : String → String → Formula) (j c1 : String) : Formula :=
  .and (occ "x" j)
    (.and (.since (occ "x" j)
                  (.and (occ "x" c1) (.and (enters c1 j) (approachGuard "x" c1 j "l1"))))
      (.and (signed c1) (.not (exc c1 j))))

/-- The applicability's selection: s1 with x's membership of the traffic. -/
def selection (j c1 : String) : Formula := selectionWith controlled j c1

/-- The obligation's re-selection: s1's region part (the traffic membership of x, a road-user
    condition, stays in the applicability; it holds of every member of x's class). -/
def reselection (j c1 : String) : Formula := selectionWith controlledAt j c1

/-- s8: carrier `c2` lies on a highway `c1` does not lie on, and no stop or yield sign governs it. -/
def throughCarrier (c2 c1 : String) : Formula :=
  .and (.existsRegion (.lit "highway") "h" (.and (onWay c2 "h") (.not (onWay c1 "h"))))
       (.not (signed c2))

/-- s9 / s7: the closest approach of x and `y` under constant velocities falls within the horizon
    at a centre distance below the conflict distance. -/
def conflict (y : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [vX, .var y] [pYieldConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vX, .var y] [pYieldConflictHorizon])
             .lt pYieldConflictCentreDistance)

/-- s7: x's present speed. -/
def speedX : Term := .measure "kin_speed" [vX]

/-- s7: x is slowing (drv.motion.slowing at the reading's resolutions). -/
def slowing : Formula := .derived "drv_motion_slowing" [vX] [pDecelResolution, pSpeedResolution]

/-- s7: the distance x needs to stop: its braking distance (speed squared over twice the model
    deceleration) where it is already slowing, otherwise the model's stopping distance. -/
def stopDistance : Term :=
  .cond slowing
    (.div (.mul speedX speedX) (.add pBasicSpeedDecelDry pBasicSpeedDecelDry))
    (.quantity "drv_motion_stopping_distance" [vX] [pBasicSpeedReactionTime, pBasicSpeedDecelDry])

/-- s7: x can no longer stop short of its projected closest approach to `y`: the distance it
    covers at its present speed until then is at most the distance it needs to stop. -/
def cannotStop (y : String) : Formula :=
  .cmp (.mul speedX (.quantity "prim_closest_approach_time" [vX, .var y] [pYieldConflictHorizon]))
       .le stopDistance

/-- s8 / s9: `y`, another vehicle, has entered `j` from the through highway, or is approaching on
    it so closely as to constitute an immediate hazard. -/
def other (y j c1 : String) : Formula :=
  .and (.not (.same vX (.var y)))
    (.and (.atom "ru_aggregate" [.var y, .lit "DEF-NRS-484A-320::vehicle"] [])
      (.existsRegion (.lit "travel_region") "c2"
        (.and (enters "c2" j)
          (.and (throughCarrier "c2" c1)
            (.or (.and (occ y j)
                       (.since (occ y j) (.and (occ y "c2") (approachGuard y "c2" j "l2"))))
                 (.and (occ y "c2") (.and (approachGuard y "c2" j "l2") (conflict y))))))))

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s1 (negated, within the selection), s3, s8, s9, s10. -/
def applicability : Formula :=
  .and (.not halted)
    (.existsRegion (.lit "intersection") "j"
      (.existsRegion (.lit "travel_region") "c1"
        (.and (selection "j" "c1") (.existsUser "y" (other "y" "j" "c1")))))

/-- Obligation: s7 with s9's standard, for every selected (j, c1) and every such y. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "j"
    (.forallRegion (.lit "travel_region") "c1"
      (.implies (reselection "j" "c1")
        (.forallUser "y"
          (.implies (other "y" "j" "c1")
            (.not (.and (occ "x" "j")
                    (.and (.not halted) (.and (conflict "y") (cannotStop "y")))))))))

def rule : Rule :=
  { id := "NRS_484B_257_1_o2"
    laws := ["NRS-484B-257-1"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "approaching so closely on such through highway as to constitute an immediate hazard"
          concepts := ["dev.governs", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.occupies", "st.lane_enters", "st.on_way"]
          params := ["p.yield_conflict_horizon", "p.yield_conflict_centre_distance"]
          convention := "A vehicle y on a carrier c2 entering j that lies on the through highway (st.on_way; no stop or yield sign governing c2, dev.governs) is so close as to constitute an immediate hazard where its closest approach to x under constant velocities falls within the gap-acceptance horizon p.yield_conflict_horizon at a centre distance below p.yield_conflict_centre_distance: the critical headway of a minor-road movement across a major stream."
          surrogate := false } ]
    residues := ["words of order: they place the yielding after the stop or slowing NRS_484B_257_1_o1 judges; a driver who skipped it is not thereby freed of yielding, so this duty is the same whether or not the stop or slowing was made."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_257_1_o2
