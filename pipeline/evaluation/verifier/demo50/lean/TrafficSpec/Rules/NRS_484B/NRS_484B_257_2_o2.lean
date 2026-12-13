/-
  NRS_484B_257_2_o2 — NRS-484B-257-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (exception): Except when traffic is being controlled by a police officer or a traffic-control signal:
    s2 (boilerplate): 2.
    s3 (subject): The driver of a vehicle
    s4 (sibling): shall stop in obedience to a stop sign or yield in compliance with a yield sign,
    s5 (sibling): in compliance with the manner prescribed in subsection 1 [NRS-484B-257-1],
    s6 (condition): prior to entering an intersection
    s7 (trigger): if a stop sign or a yield sign is erected at one or more entrances thereto
    s8 (condition): although not a part of a through highway
    s9 (obligation): and shall proceed
    s10 (standard): cautiously, yielding
    s11 (condition): to vehicles not so obligated to stop or yield
    s12 (condition): and which are within the intersection
    s13 (standard): or approaching so closely as to constitute an immediate hazard
    s14 (condition): during the time such driver is moving across or within the intersection.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.traffic_signal', 'dev.inoperative', 'dev.governs', 'st.lane_enters', 'st.intersection'], derived []
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s6: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region', 'st.lane'], derived []
    s7: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters'], derived []
    s9: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.halted']
    s11: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'dev.governs', 'dev.stop_sign', 'dev.yield_sign', 'st.lane_enters', 'rel.occupies', 'st.travel_region', 'st.lane'], derived []
    s12: atoms ['rel.occupies', 'st.intersection'], derived []
    s14: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.halted']

  How each is written:
    s3  — class of x: `ru_aggregate x DEF-NRS-484A-320::vehicle`.
    s6  — j ranges over `intersection` regions; x occupies j now and has occupied it at every
          observation since one at which it occupied an approach carrier c1 of j
          (`since (occ x j) (approach x c1 j)`). `approach u c j`: u occupies c, c enters j
          (`st_lane_enters`), and c is a lane (`st_lane`) or, of another travel-region kind, is
          taken only where u occupies no lane entering j (the lanes-first guard of the contract).
          c ranges over `travel_region`; c is not j itself (`not (same c j)`): a carrier enters an
          intersection, it is never that intersection — this only keeps `st_lane_enters` from being
          read on j, where it is unrecorded.
    s7  — some `stop_sign` or `yield_sign` device governs c1 (`dev_governs`), read at the judged
          observation (an erected sign is a standing device).
    s1  — lifts_duty, negated: not (x is DEF-NRS-484A-285::traffic and some `human_direction`
          device of role police_officer, or some `traffic_signal` device that is uncovered
          (`dev_traffic_signal_uncovered` true) and not inoperative (`dev_inoperative` false),
          governs c1 or j). A covered head lifts nothing. Its device limb speaks of the selected c1/j, so it is part of the selection of
          j and is carried again with it in the obligation (rule 3c); its road-user limb (x is
          traffic) speaks of x, not of a region, and stays in the applicability alone.
    s9/s14 — x occupies j and is not at rest: `not drv_motion_halted x [p.speed_resolution]`.
    s11 — y: another road user (`not (same y x)`), DEF-NRS-484A-320::vehicle, with an approach
          carrier c2 of j (same `approach` guard) that no stop sign and no yield sign governs.
    s12 — y occupies j now and at every observation since it occupied c2 on approach.
    s13 — or y occupies c2 on approach now and the hazard below holds.
    s10/s13 — hazard(x, y): `prim_closest_approach_within x y [h]` and
          `prim_closest_approach_distance x y [h] < D`, h = p.yield_conflict_horizon,
          D = p.yield_conflict_centre_distance.
    s10 — yielding is granting precedence: cannotStop(x, y): `kin_speed x` times
          `prim_closest_approach_time x y [h]` is at most x's stopping distance, a `Term.cond` on
          `drv_motion_slowing x [p.decel_resolution, p.speed_resolution]`: where slowing,
          kin_speed x squared divided by (p.basic_speed_decel_dry + p.basic_speed_decel_dry)
          ("twice", written as a sum: no literal two is the text's); otherwise
          `drv_motion_stopping_distance x [p.basic_speed_reaction_time, p.basic_speed_decel_dry]`.
    Obligation: for every intersection j selected as in the applicability and every such y,
          not (x occupies j, x not at rest, hazard(x, y), cannotStop(x, y)).
    s8  — residue (concessive), not written.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_2_o2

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

/-- Road user `u` occupies region `r`. -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []

/-- Carrier `c` enters intersection `j`. -/
def enters (c j : String) : Formula := .atom "st_lane_enters" [.var c, .var j] []

/-- Device `d` governs region `r`. -/
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []

/-- `c` is an approach carrier of intersection `j` through which road user `u` approaches at this
    observation: u occupies c, c is not j, c enters j, and c is a lane, or (another travel-region
    kind) u occupies no lane entering j. `l` names the inner lane variable. -/
def approach (u c j l : String) : Formula :=
  .and (occ u c)
    (.and (.not (.same (.var c) (.var j)))
      (.and (enters c j)
        (.or (.atom "st_lane" [.var c] [])
          (.not (.existsRegion (.lit "lane") l (.and (occ u l) (enters l j)))))))

/-- Some stop sign or yield sign governs carrier `c` (s7; negated in s11). -/
def signed (c d : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") d (governs d c))
      (.existsDevice (.lit "yield_sign") d (governs d c))

/-- s1: the traffic of x's approach is controlled by a police officer or by a traffic-control signal
    head that is uncovered and not inoperative, governing carrier `c` or intersection `j`. -/
def controlledBy (c j : String) : Formula :=
  .or
    (.existsDevice (.lit "human_direction") "h"
      (.and (.or (governs "h" c) (governs "h" j))
            (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])))
    (.existsDevice (.lit "traffic_signal") "g"
      (.and (.or (governs "g" c) (governs "g" j))
            (.and (.atom "dev_traffic_signal_uncovered" [.var "g"] [])
                  (.not (.atom "dev_inoperative" [.var "g"] [])))))

/-- s1 whole: the traffic so controlled is x's approach, x included (DEF-NRS-484A-285::traffic). -/
def controlled (c j : String) : Formula :=
  .and (.atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-285::traffic"] []) (controlledBy c j)

/-- s6, s7, s1: x occupies intersection `j`, entered from an approach carrier c1 that a stop or yield
    sign governs, and no police officer or operative signal controls c1 or j. `exc` is the s1 limb
    written at this place: the whole exception in the applicability, its region part (the devices
    governing c1 or j) in the obligation's re-selection. -/
def selXWith (exc : String → String → Formula) (j : String) : Formula :=
  .and (occ "x" j)
    (.existsRegion (.lit "travel_region") "c1"
      (.and (.since (occ "x" j) (approach "x" "c1" j "l1"))
        (.and (signed "c1" "d1")
          (.not (exc "c1" j)))))

def selX (j : String) : Formula := selXWith controlled j

/-- s9/s14: x is not at rest. -/
def moving : Formula := .not (.derived "drv_motion_halted" [vX] [pSpeedResolution])

/-- s10/s13: the closest approach of x and y under constant velocities falls within the horizon at a
    centre distance below the conflict distance. -/
def hazard : Formula :=
  .and (.derived "prim_closest_approach_within" [vX, .var "y"] [pYieldConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vX, .var "y"] [pYieldConflictHorizon])
      .lt pYieldConflictCentreDistance)

/-- s10: x's speed. -/
def speedX : Term := .measure "kin_speed" [vX]

/-- s10: x's stopping distance: speed squared over twice the dry deceleration where x is already
    slowing, the stopping-distance model with reaction time otherwise. -/
def stoppingDistance : Term :=
  .cond (.derived "drv_motion_slowing" [vX] [pDecelResolution, pSpeedResolution])
    (.div (.mul speedX speedX) (.add pBasicSpeedDecelDry pBasicSpeedDecelDry))
    (.quantity "drv_motion_stopping_distance" [vX] [pBasicSpeedReactionTime, pBasicSpeedDecelDry])

/-- s10: x can no longer stop short of the conflict: its travel at present speed until the closest
    approach is at most its stopping distance. -/
def cannotStop : Formula :=
  .cmp (.mul speedX (.quantity "prim_closest_approach_time" [vX, .var "y"] [pYieldConflictHorizon]))
    .le stoppingDistance

/-- s11, s12, s13: y is a vehicle other than x, not so obligated (its approach carrier c2 of `j` is
    governed by no stop sign and no yield sign), and is within `j` continuously since occupying c2, or
    occupies c2 approaching so closely as to constitute an immediate hazard. -/
def owed (j : String) : Formula :=
  .and (.not (.same (.var "y") vX))
    (.and (.atom "ru_aggregate" [.var "y", .lit "DEF-NRS-484A-320::vehicle"] [])
      (.existsRegion (.lit "travel_region") "c2"
        (.and (.not (signed "c2" "d2"))
          (.or
            (.and (occ "y" j) (.since (occ "y" j) (approach "y" "c2" j "l2")))
            (.and (approach "y" "c2" j "l2") hazard)))))

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: some intersection j selected by s6, s7 and s1; x moving (s14); and some vehicle y
    owed the yield (s11, s12, s13). -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "j"
    (.and (selX "j")
      (.and moving
        (.existsUser "y" (owed "j"))))

/-- Obligation: for every intersection j selected as in the applicability and every vehicle y owed
    the yield there, not (x occupies j, x is not at rest, the closest approach conflicts, and x can
    no longer stop short of it). -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "j"
    (.implies (selXWith controlledBy "j")
      (.forallUser "y"
        (.implies (owed "j")
          (.not (.and (occ "x" "j") (.and moving (.and hazard cannotStop)))))))

def rule : Rule :=
  { id := "NRS_484B_257_2_o2"
    laws := ["NRS-484B-257-2"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "cautiously, yielding"
          concepts := ["drv.motion.slowing", "drv.motion.stopping_distance", "kin.speed", "prim.closest_approach_distance", "prim.closest_approach_time", "prim.closest_approach_within"]
          params := ["p.yield_conflict_horizon", "p.yield_conflict_centre_distance", "p.decel_resolution", "p.speed_resolution", "p.basic_speed_decel_dry", "p.basic_speed_reaction_time"]
          convention := "Yielding is granting precedence (DEF-NRS-484A-210 'unless one grants precedence to the other'; NRS-484B-257-1 'yield the right-of-way'): x fails to yield to a vehicle owed the yield only where, moving within the intersection while in conflict with it (closest approach of the two centres, under constant velocities, within the gap-acceptance horizon p.yield_conflict_horizon at a centre distance below p.yield_conflict_centre_distance), x can no longer stop short of that conflict: the distance x covers at its present speed until the closest approach (kin.speed times prim.closest_approach_time) is at most its stopping distance, which, where x is already braking (drv.motion.slowing with p.decel_resolution and p.speed_resolution), is its speed squared over twice p.basic_speed_decel_dry, and otherwise drv.motion.stopping_distance with p.basic_speed_reaction_time and p.basic_speed_decel_dry. A vehicle braking or waiting so that the other passes first, and able to stop short of the conflict, grants precedence and is not judged by the constant-velocity forecast alone; the same stopping-distance model as NRS_484B_257_1_o2's yielding."
          surrogate := false }
      , { standard := "approaching so closely as to constitute an immediate hazard"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within", "rel.occupies", "st.lane_enters"]
          params := ["p.yield_conflict_horizon", "p.yield_conflict_centre_distance"]
          convention := "A vehicle y on an approach carrier c2 of j (rel.occupies, st.lane_enters) is so close as to constitute an immediate hazard where its closest approach to x under constant velocities falls within the gap-acceptance horizon p.yield_conflict_horizon at a centre distance below p.yield_conflict_centre_distance: the critical headway of a movement across a stream with priority."
          surrogate := false } ]
    residues := ["'although' is concessive: the duty holds where the intersection is not part of a through highway as well as where it is; the words extend, never restrict, so the duty is the same whether or not they hold."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_257_2_o2
