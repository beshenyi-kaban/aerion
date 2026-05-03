--  ---------------------------------------------------------------------------
--  Aerion.Fuel
--
--  Trip-fuel and range projection. The model is intentionally simple: a
--  constant cruise specific air range (SAR), with reserve and contingency
--  added on top.
--  ---------------------------------------------------------------------------

with Aerion.Units; use Aerion.Units;

package Aerion.Fuel is

   type Fuel_Plan is record
      Trip          : Kilograms;   --  fuel for the planned route
      Contingency   : Kilograms;   --  % of trip
      Alternate     : Kilograms;   --  to alternate from destination
      Final_Reserve : Kilograms;   --  30 min holding at 1500 ft AAL
      Total         : Kilograms;
   end record;

   --  Specific air range (NM per kg) at cruise. A typical narrow-body at
   --  long-range cruise gives SAR ~ 0.07 NM/kg.
   type Performance is record
      Cruise_TAS    : Knots;
      Cruise_FF     : Kilograms;   --  fuel flow per hour at cruise
      SAR           : Nautical_Miles;
   end record;

   function Trip_Fuel
     (Distance : Nautical_Miles;
      Wind_Comp : Knots;            --  positive = headwind
      Perf      : Performance) return Kilograms;

   function Plan
     (Distance         : Nautical_Miles;
      Wind_Comp        : Knots;
      Alternate_Dist   : Nautical_Miles;
      Contingency_Pct  : Long_Float;     --  e.g. 5.0
      Perf             : Performance) return Fuel_Plan;

   --  Range remaining given remaining fuel and current wind component.
   function Range_NM
     (Fuel_On_Board : Kilograms;
      Wind_Comp     : Knots;
      Perf          : Performance) return Nautical_Miles;

end Aerion.Fuel;
