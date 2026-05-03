# Aerion architecture

```
                  +----------------+
                  |   Aerion.Nav   |
                  +----------------+
                    |     |     |
        +-----------+     |     +-----------+
        v                 v                 v
+---------------+ +---------------+ +---------------+
| Aerion.Geo    | | Aerion.Wind   | | Aerion.Time   |
+---------------+ +---------------+ +---------------+
        |                 |                 |
        +--------+--------+--------+--------+
                 v                 v
         +---------------+ +---------------+
         | Aerion.Units  | | Aerion.       |
         | (typed scalar)| |   Waypoint    |
         +---------------+ +---------------+

  Aerion.VNAV     : vertical-profile, sibling of Geo (no Geo dependency)
  Aerion.Fuel     : sibling, depends on Units only
  Aerion.ARINC429 : leaf, no Aerion dependencies (Interfaces only)
```

## Threading

The library is **not** thread-safe. The `Database` and `Route` containers
hold mutable state and must be externally synchronised if shared across
tasks. The numeric routines in `Geo`, `VNAV`, `Wind`, `Fuel`, `Time`, and
`ARINC429` are pure functions and may be called freely from multiple tasks.

## Numerical model

- Earth is treated as a sphere of radius **R1 = (2a + b) / 3** (IUGG mean
  radius derived from WGS-84). For the typical airline navigation problem
  this is well within 0.5% of the geodesic answer; if you need geodesic
  accuracy use Karney's algorithms instead.
- All trigonometry uses `Long_Float` (64-bit IEEE).
- ARINC 429 BNR encoding uses round-toward-zero (`Long_Float'Floor`
  applied to the magnitude).

## Units

All public APIs take and return values of the named scalar types in
`Aerion.Units`. Implicit conversion between unit types is intentionally
not provided; conversions go through the `To_*` functions.
