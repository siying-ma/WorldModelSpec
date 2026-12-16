/-
  NRS_484B_250_2 — NRS-484B-250-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 2.
    s2 (trigger): When two vehicles enter an intersection from different highways
    s3 (standard): at approximately the same time,
    s4 (subject): the driver of the vehicle on the left
    s5 (obligation): shall yield the right-of-way
    s6 (condition): to the vehicle on the right.
    s7 (boilerplate): 5.
    s8 (reference): Except as otherwise provided in subsection 4 [NRS-484B-250-4],
    s9 (exception): this section does not apply at intersections controlled by official traffic-control devices
    s10 (exception): or to vehicles approaching each other from opposite directions,
    s11 (exception): when the driver of one of the vehicles
    s12 (exception): is intending to
    s13 (exception): or is making a left turn.

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.on_way', 'st.highway', 'st.travel_region', 'st.lane'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.bearing'], derived []
    s6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.bearing'], derived []
    s9: atoms ['dev.traffic_signal', 'dev.pedestrian_signal', 'dev.lane_control_signal', 'dev.speed_limit_beacon', 'dev.crossing_warning_signal', 'dev.stop_sign', 'dev.yield_sign', 'dev.speed_limit_sign', 'dev.regulatory_sign', 'dev.zone_sign', 'dev.railway_signal_or_gate', 'dev.temporary_traffic_control', 'dev.governs', 'st.lane_enters', 'st.intersection', 'st.travel_region'], derived []
    s10: atoms ['st.lane_direction', 'rel.occupies', 'st.travel_region', 'st.lane'], derived []
    s11: atoms ['sig.turn_indicator', 'sig.hand_signal'], derived []
    s13: atoms [], derived ['drv.motion.turned_left_since_entering']

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    s8: NRS_484B_250_4_o1 disjoint map {'x': 'x'} — witnesses no_effect_1_target, no_effect_1_node
    s8: NRS_484B_250_4_o2 disjoint map {'x': 'x'} — witnesses no_effect_2_target, no_effect_2_node

  How each is written.
    Class of x (s4): `ru_aggregate x DEF-NRS-484A-320::vehicle`; y (s2, s6) the same atom on y.
    s2 'enter an intersection': an entry of road user `a` into intersection j is an observation at
      which `rel_occupies a j` rises (overlapping here, not at the observation before). The carrier c
      `a` came from: at the observation before the entry, read as
      `since (rel_occupies a j) (¬ rel_occupies a j ∧ cameFrom a c)` (`runFrom`; at the entry, the
      last observation not on j is the one just before it), `cameFrom a c` =
      `since (¬ onTravel a) (carrierAt a c)` holds, i.e. c is a carrier of `a` at its latest
      observation at which it occupied any `travel_region` (j included), `a` on no travel region at
      every observation after it up to the entry. `carrierAt a c`: `a` occupies c, and c is a lane
      (`st_lane c`) or, where `a` occupies no `lane` there, c is no intersection (`st_intersection c`
      false); c ranges over `travel_region`. c need not enter j. 'x occupies j and has continuously
      since its entry' is `since (rel_occupies x j) (rises (rel_occupies x j) …)`, and x's carrier
      c1 for that entry is `runFrom x c1 j` read at the judged observation (the same entry: the one
      that began x's current run on j); y 'entered j' is an entry of y from c2 (`entry`: the rise
      with `runFrom y c2 j`) at or before the judged observation (the record's past tense).
      Where `a` came from no carrier (`noCarrier`: no travel region k with `cameFrom a k` at the
      observation before its run on j), its source is a `highway` h it occupied there
      (`runFromHighway a h j`; y's entry `entryHighway`). 'from different highways': for two
      carriers, no `highway` h with `st_on_way c1 h` and `st_on_way c2 h`; for a carrier c and a
      highway source of the other road user, no highway that road user came from lies under c
      (every highway it occupied there counted); for two highway sources c1 ≠ c2 as sources, c2 is no
      highway x came from and c1 none y came from.
    s3 (operationalization, kin.time): y's entry within p.simultaneous_entry_time before or after
      x's entry, written as two disjuncts read now: x's latest entry (since which x has occupied j) has
      an entry of y in the time window behind it (`onceWithin .time`); or an entry of y lies in the
      run of x's occupancy after x's entry, and at it x's latest entry lies in the time window behind.
    s4/s6 'on the left' / 'on the right': at x's entry observation, `rel_bearing x y right` and
      `rel_bearing y x left` (both, as the record states).
    s5 (operationalization): for every such j and y (the whole selection written again in the
      obligation), not (`rel_occupies x j`, and either (a) not `drv_motion_halted x` with
      p.speed_resolution and `untilWithin .time p.yield_conflict_horizon x (rel_occupies x j)
        (rel_occupies x j ∧ g < p.yield_conflict_clearance ∧ (g = 0 ∨ g < sd))`, or (c) below,
      read whether x is moving or at rest at this observation), with
      g = `rel_surface_gap x y` and sd = `drv_motion_stopping_distance x` (reaction_time
      p.yield_braking_lag, deceleration p.basic_speed_decel_dry), both read at that observation:
      within the horizon ahead of this observation, an observation at which x occupies j and the
      clearance between the bodies (`rel_surface_gap` read without a component: the distance
      between the nearest points, zero where they touch) is below the clearance and either is zero
      (a crash, x moving or at rest there) or is below x's stopping distance there (x moving onto
      y's body faster than it could stop within it), x occupying j at every observation from this
      one up to it ((a), `bodyConflict`); or ((c), `wentFirst`) the danger of a crash arose
      (`danger`: the centres approach each other within p.yield_conflict_horizon,
      `prim_closest_approach_within x y`, to a closest distance below
      p.yield_conflict_centre_distance, `prim_closest_approach_distance x y`, both with horizon
      p.yield_conflict_horizon) at an observation at which x occupied j, x occupying j at every
      observation from that one up to this (`since (rel_occupies x j) (rel_occupies x j ∧
      danger)`: an observation of x's current run on j, its entry or later), and at this
      observation x's body lies in y's path ahead of y (`inPathAhead`): `rel_bearing y x ahead`
      (longitudinal component positive: x ahead of y in y's frame) and `rel_surface_gap y x
      lateral` zero
      (x's body overlaps the strip y's body sweeps along its heading). The centre projection is
      read only in (c), beside x's body in y's path ahead of y, never alone. (c) does not read
      x's motion: a halt with x's body in y's path ahead of y after the danger arose fails at
      every observation at which x stands there.
    s9 (lifts_duty, a property of j, so part of j's selection in both formulas): no official
      traffic-control device controls j: no device of kind traffic_signal, pedestrian_signal,
      lane_control_signal, speed_limit_beacon, crossing_warning_signal, stop_sign, yield_sign,
      speed_limit_sign, regulatory_sign, zone_sign, railway_signal_or_gate or
      temporary_traffic_control `dev_governs` j itself (`governsJ`), and no device of kind
      traffic_signal, lane_control_signal, stop_sign, yield_sign, regulatory_sign or
      temporary_traffic_control governs a travel_region that enters j (`governsApproach`,
      `st_lane_enters`).
    s10–s13 (lifts_duty, a property of the pair, part of the pair's selection): not (the carriers'
      `st_lane_direction`s have a dot product below −p.same_direction_tolerance, and (x declares
      int.turn_left at j, or y's `sig_turn_indicator` is left, or y's `sig_hand_signal` is left, or
      `drv_motion_turned_left_since_entering` of x or of y at j with p.left_turn_min_angle and
      p.heading_since_step_carla_scene_graph)). Read at the judged observation ('is intending to or
      is making'), the carriers being those the road users came from, as s2 selects them. Where a
      source is a highway, which designates no direction, the opposite-direction condition is
      unknown (`opposedUnknown` = `definedWhen ff tt`, undefined; `st_lane_direction` is never
      read of a highway), so the exception is false where no left turn is intended, signalled or made and
      unknown otherwise: never a reason the duty does not arise.
  No narrowing of this session's own: every choice above is the record's applicability and
  obligation as stated.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_2

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pBasicSpeedDecelDry : Term := .param "p.basic_speed_decel_dry"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pLeftTurnMinAngle : Term := .param "p.left_turn_min_angle"
def pSameDirectionTolerance : Term := .param "p.same_direction_tolerance"
def pSimultaneousEntryTime : Term := .param "p.simultaneous_entry_time"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pYieldBrakingLag : Term := .param "p.yield_braking_lag"
def pYieldConflictCentreDistance : Term := .param "p.yield_conflict_centre_distance"
def pYieldConflictClearance : Term := .param "p.yield_conflict_clearance"
def pYieldConflictHorizon : Term := .param "p.yield_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Membership of the vehicle aggregate. -/
def vehicle (a : String) : Formula :=
  .atom "ru_aggregate" [.var a, .lit "DEF-NRS-484A-320::vehicle"] []

def occ (a r : String) : Formula := .atom "rel_occupies" [.var a, .var r] []
def enters (c j : String) : Formula := .atom "st_lane_enters" [.var c, .var j] []
def onWay (c h : String) : Formula := .atom "st_on_way" [.var c, .var h] []
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []

/-- Road user `a` occupies some travel region (j included). -/
def onTravel (a : String) : Formula :=
  let r := "t_" ++ a
  .existsRegion (.lit "travel_region") r (occ a r)

/-- c is a carrier of `a` at this observation: a lane `a` occupies, or, where it occupies no lane,
    a travel region other than an intersection that it occupies. -/
def carrierAt (a c : String) : Formula :=
  let l := "l_" ++ a
  .and (occ a c)
    (.or (.atom "st_lane" [.var c] [])
      (.and (.not (.atom "st_intersection" [.var c] []))
        (.not (.existsRegion (.lit "lane") l (occ a l)))))

/-- c is a carrier of `a` at its latest observation, up to this one, at which it occupied any travel
    region (`a` on no travel region at every observation after it). -/
def cameFrom (a c : String) : Formula :=
  .since (.not (onTravel a)) (carrierAt a c)

/-- c is the carrier `a` came from into j for its current run of occupancy of j: at the last
    observation before that run (where `a` did not occupy j), c is a carrier `a` came from. At an
    entry observation (`rises (occ a j)`) that observation is the one just before it. -/
def runFrom (a c j : String) : Formula :=
  .since (occ a j) (.and (.not (occ a j)) (cameFrom a c))

/-- An entry of road user `a` into j from carrier c at this observation: `a`'s footprint begins to
    overlap j here, and c is a carrier of `a` at its latest observation before this one at which it
    occupied any travel region. -/
def entry (a c j : String) : Formula :=
  .and (.rises (occ a j)) (runFrom a c j)

/-- `a` came from no carrier: there is no carrier of `a` at its latest observation, up to this one,
    at which it occupied any travel region (it occupied no travel region in the recording so far,
    or at the latest such observation it occupied only an intersection). -/
def noCarrier (a : String) : Formula :=
  let k := "k_" ++ a
  .not (.existsRegion (.lit "travel_region") k (cameFrom a k))

/-- h is a highway `a` came from into j where it came from no carrier: at the last observation
    before its current run of occupancy of j, `a` came from no carrier and occupied highway h. -/
def runFromHighway (a h j : String) : Formula :=
  .since (occ a j) (.and (.not (occ a j)) (.and (noCarrier a) (occ a h)))

/-- An entry of road user `a` into j from highway h, where it came from no carrier. -/
def entryHighway (a h j : String) : Formula :=
  .and (.rises (occ a j)) (runFromHighway a h j)

/-- s4/s6: at x's entry, y on x's right in x's frame and x on y's left in y's frame. -/
def bearing (x y : String) : Formula :=
  .and (.atom "rel_bearing" [.var x, .var y, .lit "right"] [])
       (.atom "rel_bearing" [.var y, .var x, .lit "left"] [])

/-- s2/s3/s4/s6: x has occupied j continuously since its entry, at which y was on its right;
    y entered j from c2 at or before now, within p.simultaneous_entry_time of x's entry. x's carrier
    c1 for that entry is stated apart, at the judged observation (`runFrom "x" c1 j`): x's entry
    read here is the one that began its current run, the one `runFrom` reads. -/
def timingWith (j y : String) (ey : Formula) : Formula :=
  let ex : Formula := .and (.rises (occ "x" j)) (bearing "x" y)
  .or (.since (occ "x" j) (.and ex (.onceWithin .time pSimultaneousEntryTime "x" ey)))
      (.since (occ "x" j)
        (.and ey (.and (.since (occ "x" j) ex) (.onceWithin .time pSimultaneousEntryTime "x" ex))))

/-- The simultaneity of s3, y entering j from carrier c2. -/
def timing (j y c2 : String) : Formula := timingWith j y (entry y c2 j)

/-- The cosine of the two carriers' designated directions, read normalised. -/
def dirDot (c1 c2 : String) : Term :=
  .add (.mul (.measure "st_lane_direction" [.var c1, .lit "x"]) (.measure "st_lane_direction" [.var c2, .lit "x"]))
       (.mul (.measure "st_lane_direction" [.var c1, .lit "y"]) (.measure "st_lane_direction" [.var c2, .lit "y"]))

def turnedLeft (a j : String) : Formula :=
  .derived "drv_motion_turned_left_since_entering" [.var a, .var j]
    [pLeftTurnMinAngle, pHeadingSinceStepCarlaSceneGraph]

/-- s11–s13: one of the vehicles intending or making a left turn. -/
def leftTurning (j y : String) : Formula :=
  .or (.intent "int.turn_left" (.var "x") (.var j))
    (.or (.atom "sig_turn_indicator" [.var y, .lit "left"] [])
      (.or (.atom "sig_hand_signal" [.var y, .lit "left"] [])
        (.or (turnedLeft "x" j) (turnedLeft y j))))

/-- s10–s13: approaching from opposite directions, one of them intending or making a left turn. -/
def leftTurnException (j c1 y c2 : String) : Formula :=
  .and (.cmp (dirDot c1 c2) .lt (.neg pSameDirectionTolerance)) (leftTurning j y)

/-- s10: whether the sources are opposed where a source is a highway: a highway designates no
    direction of travel, so it is undefined (unknown), never false and never true. -/
def opposedUnknown : Formula := .definedWhen .ff .tt

/-- s10–s13 where a source is a highway: the opposite-direction condition unknown, so the pair is
    excepted nowhere, and its exception is unknown only where a left turn is intended or made. -/
def leftTurnExceptionHighway (j y : String) : Formula :=
  .and opposedUnknown (leftTurning j y)

/-- s2: the source each road user came from into j: a carrier (`runFrom`), or, where it came from
    no carrier, a highway it occupied at the last observation before its entry (`runFromHighway`).
    x's source c1 and y's source c2 lie on no common highway (a highway source being its own
    highway, every highway a road user came from counted), the entries are simultaneous as s3
    reads it, and the pair is not excepted (s10–s13; a highway designates no direction of travel,
    so the opposite-direction condition is unknown where a source is a highway). -/
def pairs (j y : String) : Formula :=
  .or (.existsRegion (.lit "travel_region") "c1"
      (.and (runFrom "x" "c1" j)
        (.or
          (.existsRegion (.lit "travel_region") "c2"
            (.and (.not (.existsRegion (.lit "highway") "h" (.and (onWay "c1" "h") (onWay "c2" "h"))))
              (.and (timing j y "c2")
                (.not (leftTurnException j "c1" y "c2")))))
          (.existsRegion (.lit "highway") "c2"
            (.and (timingWith j y
                    (.and (entryHighway y "c2" j)
                      (.not (.existsRegion (.lit "highway") "h" (.and (onWay "c1" "h") (runFromHighway y "h" j))))))
              (.not (leftTurnExceptionHighway j y)))))))
      (.existsRegion (.lit "highway") "c1"
        (.and (runFromHighway "x" "c1" j)
          (.or
            (.existsRegion (.lit "travel_region") "c2"
              (.and (.not (.existsRegion (.lit "highway") "h" (.and (runFromHighway "x" "h" j) (onWay "c2" "h"))))
                (.and (timing j y "c2")
                  (.not (leftTurnExceptionHighway j y)))))
            (.existsRegion (.lit "highway") "c2"
              (.and (.not (runFromHighway "x" "c2" j))
                (.and (timingWith j y
                        (.and (entryHighway y "c2" j) (.not (runFromHighway y "c1" j))))
                  (.not (leftTurnExceptionHighway j y))))))))

/-- The disjunction of a list of formulas. -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- s9: the official traffic-control device kinds that control j where they govern j itself. -/
def junctionKinds : List String :=
  [ "traffic_signal", "pedestrian_signal", "lane_control_signal", "speed_limit_beacon"
  , "crossing_warning_signal", "stop_sign", "yield_sign", "speed_limit_sign", "regulatory_sign"
  , "zone_sign", "railway_signal_or_gate", "temporary_traffic_control" ]

/-- s9: the kinds that control j where they govern a travel region entering j. -/
def approachKinds : List String :=
  [ "traffic_signal", "lane_control_signal", "stop_sign", "yield_sign", "regulatory_sign"
  , "temporary_traffic_control" ]

/-- s9: a device of the kind governs j itself. -/
def governsJ (kind j : String) : Formula :=
  .existsDevice (.lit kind) "d" (governs "d" j)

/-- s9: a device of the kind governs a travel region entering j. -/
def governsApproach (kind j : String) : Formula :=
  .existsDevice (.lit kind) "d"
    (.existsRegion (.lit "travel_region") "cg" (.and (enters "cg" j) (governs "d" "cg")))

def uncontrolled (j : String) : Formula :=
  .not (.or (anyOf (junctionKinds.map fun k => governsJ k j))
          (anyOf (approachKinds.map fun k => governsApproach k j)))

/-- The other vehicle y, as the applicability selects it at j. -/
def other (j y : String) : Formula :=
  .and (.not (.same (.var "x") (.var y))) (.and (vehicle y) (pairs j y))

/-- s5 (a): within p.yield_conflict_horizon ahead, x occupying j at every observation up to it,
    there is an observation at which x occupies j and the clearance between the bodies of x and y
    is below p.yield_conflict_clearance and either is zero (the bodies touch or overlap) or is
    below x's stopping distance there. -/
def bodyConflict (j y : String) : Formula :=
  let gap : Term := .measure "rel_surface_gap" [.var "x", .var y]
  let stopDist : Term :=
    .quantity "drv_motion_stopping_distance" [.var "x"] [pYieldBrakingLag, pBasicSpeedDecelDry]
  let close : Formula :=
    .and (occ "x" j)
      (.and (.cmp gap .lt pYieldConflictClearance)
        (.or (.cmp gap .eq zeroMetres) (.cmp gap .lt stopDist)))
  .untilWithin .time pYieldConflictHorizon "x" (occ "x" j) close

/-- s5 (c): the danger of a crash: under their velocities here the centres of x and y approach
    each other within p.yield_conflict_horizon to a closest distance below
    p.yield_conflict_centre_distance. -/
def danger (y : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [.var "x", .var y] [pYieldConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [.var "x", .var y] [pYieldConflictHorizon])
      .lt pYieldConflictCentreDistance)

/-- s5 (c): x's body lies in y's path ahead of y: x ahead of y in y's frame, and the clearance
    between the bodies of y and x has no component across y's heading. -/
def inPathAhead (y : String) : Formula :=
  .and (.atom "rel_bearing" [.var y, .var "x", .lit "ahead"] [])
    (.cmp (.measure "rel_surface_gap" [.var y, .var "x", .lit "lateral"]) .eq zeroMetres)

/-- s5 (c): the danger arose at an observation of x's current run on j (its entry or later, x
    occupying j at every observation since), and x's body now lies in y's path ahead of y. -/
def wentFirst (j y : String) : Formula :=
  .and (.since (occ "x" j) (.and (occ "x" j) (danger y))) (inPathAhead y)

/-- s5: x occupies j, and either (a) x moves on within j (it is not at rest) and its body comes
    into conflict with y's, or (c), whether x is moving or at rest, x has taken y's path ahead of
    y after the danger arose. -/
def conflict (j y : String) : Formula :=
  .and (occ "x" j)
    (.or (.and (.not (.derived "drv_motion_halted" [.var "x"] [pSpeedResolution])) (bodyConflict j y))
      (wentFirst j y))

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := vehicle "x"

/-- Applicability: s2, s3, s4, s6; s9 and s10–s13 (lifts_duty) negated within the selection. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "j"
    (.and (occ "x" "j")
      (.and (uncontrolled "j")
        (.existsUser "y" (other "j" "y"))))

/-- Obligation: for every j and y the applicability selects, x does not move on within j into a
    close approach of its body to y's, nor go or stand in y's path ahead of y once their approach
    gave rise to the danger of a crash (s5). -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "j"
    (.forallUser "y"
      (.implies (.and (occ "x" "j") (.and (uncontrolled "j") (other "j" "y")))
        (.not (conflict "j" "y"))))

def rule : Rule :=
  { id := "NRS_484B_250_2"
    laws := ["NRS-484B-250-2"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.turn_left"]
    facts := []
    operationalizations :=
      [ { standard := "at approximately the same time"
          concepts := ["kin.time", "rel.occupies", "st.intersection"]
          params := ["p.simultaneous_entry_time"]
          convention := "Two entries into j are at approximately the same time where the observation at which y's footprint began to overlap j lies within p.simultaneous_entry_time before or after the observation at which x's did (a time window, kin.time): the departure headway within which two vehicles reach a junction together."
          surrogate := false }
      , { standard := "shall yield the right-of-way"
          concepts := ["drv.motion.halted", "drv.motion.stopping_distance", "kin.time", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.bearing", "rel.occupies", "rel.surface_gap", "st.intersection"]
          params := ["p.speed_resolution", "p.yield_conflict_horizon", "p.yield_conflict_clearance", "p.yield_conflict_centre_distance", "p.yield_braking_lag", "p.basic_speed_decel_dry"]
          convention := "'Right-of-way' is, by DEF-NRS-484A-210, 'the right of one vehicle ... to proceed in a lawful manner in preference to another vehicle ... approaching under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other'. To yield it, x lets y proceed first through the place where their paths meet: x stays out of y's path ahead of y until y has passed, and proceeds behind y without touching it. x withholds precedence where it occupies j and either (a) or (c) holds. (a) x moves on within j (it is not at rest, drv.motion.halted with p.speed_resolution false) and the danger of a crash is realised on the bodies: without leaving j, within p.yield_conflict_horizon after that observation (a time window ahead, kin.time; the critical headway a minor movement needs to cross a major stream), there is an observation at which x occupies j and the clearance between the bodies of x and y (rel.surface_gap: the distance between their nearest points, each footprint read with its own heading and extent, zero where they touch or overlap) is zero (a crash, whether x is then still moving or has come to rest in y's path) or is below p.yield_conflict_clearance (the minimum clearance a driver keeps to a vehicle passing alongside) and below the distance x needs to come to rest from its speed there (drv.motion.stopping_distance with p.yield_braking_lag and p.basic_speed_decel_dry). (c) x takes y's path before y although the circumstances gave rise to the danger of a crash: the danger arose — at x's entry into j or at some later observation while x has occupied j since, under their velocities there (before either reacts) the centres of x and y approach each other within p.yield_conflict_horizon (prim.closest_approach_within) to a closest distance below p.yield_conflict_centre_distance (prim.closest_approach_distance, the length of the passenger-car design vehicle) — and at this observation x's body lies in y's path ahead of y, whether x is then moving or at rest there: x lies ahead of y in y's frame (rel.bearing, longitudinal component positive) and the clearance between the bodies of y and x has no component across y's heading (rel.surface_gap of y and x, lateral component zero: x's body overlaps the strip y's body sweeps along its heading). Precedence is read on the order in which the two bodies take the place where their paths meet, never on how much either slows nor on whether x is moving: x's own slowing, or its coming to rest, does not show that it granted precedence while its body goes or stands in y's path ahead of y, and y's braking or stopping short of x's path is y made to grant precedence to x, whatever clearance the braking leaves. A halt grants precedence only where it keeps x out of y's path ahead of y. The centre projection only establishes that the danger arose; it is never read alone: a crossing in which x keeps out of y's path ahead of y, or one whose velocities never projected the centres within the centre distance, is no failure. x at rest within j out of y's path ahead of y, or slowing or going on beside y's path, out of y's path ahead of y, while y passes without touching it, grants precedence."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_250_2
