import TrafficSpec.Core.Foundations.Temporal
import TrafficSpec.Core.Vocab.Primitives
namespace TrafficSpec.Tests.TemporalDisclosure
open TrafficSpec Temporal Units

-- The reviewer's note on time in the rules, checked against the operators over arrays: every
-- clause of the note has a guard below, quoted in the comment above it. Concrete cases pin each
-- clause; part K compares the note, written out as a specification, with the operators on every
-- value combination of short traces.

def vT : R := R.t
def vF : R := R.f
def vU : R := R.u (.absentAtom "a")
def vs (a : Array R) : List Tri := a.toList.map (·.v)

-- every array of length n over true, false, unknown, and of every length up to k
def triVals : List R := [vT, vF, vU]
def arrs : Nat → List (List R)
  | 0 => [[]]
  | n + 1 => (arrs n).flatMap fun xs => triVals.map (· :: xs)
def upTo (k : Nat) : List (Array R) := (List.range (k + 1)).flatMap fun n => (arrs n).map List.toArray
def sameR (a b : R) : Bool := a.v == b.v && a.why == b.why

-- positions in seconds: 0.5 s sampling, a missing position, 1 s sampling
def pos5 : Array (Option Q) := #[some (seconds 0), some (milliseconds 500), some (seconds 1),
                                 some (milliseconds 1500), some (seconds 2)]
def posGap : Array (Option Q) := #[some (seconds 0), none, some (seconds 1), some (milliseconds 1500)]
def pos3 : Array (Option Q) := #[some (seconds 0), some (seconds 1), some (seconds 2)]
def posIrr : Array (Option Q) := #[some (seconds 0), some (milliseconds 400), some (milliseconds 1500), some (seconds 2)]
def posMid : Array (Option Q) := #[some (seconds 0), some (milliseconds 500), none, some (milliseconds 1500)]

def hf (pos : Array (Option Q)) (d : Q) (φ : Array R) : Array R := holdsForAll pos d "holdsFor" .outOfRange φ
def wi (pos : Array (Option Q)) (d : Q) (φ : Array R) : Array R := withinAll pos d "within" .outOfRange φ
def al (pos : Array (Option Q)) (d : Q) (ψ φ : Array R) : Array R := atLastAll pos d "atLast" .outOfRange ψ φ
def uw (pos : Array (Option Q)) (d : Q) (φ ψ : Array R) : Array R := untilWithinAll pos d "untilWithin" .outOfRange φ ψ
def ow (pos : Array (Option Q)) (d : Q) (φ : Array R) : Array R := onceWithinAll pos d "onceWithin" .outOfRange φ

-- ---------------------------------------------------------------------------------------------
-- A. "A formula is judged at each observation of the trace, and only the trace's observations
--    count: nothing before the first or after the last is assumed, and the start or end of the
--    trace alone makes nothing unknown."
-- ---------------------------------------------------------------------------------------------
-- one value per observation
#guard (alwaysAll #[vT, vF, vU]).size = 3 && (eventuallyAll #[vT, vF, vU]).size = 3
#guard (untilAll #[vT, vF, vU] #[vF, vF, vT]).size = 3 && (sinceAll #[vT, vF, vU] #[vF, vF, vT]).size = 3
#guard (hf pos5 (seconds 1) #[vT, vT, vT, vT, vT]).size = 5 && (wi pos5 (seconds 1) #[vT, vT, vT, vT, vT]).size = 5
#guard (al pos5 (seconds 1) #[vT, vT, vT, vT, vT] #[vT, vT, vT, vT, vT]).size = 5
#guard (uw pos5 (seconds 1) #[vT, vT, vT, vT, vT] #[vT, vT, vT, vT, vT]).size = 5
#guard (risesAll #[vT, vF, vU]).size = 3
-- only the trace: a body true at every observation decides ALWAYS, a window that runs to the
-- trace's end is decided by the observations it holds
#guard vs (alwaysAll #[vT, vT]) = [.t, .t]
#guard vs (wi pos5 (seconds 1) #[vF, vF, vF, vF, vF]) = [.f, .f, .f, .f, .f]

-- "Where a value the operator needs is unknown, the operator is unknown wherever that value could
--  have decided it."
-- an unknown before a later false cannot decide ALWAYS; one among trues can
#guard vs (alwaysAll #[vU, vF]) = [.f, .f]
#guard vs (alwaysAll #[vT, vU, vT]) = [.u, .u, .t]
#guard ((alwaysAll #[vT, vU, vT])[0]!).why.contains (.absentAtom "a")
-- an unknown inside a covered, adequate window: decided by a false, undecided among trues
#guard ((hf pos5 (seconds 1) #[vT, vT, vF, vU, vT])[4]!).v = .f
#guard ((hf pos5 (seconds 1) #[vT, vT, vT, vU, vT])[4]!).v = .u

-- ---------------------------------------------------------------------------------------------
-- B. "A window's length is a time, or a distance along the path of the named subject."
--    Track 1 stands still for 1.5 s, then travels 2 m every 0.5 s; positions from the trace by
--    `Primitives.positions` for each measure, the missing-position reason by `missingPos`.
-- ---------------------------------------------------------------------------------------------
def pathRows : List (Option Int) := [some 0, some 0, some 0, some 0, some 2, some 4, some 6, some 8]
def sceneP (k : Nat) (p : Option Int) : Scene :=
  { t := Int.ofNat (k * 500), subject := some 1,
    users := [{ track := 1, kin := { pathLength := p.map metres } }] }
def ctxOf (rows : List (Option Int)) : Primitives.Ctx :=
  Primitives.Ctx.mk' ((List.range rows.length).map fun k => sceneP k (rows[k]?.getD none)) {}
def ctxP : Primitives.Ctx := ctxOf pathRows
def pp : Array (Option Q) := Primitives.positions ctxP Measure.path 1
def tp : Array (Option Q) := Primitives.positions ctxP Measure.time 1
def hfM (m : Measure) (pos : Array (Option Q)) (d : Q) (φ : Array R) : Array R :=
  holdsForAll pos d "holdsFor" (Primitives.missingPos m) φ
def wiM (m : Measure) (pos : Array (Option Q)) (d : Q) (φ : Array R) : Array R :=
  withinAll pos d "within" (Primitives.missingPos m) φ
def allT8 : Array R := Array.replicate 8 vT
#guard pp = #[some (metres 0), some (metres 0), some (metres 0), some (metres 0), some (metres 2),
              some (metres 4), some (metres 6), some (metres 8)]
-- at 1.5 s the trace reaches back 1 s of time but not 4 m of path: less than the length has passed
#guard ((hfM .time tp (seconds 1) allT8)[3]!).v = .t
#guard (hfM .path pp (metres 4) allT8)[3]! = R.f
-- at 6 m the 4 m window behind holds the observations at 2, 4 and 6 m only
#guard ((hfM .path pp (metres 4) allT8)[6]!).v = .t
#guard ((hfM .path pp (metres 4) #[vT, vT, vT, vT, vF, vT, vT, vT])[6]!).v = .f
#guard ((hfM .path pp (metres 4) #[vT, vT, vT, vF, vT, vT, vT, vT])[6]!).v = .t
-- ahead of the start, 4 m of path spans 2.5 s; 1 s of time spans three standing observations
#guard ((wiM .path pp (metres 4) #[vF, vF, vF, vF, vF, vT, vF, vF])[0]!).v = .t
#guard ((wiM .time tp (seconds 1) #[vF, vF, vF, vF, vF, vT, vF, vF])[0]!).v = .f
-- a missing path length is a missing position, with the path's reason
def ppMiss : Array (Option Q) :=
  Primitives.positions (ctxOf [some 0, some 0, none, some 0, some 2, some 4, some 6, some 8]) Measure.path 1
#guard ((hfM .path ppMiss (metres 4) allT8)[3]!).why = [.absentAtom "kin_path_length"]

-- ---------------------------------------------------------------------------------------------
-- C. ALWAYS
-- ---------------------------------------------------------------------------------------------
-- "ALWAYS: the body here and at every later observation. False where the body is false at some
--  observation from here on"
#guard vs (alwaysAll #[vT, vT, vF, vT]) = [.f, .f, .f, .t]
#guard vs (alwaysAll #[vF, vU, vT]) = [.f, .u, .t]
-- "true where it is true at every one; otherwise unknown."
#guard vs (alwaysAll #[vT, vT, vT]) = [.t, .t, .t]
#guard (alwaysAll #[vT])[0]! = R.t
#guard (upTo 4).all fun φ => (List.range φ.size).all fun i =>
  (alwaysAll φ)[i]!.v == (if (φ.toList.drop i).any (·.v == .f) then .f
    else if (φ.toList.drop i).all (·.v == .t) then .t else .u)

-- ---------------------------------------------------------------------------------------------
-- D. EVENTUALLY
-- ---------------------------------------------------------------------------------------------
-- "EVENTUALLY: the body here or at some later observation. True where the body is true at some
--  observation from here on"
#guard vs (eventuallyAll #[vF, vF, vT, vF]) = [.t, .t, .t, .f]
-- "false where it is false at every one; otherwise unknown."
#guard vs (eventuallyAll #[vF, vF, vF]) = [.f, .f, .f]
#guard (eventuallyAll #[vF])[0]! = R.f
#guard (upTo 4).all fun φ => (List.range φ.size).all fun i =>
  (eventuallyAll φ)[i]!.v == (if (φ.toList.drop i).any (·.v == .t) then .t
    else if (φ.toList.drop i).all (·.v == .f) then .f else .u)

-- ---------------------------------------------------------------------------------------------
-- E. UNTIL and SINCE
-- ---------------------------------------------------------------------------------------------
-- "[0] UNTIL [1]: at each observation, [1] OR ([0] AND the UNTIL value at the next observation),
--  using three-valued AND and OR. The value beyond the last observation is false."
def untilAt : List R → List R → R
  | p :: ps, q :: qs => R.or q (R.and p (untilAt ps qs))
  | _, _ => R.f
#guard (upTo 3).all fun φ => (upTo 3).all fun ψ => φ.size != ψ.size ||
  (List.range φ.size).all fun i => sameR (untilAll φ ψ)[i]! (untilAt (φ.toList.drop i) (ψ.toList.drop i))
#guard (untilAll #[vT] #[vF])[0]! = R.f
#guard vs (untilAll #[vT, vT, vT] #[vF, vF, vT]) = [.t, .t, .t]
#guard vs (untilAll #[vF] #[vF]) = [.f]
-- an earlier unknown followed later by both operands false is still unknown
#guard vs (untilAll #[vT, vF] #[vU, vF]) = [.u, .f]
#guard vs (untilAll #[vU, vT, vF] #[vU, vF, vF]) = [.u, .f, .f]
#guard vs (untilAll #[vU, vF] #[vF, vT]) = [.u, .t]
-- three-valued AND: an unknown [0] with a false UNTIL at the next observation and a false [1] is false
#guard vs (untilAll #[vU, vF] #[vF, vF]) = [.f, .f]

-- "[0] SINCE [1]: at each observation, [1] OR ([0] AND the SINCE value at the previous
--  observation), using three-valued AND and OR. The value before the first observation is false."
def sinceAtRev : List R → List R → R
  | p :: ps, q :: qs => R.or q (R.and p (sinceAtRev ps qs))
  | _, _ => R.f
#guard (upTo 3).all fun φ => (upTo 3).all fun ψ => φ.size != ψ.size ||
  (List.range φ.size).all fun i =>
    sameR (sinceAll φ ψ)[i]! (sinceAtRev (φ.toList.take (i + 1)).reverse (ψ.toList.take (i + 1)).reverse)
#guard (sinceAll #[vT] #[vF])[0]! = R.f
#guard vs (sinceAll #[vT, vT, vT] #[vT, vF, vF]) = [.t, .t, .t]
#guard vs (sinceAll #[vF] #[vF]) = [.f]
-- the mirror case: a later unknown preceded by both operands false is still unknown
#guard vs (sinceAll #[vF, vT] #[vF, vU]) = [.f, .u]
#guard vs (sinceAll #[vF, vT, vU] #[vF, vF, vU]) = [.f, .f, .u]

-- ---------------------------------------------------------------------------------------------
-- F. HOLDS_FOR (pos5 with a 1 s window: covered from 1 s on, every window adequate)
-- ---------------------------------------------------------------------------------------------
-- "HOLDS_FOR: the body at every observation in the window of the given length behind."
-- "False where less than the length has passed since the first observation."   (whatever the body)
#guard ((hf pos5 (seconds 1) #[vT, vF, vT, vT, vT])[1]!).v = .f
#guard ((hf pos5 (seconds 1) #[vF, vT, vT, vT, vT])[0]!).v = .f
#guard ((hf pos5 (seconds 1) #[vU, vF, vT, vT, vT])[1]!).v = .f
#guard (hf pos5 (seconds 1) #[vT, vT, vT, vT, vT])[1]! = R.f
#guard (hf pos5 (seconds 1) #[vU, vT, vT, vT, vT])[1]! = R.f
-- "(for a path window: where the subject has travelled less than that distance since it)."
#guard (hfM .path pp (metres 4) allT8)[4]! = R.f
#guard ((hfM .path pp (metres 4) allT8)[5]!).v = .t
-- "Unknown where a position in the window is missing,"   (even with a false observed)
#guard ((hf posGap (seconds 2) #[vF, vF, vF, vF])[2]!).why = [.outOfRange]
#guard ((hf posGap (seconds 2) #[vF, vF, vF, vF])[1]!).why = [.outOfRange]
-- "or where the window reaches back past positions missing at the start of the trace and the body
--  was observed false nowhere in it."
def posLate : Array (Option Q) := #[none, some (seconds 0), some (seconds 1), some (seconds 2)]
#guard (hf posLate (seconds 2) #[vT, vT, vT, vT])[2]! = R.u .outOfRange
#guard (hf posLate (seconds 2) #[vT, vF, vT, vT])[2]! = R.f
#guard (hf posLate (seconds 2) #[vT, vT, vT, vT])[3]! = R.t
-- "Otherwise unknown where the observations in the window are more than half its length apart,"
--  (even with a false observed)
#guard ((hf pos5 (milliseconds 500) #[vF, vF, vF, vF, vF])[4]!).why = [.samplingGap "holdsFor"]
#guard ((hf posIrr (seconds 2) #[vF, vF, vF, vF])[3]!).why = [.samplingGap "holdsFor"]
-- "otherwise the body at every observation."
#guard vs (hf pos5 (seconds 1) #[vT, vF, vT, vT, vT]) = [.f, .f, .f, .f, .t]
#guard ((hf pos5 (seconds 1) #[vF, vF, vT, vU, vT])[4]!).v = .u
#guard ((hf pos5 (seconds 1) #[vT, vT, vT, vF, vT])[4]!).v = .f
-- observations exactly half the length apart are not more than half apart
#guard ((hf pos3 (seconds 2) #[vT, vT, vT])[2]!).v = .t

-- ---------------------------------------------------------------------------------------------
-- F2. ONCE_WITHIN (pos5 with a 1 s window behind unless stated)
-- ---------------------------------------------------------------------------------------------
-- "ONCE_WITHIN: the body at some observation in the window of the given length behind, the window
--  cut at the first observation."
#guard vs (ow pos5 (seconds 1) #[vF, vT, vF, vF, vF]) = [.f, .t, .t, .t, .f]
#guard vs (ow pos5 (seconds 2) #[vT, vF, vF, vF, vF]) = [.t, .t, .t, .t, .t]
-- "True where the body is true at an observation known to lie in that window."   (whatever is
--  missing, sparse or unknown elsewhere in it)
#guard (ow posGap (seconds 2) #[vT, vF, vF, vF])[3]! = R.t
#guard (ow pos5 (milliseconds 500) #[vF, vF, vT, vF, vF])[3]! = R.t
#guard (ow pos5 (seconds 1) #[vT, vU, vF, vF, vF])[2]! = R.t
#guard (ow posLate (seconds 2) #[vF, vT, vF, vF])[2]! = R.t
-- "Otherwise unknown where required positions or sampling are inadequate;"
#guard ((ow posGap (seconds 2) #[vF, vF, vF, vF])[2]!).why = [.outOfRange]
#guard ((ow pos5 (milliseconds 500) #[vF, vF, vF, vF, vF])[4]!).why = [.samplingGap "onceWithin"]
#guard (ow posLate (seconds 2) #[vF, vF, vF, vF])[2]! = R.u .outOfRange
-- "false where the window's recorded part is determined and every body value in it is false;"
#guard vs (ow pos5 (seconds 1) #[vF, vF, vF, vF, vF]) = [.f, .f, .f, .f, .f]
#guard (ow posLate (seconds 2) #[vF, vF, vF, vF])[3]! = R.f
-- "unknown otherwise."
#guard ((ow pos5 (seconds 1) #[vF, vU, vF, vF, vF])[2]!).why = [.absentAtom "a"]
-- "False says the body was not observed in the trace's part of the window, not that it did not
--  hold before the trace."   (the window at the first observation holds that observation only)
#guard (ow pos5 (seconds 2) #[vF, vT, vT, vT, vT])[0]! = R.f

-- ---------------------------------------------------------------------------------------------
-- G. WITHIN (pos5 with a 1 s window ahead: covered up to 1 s, every window adequate)
-- ---------------------------------------------------------------------------------------------
-- "WITHIN: the body at some observation in the window of the given length ahead, the window cut at
--  the last observation."
#guard vs (wi pos5 (seconds 1) #[vF, vF, vT, vF, vF]) = [.t, .t, .t, .f, .f]
#guard vs (wi pos5 (seconds 1) #[vF, vF, vF, vT, vF]) = [.f, .t, .t, .t, .f]
-- "True where the body is true at an observation known to lie in that window."   (whatever is
--  missing, sparse or unknown elsewhere in it)
#guard (wi pos3 (seconds 1) #[vT, vF, vF])[0]! = R.t
#guard (wi pos3 (seconds 1) #[vF, vT, vF])[0]! = R.t
#guard (wi posGap (seconds 2) #[vF, vF, vT, vF])[0]! = R.t
#guard (wi posGap (seconds 2) #[vT, vF, vF, vF])[0]! = R.t
#guard (wi pos5 (seconds 1) #[vF, vU, vT, vF, vF])[0]! = R.t
-- "Otherwise unknown where required positions or sampling are inadequate;"
#guard ((wi posGap (seconds 2) #[vF, vF, vF, vF])[0]!).why = [.outOfRange]
#guard ((wi pos3 (seconds 1) #[vF, vF, vF])[0]!).why = [.samplingGap "within"]
-- "false where the window's recorded part is determined and every body value in it is false;"
#guard vs (wi pos5 (seconds 1) #[vF, vF, vF, vF, vF]) = [.f, .f, .f, .f, .f]
#guard (wi pos5 (seconds 1) #[vF, vF, vF, vF, vF])[3]! = R.f
--  (not determined: the window reaches past positions missing at the end of the trace)
def posEarly : Array (Option Q) := #[some (seconds 0), some (seconds 1), some (seconds 2), none]
#guard (wi posEarly (seconds 2) #[vF, vF, vF, vF])[1]! = R.u .outOfRange
#guard (wi posEarly (seconds 2) #[vF, vF, vF, vF])[0]! = R.f
-- "unknown otherwise."
#guard vs (wi pos5 (seconds 1) #[vF, vU, vF, vF, vF]) = [.u, .u, .f, .f, .f]
-- "False says the body was not observed in the trace's part of the window, not that it did not
--  hold after the trace."   (the window at the last observation holds that observation only)
#guard (wi pos5 (seconds 2) #[vT, vT, vT, vT, vF])[4]! = R.f

-- ---------------------------------------------------------------------------------------------
-- H. AT_LAST (condition ψ, body φ; pos5 with a 1 s window behind)
-- ---------------------------------------------------------------------------------------------
-- "AT_LAST: the body at the last observation in the window behind at which the condition (when)
--  held."   (the last, not the first; also in a window the trace does not reach back past)
#guard ((al pos5 (seconds 1) #[vF, vF, vT, vT, vF] #[vF, vF, vT, vF, vT])[4]!).v = .f
#guard ((al pos5 (seconds 1) #[vF, vF, vT, vT, vF] #[vF, vF, vF, vT, vF])[4]!).v = .t
#guard ((al pos5 (seconds 1) #[vF, vF, vT, vT, vF] #[vF, vF, vF, vU, vF])[4]!).v = .u
#guard ((al pos5 (seconds 1) #[vT, vF, vF, vF, vF] #[vT, vF, vF, vF, vF])[1]!).v = .t
-- "Unknown where a position in the window is missing,"
#guard ((al posGap (seconds 2) #[vT, vT, vT, vT] #[vT, vT, vT, vT])[2]!).why = [.outOfRange]
-- "where the condition is unknown at an observation later than any at which it held,"
#guard ((al pos5 (seconds 1) #[vF, vF, vT, vU, vF] #[vF, vF, vT, vT, vT])[4]!).v = .u
#guard ((al pos5 (seconds 1) #[vF, vF, vF, vU, vF] #[vF, vF, vF, vT, vF])[4]!).v = .u
-- an unknown earlier than the last observation at which it held does not matter
#guard ((al pos5 (seconds 1) #[vF, vF, vU, vT, vF] #[vF, vF, vF, vT, vF])[4]!).v = .t
-- "or where the observations in the window are more than half its length apart."
#guard ((al pos5 (milliseconds 500) #[vT, vT, vT, vT, vT] #[vT, vT, vT, vT, vT])[4]!).why = [.samplingGap "atLast"]
#guard ((al pos5 (milliseconds 500) #[vF, vF, vF, vF, vF] #[vT, vT, vT, vT, vT])[4]!).why = [.samplingGap "atLast"]
-- "Where the condition held at no observation of the window: false,"   (the window reaching before
--  the first observation or not)
#guard ((al pos5 (seconds 1) #[vF, vF, vF, vF, vF] #[vT, vT, vT, vT, vT])[4]!).v = .f
#guard ((al pos5 (seconds 1) #[vF, vF, vF, vF, vF] #[vT, vT, vT, vT, vT])[2]!).v = .f
#guard (al pos5 (seconds 1) #[vF, vF, vF, vF, vF] #[vT, vT, vT, vT, vT])[1]! = R.f
#guard (al pos5 (seconds 1) #[vF, vF, vF, vF, vF] #[vF, vF, vF, vF, vF])[0]! = R.f
-- "unless the window reaches back past positions missing at the start of the trace."
#guard (al posLate (seconds 2) #[vF, vF, vF, vF] #[vT, vT, vT, vT])[2]! = R.u .outOfRange

-- ---------------------------------------------------------------------------------------------
-- I. UNTIL_WITHIN (hold φ, reach ψ; pos5 with a 1 s window ahead unless stated)
-- ---------------------------------------------------------------------------------------------
-- "UNTIL_WITHIN: reach at an observation in the window ahead, with hold true at every observation
--  from here up to but not including that observation."
#guard ((uw pos5 (seconds 1) #[vF, vF, vF, vF, vF] #[vT, vF, vF, vF, vF])[0]!).v = .t
-- "True where reach is true at an observation known to lie in that window, hold is true at every
--  observation before it, and the stretch from here to that observation has every coordinate
--  required by the selected window measure observed and no observation gap over half the window's
--  length."   (at 1.5 s the window 1.5–2 s runs to the trace's end)
#guard ((uw pos5 (seconds 1) #[vF, vF, vF, vT, vF] #[vF, vF, vF, vF, vT])[3]!).v = .t
#guard ((uw pos5 (seconds 1) #[vF, vF, vF, vF, vF] #[vF, vF, vF, vT, vF])[3]!).v = .t
--  whatever is sparse, missing or unknown after that observation: a gap of 1.1 s (over 1 s) after
--  reach at 0.4 s; a missing position after reach at 0.5 s; reach here
#guard (uw posIrr (seconds 2) #[vT, vF, vF, vF] #[vF, vT, vF, vF])[0]! = R.t
#guard (uw posMid (seconds 2) #[vT, vF, vF, vF] #[vF, vT, vF, vF])[0]! = R.t
#guard (uw pos3 (seconds 1) #[vF, vF, vF] #[vT, vF, vF])[0]! = R.t
#guard (uw pos5 (seconds 1) #[vT, vT, vU, vF, vF] #[vF, vT, vU, vF, vF])[0]! = R.t
--  not true where the stretch to reach holds a gap over half the length, or a missing position, or
--  hold unknown before reach
#guard ((uw posIrr (seconds 2) #[vT, vT, vF, vF] #[vF, vF, vT, vF])[0]!).why = [.samplingGap "untilWithin"]
#guard (uw posMid (seconds 2) #[vT, vT, vT, vF] #[vF, vF, vF, vT])[0]! = R.u .outOfRange
#guard ((uw pos5 (seconds 1) #[vU, vT, vT, vT, vT] #[vF, vT, vF, vF, vF])[0]!).v = .u
#guard ((uw posIrr (seconds 2) #[vU, vF, vF, vF] #[vF, vT, vF, vF])[0]!).why = [.samplingGap "untilWithin"]
-- "Otherwise unknown where required positions or sampling are inadequate."   (even with hold
--  failing first)
#guard ((uw posGap (seconds 2) #[vT, vT, vT, vT] #[vF, vF, vF, vF])[0]!).why = [.outOfRange]
#guard ((uw pos3 (seconds 1) #[vT, vT, vT] #[vF, vF, vF])[0]!).why = [.samplingGap "untilWithin"]
#guard ((uw pos3 (seconds 1) #[vF, vF, vF] #[vF, vF, vF])[0]!).why = [.samplingGap "untilWithin"]
-- "It is false when reach is false at every observation from here through the first false hold
--  in the window, including that observation,"   (a later reach does not help; also not covered)
#guard ((uw pos5 (seconds 1) #[vT, vF, vT, vT, vT] #[vF, vF, vT, vF, vF])[0]!).v = .f
#guard ((uw pos5 (seconds 1) #[vF, vF, vF, vT, vF] #[vF, vF, vF, vF, vF])[3]!).v = .f
#guard ((uw pos5 (Q.mk' 3 2) #[vF, vF, vT, vF, vT] #[vF, vF, vF, vF, vT])[2]!).v = .f
#guard ((uw pos5 (Q.mk' 3 2) #[vF, vF, vU, vF, vT] #[vF, vF, vF, vF, vT])[2]!).v = .f
-- ... including that observation: reach at the first false hold makes it true
#guard ((uw pos5 (Q.mk' 3 2) #[vF, vF, vT, vF, vT] #[vF, vF, vF, vT, vT])[2]!).v = .t
-- "or through the end of the window,"   (the window reaching the trace's end or not)
#guard ((uw pos5 (seconds 1) #[vT, vT, vT, vT, vT] #[vF, vF, vF, vF, vF])[0]!).v = .f
#guard ((uw pos5 (seconds 1) #[vT, vU, vU, vT, vT] #[vF, vF, vF, vF, vF])[0]!).v = .f
#guard (uw pos5 (seconds 1) #[vT, vT, vT, vT, vT] #[vF, vF, vF, vF, vF])[3]! = R.f
-- "unless the window reaches past positions missing at the end of the trace."
#guard (uw posEarly (seconds 2) #[vT, vT, vT, vT] #[vF, vF, vF, vF])[1]! = R.u .outOfRange
-- "If neither result is established, it is unknown."
#guard ((uw pos5 (seconds 1) #[vT, vT, vT, vT, vT] #[vF, vU, vF, vF, vF])[0]!).v = .u

-- ---------------------------------------------------------------------------------------------
-- J. RISES
-- ---------------------------------------------------------------------------------------------
-- "RISES: the body here and not at the previous observation; it rises at every such observation,
--  not only the first."
#guard vs (risesAll #[vF, vT, vF, vT, vT, vF, vT]) = [.f, .t, .f, .t, .f, .f, .t]
#guard (upTo 4).all fun φ => (List.range φ.size).all fun i => i == 0 ||
  (risesAll φ)[i]!.v == Tri.and φ[i]!.v (Tri.not φ[i - 1]!.v)
-- "At the first observation of the trace it is false."
#guard (upTo 4).all fun φ => φ.size == 0 || (risesAll φ)[0]! == R.f

-- ---------------------------------------------------------------------------------------------
-- K. The note as a specification. Every position observed; the window behind i holds the j ≤ i
--    with pos i − pos j ≤ d, the window ahead the j ≥ i with pos j − pos i ≤ d; the trace reaches
--    back the whole length when some observation is at least d behind; the window is inadequate
--    when two consecutive observations in it are more than d/2 apart. Compared with the operators
--    on every body (and condition) over short traces, in time and along a path.
-- ---------------------------------------------------------------------------------------------
def backIdx (p : Array Q) (d : Q) (i : Nat) : List Nat :=
  (List.range (i + 1)).filter fun j => Q.le (Q.sub p[i]! p[j]!) d
def fwdIdx (p : Array Q) (d : Q) (i : Nat) : List Nat :=
  (List.range p.size).filter fun j => i ≤ j && Q.le (Q.sub p[j]! p[i]!) d
def reachesBack (p : Array Q) (d : Q) (i : Nat) : Bool :=
  (List.range (i + 1)).any fun j => Q.ge (Q.sub p[i]! p[j]!) d
def apart (p : Array Q) (d : Q) (js : List Nat) : Bool :=
  (js.zip js.tail).any fun (a, b) => Q.gt (Q.sub p[b]! p[a]!) (Q.half d)
def isV (a : Array R) (v : Tri) (j : Nat) : Bool := a[j]!.v == v

def holdsSpec (p : Array Q) (d : Q) (φ : Array R) (i : Nat) : Tri :=
  let W := backIdx p d i
  if !reachesBack p d i then .f
  else if apart p d W then .u
  else if W.any (isV φ .f) then .f else if W.all (isV φ .t) then .t else .u

def withinSpec (p : Array Q) (d : Q) (φ : Array R) (i : Nat) : Tri :=
  let W := fwdIdx p d i
  if W.any (isV φ .t) then .t
  else if apart p d W then .u
  else if W.all (isV φ .f) then .f else .u

def atLastSpec (p : Array Q) (d : Q) (ψ φ : Array R) (i : Nat) : Tri :=
  let W := backIdx p d i
  if apart p d W then .u
  else match (W.filter (isV ψ .t)).getLast? with
    | some j => if W.any (fun k => j < k && isV ψ .u k) then .u else φ[j]!.v
    | none => if W.any (isV ψ .u) then .u else .f

def onceWithinSpec (p : Array Q) (d : Q) (φ : Array R) (i : Nat) : Tri :=
  let W := backIdx p d i
  if W.any (isV φ .t) then .t
  else if apart p d W then .u
  else if W.all (isV φ .f) then .f else .u

def untilWithinSpec (p : Array Q) (d : Q) (φ ψ : Array R) (i : Nat) : Tri :=
  let W := fwdIdx p d i
  if W.any (fun j => isV ψ .t j && (W.all fun k => j ≤ k || isV φ .t k) && !apart p d (W.filter (· ≤ j))) then .t
  else if apart p d W then .u
  else
    let throughFirstFalseHold := match W.find? (isV φ .f) with
      | some a => W.all fun k => a < k || isV ψ .f k
      | none => false
    if throughFirstFalseHold || W.all (isV ψ .f) then .f else .u

-- 0.5 s sampling; irregular sampling; a subject standing, then moving (metres); 1 s sampling
def posSets : List (Array Q) :=
  [#[Q.zero, Q.mk' 1 2, Q.ofInt 1, Q.mk' 3 2, Q.ofInt 2],
   #[Q.zero, Q.mk' 2 5, Q.mk' 3 2, Q.ofInt 2, Q.mk' 11 5],
   #[metres 0, metres 0, metres 0, metres 2, metres 4],
   #[Q.zero, Q.ofInt 1, Q.ofInt 2, Q.ofInt 3, Q.ofInt 4]]
def lengths : List Q := [Q.mk' 1 2, Q.ofInt 1, Q.mk' 3 2, Q.ofInt 2, Q.ofInt 4]

#guard posSets.all fun p => lengths.all fun d => (arrs 5).all fun l =>
  let φ := l.toArray
  let o := p.map some
  let h := hf o d φ
  let w := wi o d φ
  let o' := ow o d φ
  (List.range 5).all fun i => h[i]!.v == holdsSpec p d φ i && w[i]!.v == withinSpec p d φ i &&
    o'[i]!.v == onceWithinSpec p d φ i

def take4 (p : Array Q) : Array Q := p.extract 0 4
#guard posSets.all fun p => [Q.mk' 1 2, Q.ofInt 1, Q.ofInt 2].all fun d => (arrs 4).all fun l1 => (arrs 4).all fun l2 =>
  let a := l1.toArray
  let b := l2.toArray
  let q := take4 p
  let o := q.map some
  let x := al o d a b
  let y := uw o d a b
  (List.range 4).all fun i => x[i]!.v == atLastSpec q d a b i && y[i]!.v == untilWithinSpec q d a b i

end TrafficSpec.Tests.TemporalDisclosure
