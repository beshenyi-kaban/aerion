with Interfaces; use Interfaces;

package body Aerion.ARINC429 is

   ---------------------------------------------------------------------------
   --  Bit-field helpers. Bit numbers in comments are 1-based as per the
   --  ARINC spec (bit 1 = LSB). Internally we use 0-based shifts.
   ---------------------------------------------------------------------------

   function Reverse_Label (L : Label_Type) return Word32 is
      X : Word32 := Word32 (L);
      R : Word32 := 0;
   begin
      --  ARINC labels are transmitted LSB-first, so the on-wire byte is
      --  the bit-reversal of the octal label value.
      for I in 0 .. 7 loop
         R := Shift_Left (R, 1) or (X and 1);
         X := Shift_Right (X, 1);
      end loop;
      return R;
   end Reverse_Label;

   function Place_Field (Value : Word32; Lsb_Bit : Natural; Width : Natural)
                         return Word32
   is
      Mask : constant Word32 :=
        (Shift_Left (1, Width) - 1);
   begin
      return Shift_Left (Value and Mask, Lsb_Bit);
   end Place_Field;

   function Extract (W : Word32; Lsb_Bit : Natural; Width : Natural)
                     return Word32
   is
      Mask : constant Word32 := Shift_Left (1, Width) - 1;
   begin
      return Shift_Right (W, Lsb_Bit) and Mask;
   end Extract;

   ---------------------------------------------------------------------------
   --  Parity: odd parity over the entire 32-bit word, computed as XOR of
   --  bits 1..31 then placed in bit 32.
   ---------------------------------------------------------------------------
   function Compute_Parity (W : Word32) return Word32 is
      X : Word32 := W and 16#7FFF_FFFF#;   --  clear current parity bit
      P : Word32 := 0;
   begin
      while X /= 0 loop
         P := P xor (X and 1);
         X := Shift_Right (X, 1);
      end loop;
      --  odd parity: parity bit makes total number of 1s odd.
      return (W and 16#7FFF_FFFF#) or Shift_Left (P, 31);
   end Compute_Parity;

   function Has_Valid_Parity (W : Word32) return Boolean is
      X : Word32 := W;
      P : Word32 := 0;
   begin
      while X /= 0 loop
         P := P xor (X and 1);
         X := Shift_Right (X, 1);
      end loop;
      return P = 1;
   end Has_Valid_Parity;

   ---------------------------------------------------------------------------
   --  BNR encode.
   ---------------------------------------------------------------------------
   function Encode_BNR
     (Label      : Label_Type;
      SDI        : SDI_Type;
      Value      : Long_Float;
      Max_Value  : Long_Float;
      Bits       : Positive;
      SSM_Pos    : SSM_Code := Plus_Or_North_East;
      SSM_Neg    : SSM_Code := Minus_Or_South_West) return Word32
   is
      W       : Word32 := 0;
      Mag     : Long_Float := abs Value;
      Resol   : constant Long_Float := Max_Value / 2.0 ** (Bits - 1);
      Raw     : Word32;
      SSM_Val : SSM_Code;
   begin
      if Mag > Max_Value then
         Mag := Max_Value;
      end if;

      Raw := Word32 (Long_Float'Floor (Mag / Resol));

      --  Place label (bits 1..8), bit-reversed for transmission order.
      W := W or Reverse_Label (Label);

      --  SDI (bits 9..10).
      W := W or Place_Field (Word32 (SDI), 8, 2);

      --  Data field (bits 11..29), 19 bits maximum.
      W := W or Place_Field (Raw, 10, Bits);

      --  SSM (bits 30..31).
      if Value >= 0.0 then
         SSM_Val := SSM_Pos;
      else
         SSM_Val := SSM_Neg;
      end if;
      W := W or Place_Field (Word32 (SSM_Code'Pos (SSM_Val)), 29, 2);

      return Compute_Parity (W);
   end Encode_BNR;

   ---------------------------------------------------------------------------
   --  BNR decode.
   ---------------------------------------------------------------------------
   procedure Decode_BNR
     (W          : Word32;
      Max_Value  : Long_Float;
      Bits       : Positive;
      Value      : out Long_Float;
      Label      : out Label_Type;
      SDI        : out SDI_Type;
      SSM        : out SSM_Code)
   is
      Resol  : constant Long_Float := Max_Value / 2.0 ** (Bits - 1);
      Raw    : Word32;
      SSM_R  : Word32;
   begin
      if not Has_Valid_Parity (W) then
         raise ARINC_Format_Error;
      end if;

      Label := Label_Type (Reverse_Label (Label_Type (W and 16#FF#)));
      SDI   := SDI_Type   (Extract (W, 8, 2));
      Raw   := Extract (W, 10, Bits);
      SSM_R := Extract (W, 29, 2);
      SSM   := SSM_Code'Val (SSM_R);

      Value := Long_Float (Raw) * Resol;
      if SSM = Minus_Or_South_West then
         Value := -Value;
      end if;
   end Decode_BNR;

   ---------------------------------------------------------------------------
   --  BCD encode. Up to 5 digits, MSB first in Digits_In.
   ---------------------------------------------------------------------------
   function Encode_BCD
     (Label  : Label_Type;
      SDI    : SDI_Type;
      Digits_In : String) return Word32
   is
      W   : Word32 := 0;
      Pos : Natural := 0;
      D   : Word32;
   begin
      if Digits_In'Length > 5 then
         raise ARINC_Format_Error;
      end if;

      --  Pack BCD digits into bits 11..29, four bits per digit, MSD at the
      --  highest position used.
      for I in reverse Digits_In'Range loop
         if Digits_In (I) not in '0' .. '9' then
            raise ARINC_Format_Error;
         end if;
         D := Word32 (Character'Pos (Digits_In (I)) - Character'Pos ('0'));
         W := W or Place_Field (D, 10 + Pos * 4, 4);
         Pos := Pos + 1;
      end loop;

      W := W or Reverse_Label (Label);
      W := W or Place_Field (Word32 (SDI), 8, 2);
      return Compute_Parity (W);
   end Encode_BCD;

end Aerion.ARINC429;
