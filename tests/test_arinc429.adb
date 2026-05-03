with Ada.Text_IO;       use Ada.Text_IO;
with Interfaces;        use Interfaces;
with Aerion.ARINC429;   use Aerion.ARINC429;

procedure Test_Arinc429 is
   W   : Word32;
   V   : Long_Float;
   L   : Label_Type;
   S   : SDI_Type;
   Sm  : SSM_Code;
begin
   --  Label 310 (octal) is "true heading"; full-scale 180 deg, 15 bits.
   W := Encode_BNR
     (Label     => 8#310#,
      SDI       => 0,
      Value     => 90.0,
      Max_Value => 180.0,
      Bits      => 15);

   Decode_BNR (W, 180.0, 15, V, L, S, Sm);

   if abs (V - 90.0) < 0.05 then
      Put_Line ("ok   BNR round-trip 90 deg");
   else
      Put_Line ("FAIL BNR round-trip got " & Long_Float'Image (V));
   end if;

   if Has_Valid_Parity (W) then
      Put_Line ("ok   parity valid");
   else
      Put_Line ("FAIL parity invalid");
   end if;
end Test_Arinc429;
