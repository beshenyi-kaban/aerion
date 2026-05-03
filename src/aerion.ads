--  ---------------------------------------------------------------------------
--  Aerion - Flight Management library
--
--  Root package. Holds library-wide constants, exceptions, and the version
--  string. Subsystem packages are children of this unit.
--  ---------------------------------------------------------------------------

package Aerion is

   pragma Pure;

   Version : constant String := "0.7.3";

   --  Earth model (WGS-84). Equatorial radius and flattening are the
   --  defining parameters; the polar radius is derived for convenience.
   WGS84_A      : constant := 6_378_137.0;          --  semi-major axis [m]
   WGS84_F      : constant := 1.0 / 298.257_223_563; --  flattening
   WGS84_B      : constant := WGS84_A * (1.0 - WGS84_F);  --  semi-minor [m]

   --  Mean Earth radius used for spherical great-circle approximations.
   --  IUGG mean radius R1 = (2a + b) / 3.
   Earth_Radius_M  : constant := (2.0 * WGS84_A + WGS84_B) / 3.0;
   Earth_Radius_NM : constant := Earth_Radius_M / 1852.0;

   --  Common exceptions raised across the library.
   Invalid_Coordinate : exception;
   Invalid_Route      : exception;
   ARINC_Format_Error : exception;

end Aerion;
