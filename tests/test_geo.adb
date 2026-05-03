with Ada.Text_IO; use Ada.Text_IO;
with Aerion.Geo;  use Aerion.Geo;
with Aerion.Units; use Aerion.Units;

procedure Test_Geo is

   procedure Approx (Label : String; Got, Expected, Tol : Long_Float) is
   begin
      if abs (Got - Expected) <= Tol then
         Put_Line ("ok   " & Label);
      else
         Put_Line ("FAIL " & Label
                   & " got=" & Long_Float'Image (Got)
                   & " expected=" & Long_Float'Image (Expected));
      end if;
   end Approx;

   KJFK : constant Position := (40.6398, -73.7789);
   EGLL : constant Position := (51.4700,  -0.4543);

begin
   --  Reference: KJFK -> EGLL ~ 3000 NM, initial bearing ~ 51 deg true.
   Approx ("KJFK->EGLL distance NM",
           Long_Float (Great_Circle_Distance (KJFK, EGLL)),
           3000.0, 30.0);

   Approx ("KJFK->EGLL initial bearing deg",
           Long_Float (Initial_Bearing (KJFK, EGLL)),
           51.0, 2.0);

   Approx ("Magnetic round-trip",
           Long_Float (To_True (To_Magnetic (90.0, KJFK), KJFK)),
           90.0, 0.001);
end Test_Geo;
