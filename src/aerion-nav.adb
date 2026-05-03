package body Aerion.Nav is

   function Compute
     (R        : Route;
      Aircraft : Position;
      TAS      : Knots;
      Wind     : Wind_Vector;
      Now      : UTC) return Lateral_Command
   is
      Idx     : constant Positive := Active_Leg (R, Aircraft);
      L_Start : constant Position := Get (R, Idx).WP.Pos;
      L_End   : constant Position := Get (R, Idx + 1).WP.Pos;
      Track   : constant Degrees  := Initial_Bearing (L_Start, L_End);
      Sol     : constant Wind_Solution := Solve (Track, TAS, Wind);
      DTG     : constant Nautical_Miles :=
        Great_Circle_Distance (Aircraft, L_End);
      Cmd     : Lateral_Command;
   begin
      Cmd.Active_Index   := Idx;
      Cmd.Desired_Track  := Track;
      Cmd.XTE            := Cross_Track_Error (Aircraft, L_Start, L_End);
      Cmd.Distance_To_Go := DTG;
      Cmd.Heading        := Sol.Heading;
      Cmd.ETA_Next       := ETA (Now, DTG, Sol.Ground_Speed);
      return Cmd;
   end Compute;

end Aerion.Nav;
