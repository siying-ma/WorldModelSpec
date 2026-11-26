/-
  TrafficSpec.Tests.GovernsCrossing
  The crosswalks a pedestrian or traffic signal head directs: true for a recorded crosswalk, false
  for one the complete record leaves out, unknown where the source records none; the dispatch by
  name; the JSON key; admission of the record; masking by the manifest; the region kind Core declares.
-/
import TrafficSpec.Core.Language.Semantics
import TrafficSpec.Core.Runtime.Decode
import TrafficSpec.Core.Runtime.Admission
import TrafficSpec.Core.Evidence.TraceLint
namespace TrafficSpec.Tests.GovernsCrossing
open TrafficSpec TrafficSpec.Decode

def atomV (s : Scene) (n : String) (args : List Primitives.DArg) : Option (Option Bool) :=
  match Semantics.evalAtomE s n args [] with
  | .ok r => some r.v.toOption
  | .error _ => none
def scene (sts : List Structure := []) (ds : List Device := []) : Scene :=
  { t := 0, structures := sts, devices := ds }
def decodeScene (j : String) : Scene := ((parse trace s!"\{\"scenes\": [{j}]}").toOption.getD []).headD { t := 0 }
def without (id : String) : Manifest := { Manifest.full "t" with entries := (Manifest.full "t").entries.filter (·.1 != id) }
def admitted (s : Scene) : Bool := (Admission.defects [s] Q.zero).isEmpty

-- the places: two crosswalks, a lane, a sidewalk
def places : List Structure :=
  [{ id := 30, kind := .crosswalk }, { id := 31, kind := .crosswalk }, { id := 32, kind := .lane }, { id := 33, kind := .sidewalk }]

-- the heads: recorded, recorded none, not recorded
def walkHead : Device := { id := 60, kind := .pedestrianSignal, governsCrossing := some [30] }
def carHead : Device := { id := 61, kind := .trafficSignal, governsCrossing := some [31] }
def noneHead : Device := { id := 62, kind := .pedestrianSignal, governsCrossing := some [] }
def unrecorded : Device := { id := 63, kind := .pedestrianSignal }
def heads : Scene := scene places [walkHead, carHead, noneHead, unrecorded]

#guard dev_governs_crossing heads 60 30 = some true
#guard dev_governs_crossing heads 60 31 = some false
#guard dev_governs_crossing heads 61 31 = some true
#guard dev_governs_crossing heads 61 30 = some false
#guard dev_governs_crossing heads 62 30 = some false
#guard dev_governs_crossing heads 62 31 = some false
#guard dev_governs_crossing heads 63 30 = none
#guard dev_governs_crossing heads 99 30 = none
#guard atomV heads "dev_governs_crossing" [.v 60, .v 30] = some (some true)
#guard atomV heads "dev_governs_crossing" [.v 62, .v 30] = some (some false)
#guard atomV heads "dev_governs_crossing" [.v 63, .v 30] = some none
#guard atomV heads "dev_governs_crossing" [.v 60] = none
-- `governs` records no crosswalk direction
#guard dev_governs_crossing (scene places [{ id := 64, kind := .pedestrianSignal, governs := [30] }]) 64 30 = none

-- the decoder: a list is the complete record, `[]` records none, an absent or null key records nothing
def headJson (v : String) : String :=
  s!"\{\"t\": 0, \"structures\": [\{\"id\": 30, \"kind\": \"crosswalk\"}], \"devices\": [\{\"id\": 60, \"kind\": \"pedestrian_signal\"{if v.isEmpty then "" else s!", \"governs_crossing\": {v}"}}]}"
#guard dev_governs_crossing (decodeScene (headJson "[30]")) 60 30 = some true
#guard dev_governs_crossing (decodeScene (headJson "[]")) 60 30 = some false
#guard dev_governs_crossing (decodeScene (headJson "null")) 60 30 = none
#guard dev_governs_crossing (decodeScene (headJson "")) 60 30 = none

-- admission: a record on a pedestrian or traffic signal head naming crosswalks passes; another
-- device kind, another kind of region or a region not in the scene is refused
#guard admitted heads
#guard !admitted (scene places [{ id := 65, kind := .stopSign, governsCrossing := some [30] }])
#guard !admitted (scene places [{ id := 65, kind := .crossingWarningSignal, governsCrossing := some [30] }])
#guard !admitted (scene places [{ id := 65, kind := .regulatorySign, governsCrossing := some [30] }])
#guard !admitted (scene places [{ walkHead with governsCrossing := some [32] }])
#guard !admitted (scene places [{ carHead with governsCrossing := some [33] }])
#guard !admitted (scene places [{ walkHead with governsCrossing := some [99] }])
#guard admitted (scene places [{ id := 65, kind := .stopSign, governsCrossing := some [] }])
#guard (Admission.defects [scene places [{ walkHead with governsCrossing := some [32] }]] Q.zero) =
  ["scene t=0: device 60 governs_crossing: structure 32 is `lane`, not `crosswalk`"]
#guard (Admission.defects [scene places [{ id := 65, kind := .stopSign, governsCrossing := some [30] }]] Q.zero) =
  ["scene t=0: device 65 governs_crossing: only a pedestrian_signal or traffic_signal head carries it"]
-- the JSON path is held to the same admission
#guard (match parse trace "{\"scenes\": [{\"t\": 0, \"structures\": [{\"id\": 32, \"kind\": \"lane\"}], \"devices\": [{\"id\": 60, \"kind\": \"pedestrian_signal\", \"governs_crossing\": [32]}]}]}" with
  | .ok τ => (Admission.defects τ Q.zero).length == 1
  | .error _ => false)

-- the hand-written trace check names a region a record names only where it is in the scene
#guard (TraceLint.checkReferences [scene places [{ walkHead with governsCrossing := some [99] }]]).length = 1
#guard TraceLint.checkReferences [heads] = []

-- masking: unknown where the manifest does not supply the relation
#guard dev_governs_crossing (mask (without "dev.governs_crossing") heads) 60 30 = none
#guard dev_governs_crossing (mask (without "dev.governs") heads) 60 30 = some true
#guard dev_governs_crossing (mask (without "dev.governs_sidewalk") heads) 62 30 = some false

-- the region kind Core declares: a crosswalk
#guard TraceLint.regionArgKinds.lookup ("dev_governs_crossing", 1) = some (some [.crosswalk])
#guard Semantics.atomArgSorts "dev_governs_crossing" = some [some .device, some .region]

end TrafficSpec.Tests.GovernsCrossing
