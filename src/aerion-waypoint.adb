with Ada.Characters.Handling; use Ada.Characters.Handling;

package body Aerion.Waypoint is

   ---------------------------------------------------------------------------
   --  Pad / normalise an ICAO ident string to the fixed Ident slot.
   --  Leading/trailing whitespace is trimmed; the result is upper-cased.
   ---------------------------------------------------------------------------
   function Normalise_Ident (S : String) return Ident is
      Buf : Ident := (others => ' ');
      J   : Positive := 1;
   begin
      for I in S'Range loop
         exit when J > Max_Ident;
         if S (I) /= ' ' then
            Buf (J) := To_Upper (S (I));
            J := J + 1;
         end if;
      end loop;
      return Buf;
   end Normalise_Ident;

   function Same_Ident (A, B : Ident) return Boolean is
   begin
      for I in Ident'Range loop
         if A (I) /= B (I) then
            return False;
         end if;
      end loop;
      return True;
   end Same_Ident;

   ---------------------------------------------------------------------------
   --  Database operations. Linear-probe over a fixed slot array - fine for
   --  the few-thousand-waypoint case typical of an FMS nav database.
   ---------------------------------------------------------------------------

   procedure Insert (DB : in out Database; W : Waypoint_Record) is
      Norm : constant Ident := Normalise_Ident (W.Id);
      Rec  : Waypoint_Record := W;
   begin
      Rec.Id := Norm;
      for I in DB.Slots'Range loop
         if not DB.Slots (I).Used then
            DB.Slots (I) := (Used => True, WP => Rec);
            DB.Count := DB.Count + 1;
            return;
         elsif Same_Ident (DB.Slots (I).WP.Id, Norm) then
            DB.Slots (I).WP := Rec;     --  update in place
            return;
         end if;
      end loop;
      raise Constraint_Error;           --  database full
   end Insert;

   function Lookup (DB : Database; Id_S : String) return Waypoint_Record is
      Key : constant Ident := Normalise_Ident (Id_S);
   begin
      for I in DB.Slots'Range loop
         if DB.Slots (I).Used and then Same_Ident (DB.Slots (I).WP.Id, Key)
         then
            return DB.Slots (I).WP;
         end if;
      end loop;
      raise Constraint_Error;
   end Lookup;

   function Contains (DB : Database; Id_S : String) return Boolean is
      Key : constant Ident := Normalise_Ident (Id_S);
   begin
      for I in DB.Slots'Range loop
         if DB.Slots (I).Used and then Same_Ident (DB.Slots (I).WP.Id, Key)
         then
            return True;
         end if;
      end loop;
      return False;
   end Contains;

   procedure Remove (DB : in out Database; Id_S : String) is
      Key : constant Ident := Normalise_Ident (Id_S);
   begin
      for I in DB.Slots'Range loop
         if DB.Slots (I).Used and then Same_Ident (DB.Slots (I).WP.Id, Key)
         then
            DB.Slots (I).Used := False;
            DB.Count := DB.Count - 1;
            return;
         end if;
      end loop;
   end Remove;

   function Size (DB : Database) return Natural is (DB.Count);

   ---------------------------------------------------------------------------
   --  Route operations.
   ---------------------------------------------------------------------------

   procedure Append (R : in out Route; L : Leg) is
   begin
      if R.Count = Max_Route_Legs then
         raise Invalid_Route;
      end if;
      R.Count := R.Count + 1;
      R.Legs (R.Count) := L;
   end Append;

   function Length (R : Route) return Natural is (R.Count);

   function Get (R : Route; Index : Positive) return Leg is
   begin
      if Index > R.Count then
         raise Invalid_Route;
      end if;
      return R.Legs (Index);
   end Get;

   procedure Clear (R : in out Route) is
   begin
      R.Count := 0;
   end Clear;

   function Leg_Distance (R : Route; Index : Positive) return Nautical_Miles
   is
   begin
      if Index >= R.Count then
         return 0.0;
      end if;
      return Great_Circle_Distance
        (R.Legs (Index).WP.Pos, R.Legs (Index + 1).WP.Pos);
   end Leg_Distance;

   function Route_Distance (R : Route) return Nautical_Miles is
      Total : Nautical_Miles := 0.0;
   begin
      for I in 1 .. R.Count - 1 loop
         Total := Total + Leg_Distance (R, I);
      end loop;
      return Total;
   end Route_Distance;

   ---------------------------------------------------------------------------
   --  Find the active leg. We march through the route, computing along-track
   --  distance from each leg's start; the active leg is the first one for
   --  which along-track is between 0 and the leg length.
   ---------------------------------------------------------------------------
   function Active_Leg
     (R : Route; Aircraft : Position) return Positive
   is
      Atd, Len : Nautical_Miles;
   begin
      if R.Count < 2 then
         return 1;
      end if;

      for I in 1 .. R.Count - 1 loop
         Len := Leg_Distance (R, I);
         Atd := Along_Track_Distance
           (Aircraft, R.Legs (I).WP.Pos, R.Legs (I + 1).WP.Pos);
         if Atd >= 0.0 and Atd <= Len then
            return I;
         end if;
      end loop;
      return R.Count;
   end Active_Leg;

end Aerion.Waypoint;
