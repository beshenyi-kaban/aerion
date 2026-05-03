--  ---------------------------------------------------------------------------
--  Aerion.Nav
--
--  Lateral-navigation glue. Combines the geo, waypoint, wind, and time
--  primitives to expose a single "what should the autoflight do now?"
--  query, suitable for driving an autopilot's lateral mode.
--  ---------------------------------------------------------------------------

with Aerion.Geo;       use Aerion.Geo;
with Aerion.Units;     use Aerion.Units;
with Aerion.Waypoint;  use Aerion.Waypoint;
with Aerion.Wind;      use Aerion.Wind;
with Aerion.Time;      use Aerion.Time;

package Aerion.Nav is

   type Lateral_Command is record
      Active_Index   : Positive;
      Desired_Track  : Degrees;        --  great-circle bearing to the next fix
      XTE            : Nautical_Miles; --  cross-track error, +ve = right
      Distance_To_Go : Nautical_Miles; --  along the current leg
      ETA_Next       : UTC;
      Heading        : Degrees;        --  heading to fly in current wind
   end record;

   function Compute
     (R        : Route;
      Aircraft : Position;
      TAS      : Knots;
      Wind     : Wind_Vector;
      Now      : UTC) return Lateral_Command;

end Aerion.Nav;
