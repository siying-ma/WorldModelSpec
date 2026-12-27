/-
  LVMC_11_46_030_o1 — LVMC-11-46-030

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    v1 (subject): It shall be unlawful for any person driving or operating, propelling or causing to be propelled, any vehicle
    v2 (obligation): to fail to stop
    v3 (condition): not less than fifty feet from the nearest side of
    v4 (condition): a school pedestrian lane
    v5 (condition): where any signal device, flagman or other person is stationed
    v6 (condition): giving warning that children are about to cross or are crossing
    v7 (condition): the street
    v8 (boilerplate): and
    v9 (sibling): it is further declared unlawful to proceed
    v10 (sibling): until such signal has stopped, raised, or been removed
    v11 (sibling): or the flagman or person stationed at such pedestrian lane has given a signal to go
    v12 (sibling): or has left the locality

  Elements (span → atoms, derived):
    v1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    v2: atoms [], derived ['drv.motion.at_rest']
    v3: atoms ['st.region_geometry'], derived []
    v4: atoms ['st.crosswalk', 'st.on_way', 'st.highway', 'prim.region_offset_along', 'rel.occupies', 'st.travel_region', 'st.lane'], derived []
    v5: atoms ['dev.crossing_warning_signal', 'dev.human_direction', 'dev.governs'], derived []
    v6: atoms ['dev.crossing_warning_signal', 'dev.human_direction'], derived []

  Literals the text states (each written through its Units constructor):
    v3: 50 ft — fifty feet

  How each span is written:
    v1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the class of s).
    v4: crosswalk k (a `crosswalk` quantifier) is the nearest ahead of s along carrier c: some
        `highway` h with `st_on_way c h` and `st_on_way k h`, `prim_region_offset_along s k c > 0`,
        and no crosswalk k2 on h at a positive offset smaller than k's. The carrier c is a `lane` s
        occupies (`rel_occupies`), or, only where s occupies no lane, a `travel_region` s occupies.
    v5, v6: a `crossing_warning_signal` device governing c (`dev_governs`) whose `active` is true,
        or a `human_direction` device governing c with role flagger / school_crossing_guard /
        police_officer and indication stop.
    v3: `st_region_geometry_distance s k` against the literal fifty feet (`Units.feet 50`).
    v7: `asm.within_city_limits` in the applicability.
    v2: `drv_motion_at_rest s p.halt_speed_tolerance`.
  The event (applicability, for some crosswalk k): the warning is given for k (through some carrier
  as above) and `rises (distance < 50 ft)`: below fifty feet here, at least fifty feet at the
  observation before.
  The obligation, for every crosswalk k at which the event occurs: at the observation before the
  event, `since (W) (at_rest ∧ W)` holds, W = warning given for k ∧ distance ≥ 50 ft. This ends the
  search exactly at the latest observation without the warning for k, or at the previous event
  (an earlier event needs a distance below 50 ft with the warning given, which W excludes; and any
  drop below 50 ft from a W-observation while the warning holds is such an event). `since` reads
  only the recording, so a search reaching its first observation without the act finds none.
  "At the observation before" is `rises (not S)`: at the event S is false (distance below 50 ft),
  so `rises (not S)` is S at the previous observation. The duty per carrier collapses to the duty
  per crosswalk: two carriers selecting the same k give the same event and search; every k with
  an event is judged (`forallRegion`), so the rule is violated where violated for any.
  Choice left open: the search's "warning was given for k" is read through any carrier s occupies
  (lanes first), the same reading the event uses, not tied to the carrier of the event.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_46_030_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The literal the text states (v3): fifty feet. -/
def fiftyFeet : Term := .lit (Units.feet 50) .metre

def v (n : String) : Arg := .var n

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- v5, v6: a device stationed for carrier `c` giving warning — an active crossing warning signal
    governing `c`, or a person directing traffic (flagger, school crossing guard or police officer)
    governing `c` and showing stop. -/
def warningOn (c : String) : Formula :=
  .or
    (.existsDevice (.lit "crossing_warning_signal") "d"
      (.and (.atom "dev_governs" [v "d", v c] [])
            (.atom "dev_crossing_warning_signal_active" [v "d"] [])))
    (.existsDevice (.lit "human_direction") "d"
      (.and (.atom "dev_governs" [v "d", v c] [])
        (.and (.or (.atom "dev_human_direction_role" [v "d", .lit "flagger"] [])
                (.or (.atom "dev_human_direction_role" [v "d", .lit "school_crossing_guard"] [])
                     (.atom "dev_human_direction_role" [v "d", .lit "police_officer"] [])))
              (.atom "dev_human_direction_indication" [v "d", .lit "stop"] []))))

/-- s's signed offset to crosswalk `k` along carrier `c`'s designated direction. -/
def offsetAlong (k c : String) : Term := .quantity "prim_region_offset_along" [vS, v k, v c] []

/-- v4: `k` is the nearest crosswalk ahead of s along `c`, lying on the highway `c` lies on. -/
def nearestAhead (k c : String) : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "st_on_way" [v c, v "h"] [])
      (.and (.atom "st_on_way" [v k, v "h"] [])
        (.and (.cmp (offsetAlong k c) .gt zeroMetres)
          (.not (.existsRegion (.lit "crosswalk") "k2"
            (.and (.atom "st_on_way" [v "k2", v "h"] [])
              (.and (.cmp (offsetAlong "k2" c) .gt zeroMetres)
                    (.cmp (offsetAlong "k2" c) .lt (offsetAlong k c)))))))))

/-- The warning given for crosswalk `k` through carrier `c`. -/
def givenVia (k c : String) : Formula := .and (warningOn c) (nearestAhead k c)

/-- The warning given for crosswalk `k`: through a carrier s's footprint overlaps, lanes first
    (a lane s occupies; any other travel region only where s occupies no lane). -/
def warnedFor (k : String) : Formula :=
  .or
    (.existsRegion (.lit "lane") "c"
      (.and (.atom "rel_occupies" [vS, v "c"] []) (givenVia k "c")))
    (.and
      (.not (.existsRegion (.lit "lane") "l" (.atom "rel_occupies" [vS, v "l"] [])))
      (.existsRegion (.lit "travel_region") "c"
        (.and (.atom "rel_occupies" [vS, v "c"] []) (givenVia k "c"))))

/-- v3: s's body below the literal fifty feet from `k`. -/
def within50 (k : String) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, v k]) .lt fiftyFeet

/-- The warning given for `k` and s's body at least fifty feet from `k`. -/
def warnedFar (k : String) : Formula := .and (warnedFor k) (.not (within50 k))

/-- The event: the warning given for `k` and s's body below fifty feet from `k`, having been at
    least fifty feet at the observation before. -/
def event (k : String) : Formula := .and (warnedFor k) (.rises (within50 k))

/-- The act found in the bounded search, read at the observation before the event: s at rest while
    the warning was given for `k` and its body at least fifty feet from `k`, at an observation from
    which, up to the observation before the event, the warning was given for `k` and s stayed at
    least fifty feet from `k` (so no observation without the warning and no earlier event lies
    between). -/
def halted (k : String) : Formula :=
  .since (warnedFar k)
    (.and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]) (warnedFar k))

/-- Applicability: v3 (condition): not less than fifty feet from the nearest side of; v4 (condition): a school pedestrian lane; v5 (condition): where any signal device, flagman or other person is stationed; v6 (condition): giving warning that children are about to cross or are crossing; v7 (condition): the street -/
def applicability : Formula :=
  .and (.asm "asm.within_city_limits")
    (.existsRegion (.lit "crosswalk") "k" (event "k"))

/-- Obligation: v2 (obligation): to fail to stop. For every crosswalk for which the event occurs
    here, the halt is found: `halted k` held at the previous observation. At the event `halted k`
    is false (the body is within fifty feet), so `rises (not (halted k))` is exactly `halted k` at
    the observation before. -/
def obligation : Formula :=
  .forallRegion (.lit "crosswalk") "k"
    (.implies (event "k") (.rises (.not (halted "k"))))

def rule : Rule :=
  { id := "LVMC_11_46_030_o1"
    laws := ["LVMC-11-46-030"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_46_030_o1
