/-
  NRS_484B_560_7a — NRS-484B-560-7a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (boilerplate): 7.
    g2 (subject): It is unlawful for the driver of any vehicle:
    g3 (boilerplate): (a)
    g4 (trigger): When crossing at grade any track or tracks of a railroad,
    g5 (obligation): to fail to completely cross the track or tracks without stopping
    g6 (condition): due to insufficient:
    g7 (condition): (1) Space for the vehicle on the opposite side of the railroad crossing; or
    g8 (condition): (2) Undercarriage clearance of the vehicle; or
    g9 (boilerplate): 8.
    g10 (boilerplate): As used in this section, “completely cross” means
    g11 (definitional): to travel across a railroad track or tracks in such a manner that the trailing end of the vehicle is 15 feet or more past the nearest rail of the railroad track or tracks.

  Elements (span → atoms, derived):
    g2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    g4: atoms ['rel.occupies', 'st.railway_crossing', 'st.railway_track'], derived []
    g5: atoms ['rel.occupies', 'st.railway_track', 'st.travel_region', 'prim.region_gap_along', 'prim.region_offset_along'], derived ['drv.motion.at_rest']
    g6: atoms [], derived ['drv.motion.at_rest']
    g7: atoms ['rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    g8: atoms ['ru.disabled'], derived []
    g11: atoms ['prim.region_gap_along', 'prim.region_offset_along', 'st.railway_track'], derived []

  How each is written:
    g2  `clsS`: ru_aggregate s "DEF-NRS-484A-320::vehicle".
    g4  `onCrossing`: s occupies a region of kind railway_crossing whose kind is railroad
        (rel_occupies, st_railway_crossing_kind).
    g5/g11 `trackBehindShort s t`: some travel region c that s occupies (the carrier, kind
        travel_region) has t behind s's reference point along c's direction
        (prim_region_offset_along < 0) and the gap between s's body and t along c
        (prim_region_gap_along) below 15 ft (Units.feet 15, the literal of g11). Several carriers:
        an existential, so complete crossing holds only where it holds along every one.
    g4/g5 `crossingTrack s t`: t is a railroad track (st_railway_track_kind) and
        `since (trackBehindShort s t) (rel_occupies s t)`: s occupies t now, or occupied it at an
        earlier observation and has had t behind it short of 15 ft at every observation since. This
        is at once the selection of the track being crossed and "not completely crossed" (at the
        judged observation s occupies t or has it behind short of 15 ft).
        The record's "s overlapping a crossing or track at every observation since" is not a separate
        disjunct of the `since`: with s on t it is the `since`'s own anchor, and a later observation
        on which s is on a crossing or another track with t neither occupied nor behind short of
        15 ft can be followed by "not completely crossed t" only if s reverses onto t; the gate
        found those leaves vacuous (gate run 1). Likewise a railroad track s occupies now is
        `crossingTrack` itself, so it is not repeated as a disjunct of the applicability.
    Applicability: `onCrossing` or some railway track t with `crossingTrack s t`.
    Obligation: s not at rest (drv_motion_at_rest, p.halt_speed_tolerance), or neither cause shown,
        or no railroad track t with `crossingTrack s t` (the applicability's selection restated, 3c,
        which is also the track not completely crossed).
    g6/g7 cause (space): some road user r other than s in s's path ahead
        (drv_interaction_in_path_ahead s r) with rel_surface_gap (the distance read) at most
        p.queue_standstill_gap.
    g8 cause (clearance): ru_disabled s.

  Literals the text states (each written through its Units constructor):
    g11: 15 ft — 15 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_560_7a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-- g11: "15 feet or more past the nearest rail". -/
def completeCrossDistance : Term := .lit (Units.feet 15) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- g4: s's footprint overlaps a railroad level crossing. -/
def onCrossing : Formula :=
  .existsRegion (.lit "railway_crossing") "x"
    (.and (.atom "rel_occupies" [vS, .var "x"] [])
          (.atom "st_railway_crossing_kind" [.var "x", .lit "railroad"] []))

/-- g5/g11: track `t` lies behind s along some carrier c s occupies, with the gap between s's body
    and t along c below 15 ft: the trailing end not yet 15 ft past the nearest rail. -/
def trackBehindShort (t : String) : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.and (.cmp (.quantity "prim_region_offset_along" [vS, .var t, .var "c"] []) .lt zeroMetres)
            (.cmp (.quantity "prim_region_gap_along" [vS, .var t, .var "c"] []) .lt completeCrossDistance)))

/-- g4/g5: s is crossing railroad track `t` at grade and has not completely crossed it: s occupies
    t now, or occupied it at an earlier observation and at every observation since has had t behind
    it along a carrier it occupies with the gap below 15 ft. -/
def crossingTrack (t : String) : Formula :=
  .and (.atom "st_railway_track_kind" [.var t, .lit "railroad"] [])
    (.since (trackBehindShort t) (.atom "rel_occupies" [vS, .var t] []))

/-- g6–g8: the causes, read through their outcomes. -/
def cause : Formula :=
  .or
    (.existsUser "r"
      (.and (.not (.same vS (.var "r")))
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "r"] [])
              (.cmp (.measure "rel_surface_gap" [vS, .var "r"]) .le pQueueStandstillGap))))
    (.atom "ru_disabled" [vS] [])

/-- Applicability: g4 (trigger): When crossing at grade any track or tracks of a railroad. -/
def applicability : Formula :=
  .or onCrossing (.existsRegion (.lit "railway_track") "t" (crossingTrack "t"))

/-- Obligation: g5 (obligation): to fail to completely cross the track or tracks without stopping,
    g6–g8 its causes. -/
def obligation : Formula :=
  .not
    (.and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.and cause
        (.existsRegion (.lit "railway_track") "t" (crossingTrack "t"))))

def rule : Rule :=
  { id := "NRS_484B_560_7a"
    laws := ["NRS-484B-560-7a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_560_7a
