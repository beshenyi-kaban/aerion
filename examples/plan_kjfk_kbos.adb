--  ---------------------------------------------------------------------------
--  Tiny end-to-end example: build a 2-leg route from KJFK via the HFD VOR
--  to KBOS, plan trip fuel and ETA at a typical narrow-body cruise.
--  ---------------------------------------------------------------------------

with Ada.Text_IO;        use Ada.Text_IO;
with Aerion;
with Aerion.Geo;         use Aerion.Geo;
with Aerion.Units;       use Aerion.Units;
with Aerion.Waypoint;    use Aerion.Waypoint;
with Aerion.Wind;        use Aerion.Wind;
with Aerion.Fuel;        use Aerion.Fuel;
with Aerion.Time;        use Aerion.Time;
with Aerion.Nav;         use Aerion.Nav;

procedure Plan_KJFK_KBOS is

   function WP (Id : String; Lat, Lon : Long_Float; K : Fix_Kind)
                return Waypoint_Record
   is
      W : Waypoint_Record;
   begin
      W.Id (1 .. Id'Length) := Id;
      for I in Id'Length + 1 .. Max_Ident loop
         W.Id (I) := ' ';
      end loop;
      W.Kind := K;
      W.Pos  := (Lat => Degrees (Lat), Lon => Degrees (Lon));
      return W;
   end WP;

   R    : Route;
   Perf : constant Performance :=
     (Cruise_TAS => 440.0, Cruise_FF => 2_400.0, SAR => 0.07);
   Wind : constant Wind_Vector := (From_Direction => 270.0, Speed => 35.0);

   KJFK : constant Waypoint_Record :=
     WP ("KJFK", 40.6398, -73.7789, Airport);
   HFD  : constant Waypoint_Record :=
     WP ("HFD",  41.6411, -72.5468, VOR);
   KBOS : constant Waypoint_Record :=
     WP ("KBOS", 42.3656, -71.0096, Airport);

   Aircraft : constant Position := (40.7, -73.6);
   Now_UTC  : constant UTC := Make (14, 30, 00);

   Cmd : Lateral_Command;
   FP  : Fuel_Plan;

begin
   Append (R, (WP => KJFK, others => <>));
   Append (R, (WP => HFD,  others => <>));
   Append (R, (WP => KBOS, others => <>));

   Cmd := Compute (R, Aircraft, 440.0, Wind, Now_UTC);

   Put_Line ("Active leg : " & Positive'Image (Cmd.Active_Index));
   Put_Line ("Desired tk : " & Degrees'Image (Cmd.Desired_Track));
   Put_Line ("Heading    : " & Degrees'Image (Cmd.Heading));
   Put_Line ("XTE NM     : " & Nautical_Miles'Image (Cmd.XTE));
   Put_Line ("DTG NM     : " & Nautical_Miles'Image (Cmd.Distance_To_Go));
   Put_Line ("ETA next   : " & Image (Cmd.ETA_Next));

   FP := Plan
     (Distance        => Route_Distance (R),
      Wind_Comp       => 25.0,
      Alternate_Dist  => 80.0,
      Contingency_Pct => 5.0,
      Perf            => Perf);

   Put_Line ("Trip kg    : " & Kilograms'Image (FP.Trip));
   Put_Line ("Total kg   : " & Kilograms'Image (FP.Total));
end Plan_KJFK_KBOS;
