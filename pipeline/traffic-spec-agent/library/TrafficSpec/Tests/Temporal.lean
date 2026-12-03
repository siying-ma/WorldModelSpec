import TrafficSpec.Core.Foundations.Temporal
import TrafficSpec.Tests.Time
namespace TrafficSpec.Tests
open TrafficSpec Temporal Units

def vs (a : Array R) : Array Tri := a.map (·.v)
def allF (n : Nat) : Array R := Array.replicate n R.f
def allT (n : Nat) : Array R := Array.replicate n R.t

-- one observation, a 20 s window behind it: less than the window has elapsed, so false whatever
-- the operand holds, with no reason
def oneObs : Array (Option Q) := #[some (seconds 0)]
#guard (holdsForAll oneObs (seconds 20) "holdsFor" .outOfRange #[R.f])[0]! = R.f
#guard (holdsForAll oneObs (seconds 20) "holdsFor" .outOfRange #[R.t])[0]! = R.f
#guard (holdsForAll oneObs (seconds 20) "holdsFor" .outOfRange #[R.u (.absentAtom "a")])[0]! = R.f
#guard (alwaysAll #[R.f])[0]!.v = .f
#guard (alwaysAll #[R.t])[0]! = R.t

-- 0.5 s sampling, a 1 s window, covered from 1 s on: false before the window has elapsed, then φ
-- at every observation of the window
def mixed : Array R := #[R.t, R.f, R.t, R.t, R.t]
#guard vs (holdsForAll pos5 (seconds 1) "holdsFor" .outOfRange mixed) = #[.f, .f, .f, .f, .t]
#guard vs (holdsForAll pos5 (seconds 1) "holdsFor" .outOfRange (allT 5)) = #[.f, .f, .t, .t, .t]
#guard vs (holdsForAll pos5 (seconds 2) "holdsFor" .outOfRange (allT 5)) = #[.f, .f, .f, .f, .t]
-- an unknown inside a covered window stays unknown
#guard vs (holdsForAll pos5 (seconds 1) "holdsFor" .outOfRange #[R.t, R.t, R.t, R.u (.absentAtom "a"), R.t]) = #[.f, .f, .t, .u, .u]
-- a missing position and an inadequately sampled covered window are unchanged
#guard ((holdsForAll posGap (seconds 2) "holdsFor" .outOfRange #[R.f, R.f, R.f, R.f])[2]!).why = [.outOfRange]
#guard ((holdsForAll pos5 (milliseconds 500) "holdsFor" .outOfRange mixed)[2]!).why = [.samplingGap "holdsFor"]

-- the negated window: some observation of the window fails φ, which also holds while the window
-- has not elapsed, whether or not φ ever fails
#guard vs (mapNot (holdsForAll pos5 (seconds 1) "holdsFor" .outOfRange (allT 5))) = #[.t, .t, .f, .f, .f]

-- a path window whose start lies on positions missing at the start of the recording: those are
-- missing inputs, unknown (`missing`) unless a false inside decides it
def pathLate : Array (Option Q) := #[none, none, some (metres 0), some (metres 1), some (metres 2), some (metres 3)]
#guard ((holdsForAll pathLate (metres 2) "holdsFor" (.absentAtom "kin_path_length") (allT 6))[3]!) =
  R.u (.absentAtom "kin_path_length")
#guard ((holdsForAll pathLate (metres 2) "holdsFor" (.absentAtom "kin_path_length") #[R.t, R.t, R.f, R.t, R.t, R.t])[3]!) = R.f
#guard ((holdsForAll pathLate (metres 2) "holdsFor" (.absentAtom "kin_path_length") (allT 6))[4]!) = R.t

-- unbounded operators range over the recording: no event anywhere is false, a condition holding at
-- every remaining observation is true
#guard vs (eventuallyAll (allF 4)) = #[.f, .f, .f, .f]
#guard vs (onceAll (allF 4)) = #[.f, .f, .f, .f]
#guard vs (sinceAll (allT 4) (allF 4)) = #[.f, .f, .f, .f]
#guard vs (untilAll (allT 4) (allF 4)) = #[.f, .f, .f, .f]
#guard vs (alwaysAll (allT 4)) = #[.t, .t, .t, .t]
#guard vs (alwaysAll #[R.t, R.t, R.f, R.t]) = #[.f, .f, .f, .t]
#guard vs (eventuallyAll #[R.f, R.f, R.t, R.f]) = #[.t, .t, .t, .f]
-- an unknown inside the recording keeps its reason
#guard (eventuallyAll #[R.f, R.u (.absentAtom "a"), R.f])[0]! = R.u (.absentAtom "a")
#guard (sinceAll (allT 3) #[R.f, R.u (.absentAtom "a"), R.f])[2]! = R.u (.absentAtom "a")

-- a rising edge needs an observed false-to-true change: false at the first observation
#guard vs (risesAll #[R.t, R.t, R.f, R.t]) = #[.f, .f, .f, .t]
#guard vs (risesAll (allF 3)) = #[.f, .f, .f]
#guard (risesAll #[R.u (.absentAtom "a"), R.t])[0]! = R.f
#guard (risesAll #[R.u (.absentAtom "a"), R.t])[1]! = R.u (.absentAtom "a")

-- the window ahead runs to the last observation: no witness before the end is false, a witness is
-- true
#guard vs (withinAll pos5 (seconds 1) "within" .outOfRange (allF 5)) = #[.f, .f, .f, .f, .f]
#guard vs (withinAll pos5 (seconds 1) "within" .outOfRange #[R.f, R.f, R.f, R.f, R.t]) = #[.f, .f, .t, .t, .t]
#guard vs (untilWithinAll pos5 (seconds 1) "untilWithin" .outOfRange (allT 5) (allF 5)) = #[.f, .f, .f, .f, .f]
#guard vs (untilWithinAll pos5 (seconds 1) "untilWithin" .outOfRange (allT 5) #[R.f, R.f, R.f, R.f, R.t]) =
  #[.f, .f, .t, .t, .t]
-- a window ahead reaching past positions missing at the end of the recording stays unknown short
-- of a witness
def pathEarly : Array (Option Q) := #[some (metres 0), some (metres 1), none, none]
#guard (withinAll pathEarly (metres 2) "within" (.absentAtom "kin_path_length") (allF 4))[1]! =
  R.u (.absentAtom "kin_path_length")
#guard (withinAll pathEarly (metres 2) "within" (.absentAtom "kin_path_length") #[R.f, R.t, R.f, R.f])[0]! = R.t
-- a witness ahead decides first, whatever is sparse, missing or unknown elsewhere in the window;
-- with none, a gap or a missing position keeps its reason, and a determined window is false
def wi (pos : Array (Option Q)) (d : Q) (φ : Array R) : Array R := withinAll pos d "within" .outOfRange φ
def uw (pos : Array (Option Q)) (d : Q) (φ ψ : Array R) : Array R := untilWithinAll pos d "untilWithin" .outOfRange φ ψ
def fwdIrr : Array (Option Q) := #[some (seconds 0), some (milliseconds 400), some (milliseconds 1500), some (seconds 2)]
def fwdMid : Array (Option Q) := #[some (seconds 0), some (milliseconds 500), none, some (milliseconds 1500)]
#guard (wi fwdIrr (seconds 2) #[R.f, R.f, R.t, R.f])[0]! = R.t
#guard (wi fwdMid (seconds 2) #[R.f, R.f, R.f, R.t])[0]! = R.t
#guard (wi fwdMid (seconds 2) #[R.f, R.u (.absentAtom "a"), R.f, R.t])[0]! = R.t
#guard (wi fwdIrr (seconds 2) (allF 4))[0]! = R.u (.samplingGap "within")
#guard (wi fwdMid (seconds 2) (allF 4))[0]! = R.u .outOfRange
#guard (wi fwdIrr (seconds 3) (allF 4))[0]! = R.f
-- `untilWithin`: reach confirmed with hold true before it over an adequately sampled stretch
-- decides, whatever follows; a gap or a missing position inside the stretch, or hold unknown
-- before reach, leaves it undecided
#guard (uw fwdIrr (seconds 2) #[R.t, R.f, R.f, R.f] #[R.f, R.t, R.f, R.f])[0]! = R.t
#guard (uw fwdMid (seconds 2) #[R.t, R.f, R.f, R.f] #[R.f, R.t, R.f, R.f])[0]! = R.t
#guard (uw fwdIrr (seconds 2) #[R.t, R.t, R.f, R.f] #[R.f, R.f, R.t, R.f])[0]! = R.u (.samplingGap "untilWithin")
#guard (uw fwdMid (seconds 2) #[R.t, R.t, R.t, R.f] #[R.f, R.f, R.f, R.t])[0]! = R.u .outOfRange
#guard (uw fwdIrr (seconds 2) #[R.u (.absentAtom "a"), R.f, R.f, R.f] #[R.f, R.t, R.f, R.f])[0]! = R.u (.samplingGap "untilWithin")
#guard (uw pos5 (seconds 1) #[R.u (.absentAtom "a"), R.t, R.t, R.t, R.t] #[R.f, R.t, R.f, R.f, R.f])[0]!.v = .u
#guard (uw fwdIrr (seconds 2) (allT 4) (allF 4))[0]! = R.u (.samplingGap "untilWithin")
#guard (uw fwdIrr (seconds 3) (allT 4) (allF 4))[0]! = R.f

-- the latest guard in the window behind: a guard that holds nowhere in the recording's part of the
-- window is false
#guard vs (atLastAll pos5 (seconds 1) "atLast" .outOfRange (allF 5) (allT 5)) = #[.f, .f, .f, .f, .f]
#guard vs (atLastAll pos5 (seconds 1) "atLast" .outOfRange #[R.t, R.f, R.f, R.f, R.f] (allT 5)) = #[.t, .t, .t, .f, .f]
#guard (atLastAll pathLate (metres 2) "atLast" (.absentAtom "kin_path_length") (allF 6) (allT 6))[3]! =
  R.u (.absentAtom "kin_path_length")

-- `onceWithin`: some observation of the window behind, clipped to the recording
def ow (pos : Array (Option Q)) (d : Q) (φ : Array R) : Array R := onceWithinAll pos d "onceWithin" .outOfRange φ
-- no event: false everywhere, the windows clipped at the start included
#guard vs (ow pos5 (seconds 1) (allF 5)) = #[.f, .f, .f, .f, .f]
-- one witness: true in every window that holds it, false after it leaves
#guard vs (ow pos5 (seconds 1) #[R.f, R.t, R.f, R.f, R.f]) = #[.f, .t, .t, .t, .f]
-- a witness decides although another observation of the window is unknown
#guard (ow pos5 (seconds 1) #[R.t, R.u (.absentAtom "a"), R.f, R.f, R.f])[1]! = R.t
-- unknown with no witness stays unknown, with the value's reason
#guard (ow pos5 (seconds 1) #[R.f, R.u (.absentAtom "a"), R.f, R.f, R.f])[2]! = R.u (.absentAtom "a")
#guard (ow pos5 (seconds 1) #[R.f, R.u (.absentAtom "a"), R.f, R.f, R.f])[4]! = R.f
-- clipped at the start: decided from the first observation on
#guard (ow pos5 (seconds 2) (allF 5))[0]! = R.f
#guard (ow pos5 (seconds 2) #[R.t, R.f, R.f, R.f, R.f])[3]! = R.t
-- a true observation known to lie in the window decides, whatever is sparse or missing elsewhere
#guard (ow pos5 (milliseconds 500) #[R.f, R.f, R.t, R.f, R.f])[2]! = R.t
#guard (ow pos5 (milliseconds 500) #[R.f, R.f, R.t, R.f, R.f])[3]! = R.t
#guard (ow posGap (seconds 2) #[R.f, R.f, R.t, R.f])[3]! = R.t
#guard (ow posGap (seconds 2) #[R.t, R.f, R.f, R.f])[3]! = R.t
-- with no true observation, a sampling gap or a missing position keeps its reason
#guard (ow pos5 (milliseconds 500) (allF 5))[2]! = R.u (.samplingGap "onceWithin")
#guard (ow posGap (seconds 2) (allF 4))[2]! = R.u .outOfRange
#guard (ow posGap (seconds 2) (allF 4))[3]! = R.u .outOfRange
-- every value false in a determined window: false
#guard (ow pos5 (seconds 1) (allF 5))[4]! = R.f
-- a path window reaching back past positions missing at the start of the recording: unknown short
-- of a witness
#guard (onceWithinAll pathLate (metres 2) "onceWithin" (.absentAtom "kin_path_length") (allF 6))[3]! =
  R.u (.absentAtom "kin_path_length")
#guard (onceWithinAll pathLate (metres 2) "onceWithin" (.absentAtom "kin_path_length") #[R.f, R.f, R.f, R.t, R.f, R.f])[3]! = R.t
#guard (onceWithinAll pathLate (metres 2) "onceWithin" (.absentAtom "kin_path_length") (allF 6))[4]! = R.f

-- runs counted from the first observation where they reach it, no onset asserted there
#guard (runStartAll "r" (allT 3)).toList.map (·.toOption) = [some (some 0), some (some 0), some (some 0)]
#guard (runStartAll "r" (allF 2)).toList.map (·.toOption) = [some none, some none]
#guard (countEdgesAll "count" #[R.t, R.f, R.t, R.f, R.t] (allT 5)).toList.map (·.toOption) =
  [some 0, some 0, some 1, some 1, some 2]
-- a count since a condition false at every observation so far is zero; an unknown value that could
-- hide its onset keeps the count unknown
#guard (countEdgesAll "count" (allT 2) (allF 2)).toList.map (·.toOption) = [some 0, some 0]
#guard (countEdgesAll "count" (allT 3) #[R.f, R.u (.absentAtom "a"), R.f]).toList.map (fun e => match e with | .error w => some w | _ => none) =
  [none, some (.absentAtom "a"), some (.absentAtom "a")]
#guard (sinceRiseAll #[seconds 0, seconds 1, seconds 2] (allT 3)).toList.map (·.toOption) =
  [some (seconds 0), some (seconds 1), some (seconds 2)]
#guard (sinceRiseAll #[seconds 0, seconds 1] (allF 2)).toList.map (fun e => match e with | .error w => some w | _ => none) =
  [some (.undefined "since_rise"), some (.undefined "since_rise")]
#guard (distanceWhileAll #[some (metres 0), some (metres 2), some (metres 5)] (allT 3)).toList.map (·.toOption) =
  [some (metres 0), some (metres 2), some (metres 5)]

end TrafficSpec.Tests
