--  ---------------------------------------------------------------------------
--  Aerion.Units
--
--  Strongly-typed scalar units for navigation. Operators between distinct
--  unit types are intentionally not provided; conversion functions are the
--  only way to cross unit boundaries.
--  ---------------------------------------------------------------------------

package Aerion.Units is

   pragma Pure;

   --  Angles are always in degrees at the API surface; radians appear only
   --  internally inside trig-bearing routines.
   type Degrees is new Long_Float;
   type Radians is new Long_Float;

   --  Linear distance.
   type Meters         is new Long_Float;
   type Nautical_Miles is new Long_Float;
   type Feet           is new Long_Float;

   --  Speed.
   type Knots          is new Long_Float;   --  NM / hour
   type Meters_Per_Sec is new Long_Float;
   type Feet_Per_Min   is new Long_Float;

   --  Mass / fuel.
   type Kilograms      is new Long_Float;
   type Pounds         is new Long_Float;

   --  Time (seconds, signed for use as relative offsets).
   type Seconds        is new Long_Float;

   --  Conversion constants.
   --  1 NM = 1852 m by international definition (1929).
   M_Per_NM   : constant := 1852.0;
   Ft_Per_M   : constant := 3.280_839_895;
   Lb_Per_Kg  : constant := 2.204_622_622;

   Pi         : constant := 3.141_592_653_589_793;
   Deg_To_Rad : constant := Pi / 180.0;
   Rad_To_Deg : constant := 180.0 / Pi;

   function To_Rad (D : Degrees) return Radians;
   function To_Deg (R : Radians) return Degrees;

   function To_Meters (D : Nautical_Miles) return Meters;
   function To_NM     (D : Meters)         return Nautical_Miles;
   function To_Meters (H : Feet)           return Meters;
   function To_Feet   (H : Meters)         return Feet;

   function To_MPS    (V : Knots)          return Meters_Per_Sec;
   function To_Knots  (V : Meters_Per_Sec) return Knots;

   function To_Kg     (M : Pounds)         return Kilograms;
   function To_Lb     (M : Kilograms)      return Pounds;

   --  Normalise a bearing to [0, 360). Useful when summing variation,
   --  drift, and heading without worrying about wrap.
   function Normalise (Bearing : Degrees) return Degrees;

private

   function To_Rad (D : Degrees) return Radians is
     (Radians (Long_Float (D) * Deg_To_Rad));

   function To_Deg (R : Radians) return Degrees is
     (Degrees (Long_Float (R) * Rad_To_Deg));

   function To_Meters (D : Nautical_Miles) return Meters is
     (Meters (Long_Float (D) * M_Per_NM));

   function To_NM (D : Meters) return Nautical_Miles is
     (Nautical_Miles (Long_Float (D) / M_Per_NM));

   function To_Meters (H : Feet) return Meters is
     (Meters (Long_Float (H) / Ft_Per_M));

   function To_Feet (H : Meters) return Feet is
     (Feet (Long_Float (H) * Ft_Per_M));

   --  1 kt = 0.514_444... m/s (= 1852 / 3600).
   function To_MPS (V : Knots) return Meters_Per_Sec is
     (Meters_Per_Sec (Long_Float (V) * 0.514_444));

   function To_Knots (V : Meters_Per_Sec) return Knots is
     (Knots (Long_Float (V) / 0.514_444));

   function To_Kg (M : Pounds) return Kilograms is
     (Kilograms (Long_Float (M) / Lb_Per_Kg));

   function To_Lb (M : Kilograms) return Pounds is
     (Pounds (Long_Float (M) * Lb_Per_Kg));

   --  Reduce to canonical range. We use Truncation rather than Floor for
   --  speed; bearings on the API are already non-negative.
   function Normalise (Bearing : Degrees) return Degrees is
     (Bearing - Degrees (360.0) *
        Degrees (Long_Float'Truncation (Long_Float (Bearing) / 360.0)));

end Aerion.Units;
