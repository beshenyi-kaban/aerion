--  ---------------------------------------------------------------------------
--  Aerion.Wind
--
--  Wind triangle: solve for ground speed, drift, and required heading given
--  TAS, wind, and desired track.
--  ---------------------------------------------------------------------------

with Aerion.Units; use Aerion.Units;

package Aerion.Wind is

   type Wind_Vector is record
      From_Direction : Degrees;   --  meteorological "wind from"
      Speed          : Knots;
   end record;

   type Wind_Solution is record
      Heading      : Degrees;     --  true heading to fly
      Ground_Speed : Knots;
      Drift_Angle  : Degrees;     --  positive = drift to right of heading
   end record;

   --  Solve for the heading and ground speed required to make good the
   --  desired Track at the given TAS in the given wind.
   function Solve
     (Track : Degrees;
      TAS   : Knots;
      Wind  : Wind_Vector) return Wind_Solution;

   --  Decompose wind into headwind (positive = on the nose) and crosswind
   --  (positive = from the right) relative to a runway heading.
   procedure Components
     (Runway_Heading : Degrees;
      Wind           : Wind_Vector;
      Headwind       : out Knots;
      Crosswind      : out Knots);

end Aerion.Wind;
