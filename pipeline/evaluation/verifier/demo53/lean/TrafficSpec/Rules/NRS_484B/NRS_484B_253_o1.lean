/-
  NRS_484B_253_o1 — NRS-484B-253

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): The driver of a vehicle
    s2 (trigger): within an intersection
    s3 (trigger): intending to turn to the left
    s4 (obligation): shall yield the right-of-way to any vehicle
    s5 (condition): approaching from the opposite direction which is within the intersection
    s6 (standard): or so close thereto as to constitute an immediate hazard,
    s7 (sibling): but such driver, having so yielded
    s8 (sibling): and having given a signal when and as required,
    s9 (exception): may make such left turn
    s10 (sibling): and the drivers of all other vehicles approaching the intersection from the opposite direction
    s11 (sibling): shall yield the right-of-way to the vehicle making the left turn.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region', 'st.lane'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'rel.contact'], derived ['drv.motion.halted', 'drv.motion.yawing_left']
    s5: atoms ['st.lane_direction', 'st.lane_enters', 'rel.occupies', 'st.intersection', 'st.travel_region', 'st.lane'], derived []

  How each is written:
    s1: x's class is `ru_aggregate x "DEF-NRS-484A-320::vehicle"`; so is every y's (s4 'any vehicle').
    s2: some intersection j (`existsRegion "intersection"`) that x occupies now and has at every
        observation since it occupied an approach carrier c1 of j (`since`, rel_occupies,
        st_lane_enters). Carriers are taken lanes first: c1 ranges over lanes that enter j, or
        over travel regions that enter j at an observation where x occupied no lane entering j.
        A travel region so taken is not j itself (`not (same c j)`): st.lane_enters admits as a
        carrier only a lane, roadway, one-way roadway, shoulder or bicycle lane or path, and the
        adapter records no entrance on an intersection, so j as its own carrier would only ever
        be unknown. The same holds for y's carrier c2.
    s3: `intent "int.turn_left" x j`, read at the judged observation.
    s5: some road user y, not x, of the aggregate, with an approach carrier c2 of j (lanes first,
        as for c1) whose designated direction is opposed to c1's: the dot product of the two
        normalised st_lane_direction vectors below −p.same_direction_tolerance. y is "within the
        intersection" where it occupies j now and at every observation since it occupied c2.
    s6: or y occupies c2 now and its closest approach to x under constant velocities falls within
        p.yield_conflict_horizon (prim_closest_approach_within) at a centre distance below
        p.yield_conflict_centre_distance (prim_closest_approach_distance).
    s4: the obligation negates the applicability's whole selection (j, c1, y) conjoined with x
        occupying j, not at rest (drv_motion_halted with p.speed_resolution), its heading turning
        to the left (drv_motion_yawing_left with p.yaw_rate_resolution: proceeding with the left
        turn s9 permits only once x has yielded), in the s6 projected conflict with that y, and
        staying not at rest up to the first observation at which the projected conflict no longer
        holds or the bodies of x and y touch (rel_contact): the strong `until` (not halted) (not
        conflict, or contact), false where neither comes within the trace. Violated where it holds
        for some such y; a halt while the conflict lasts grants precedence; motion that is no left
        turn (yaw rate at most the resolution) takes no precedence.
    s9: the node's residue (meets_duty, changes no verdict of this node): no formula.
  No choice beyond the record's: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_253_o1

/-- The binders, as arguments (order and names are the node's). -/
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pSameDirectionTolerance : Term := .param "p.same_direction_tolerance"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pYawRateResolution : Term := .param "p.yaw_rate_resolution"
def pYieldConflictCentreDistance : Term := .param "p.yield_conflict_centre_distance"
def pYieldConflictHorizon : Term := .param "p.yield_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- The aggregate the node admits for "vehicle" (s1, s4). -/
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"

def and3 (a b c : Formula) : Formula := .and a (.and b c)

/-- `u` occupies region `r` (rel.occupies). -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []

/-- Carrier `c` is an approach to intersection `j` (st.lane_enters). -/
def enters (c j : String) : Formula := .atom "st_lane_enters" [.var c, .var j] []

/-- `u` occupies `j` now and has at every observation since it occupied its carrier as `ψ` states. -/
def inSince (u j : String) (ψ : Formula) : Formula := .and (occ u j) (.since (occ u j) ψ)

/-- A travel region taken as an approach carrier is not the intersection j itself: st.lane_enters
    names as carriers only a lane, roadway, one-way roadway, shoulder or bicycle lane or path, and
    no source records an entrance on an intersection, so j as its own carrier is never decided. -/
def notTheIntersection (c : String) : Formula := .not (.same (.var c) (.var "j"))

/-- The lane-first guard: `u` occupies no lane that enters `j`. -/
def noLaneEntering (u j l : String) : Formula :=
  .not (.existsRegion (.lit "lane") l (.and (occ u l) (enters l j)))

/-- s5 'from the opposite direction': the designated directions of the two carriers are opposed,
    their cosine (the dot product of the normalised directions) below −p.same_direction_tolerance. -/
def opposed (c1 c2 : String) : Formula :=
  .cmp (.add (.mul (.measure "st_lane_direction" [.var c1, .lit "x"]) (.measure "st_lane_direction" [.var c2, .lit "x"]))
             (.mul (.measure "st_lane_direction" [.var c1, .lit "y"]) (.measure "st_lane_direction" [.var c2, .lit "y"])))
       .lt (.neg pSameDirectionTolerance)

/-- s6 (operationalization): the closest approach of x and y under constant velocities falls within
    p.yield_conflict_horizon at a centre distance below p.yield_conflict_centre_distance. -/
def hazard : Formula :=
  .and (.derived "prim_closest_approach_within" [vX, .var "y"] [pYieldConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vX, .var "y"] [pYieldConflictHorizon])
             .lt pYieldConflictCentreDistance)

/-- s5: road user `y` approaches `j` from the direction opposite to carrier `c1`, through its own
    approach carrier `c2` (lanes first; another travel region only where y occupies no lane that
    enters j), and either is within j continuously since occupying c2, or occupies c2 so close as
    to constitute an immediate hazard (s6). -/
def yApproaches (c1 : String) : Formula :=
  .or
    (.existsRegion (.lit "lane") "c2"
      (and3 (enters "c2" "j") (opposed c1 "c2")
        (.or (inSince "y" "j" (occ "y" "c2"))
             (.and (occ "y" "c2") hazard))))
    (.existsRegion (.lit "travel_region") "c2"
      (and3 (notTheIntersection "c2") (enters "c2" "j") (.and (opposed c1 "c2")
        (.or (inSince "y" "j" (.and (occ "y" "c2") (noLaneEntering "y" "j" "l2")))
             (and3 (occ "y" "c2") (noLaneEntering "y" "j" "l2") hazard)))))

/-- Some vehicle y other than x approaching as s5/s6 state against x's carrier `c1`, with `extra`
    of the pair. -/
def someOpposing (c1 : String) (extra : Formula) : Formula :=
  .existsUser "y"
    (and3 (.not (.same vX (.var "y")))
          (.atom "ru_aggregate" [.var "y", .lit aggVehicle] [])
          (.and (yApproaches c1) extra))

/-- s2/s3 with s5: x is within intersection j, continuously since its entry from carrier c1 (lanes
    first; another travel region only where x occupied no lane entering j), x declares a left turn
    at j, and some vehicle approaches from the opposite direction (with `extra` of the pair). -/
def selection (extra : Formula) : Formula :=
  .existsRegion (.lit "intersection") "j"
    (and3 (occ "x" "j")
          (.intent "int.turn_left" vX (.var "j"))
          (.or
            (.existsRegion (.lit "lane") "c1"
              (.and (inSince "x" "j" (.and (occ "x" "c1") (enters "c1" "j")))
                    (someOpposing "c1" extra)))
            (.existsRegion (.lit "travel_region") "c1"
              (and3 (notTheIntersection "c1")
                    (inSince "x" "j" (and3 (occ "x" "c1") (enters "c1" "j") (noLaneEntering "x" "j" "l1")))
                    (someOpposing "c1" extra)))))

/-- x is not at rest (drv.motion.halted false). -/
def moving : Formula := .not (.derived "drv_motion_halted" [vX] [pSpeedResolution])

/-- x's heading is turning to the left (drv.motion.yawing_left): x proceeds with its left turn. -/
def yawingLeft : Formula := .derived "drv_motion_yawing_left" [vX] [pYawRateResolution]

/-- s4 'yield the right-of-way' not granted: x moves within j (not at rest) with its heading turning
    to the left while its projected closest approach to y is a conflict (s6), and stays in motion
    at every observation up to the first at which that conflict no longer holds or the bodies of x
    and y touch (rel.contact). -/
def notYielding : Formula :=
  and3 (occ "x" "j") moving
    (and3 yawingLeft hazard
      (.until moving (.or (.not hazard) (.atom "rel_contact" [vX, .var "y"] []))))

/-- Class of `x`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsX : Formula := .atom "ru_aggregate" [vX, .lit aggVehicle] []

/-- Applicability: s2 (trigger): within an intersection; s3 (trigger): intending to turn to the left; s5 (condition): approaching from the opposite direction which is within the intersection -/
def applicability : Formula := selection .tt

/-- Obligation: s4 (obligation): shall yield the right-of-way to any vehicle; s6 (standard): or so close thereto as to constitute an immediate hazard,; s9 (exception, meets_duty: beside the duty): may make such left turn
    — for every such j, c1 and y (the applicability's whole selection, repeated), not (x moving
    within j, its heading turning left, into a projected conflict with y and staying in motion
    until it has passed or the bodies touch). s9 is the node's residue: no formula. -/
def obligation : Formula := .not (selection notYielding)

def rule : Rule :=
  { id := "NRS_484B_253_o1"
    laws := ["NRS-484B-253"]
    binders :=
      [ { name := "x", cls := clsX } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.turn_left"]
    facts := []
    operationalizations :=
      [ { standard := "so close thereto as to constitute an immediate hazard"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within", "rel.occupies", "st.lane_enters"]
          params := ["p.yield_conflict_horizon", "p.yield_conflict_centre_distance"]
          convention := "A vehicle on an approach carrier c2 of j (rel.occupies, st.lane_enters) is so close as to constitute an immediate hazard where its closest approach to x under constant velocities falls within the gap-acceptance horizon p.yield_conflict_horizon at a centre distance below p.yield_conflict_centre_distance (the design-vehicle length): the critical headway of a left turn across an opposing stream."
          surrogate := false } ]
    residues := ["the permission covers a turn made once no vehicle is owed the yield; where no such vehicle is within j or an immediate hazard the duty already holds compliant, so the words change no verdict of this node; they condition NRS_484B_253_o2."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_253_o1
