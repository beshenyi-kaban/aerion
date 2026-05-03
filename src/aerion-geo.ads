--  ---------------------------------------------------------------------------
--  Aerion.Geo
--
--  Spherical-Earth geodesy used by lateral navigation: great-circle distance
--  and bearing, rhumb-line distance and bearing, cross-track and along-track
--  error, and magnetic variation lookup.
--
--  Distances are returned in Nautical_Miles, bearings in Degrees true.
--  All inputs are checked: latitude must be within [-90, +90], longitude
--  within (-180, +180]; otherwise Invalid_Coordinate is raised.
--  ---------------------------------------------------------------------------

with Aerion.Units; use Aerion.Units;

package Aerion.Geo is

   type Position is record
      Lat : Degrees;     --  geodetic latitude, [-90, 90]
      Lon : Degrees;     --  longitude, (-180, 180]
   end record;

   function Valid (P : Position) return Boolean;

   function Great_Circle_Distance (A, B : Position) return Nautical_Miles;
   function Initial_Bearing       (A, B : Position) return Degrees;
   function Final_Bearing         (A, B : Position) return Degrees;

   function Rhumb_Distance        (A, B : Position) return Nautical_Miles;
   function Rhumb_Bearing         (A, B : Position) return Degrees;

   --  Cross-track (XTE) and along-track distance from a great-circle leg
   --  defined by (Leg_Start -> Leg_End). Positive XTE means right of track.
   function Cross_Track_Error
     (Aircraft, Leg_Start, Leg_End : Position) return Nautical_Miles;

   function Along_Track_Distance
     (Aircraft, Leg_Start, Leg_End : Position) return Nautical_Miles;

   --  Project Distance NM along Bearing from Origin (great-circle).
   function Destination
     (Origin   : Position;
      Bearing  : Degrees;
      Distance : Nautical_Miles) return Position;

   --  Magnetic variation east-positive at a given position. Pulled from a
   --  small piecewise-linear table; sufficient for non-polar latitudes.
   --
   --  Convention: True_Heading = Magnetic_Heading + Variation
   --              (East variation is positive)
   function Magnetic_Variation (At_Position : Position) return Degrees;

   function To_Magnetic (True_Bearing : Degrees; At_Position : Position)
                        return Degrees;
   function To_True     (Mag_Bearing  : Degrees; At_Position : Position)
                        return Degrees;

end Aerion.Geo;
