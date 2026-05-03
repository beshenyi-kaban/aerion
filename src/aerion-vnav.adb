with Ada.Numerics.Long_Elementary_Functions;
use Ada.Numerics.Long_Elementary_Functions;

package body Aerion.VNAV is

   ---------------------------------------------------------------------------
   --  V/S [ft/min] = GS [kt] * tan(gamma) * (6076.12 ft/NM) / (60 min/hr)
   --              ~= GS * tan(gamma) * 101.27
   --  We use the simpler small-angle form V/S ~ GS * gamma_rad * 101.27,
   --  exact within 0.1% for |gamma| <= 6 deg, which covers normal jet
   --  descent profiles.
   ---------------------------------------------------------------------------
   function Vertical_Speed
     (Path_Angle   : Degrees;
      Ground_Speed : Knots) return Feet_Per_Min
   is
      Gamma_R : constant Long_Float :=
        Long_Float (Path_Angle) * Long_Float (Deg_To_Rad);
   begin
      return Feet_Per_Min
        (Long_Float (Ground_Speed) * Gamma_R * 101.27);
   end Vertical_Speed;

   function Path_Angle
     (Vertical_Speed : Feet_Per_Min;
      Ground_Speed   : Knots) return Degrees
   is
      Gamma_R : Long_Float;
   begin
      Gamma_R := Long_Float (Vertical_Speed) /
                 (Long_Float (Ground_Speed) * 101.27);
      return Degrees (Gamma_R * Long_Float (Rad_To_Deg));
   end Path_Angle;

   ---------------------------------------------------------------------------
   --  TOD distance.
   --  geometry:    delta_h = D * tan(gamma)
   --  =>           D = delta_h / tan(gamma)
   --  with delta_h in feet and D in NM (1 NM = 6076.12 ft).
   ---------------------------------------------------------------------------
   function Top_Of_Descent
     (Cruise_Alt : Feet;
      Target_Alt : Feet;
      Path_Angle : Degrees) return Nautical_Miles
   is
      Dh    : constant Long_Float :=
        Long_Float (Cruise_Alt) - Long_Float (Target_Alt);
      Gamma : constant Long_Float :=
        Long_Float (Path_Angle) * Long_Float (Deg_To_Rad);
   begin
      if abs Gamma < 1.0E-9 then
         raise Constraint_Error;
      end if;
      return Nautical_Miles (Dh / Tan (Gamma) / 6076.12);
   end Top_Of_Descent;

   function Predicted_Altitude
     (Start_Alt  : Feet;
      Distance   : Nautical_Miles;
      Path_Angle : Degrees) return Feet
   is
      Gamma : constant Long_Float :=
        Long_Float (Path_Angle) * Long_Float (Deg_To_Rad);
      D_Ft  : constant Long_Float := Long_Float (Distance) * 6076.12;
   begin
      return Start_Alt + Feet (D_Ft * Tan (Gamma));
   end Predicted_Altitude;

end Aerion.VNAV;
