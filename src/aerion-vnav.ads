--  ---------------------------------------------------------------------------
--  Aerion.VNAV
--
--  Vertical navigation: vertical-speed / gradient relations, top-of-descent
--  computation, and altitude prediction along a path.
--  ---------------------------------------------------------------------------

with Aerion.Units; use Aerion.Units;

package Aerion.VNAV is

   --  Convert a flight-path angle (degrees, positive = climb) to vertical
   --  speed at the given ground speed.
   function Vertical_Speed
     (Path_Angle  : Degrees;
      Ground_Speed : Knots) return Feet_Per_Min;

   --  Inverse of the above.
   function Path_Angle
     (Vertical_Speed : Feet_Per_Min;
      Ground_Speed   : Knots) return Degrees;

   --  Distance to top-of-descent for an idle-thrust descent at the given
   --  path angle from Cruise_Alt to Target_Alt.
   --
   --  The "rule of three" approximation used by most line crews is
   --      TOD_NM = (cruise_alt_ft - target_alt_ft) / 300
   --  which corresponds to a 3-degree path. We compute the exact value
   --  from the requested Path_Angle.
   function Top_Of_Descent
     (Cruise_Alt : Feet;
      Target_Alt : Feet;
      Path_Angle : Degrees) return Nautical_Miles;

   --  Predicted altitude after travelling Distance NM along a constant
   --  Path_Angle path starting from Start_Alt.
   function Predicted_Altitude
     (Start_Alt  : Feet;
      Distance   : Nautical_Miles;
      Path_Angle : Degrees) return Feet;

end Aerion.VNAV;
