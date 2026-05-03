--  ---------------------------------------------------------------------------
--  Aerion.ARINC429
--
--  ARINC 429 word codec.
--
--  An ARINC 429 word is 32 bits laid out as:
--      bit 32      parity (odd)
--      bit 31..30  SSM (sign / status matrix)
--      bit 29..11  data field (BNR or BCD)
--      bit 10..9   SDI (source / destination identifier)
--      bit  8..1   label (octal, transmitted LSB first)
--
--  This package encodes/decodes BNR (binary, two's-complement-style with a
--  separate sign bit in the SSM) and BCD payloads, computes parity, and
--  validates label/SDI ranges.
--  ---------------------------------------------------------------------------

with Interfaces;

package Aerion.ARINC429 is

   subtype Word32 is Interfaces.Unsigned_32;

   type SSM_Code is (No_Computed_Data, Functional_Test,
                     Plus_Or_North_East, Minus_Or_South_West);

   type Label_Type   is mod 8#400#;     --  octal 000..377
   type SDI_Type     is mod 4;          --  0..3

   --  BNR encode: physical_value -> word.
   --  Resolution = max_value / 2^(bits-1) ; the sign goes into the SSM.
   function Encode_BNR
     (Label      : Label_Type;
      SDI        : SDI_Type;
      Value      : Long_Float;
      Max_Value  : Long_Float;       --  full-scale, positive
      Bits       : Positive;         --  data bits (excl. sign)
      SSM_Pos    : SSM_Code := Plus_Or_North_East;
      SSM_Neg    : SSM_Code := Minus_Or_South_West) return Word32;

   procedure Decode_BNR
     (W          : Word32;
      Max_Value  : Long_Float;
      Bits       : Positive;
      Value      : out Long_Float;
      Label      : out Label_Type;
      SDI        : out SDI_Type;
      SSM        : out SSM_Code);

   --  BCD encode: up to 5 BCD digits in the data field (19 bits / 4).
   function Encode_BCD
     (Label  : Label_Type;
      SDI    : SDI_Type;
      Digits_In : String) return Word32;

   --  Parity bit (bit 32). ARINC 429 uses odd parity over bits 1..31.
   function Compute_Parity (W : Word32) return Word32;

   function Has_Valid_Parity (W : Word32) return Boolean;

end Aerion.ARINC429;
