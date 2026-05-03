with Ada.Numerics.Long_Elementary_Functions;
use Ada.Numerics.Long_Elementary_Functions;

package body Aerion.Wind is

   function LF (X : Degrees) return Long_Float is (Long_Float (X));
   function LF (X : Knots)   return Long_Float is (Long_Float (X));

   ---------------------------------------------------------------------------
   --  Wind triangle.
   --
   --  Convention: wind direction is "from", track and heading are "to",
   --  measured clockwise from true north. The angle between wind and
   --  track is wta = wind_from - track. Crosswind component perpendicular
   --  to track is W_perp = wind_speed * sin(wta); headwind component is
   --  W_par = wind_speed * cos(wta).
   --
   --  WCA = arcsin(W_perp / TAS) and GS = TAS * cos(WCA) - W_par.
   ---------------------------------------------------------------------------
   function Solve
     (Track : Degrees;
      TAS   : Knots;
      Wind  : Wind_Vector) return Wind_Solution
   is
      Wta, W_perp, W_par, WCA : Long_Float;
      Result : Wind_Solution;
   begin
      Wta    := (LF (Wind.From_Direction) - LF (Track))
                * Long_Float (Deg_To_Rad);
      W_perp := LF (Wind.Speed) * Sin (Wta);
      W_par  := LF (Wind.Speed) * Cos (Wta);

      WCA    := Arcsin (W_perp / LF (TAS));

      Result.Heading      := Normalise
        (Track + Degrees (WCA * Long_Float (Rad_To_Deg)));
      Result.Drift_Angle  := Degrees (WCA * Long_Float (Rad_To_Deg));
      Result.Ground_Speed := Knots (LF (TAS) * Cos (WCA) - W_par);
      return Result;
   end Solve;

   ---------------------------------------------------------------------------
   --  Runway components.
   ---------------------------------------------------------------------------
   procedure Components
     (Runway_Heading : Degrees;
      Wind           : Wind_Vector;
      Headwind       : out Knots;
      Crosswind      : out Knots)
   is
      Theta : constant Long_Float :=
        (LF (Wind.From_Direction) - LF (Runway_Heading))
        * Long_Float (Deg_To_Rad);
   begin
      Headwind  := Knots (LF (Wind.Speed) * Cos (Theta));
      Crosswind := Knots (LF (Wind.Speed) * Sin (Theta));
   end Components;

end Aerion.Wind;
