$( A single wrap of a positive overflow changes the answer. Instantiate
   A with 2147483697 and B with 4294967296 in the rune regression. $)
${ 
  ep-sum $e |- ( ph -> A e. RR ) $.
  ep-width $e |- ( ph -> B e. RR+ ) $.
  ep-wrapped $p |- ( ph -> ( A - B ) =/= A ) $=
    wph cA cB cmin co cA
    wph cA cB ep-sum wph cB ep-width rpred resubcld
    wph cA cB ep-sum ep-width ltsubrpd
    ltned $.
$}
