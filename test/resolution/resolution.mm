$( Append to set.mm. No new axioms. The letters ph, ps, ch stand for
   the pivot and the two residual clauses in the first inference. $)
${ 
  ep-pos $e |- ( ph \/ ps ) $.
  ep-neg $e |- ( -. ph \/ ch ) $.
  ep-resolve $p |- ( ps \/ ch ) $=
    wph wps wo wph wn wch wo wps wch wo
    ep-pos ep-neg wph wps wch wl-orel12 mp2an $.
$}

${ 
  ep-clause $e |- ( ph \/ ps ) $.
  ep-unit $e |- -. ph $.
  ep-delete $p |- ps $=
    wph wn wps ep-unit wph wps ep-clause ori ax-mp $.
$}

$( Question 1.1. Here ph, ps and ch are a, b and c. Eliminate a first. $)
${ 
  ep-ac $e |- ( ph \/ -. ch ) $.
  ep-abc $e |- ( ph \/ ( ps \/ ch ) ) $.
  ep-a $e |- -. ph $.
  ep-ab $e |- ( ph \/ -. ps ) $.
  ep-refute $p |- F. $=
    wch wfal
    wps wch
      wph wps wch wo ep-abc ep-a ep-delete
      wph wps wn ep-ab ep-a ep-delete
    ep-delete
    wph wch wn ep-ac ep-a ep-delete
    pm2.24ii $.
$}

ep-weakening $p |- ( ph -> ( ph \/ ps ) ) $= wph wps orc $.
ep-entails $p |- ( ( ph -> ps ) <-> -. ( ph /\ -. ps ) ) $= wph wps iman $.

$( Certify a countermodel by proving the negation of the instantiated claim. $)
${ 
  ep-premise $e |- ph $.
  ep-counter $e |- -. ps $.
  ep-invalid $p |- -. ( ph -> ps ) $=
    wph wps wi wn wph wps wn wa
    wph wps wn ep-premise ep-counter pm3.2i
    wph wps pm4.61 mpbir $.
$}

$( Same sign twice, a = true, p = q = false. $)
ep-same-sign $p |- -. ( ( ( T. \/ F. ) /\ ( T. \/ F. ) ) -> ( F. \/ F. ) ) $=
  wtru wfal wo wtru wfal wo wa wfal wfal wo
  wtru wfal wo wtru wfal wo
  wtru wfal tru orci wtru wfal tru orci pm3.2i
  wfal wfal wo wfal fal wfal wfal wfal wfal id wfal id jaoi mto
  ep-invalid $.

$( Dropping the right remainder, a = true, p = false, q = true. $)
ep-dropped $p |- -. ( ( ( T. \/ F. ) /\ ( -. T. \/ T. ) ) -> F. ) $=
  wtru wfal wo wtru wn wtru wo wa wfal
  wtru wfal wo wtru wn wtru wo
  wtru wfal tru orci wtru wtru wn tru olci pm3.2i
  fal ep-invalid $.
