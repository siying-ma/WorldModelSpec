# LVMC_11_52_130_A13 — task result

## Final verdict

**UNANCHORED_VARIABLE** on the applicability's device variable `d` (span h8). The node is wrong
as mapped: nothing in the formula language or the node's claims can anchor h8's device, so I
stopped with 2 of the 6 gate runs unused.

## Gate runs

1. **UNANCHORED_VARIABLE** (`d` in the applicability). The outline test measured the ground
   distance from s's body rectangle to the device with `.cond` and `.abs`. Since the
   comparison reads both `dev_position d` and `kin_position s`, I guessed the anchoring walker
   does not look inside `cond`/`abs`. **Change:** I added a conjunct the outline test already
   implies: the centre-to-device distance compared in plain `add`/`sub`/`mul`.
2. **GATE_TIMEOUT**: "the evaluation failed twice on a resource limit (stack overflow)". Core's
   evaluator (`Semantics.evalAll`/`evalTAll`) has nothing that grows exponentially here. My guess
   is that a gate analysis expands the 12-way disjunction over device kinds, and three literals
   per kind instead of two multiplied that expansion. I could not confirm this. **Change:** I
   dropped the extra conjunct and wrote the outline test as one comparison with no `cond`:
   (E + |E|)² per axis, with E = 2|a| − F.
3. **UNANCHORED_VARIABLE** (same). **Change:** to test whether the walker skips `abs`, I added
   the same plain-arithmetic term (dx²) to both sides of the comparison. This reads `dev_position
   d` and `kin_position s` outside any `abs`/`cond`.
4. **UNANCHORED_VARIABLE** (same). So the gate does not anchor a variable through a comparison
   of separate measures, even one that plainly reads both. It wants one atom that relates `d` to
   a binder or an anchored variable. I removed the extra term again; the rule file now holds the
   clean single comparison.

## Why the node is wrong (span h8)

h8 maps "within thirty feet of any official traffic control signal or device" to:
- the device's location (`dev.position`), and
- s's body outline (`kin.position`, `kin.heading`, `kin.extent`),

compared against the literal 30 ft. A device quantified over (`existsDevice <kind> "d"`) can be
tied to s only through such a comparison: no atom in the vocabulary relates a device to a road
user.
- `dev_governs` relates a device to a region.
- `rel_occupies` and `st_region_geometry_distance` relate a road user to a region.
- A concept cannot take a device as a formal (`ArgSort` has track, region, literal and nat
  only), so a `drv.*` concept cannot supply the relation either.

The gate does not accept the comparison as an anchor. Rule 3b lists "a comparison that reads
both", but run 4 shows a plain one is rejected. The only anchor the gate accepts is
`dev_governs d r ∧ rel_occupies s r`. That would add a condition h8 does not state ("a device
governing a region s occupies"), which is a weaker trigger than the record's, and the record
itself says the device serves any public way. I may not narrow a condition span this way.

**What the plan or the harness must change (one of):**
- **Gate:** accept as anchoring a comparison whose terms read a measured atom of the quantified
  device (`dev_position d`) and a measured atom of a binder (`kin_position s`), as rule 3b's text
  says. With that, the rule as written should pass anchoring. The walker should also read inside
  `Term.abs` and `Term.cond`.
- **Ontology:** add an atom relating a device to a road user, such as the ground distance from a
  road user's body outline to a device's location (track, device). h8 would claim it in place
  of the hand-built rectangle distance.
- **Plan:** if neither is available, h8's "within thirty feet of … device" is unexpressible as
  mapped and should be withdrawn as a gap.

Also for the operator: the GATE_TIMEOUT (stack overflow) in run 2 came from a rule with three
leaves inside each of the 12 device-kind quantifiers. If the gate expands disjunctions
combinatorially, an h8 written with a corner-by-corner distance test (no `abs`) would hit the
same limit.

## Choices the node left open, and what I chose

- **h8 distance:** the ground distance from s's body rectangle (placed by position, heading and
  extent) to the device point, computed exactly in s's frame. It is compared squared and scaled,
  so the text's 30 ft (`Units.feet 30`) is the only literal.
- **h8 kinds:** one `existsDevice` per listed control-device kind, joined by `or`. A person
  directing traffic is excluded, as the record says.
- **h6 railway "gate not up":** written as gate ∈ {lowering, down, raising}. A crossing with no
  gate (`none`) and dark lights gives no instruction, per the record's own "a device's presence
  alone is no instruction to halt". The reviewer should confirm this.
- **h6 red-type indications:** red_arrow is written for each direction (left, right, straight,
  u_turn), beside circular_red, flashing_red and circular_yellow.
- **h4:** the surface gap is read as the distance (the two-argument `rel_surface_gap`). `o` is
  required to be some road user other than s.
- **h5:** `.requiredBy .halt "s"`. In every witness, `setMembers` holds one small member rule:
  a halt required at a flagger's stop direction governing a travel region the road user occupies.
- **Purposes:** `purposes := [.standingOrParking]`, which the record declares but the skeleton
  lacked.

## Witnesses written

The file has 20 witnesses:
- the planned ones: forbid, permit, idle, blind, branch_1, and the two purpose witnesses;
- branch_2: the closest-approach limb of h4;
- branch_3: the h5 flagger;
- branch_4: the h6 police officer;
- branch_5: the h6 stop sign;
- branch_6 and branch_7: the h6 railway lights and gate;
- branch_8 to branch_15: one per remaining device kind of h8.

The gate never got far enough to evaluate them.

## Why I finished

I finished because the node is wrong. h8's device cannot be anchored with the node's claims
and the language's atoms, and the gate rejects the comparison anchor that rule 3b describes.
Any rule that passes would have to narrow a condition span, which is not allowed.
