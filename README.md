# Aerion

Ada 2012 library for flight-management computations: WGS-84 geodesy, lateral
and vertical navigation, wind/fuel modelling, and ARINC 429 word
encoding/decoding. Targets DO-178C DAL-C-style civil avionics use, but is
distributed as a general-purpose engineering library and ships without flight
qualification evidence.

## Features

- WGS-84 great-circle and rhumb-line distance / bearing
- Cross-track and along-track error for lateral nav
- WMM-style magnetic variation (table-driven, linear interpolation)
- Vertical profile: top-of-descent, vertical speed, gradient
- Wind-triangle (TAS / GS / drift) and fuel-burn projection
- ARINC 429 BNR / BCD label encode and decode with parity
- In-memory waypoint database and route sequencing

## Build

```sh
gprbuild -P aerion.gpr
```

GNAT 12 or later. No external dependencies.

## Layout

```
src/
  aerion.ads                    -- root package
  aerion-units.ads              -- typed units (NM, ft, kt, deg)
  aerion-geo.{ads,adb}          -- great-circle / rhumb / variation
  aerion-nav.{ads,adb}          -- lateral nav, XTE, leg sequencing
  aerion-vnav.{ads,adb}         -- vertical profile, TOD, gradient
  aerion-wind.{ads,adb}         -- wind triangle
  aerion-fuel.{ads,adb}         -- fuel burn / range
  aerion-arinc429.{ads,adb}     -- ARINC 429 word codec
  aerion-waypoint.{ads,adb}     -- waypoint DB and route
  aerion-time.{ads,adb}         -- ETA, UTC arithmetic
tests/
examples/
```

## License

BSD-3-Clause. Not certified for use in airborne systems.
