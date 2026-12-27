$( Append to set.mm.  Casting twice to the same unsigned width changes
   nothing after the first cast.  B is the modulus, e.g. 256 for u8. $)
odin-prover-wrap-idempotent $p |- ( ( A e. ZZ /\ B e. NN ) ->
  ( ( A mod B ) mod B ) = ( A mod B ) ) $=
  cA cz wcel cB cn wcel wa
  cA cB cmo co cc0 cB cfzo co wcel
  cA cB cmo co cB cmo co cA cB cmo co wceq
  cA cB zmodfzo
  cA cB cmo co cB zmodidfzoimp
  syl $.

$( To bound a right shift, use this twice, with C the positive power of
   two. First compare the lower bound with the input, then the input
   with the upper bound. $)
${ 
  odin-prover-shift.1 $e |- ( ph -> A e. RR ) $.
  odin-prover-shift.2 $e |- ( ph -> B e. RR ) $.
  odin-prover-shift.3 $e |- ( ph -> C e. RR+ ) $.
  odin-prover-shift.4 $e |- ( ph -> A <_ B ) $.
  odin-prover-shift-order $p |- ( ph ->
    ( |_ ` ( A / C ) ) <_ ( |_ ` ( B / C ) ) ) $=
    wph
    cA cC cdiv co cr wcel
    cB cC cdiv co cr wcel
    cA cC cdiv co cB cC cdiv co cle wbr
    cA cC cdiv co cfl cfv cB cC cdiv co cfl cfv cle wbr
    wph cA cC odin-prover-shift.1 odin-prover-shift.3 rerpdivcld
    wph cB cC odin-prover-shift.2 odin-prover-shift.3 rerpdivcld
    wph cA cB cC odin-prover-shift.1 odin-prover-shift.2 odin-prover-shift.3 odin-prover-shift.4 lediv1dd
    cA cC cdiv co cB cC cdiv co flwordi syl3anc $.
$}
