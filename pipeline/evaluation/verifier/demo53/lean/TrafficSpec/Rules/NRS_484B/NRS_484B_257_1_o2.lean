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
    s1: atoms ['dev.governs', 'dev.human_direction', 'dev.inoperative', 'dev.traffic_signal', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'st.intersection', 'st.lane_enters'], derived []
    s3: atoms ['dev.governs', 'dev.stop_sign', 'dev.yield_sign', 'rel.occupies', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s6: atoms ['dev.governs', 'dev.stop_sign', 'dev.yield_sign', 'rel.occupies', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived ['drv.motion.halted', 'drv.motion.slowing']
    s7: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.occupies', 'ru.aggregate=DEF-NRS-484A-320::vehicle', 'st.intersection'], derived ['drv.motion.halted']
    s8: atoms ['dev.governs', 'dev.stop_sign', 'dev.yield_sign', 'rel.occupies', 'st.highway', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.on_way', 'st.travel_region'], derived []
    s10: atoms ['rel.occupies', 'st.intersection'], derived ['drv.motion.halted']

  How each span is written.
    s4: the class of x is `ru_aggregate x DEF-NRS-484A-320::vehicle`.
    s10: x occupies an intersection j (`existsRegion intersection j`, `rel_occupies x j`); x's motion
      ("moving") is read in the obligation (`drv_motion_halted` false), per the record's s7 narrowing.
    s3 + s6: the approach carrier c ranges over `travel_region` and enters j (`st_lane_enters c j`),
      with the lane-first guard: c is a lane (`existsRegion lane` naming c itself), or no lane the
      road user occupies enters j. A stop sign or a yield sign governs c (`dev_governs`). The act
      lies on the approach: `since (x occupies c or j) (x occupies c and not j, guard, act)`, with
      act = stopped, or (a yield sign governs c and `drv_motion_slowing x`), where stopped is
      `drv_motion_halted x` with the time since it last became true (`Term.sinceRise`) at least
      p.min_stop_duration, read at the observation of the act with no window of observations. The
      guard is read at the observation of the act, where x occupies c.
    s1 (lifts_duty): traffic (`ru_aggregate x DEF-NRS-484A-285::traffic`) controlled by a
      `human_direction` device of role police_officer, or an uncovered, not inoperative
      `traffic_signal`, governing c or j. It speaks of the selected c and j, so it belongs to the
      selection (hard rule 3c): negated in the applicability and again in the obligation's
      re-selection of c and j.
    s7 + s9 + s8: the obligation re-selects j and c with the whole selection and, for every road
      user y other than x of the vehicle aggregate owed the right-of-way, forbids x moving while the
      projected closest approach of x and y lies within p.yield_conflict_horizon
      (`prim_closest_approach_within`) at a centre distance below p.yield_conflict_centre_distance
      (`prim_closest_approach_distance`). y is owed the right-of-way where a carrier d enters j
      (lane-first guard over y's lanes), no stop sign and no yield sign governs d, d lies on a
      highway w on which j lies and c does not lie (`st_on_way`, `existsRegion highway`), and y
      either occupies d and not j (approaching, s9) or occupies j and has occupied j since an
      observation at which it occupied d and not j (entered, s8).

  No choice beyond the record's own narrowings was needed: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDecelResolution : Term := .param "p.decel_resolution"
def pMinStopDuration : Term := .param "p.min_stop_duration"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pYieldConflictCentreDistance : Term := .param "p.yield_conflict_centre_distance"
def pYieldConflictHorizon : Term := .param "p.yield_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggTraffic : String := "DEF-NRS-484A-285::traffic"

/-- Road user `u` occupies region `r`. -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []

/-- Carrier `r` enters intersection `j`. -/
def enters (r j : String) : Formula := .atom "st_lane_enters" [.var r, .var j] []

/-- Some device of kind `k` governs region `r`. -/
def governedBy (k dv r : String) : Formula :=
  .existsDevice (.lit k) dv (.atom "dev_governs" [.var dv, .var r] [])

/-- The lane-first guard for road user `u` approaching `j` through carrier `cv`: `cv` is a lane,
    or no lane `u` occupies enters `j`. -/
def laneFirst (u cv j lk lo : String) : Formula :=
  .or (.existsRegion (.lit "lane") lk (.same (.var lk) (.var cv)))
      (.not (.existsRegion (.lit "lane") lo (.and (occ u lo) (enters lo j))))

/-- x is at rest (drv.motion.halted). -/
def halted : Formula := .derived "drv_motion_halted" [vX] [pSpeedResolution]

/-- x is slowing (drv.motion.slowing). -/
def slowing : Formula := .derived "drv_motion_slowing" [vX] [pDecelResolution, pSpeedResolution]

/-- s3: a stop sign or a yield sign governs carrier `c`. -/
def signGoverns (c : String) : Formula :=
  .or (governedBy "stop_sign" "ss" c) (governedBy "yield_sign" "ys" c)

/-- s6 "stopped": x at rest, having been at rest for at least p.min_stop_duration (the time since
    drv.motion.halted last became true). -/
def stopped : Formula :=
  .and halted (.cmp (.sinceRise halted) .ge pMinStopDuration)

/-- s6: stopped or, in the event of a yield sign, slowed or stopped. -/
def act (c : String) : Formula :=
  .or stopped (.and (governedBy "yield_sign" "ya" c) slowing)

/-- s3 + s6 + s10: c is an approach carrier of j governed by a stop or yield sign, on which x
    performed the act while not in j, x having occupied c or j at every observation since. -/
def approach (c j : String) : Formula :=
  .and (enters c j)
    (.and (signGoverns c)
      (.since (.or (occ "x" c) (occ "x" j))
        (.and (occ "x" c)
          (.and (.not (occ "x" j))
            (.and (laneFirst "x" c j "kx" "lx") (act c))))))

/-- s1: traffic (x's) controlled by a police officer or a traffic-control signal governing c or j. -/
def controlled (c j : String) : Formula :=
  .and (.atom "ru_aggregate" [vX, .lit aggTraffic] [])
    (.or
      (.existsDevice (.lit "human_direction") "po"
        (.and (.atom "dev_human_direction_role" [.var "po", .lit "police_officer"] [])
          (.or (.atom "dev_governs" [.var "po", .var c] []) (.atom "dev_governs" [.var "po", .var j] []))))
      (.existsDevice (.lit "traffic_signal") "ts"
        (.and (.atom "dev_traffic_signal_uncovered" [.var "ts"] [])
          (.and (.not (.atom "dev_inoperative" [.var "ts"] []))
            (.or (.atom "dev_governs" [.var "ts", .var c] []) (.atom "dev_governs" [.var "ts", .var j] []))))))

/-- The whole selection of c for j: the approach, with the exception negated. -/
def selection (c j : String) : Formula := .and (approach c j) (.not (controlled c j))

/-- s8/s9 "such through highway": carrier d is governed by no stop sign and no yield sign and lies
    on a highway w on which j lies and which x's carrier c does not lie on. -/
def throughHighway (d j c : String) : Formula :=
  .and (.not (governedBy "stop_sign" "sd" d))
    (.and (.not (governedBy "yield_sign" "yd" d))
      (.existsRegion (.lit "highway") "w"
        (.and (.atom "st_on_way" [.var d, .var "w"] [])
          (.and (.atom "st_on_way" [.var j, .var "w"] [])
            (.not (.atom "st_on_way" [.var c, .var "w"] []))))))

/-- y is owed the right-of-way at j (x approaching through c): from a carrier d of such through
    highway, y is approaching (occupies d, not j) or has entered j (occupies j since it occupied d
    and not j). -/
def owed (y j c : String) : Formula :=
  .existsRegion (.lit "travel_region") "d"
    (.and (enters "d" j)
      (.and (throughHighway "d" j c)
        (.or
          (.and (occ y "d") (.and (.not (occ y j)) (laneFirst y "d" j "ka" "la")))
          (.and (occ y j)
            (.since (occ y j)
              (.and (occ y "d") (.and (.not (occ y j)) (laneFirst y "d" j "ke" "le"))))))))

/-- s7 + s9: x and y reach their projected closest approach within the horizon at a centre
    distance below the conflict distance. -/
def conflict (y : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [vX, .var y] [pYieldConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vX, .var y] [pYieldConflictHorizon])
      .lt pYieldConflictCentreDistance)

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit aggVehicle] []

/-- Applicability: s1 (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer or a traffic-control signal:; s3 (trigger): When proper signs have been erected,; s6 (condition): After having stopped or, in the event of a yield sign, slowed or stopped,; s8 (condition): which have entered the intersection from such through highway; s10 (condition): during the time such driver is moving across or within the intersection. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "j"
    (.and (occ "x" "j")
      (.existsRegion (.lit "travel_region") "c" (selection "c" "j")))

/-- Obligation: s7 (obligation): the driver shall yield the right-of-way to other vehicles; s9 (standard): or which are approaching so closely on such through highway as to constitute an immediate hazard -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "j"
    (.implies (occ "x" "j")
      (.forallRegion (.lit "travel_region") "c"
        (.implies (selection "c" "j")
          (.forallUser "y"
            (.implies
              (.and (.not (.same (.var "y") vX))
                (.and (.atom "ru_aggregate" [.var "y", .lit aggVehicle] []) (owed "y" "j" "c")))
              (.not (.and (.not halted) (conflict "y"))))))))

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
          concepts := ["dev.governs", "dev.stop_sign", "dev.yield_sign", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.occupies", "st.highway", "st.intersection", "st.lane", "st.lane_enters", "st.on_way", "st.travel_region"]
          params := ["p.yield_conflict_horizon", "p.yield_conflict_centre_distance"]
          convention := "gap acceptance: a vehicle on the major stream is an immediate hazard to a minor movement crossing or turning when, under constant velocities, the two centres reach their closest approach within the critical headway the minor movement needs (p.yield_conflict_horizon) at a centre distance below the passenger-car design-vehicle length (p.yield_conflict_centre_distance). y is approaching on such through highway where it occupies a carrier d entering j (rel.occupies, st.lane_enters, lane-first guard) and not j, d governed by no stop or yield sign and lying on a highway j lies on other than x's (st.on_way, st.highway, dev.governs)."
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_257_1_o2
