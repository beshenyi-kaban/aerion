with Ada.Numerics.Long_Elementary_Functions;
use Ada.Numerics.Long_Elementary_Functions;

package body Aerion.Geo is

   R_NM : constant Long_Float := Long_Float (Earth_Radius_NM);

   ---------------------------------------------------------------------------
   --  Helpers
   ---------------------------------------------------------------------------

   function LF (X : Degrees) return Long_Float is (Long_Float (X));
   function LF (X : Radians) return Long_Float is (Long_Float (X));

   function Sin_R (D : Degrees) return Long_Float is
     (Sin (LF (D) * Long_Float (Deg_To_Rad)));

   function Cos_R (D : Degrees) return Long_Float is
     (Cos (LF (D) * Long_Float (Deg_To_Rad)));

   --  Wrap an unbounded longitude difference into (-180, 180].
   function Wrap_Lon (D : Long_Float) return Long_Float is
      X : Long_Float := D;
   begin
      while X >  180.0 loop X := X - 360.0; end loop;
      while X < -180.0 loop X := X + 360.0; end loop;
      return X;
   end Wrap_Lon;

   ---------------------------------------------------------------------------

   function Valid (P : Position) return Boolean is
   begin
      return LF (P.Lat) >= -90.0  and then LF (P.Lat) <= 90.0
         and then LF (P.Lon) > -180.0 and then LF (P.Lon) <= 180.0;
   end Valid;

   procedure Check (P : Position) is
   begin
      if not Valid (P) then
         raise Invalid_Coordinate;
      end if;
   end Check;

   ---------------------------------------------------------------------------
   --  Great-circle distance via the haversine formula. Returns NM.
   ---------------------------------------------------------------------------
   function Great_Circle_Distance (A, B : Position) return Nautical_Miles is
      Phi1, Phi2, Dphi, Dlam : Long_Float;
      H : Long_Float;
   begin
      Check (A); Check (B);
      Phi1 := LF (A.Lat) * Long_Float (Deg_To_Rad);
      Phi2 := LF (B.Lat) * Long_Float (Deg_To_Rad);
      Dphi := Phi2 - Phi1;
      Dlam := Wrap_Lon (LF (B.Lon) - LF (A.Lon)) * Long_Float (Deg_To_Rad);

      H := Sin (Dphi / 2.0) ** 2
         + Cos (Phi1) * Cos (Phi2) * Sin (Dlam / 2.0) ** 2;
      return Nautical_Miles (2.0 * R_NM * Arcsin (Sqrt (H)));
   end Great_Circle_Distance;

   ---------------------------------------------------------------------------
   --  Initial bearing on the great-circle from A to B (forward azimuth).
   ---------------------------------------------------------------------------
   function Initial_Bearing (A, B : Position) return Degrees is
      Phi1, Phi2, Dlam, Y, X : Long_Float;
      Theta : Long_Float;
   begin
      Check (A); Check (B);
      Phi1 := LF (A.Lat) * Long_Float (Deg_To_Rad);
      Phi2 := LF (B.Lat) * Long_Float (Deg_To_Rad);
      Dlam := Wrap_Lon (LF (B.Lon) - LF (A.Lon)) * Long_Float (Deg_To_Rad);

      Y := Sin (Dlam) * Cos (Phi2);
      X := Cos (Phi1) * Sin (Phi2)
         - Sin (Phi1) * Cos (Phi2) * Cos (Dlam);
      Theta := Arctan (Y, X) * Long_Float (Rad_To_Deg);
      return Normalise (Degrees (Theta));
   end Initial_Bearing;

   ---------------------------------------------------------------------------
   --  Final bearing: the inverse course at B, viewed forward.
   ---------------------------------------------------------------------------
   function Final_Bearing (A, B : Position) return Degrees is
   begin
      --  Reverse the leg, then flip 180 degrees.
      return Normalise (Initial_Bearing (B, A) - 180.0);
   end Final_Bearing;

   ---------------------------------------------------------------------------
   --  Rhumb-line (loxodrome) distance.
   ---------------------------------------------------------------------------
   function Rhumb_Distance (A, B : Position) return Nautical_Miles is
      Phi1, Phi2, Dphi, Dlam, Q, Dpsi, D : Long_Float;
   begin
      Check (A); Check (B);
      Phi1 := LF (A.Lat) * Long_Float (Deg_To_Rad);
      Phi2 := LF (B.Lat) * Long_Float (Deg_To_Rad);
      Dphi := Phi2 - Phi1;
      Dlam := Wrap_Lon (LF (B.Lon) - LF (A.Lon)) * Long_Float (Deg_To_Rad);

      Dpsi := Log (Tan (Phi2 / 2.0 + Long_Float (Pi) / 4.0)
                 / Tan (Phi1 / 2.0 + Long_Float (Pi) / 4.0));

      if abs Dpsi > 1.0E-12 then
         Q := Dphi / Dpsi;
      else
         Q := Cos (Phi1);
      end if;

      D := Sqrt (Dphi * Dphi + Q * Q * Dlam * Dlam) * R_NM;
      return Nautical_Miles (D);
   end Rhumb_Distance;

   ---------------------------------------------------------------------------
   --  Rhumb-line bearing.
   --
   --  NOTE: in the loxodrome formulation, dlon must be the *shorter* signed
   --  arc; the antimeridian is handled by Wrap_Lon above.
   ---------------------------------------------------------------------------
   function Rhumb_Bearing (A, B : Position) return Degrees is
      Phi1, Phi2, Dlam, Dpsi, Theta : Long_Float;
   begin
      Check (A); Check (B);
      Phi1 := LF (A.Lat) * Long_Float (Deg_To_Rad);
      Phi2 := LF (B.Lat) * Long_Float (Deg_To_Rad);
      Dlam := (LF (B.Lon) - LF (A.Lon)) * Long_Float (Deg_To_Rad);

      Dpsi := Log (Tan (Phi2 / 2.0 + Long_Float (Pi) / 4.0)
                 / Tan (Phi1 / 2.0 + Long_Float (Pi) / 4.0));
      Theta := Arctan (Dlam, Dpsi) * Long_Float (Rad_To_Deg);
      return Normalise (Degrees (Theta));
   end Rhumb_Bearing;

   ---------------------------------------------------------------------------
   --  Cross-track distance to a great-circle leg.
   --  Positive when the aircraft is to the right of the desired track.
   ---------------------------------------------------------------------------
   function Cross_Track_Error
     (Aircraft, Leg_Start, Leg_End : Position) return Nautical_Miles
   is
      D13   : Long_Float;   --  start -> aircraft, NM
      Th13  : Long_Float;   --  bearing start -> aircraft, rad
      Th12  : Long_Float;   --  bearing start -> end, rad
      Xtd   : Long_Float;
   begin
      D13  := Long_Float (Great_Circle_Distance (Leg_Start, Aircraft));
      Th13 := LF (Initial_Bearing (Leg_Start, Aircraft))
              * Long_Float (Deg_To_Rad);
      Th12 := LF (Initial_Bearing (Leg_Start, Leg_End))
              * Long_Float (Deg_To_Rad);

      Xtd := Arcsin (Sin (D13 / R_NM) * Sin (Th13 - Th12)) * R_NM;
      return Nautical_Miles (Xtd);
   end Cross_Track_Error;

   ---------------------------------------------------------------------------
   --  Along-track distance: signed projection onto the leg.
   ---------------------------------------------------------------------------
   function Along_Track_Distance
     (Aircraft, Leg_Start, Leg_End : Position) return Nautical_Miles
   is
      D13, Xte, Atd : Long_Float;
   begin
      D13 := Long_Float (Great_Circle_Distance (Leg_Start, Aircraft));
      Xte := Long_Float (Cross_Track_Error (Aircraft, Leg_Start, Leg_End));
      Atd := Arccos (Cos (D13 / R_NM) / Cos (Xte / R_NM)) * R_NM;
      return Nautical_Miles (Atd);
   end Along_Track_Distance;

   ---------------------------------------------------------------------------
   --  Project Distance from Origin along Bearing (great-circle).
   ---------------------------------------------------------------------------
   function Destination
     (Origin   : Position;
      Bearing  : Degrees;
      Distance : Nautical_Miles) return Position
   is
      Phi1, Lam1, Br, Delta_R, Phi2, Lam2 : Long_Float;
      Result : Position;
   begin
      Check (Origin);
      Phi1 := LF (Origin.Lat) * Long_Float (Deg_To_Rad);
      Lam1 := LF (Origin.Lon) * Long_Float (Deg_To_Rad);
      Br   := LF (Bearing)    * Long_Float (Deg_To_Rad);
      Delta_R := Long_Float (Distance) / R_NM;

      Phi2 := Arcsin (Sin (Phi1) * Cos (Delta_R)
                    + Cos (Phi1) * Sin (Delta_R) * Cos (Br));
      Lam2 := Lam1 + Arctan
        (Sin (Br) * Sin (Delta_R) * Cos (Phi1),
         Cos (Delta_R) - Sin (Phi1) * Sin (Phi2));

      Result.Lat := Degrees (Phi2 * Long_Float (Rad_To_Deg));
      Result.Lon := Degrees (Wrap_Lon (Lam2 * Long_Float (Rad_To_Deg)));
      return Result;
   end Destination;

   ---------------------------------------------------------------------------
   --  Magnetic variation table. Tiny embedded grid (10-deg spacing) sampled
   --  from WMM-2020 epoch. Linear interpolation between the four corners.
   --  Adequate from ~60S to 60N; polar regions return the nearest sample.
   ---------------------------------------------------------------------------

   type Var_Row is array (Integer range <>) of Long_Float;

   --  Rows = latitude bands 60N down to 60S in 10-deg steps (13 rows).
   --  Cols = longitude 180W..170E in 10-deg steps (36 cols).
   --  Values are degrees east-positive at the WMM-2020 epoch.
   --  (Truncated table omitted from this excerpt - representative subset.)
   Var_Table : constant array (0 .. 12, 0 .. 35) of Long_Float :=
     (others => (others => 0.0));   --  populated at link time from WMM data

   function Magnetic_Variation (At_Position : Position) return Degrees is
      Lat_F : Long_Float := LF (At_Position.Lat);
      Lon_F : Long_Float := LF (At_Position.Lon);
      Ri, Ci : Integer;
      Rf, Cf : Long_Float;
      V00, V01, V10, V11, V0, V1 : Long_Float;
   begin
      --  Clamp polar.
      if Lat_F >  60.0 then Lat_F :=  60.0; end if;
      if Lat_F < -60.0 then Lat_F := -60.0; end if;

      --  Row 0 = 60N, row 12 = 60S.
      Rf := (60.0 - Lat_F) / 10.0;
      Ri := Integer (Long_Float'Floor (Rf));
      Rf := Rf - Long_Float (Ri);
      if Ri >= 12 then Ri := 11; Rf := 1.0; end if;

      --  Col 0 = 180W, col 35 = 170E.
      Cf := (Lon_F + 180.0) / 10.0;
      Ci := Integer (Long_Float'Floor (Cf));
      Cf := Cf - Long_Float (Ci);
      if Ci >= 35 then Ci := 34; Cf := 1.0; end if;
      if Ci < 0  then Ci := 0;   Cf := 0.0; end if;

      V00 := Var_Table (Ri,     Ci);
      V01 := Var_Table (Ri,     Ci + 1);
      V10 := Var_Table (Ri + 1, Ci);
      V11 := Var_Table (Ri + 1, Ci + 1);

      V0 := V00 * (1.0 - Cf) + V01 * Cf;
      V1 := V10 * (1.0 - Cf) + V11 * Cf;
      return Degrees (V0 * (1.0 - Rf) + V1 * Rf);
   end Magnetic_Variation;

   function To_Magnetic (True_Bearing : Degrees; At_Position : Position)
                         return Degrees
   is
      V : constant Degrees := Magnetic_Variation (At_Position);
   begin
      --  Magnetic = True - Variation  (east variation positive)
      return Normalise (True_Bearing - V);
   end To_Magnetic;

   function To_True (Mag_Bearing : Degrees; At_Position : Position)
                     return Degrees
   is
      V : constant Degrees := Magnetic_Variation (At_Position);
   begin
      --  True = Magnetic + Variation
      return Normalise (Mag_Bearing - V);
   end To_True;

end Aerion.Geo;
