package body Aerion.Fuel is

   ---------------------------------------------------------------------------
   --  Trip fuel = fuel-flow * time-enroute,
   --  where time = distance / GS and GS = TAS - wind_component.
   ---------------------------------------------------------------------------
   function Trip_Fuel
     (Distance  : Nautical_Miles;
      Wind_Comp : Knots;
      Perf      : Performance) return Kilograms
   is
      GS : constant Long_Float :=
        Long_Float (Perf.Cruise_TAS) - Long_Float (Wind_Comp);
      T_Hours : Long_Float;
   begin
      if GS <= 0.0 then
         raise Constraint_Error;
      end if;
      T_Hours := Long_Float (Distance) / GS;
      return Kilograms (T_Hours * Long_Float (Perf.Cruise_FF));
   end Trip_Fuel;

   ---------------------------------------------------------------------------
   function Plan
     (Distance         : Nautical_Miles;
      Wind_Comp        : Knots;
      Alternate_Dist   : Nautical_Miles;
      Contingency_Pct  : Long_Float;
      Perf             : Performance) return Fuel_Plan
   is
      P : Fuel_Plan;
   begin
      P.Trip          := Trip_Fuel (Distance, Wind_Comp, Perf);
      P.Contingency   := Kilograms (Long_Float (P.Trip)
                                    * Contingency_Pct / 100.0);
      P.Alternate     := Trip_Fuel (Alternate_Dist, 0.0, Perf);
      --  Final reserve = 30 minutes of holding fuel-flow.
      P.Final_Reserve := Kilograms (0.5 * Long_Float (Perf.Cruise_FF));
      P.Total         := P.Trip + P.Contingency
                       + P.Alternate + P.Final_Reserve;
      return P;
   end Plan;

   ---------------------------------------------------------------------------
   function Range_NM
     (Fuel_On_Board : Kilograms;
      Wind_Comp     : Knots;
      Perf          : Performance) return Nautical_Miles
   is
      GS : constant Long_Float :=
        Long_Float (Perf.Cruise_TAS) + Long_Float (Wind_Comp);
   begin
      return Nautical_Miles
        ((Long_Float (Fuel_On_Board) / Long_Float (Perf.Cruise_FF)) * GS);
   end Range_NM;

end Aerion.Fuel;
