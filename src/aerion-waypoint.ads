--  ---------------------------------------------------------------------------
--  Aerion.Waypoint
--
--  In-memory waypoint database and route container. Waypoints are looked up
--  by ICAO identifier; the database supports up to Max_Waypoints entries.
--  Routes are ordered sequences of waypoints with optional altitude and
--  speed constraints at each fix.
--  ---------------------------------------------------------------------------

with Aerion.Geo;   use Aerion.Geo;
with Aerion.Units; use Aerion.Units;

package Aerion.Waypoint is

   Max_Ident       : constant := 5;     --  ICAO ident length (e.g. KJFK)
   Max_Waypoints   : constant := 4096;
   Max_Route_Legs  : constant := 256;

   subtype Ident is String (1 .. Max_Ident);

   type Fix_Kind is (Airport, VOR, NDB, Intersection, User_Defined);

   type Waypoint_Record is record
      Id   : Ident;
      Kind : Fix_Kind;
      Pos  : Position;
   end record;

   type Altitude_Constraint is (None, At_Or_Above, At_Or_Below, At_Exact);

   type Leg is record
      WP        : Waypoint_Record;
      Alt_Type  : Altitude_Constraint := None;
      Altitude  : Feet := 0.0;
      Speed     : Knots := 0.0;        --  0 means no constraint
   end record;

   type Database is private;

   procedure Insert  (DB : in out Database; W : Waypoint_Record);
   function  Lookup  (DB : Database; Id_S : String) return Waypoint_Record;
   function  Contains (DB : Database; Id_S : String) return Boolean;
   procedure Remove  (DB : in out Database; Id_S : String);
   function  Size    (DB : Database) return Natural;

   type Route is private;

   procedure Append (R : in out Route; L : Leg);
   function  Length (R : Route) return Natural;
   function  Get    (R : Route; Index : Positive) return Leg;
   procedure Clear  (R : in out Route);

   --  Distance along the route from leg Index to leg Index+1.
   function Leg_Distance (R : Route; Index : Positive) return Nautical_Miles;

   --  Total route distance.
   function Route_Distance (R : Route) return Nautical_Miles;

   --  Find the index of the active leg given current position. Returns the
   --  leg whose along-track distance places the aircraft between the leg
   --  start and end. If past the final leg, returns Length(R).
   function Active_Leg
     (R : Route; Aircraft : Position) return Positive;

private

   type Slot is record
      Used : Boolean := False;
      WP   : Waypoint_Record;
   end record;

   type Slot_Array is array (1 .. Max_Waypoints) of Slot;

   type Database is record
      Slots : Slot_Array;
      Count : Natural := 0;
   end record;

   type Leg_Array is array (1 .. Max_Route_Legs) of Leg;

   type Route is record
      Legs  : Leg_Array;
      Count : Natural := 0;
   end record;

end Aerion.Waypoint;
