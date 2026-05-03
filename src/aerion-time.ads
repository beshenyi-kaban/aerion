--  ---------------------------------------------------------------------------
--  Aerion.Time
--
--  UTC arithmetic and ETA computation. We use a simple "seconds-of-day"
--  representation; callers are responsible for handling day rollover when
--  flights cross midnight.
--  ---------------------------------------------------------------------------

with Aerion.Units; use Aerion.Units;

package Aerion.Time is

   subtype Sec_Of_Day is Integer range 0 .. 86_399;

   type UTC is record
      Sod : Sec_Of_Day := 0;     --  seconds since 00:00:00 UTC
   end record;

   function Make (Hours, Minutes, Seconds : Natural) return UTC;
   function Image (T : UTC) return String;     --  "HH:MM:SS"

   function Add
     (T : UTC; Delta_Seconds : Seconds) return UTC;

   function ETA
     (Now           : UTC;
      Distance      : Nautical_Miles;
      Ground_Speed  : Knots) return UTC;

   function Time_To_Go
     (Distance      : Nautical_Miles;
      Ground_Speed  : Knots) return Seconds;

end Aerion.Time;
