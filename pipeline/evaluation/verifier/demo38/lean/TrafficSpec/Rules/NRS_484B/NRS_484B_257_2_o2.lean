/-
  NRS_484B_257_2_o2 — NRS-484B-257-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (exception): Except when traffic is being controlled by a police officer or a traffic-control signal:
    f2 (subject): The driver of a vehicle
    f3 (sibling): shall stop in obedience to a stop sign or yield in compliance with a yield sign,
    f4 (sibling): in compliance with the manner prescribed in subsection 1 [NRS-484B-257-1],
    f5 (condition): prior to entering an intersection
    f6 (trigger): if a stop sign or a yield sign is erected at one or more entrances thereto
    f7 (condition): although not a part of a through highway
    g1 (standard): and shall proceed cautiously,
    g2 (obligation): yielding
    g3 (condition): to vehicles not so obligated to stop or yield
    g4 (condition): and which are within the intersection
    g5 (condition): or approaching so closely
    g6 (standard): as to constitute an immediate hazard
    g7 (condition): during the time such driver is moving across or within the intersection.

  How each span is written:
    f2: the class of `ego` is `ru_aggregate ego DEF-NRS-484A-320::vehicle`.
    f5, f6, g7 (`egoIn I`): ego occupies the intersection I (a region of kind `intersection`)
      continuously since its latest entry into I (`since (rel_occupies ego I) (drv_position_enters_region
      ego I ∧ …)`); at that entry, some carrier c (a region of kind `lane` or `roadway`) entering I
      (`st_lane_enters c I`) that ego occupied at the observation before the entry (`occBefore`) is
      governed (`dev_governs`) by a device of kind `stop_sign` or `yield_sign`.
      "occupied at the observation before" is written exactly with `rises`: not on c now and on c
      before (`rises ¬occ`), or on c now and not newly (`occ ∧ ¬rises occ`).
    f1 (lifts_duty, negated in the applicability; and, because it speaks of the selected
      intersection, again for each intersection in the obligation, rule 3c): ego is traffic
      (`ru_aggregate ego DEF-NRS-484A-285::traffic`) and some device controls I: it governs I itself,
      or governs a carrier entering I that ego occupies at the judged observation; the device is a
      `human_direction` of role `police_officer`, or a `traffic_signal` that is not inoperative
      (`dev_inoperative`) and does not show `dark` (`dev_traffic_signal_shows`).
    g3 (`notObligated v I`): for every carrier c2 entering I that v occupies now, or occupied at the
      observation before its latest entry into I (the same `since`/`enters_region`/`occBefore`
      shape), no stop sign or yield sign governs c2.
    g4: `rel_occupies v I`.  g5/g6: v occupies a carrier entering I and is an immediate hazard:
      `prim_closest_approach_within ego v [horizon]` and `prim_closest_approach_distance ego v
      [horizon] < clearance`.
    owed v I: v a vehicle (`ru_aggregate v DEF-NRS-484A-320::vehicle`), not ego, not so obligated,
      and (within I, or approaching so closely).
    g1/g2 (obligation): for every intersection I selected as in the applicability (the whole
      selection repeated, f1 included) and every vehicle v owed precedence there, ego is at rest
      (`drv_motion_at_rest ego [p.speed_resolution]`) or is not in conflict with v (not both the
      closest approach within the horizon and its centre distance below the clearance).
    f7: residue (the node's).

  Choices the text did not dictate:
    - f1 "the subject's carrier" is read as the record states it: a carrier entering I that ego
      occupies at the judged observation; once ego's footprint has left its approach, only a device
      governing I itself controls it.
    - The carrier quantifiers range over the two kinds the node claims, `lane` and `roadway`
      (existential: either kind; universal: both kinds).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_2_o2

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pRightOfWayClearance : Term := .param "p.right_of_way_clearance"
def pRightOfWayHorizon : Term := .param "p.right_of_way_horizon"
def pSpeedResolution : Term := .param "p.speed_resolution"

def zeroMetres : Term := .lit Q.zero .metre

def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggTraffic : String := "DEF-NRS-484A-285::traffic"

/-- A road user's footprint overlaps a region. -/
def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []

/-- Carrier `c` is an approach to intersection `i`. -/
def entersLane (c i : String) : Formula := .atom "st_lane_enters" [.var c, .var i] []

/-- Device `d` governs region `r`. -/
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []

/-- Some carrier (a lane or a roadway) `c` with φ. -/
def existsCarrier (c : String) (φ : Formula) : Formula :=
  .or (.existsRegion (.lit "lane") c φ) (.existsRegion (.lit "roadway") c φ)

/-- Every carrier (a lane or a roadway) `c` has φ. -/
def forallCarrier (c : String) (φ : Formula) : Formula :=
  .and (.forallRegion (.lit "lane") c φ) (.forallRegion (.lit "roadway") c φ)

/-- `x` occupied `c` at the observation before this one. -/
def occBefore (x c : String) : Formula :=
  .or (.rises (.not (occ x c))) (.and (occ x c) (.not (.rises (occ x c))))

/-- A stop sign or a yield sign governs carrier `c` (f6, g3). -/
def signGoverns (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "dStop" (governs "dStop" c))
      (.existsDevice (.lit "yield_sign") "dYield" (governs "dYield" c))

def entersRegion (x r : String) : Formula := .derived "drv_position_enters_region" [.var x, .var r] []

/-- f5, f6, g7: ego within `i` continuously since its latest entry, made from a carrier entering `i`
    that a stop sign or a yield sign governed at that entry. -/
def egoIn (i : String) : Formula :=
  .since (occ "ego" i)
    (.and (entersRegion "ego" i)
      (existsCarrier "c" (.and (entersLane "c" i) (.and (occBefore "ego" "c") (signGoverns "c")))))

/-- f1: device `d` controls traffic at `i`: it governs `i`, or ego's carrier entering `i`. -/
def controls (d i : String) : Formula :=
  .or (governs d i)
      (existsCarrier "cE" (.and (entersLane "cE" i) (.and (occ "ego" "cE") (governs d "cE"))))

/-- f1: traffic at `i` is being controlled by a police officer or a traffic-control signal. -/
def controlled (i : String) : Formula :=
  .and (.atom "ru_aggregate" [vEgo, .lit aggTraffic] [])
    (.or
      (.existsDevice (.lit "human_direction") "dP"
        (.and (.atom "dev_human_direction_role" [.var "dP", .lit "police_officer"] []) (controls "dP" i)))
      (.existsDevice (.lit "traffic_signal") "dS"
        (.and (controls "dS" i)
          (.and (.not (.atom "dev_inoperative" [.var "dS"] []))
                (.not (.atom "dev_traffic_signal_shows" [.var "dS", .lit "dark"] []))))))

/-- g3: no stop sign or yield sign governs the carrier entering `i` that `v` occupies, or occupied
    at the observation before its latest entry into `i`. -/
def notObligated (v i : String) : Formula :=
  forallCarrier "c2"
    (.implies
      (.and (entersLane "c2" i)
        (.or (occ v "c2") (.since (occ v i) (.and (entersRegion v i) (occBefore v "c2")))))
      (.not (signGoverns "c2")))

/-- g1, g6: the time-to-collision conflict criterion between ego and `v`. -/
def conflict (v : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [vEgo, .var v] [pRightOfWayHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vEgo, .var v] [pRightOfWayHorizon]) .lt pRightOfWayClearance)

/-- g3–g6: vehicle `v` is owed precedence at `i`. -/
def owed (v i : String) : Formula :=
  .and (.atom "ru_aggregate" [.var v, .lit aggVehicle] [])
    (.and (.not (.same (.var v) vEgo))
      (.and (notObligated v i)
        (.or (occ v i)
             (.and (existsCarrier "c3" (.and (entersLane "c3" i) (occ v "c3"))) (conflict v)))))

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit aggVehicle] []

/-- Applicability: ego within an intersection it entered from a sign-controlled approach, traffic
    not controlled by a police officer or a traffic-control signal, and some vehicle owed precedence. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "I"
    (.and (egoIn "I") (.and (.not (controlled "I")) (.existsUser "v" (owed "v" "I"))))

/-- Obligation: at every such intersection, for every vehicle owed precedence, ego at rest or not in
    conflict with it. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "I"
    (.implies (.and (egoIn "I") (.not (controlled "I")))
      (.forallUser "v"
        (.implies (owed "v" "I")
          (.or (.derived "drv_motion_at_rest" [vEgo] [pSpeedResolution]) (.not (conflict "v"))))))

def rule : Rule :=
  { id := "NRS_484B_257_2_o2"
    laws := ["NRS-484B-257-2"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "proceed cautiously, yielding: the danger of a crash that giving precedence avoids"
          concepts := ["drv.motion.at_rest", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.right_of_way_horizon", "p.right_of_way_clearance", "p.speed_resolution"]
          convention := "Time-to-collision conflict criterion of the traffic conflict technique: the subject proceeds cautiously where it is at rest at every observation at which, under constant velocities, its centre and that of a vehicle owed precedence reach their closest approach within the horizon (prim.closest_approach_within) at a centre distance below the clearance (prim.closest_approach_distance); direction, speed and proximity enter through the velocities and positions read."
          surrogate := false }
      , { standard := "approaching so closely as to constitute an immediate hazard"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.right_of_way_horizon", "p.right_of_way_clearance"]
          convention := "The same time-to-collision conflict criterion: an approaching vehicle is an immediate hazard where, under constant velocities, its centre and the subject's reach their closest approach within the horizon at a centre distance below the clearance."
          surrogate := false } ]
    residues := ["\"although not a part of a through highway\" states that the duty holds even where the intersection is no part of a through highway; it holds equally where it is, so the duty is the same whether or not the words hold."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_257_2_o2
