/-
  LVMC_11_18_020 — LVMC-11-18-020

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (definitional): The City Traffic Engineer is authorized to mark and maintain with yellow paint or road buttons crosswalks approximately twelve feet in width at intersections in the vicinity of schools where in the opinion of the City Traffic Engineer crossing the roadway by schoolchildren is unsafe.
    c2 (definitional): The City Traffic Engineer, if necessary, is further authorized to mark and maintain with a distinguishing color or road buttons upon the pavement or by signs erected along the curb in a conspicuous manner, the words "School-Xing," not less than one hundred feet in advance of each crosswalk established
    c3 (boilerplate): and
    c4 (subject): it shall be unlawful for the operator of any vehicle
    c5 (obligation): to drive into a crosswalk
    c6 (condition): where there is displayed a sign with the words "School-Xing,"
    c7 (condition): when there is in the crosswalk
    c8 (condition): upon the side of the roadway on which said vehicle is coming
    c9 (condition): any person
    c10 (condition): attempting to cross
    c11 (condition): the street

  Elements (span → atoms, derived):
    c1: atoms ['st.crosswalk', 'st.entrance_of', 'st.intersection'], derived []
    c2: atoms ['dev.zone_sign', 'dev.governs'], derived []
    c4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c5: atoms ['rel.occupies', 'st.crosswalk'], derived ['drv.position.enters_region']
    c6: atoms ['dev.zone_sign', 'dev.governs', 'rel.occupies', 'st.entrance_of', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    c7: atoms ['rel.occupies', 'st.crosswalk'], derived []
    c8: atoms ['rel.bearing', 'prim.region_lateral_offset', 'st.centre_line', 'st.on_way', 'st.highway', 'st.one_way_roadway'], derived []
    c9: atoms ['ru.pedestrian', 'ru.child', 'ru.pedestrian_with_white_cane_or_guide_animal', 'ru.bicycle', 'ru.electric_bicycle', 'ru.electric_scooter'], derived []
    c10: atoms ['rel.occupies', 'st.crosswalk'], derived []

  How each is written:
    c4: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the binder's class.
    c1/c6: an intersection x (`st_intersection` as the quantifier kind); an approach carrier c that
      s occupies (`rel_occupies`) and that enters x (`st_lane_enters`), taken a lane first
      (quantifier kind `lane`) and another travel region (kind `travel_region`) only where no lane
      s occupies enters x; a zone sign d (kind `zone_sign`) of kind `school_crossing`, not an end
      sign (`dev_zone_sign_kind`, `dev_zone_sign_end`), governing c (`dev_governs`); a crosswalk k
      (`st_crosswalk`) marking c's entrance (`st_entrance_of k c`). The applicability asks that such
      a carrier, sign and crosswalk exist (and `asm.within_city_limits`, c11); the obligation
      repeats the whole selection universally, so the duty is owed through every approach carrier
      and every crosswalk so selected.
    c5: `drv_position_enters_region s k` (the concept, called, not re-implemented).
    c7/c9/c10: some road user p other than s, of one of the six classes of c9 (each its own atom),
      whose footprint overlaps k (`rel_occupies p k`) at the observation of entry.
    c8: the way h (`highway` quantifier kind) c lies on (`st_on_way c h`). p is on s's side where a
      one-way roadway w lies on h and s occupies it (`one_way_roadway` kind, `st_on_way w h`,
      `rel_occupies s w`: c lies on that roadway), or some centre line l lying on h
      (`centre_line` kind, `st_on_way l h`) has a signed lateral offset o from s
      (`prim_region_lateral_offset s l`) that the lateral component b of p's bearing from s
      (`rel_bearing s p`, component "y" = lateral) does not pass: b and o of strictly opposite
      sign, or |b| ≤ |o|. Where neither a one-way roadway nor a centre line is recorded on h, the
      side is undefined (`definedWhen`), so the verdict is unknown wherever it would turn on it.
    Choices the record left open (written as the record states them, so no narrowing):
      - "c lies on a one-way roadway" has no carrier-to-roadway relation among the claimed atoms; it
        is written as a one-way roadway lying on the way c lies on that s occupies.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_18_020

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

def occ (a r : String) : Formula := .atom "rel_occupies" [.var a, .var r] []

def entersX (c : String) : Formula := .atom "st_lane_enters" [.var c, .var "x"] []

/-- No lane s occupies enters x. -/
def noLaneEnters : Formula :=
  .not (.existsRegion (.lit "lane") "c0" (.and (occ "s" "c0") (entersX "c0")))

/-- Some approach carrier c of s into x (a lane first; another travel region only where no lane s
    occupies enters x) satisfies `body`. -/
def someApproach (body : Formula) : Formula :=
  .or (.existsRegion (.lit "lane") "c" (.and (.and (occ "s" "c") (entersX "c")) body))
      (.existsRegion (.lit "travel_region") "c"
        (.and (.and (.and (occ "s" "c") (entersX "c")) noLaneEnters) body))

/-- Every approach carrier c of s into x satisfies `body`. -/
def everyApproach (body : Formula) : Formula :=
  .and (.forallRegion (.lit "lane") "c" (.implies (.and (occ "s" "c") (entersX "c")) body))
       (.forallRegion (.lit "travel_region") "c"
         (.implies (.and (.and (occ "s" "c") (entersX "c")) noLaneEnters) body))

/-- c6: a "School-Xing" zone sign (kind school_crossing, not an end sign) governs carrier c. -/
def schoolSign : Formula :=
  .existsDevice (.lit "zone_sign") "d"
    (.and (.atom "dev_governs" [.var "d", .var "c"] [])
      (.and (.atom "dev_zone_sign_kind" [.var "d", .lit "school_crossing"] [])
            (.not (.atom "dev_zone_sign_end" [.var "d"] []))))

/-- c1/c6: crosswalk k marks c's entrance. -/
def marks : Formula := .atom "st_entrance_of" [.var "k", .var "c"] []

/-- c9: a person on foot, or riding a device the vehicle definition leaves out. -/
def personClass : Formula :=
  .or (.atom "ru_pedestrian" [.var "p"] [])
  (.or (.atom "ru_child" [.var "p"] [])
  (.or (.atom "ru_pedestrian_with_white_cane_or_guide_animal" [.var "p"] [])
  (.or (.atom "ru_bicycle" [.var "p"] [])
  (.or (.atom "ru_electric_bicycle" [.var "p"] [])
       (.atom "ru_electric_scooter" [.var "p"] [])))))

/-- c8: the lateral component of p's bearing from s. -/
def bearingLat : Term := .measure "rel_bearing" [vS, .var "p", .lit "y"]

/-- c8: the signed lateral offset of centre line l from s. -/
def offsetL : Term := .quantity "prim_region_lateral_offset" [vS, .var "l"] []

/-- c8: p's bearing does not pass the centre line's offset: opposite sign, or no greater magnitude. -/
def notBeyond : Formula :=
  .or (.and (.cmp bearingLat .lt zeroMetres) (.cmp offsetL .gt zeroMetres))
  (.or (.and (.cmp bearingLat .gt zeroMetres) (.cmp offsetL .lt zeroMetres))
       (.cmp (.abs bearingLat) .le (.abs offsetL)))

/-- c8: a one-way roadway lying on way h, which s occupies. -/
def oneWay : Formula :=
  .existsRegion (.lit "one_way_roadway") "w"
    (.and (.atom "st_on_way" [.var "w", .var "h"] []) (occ "s" "w"))

/-- c8: some centre line lies on way h. -/
def centreRecorded : Formula :=
  .existsRegion (.lit "centre_line") "l" (.atom "st_on_way" [.var "l", .var "h"] [])

/-- c8: p is upon the side of the roadway on which s is coming. -/
def onSide : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "st_on_way" [.var "c", .var "h"] [])
      (.definedWhen (.or oneWay centreRecorded)
        (.or oneWay
          (.existsRegion (.lit "centre_line") "l"
            (.and (.atom "st_on_way" [.var "l", .var "h"] []) notBeyond)))))

/-- c7–c10: some person other than s in crosswalk k, on s's side. -/
def personInK : Formula :=
  .existsUser "p"
    (.and (.not (.same (.var "p") vS))
      (.and personClass (.and (occ "p" "k") onSide)))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: c6 the signed approach and its crosswalk; c11 the street (assumption). -/
def applicability : Formula :=
  .and (.asm "asm.within_city_limits")
    (.existsRegion (.lit "intersection") "x"
      (someApproach
        (.and schoolSign (.existsRegion (.lit "crosswalk") "k" marks))))

/-- Obligation: c5 s does not drive into such a crosswalk while a person is in it on s's side. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (everyApproach
      (.implies schoolSign
        (.forallRegion (.lit "crosswalk") "k"
          (.implies marks
            (.not (.and (.derived "drv_position_enters_region" [vS, .var "k"] []) personInK))))))

def rule : Rule :=
  { id := "LVMC_11_18_020"
    laws := ["LVMC-11-18-020"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_18_020
