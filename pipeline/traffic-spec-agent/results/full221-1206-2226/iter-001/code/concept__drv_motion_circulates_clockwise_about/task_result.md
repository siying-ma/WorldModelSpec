# drv.motion.circulates_clockwise_about — task result

**Final verdict: OK** (3 witnesses, 3 names, reads 3 atoms)

## Body

With offset d = kin.position(u) − st.region_geometry(r) (reference point, components "x"/"y")
and v = kin.velocity(u):

    d.x·v.y < d.y·v.x   ∧   (d.x·v.y − d.y·v.x)² > speed_tolerance² · (d.x² + d.y²)

This is the contract's division-free statement: the cross product is negative (clockwise) and its
square exceeds tolerance² times the squared offset length. A halt, radial motion, or coinciding
reference points all give a cross product of 0, so the first conjunct fails. Any unobserved
component makes the result unknown.

## Gate runs

1. **CHECK_FAIL**: units, "compares m^2·s^-1 with m". I had written `cross < 0` with a zero literal
   tagged `.metre`, and no unit tag carries m²/s. I rewrote it as `d.x·v.y < d.y·v.x`, which is the
   same inequality and has matching units.
2. **WITNESS_FAIL**: the witnesses built region 100 as a point structure with no boundary. The
   adapter rejects that, because occupancy is observed and so every structure needs a boundary. I
   made it a 40 m square (`Build.rect`) with its reference point set to the origin.
3. **OK**.

## Choices left open

- No narrowing. The contract fixes the computation exactly. The only change is the one in run 1,
  where `c < 0` is written as `d.x·v.y < d.y·v.x`. This is an identity, not a different reading.
- Witness figures:
  - **Region:** r is a roundabout, a square from (−20, −20) to (20, 20) with its reference point at (0, 0).
  - **Road user:** u is a motor vehicle at (10, 0).
  - **Speeds:** 5 m/s due south in `holds`, 5 m/s due north in `fails`. `blind` is `holds` with `kin.velocity` masked.
  - **Parameter:** speed_tolerance = 1 m/s.

## Why I finished

The gate returned OK on the third run.
