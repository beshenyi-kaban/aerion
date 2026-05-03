package body Aerion.Time is

   function Make (Hours, Minutes, Seconds : Natural) return UTC is
      S : constant Integer := Hours * 3600 + Minutes * 60 + Seconds;
   begin
      return (Sod => S mod 86_400);
   end Make;

   function Pad2 (N : Natural) return String is
      S : constant String := Natural'Image (N);
   begin
      if N < 10 then
         return "0" & S (S'First + 1 .. S'Last);
      else
         return S (S'First + 1 .. S'Last);
      end if;
   end Pad2;

   function Image (T : UTC) return String is
      H : constant Natural := T.Sod / 3600;
      M : constant Natural := (T.Sod / 60) mod 60;
      S : constant Natural := T.Sod mod 60;
   begin
      return Pad2 (H) & ":" & Pad2 (M) & ":" & Pad2 (S);
   end Image;

   ---------------------------------------------------------------------------
   --  Add a (possibly fractional / negative) delta in seconds. We round to
   --  the nearest whole second on entry; sub-second drift accumulates only
   --  within the caller's own arithmetic.
   ---------------------------------------------------------------------------
   function Add (T : UTC; Delta_Seconds : Seconds) return UTC is
      D : constant Integer := Integer (Long_Float (Delta_Seconds));
      X : Integer := T.Sod + D;
   begin
      X := X mod 86_400;
      if X < 0 then
         X := X + 86_400;
      end if;
      return (Sod => X);
   end Add;

   function Time_To_Go
     (Distance     : Nautical_Miles;
      Ground_Speed : Knots) return Seconds
   is
   begin
      if Long_Float (Ground_Speed) <= 0.0 then
         raise Constraint_Error;
      end if;
      --  hours -> seconds
      return Seconds
        ((Long_Float (Distance) / Long_Float (Ground_Speed)) * 3600.0);
   end Time_To_Go;

   function ETA
     (Now           : UTC;
      Distance      : Nautical_Miles;
      Ground_Speed  : Knots) return UTC is
   begin
      return Add (Now, Time_To_Go (Distance, Ground_Speed));
   end ETA;

end Aerion.Time;
