## -*- texinfo -*-
## @deftypefn {} {@var{tf} =} lt_is_company_code (@var{code})
## Test a Lithuanian company code (juridinio asmens kodas).
##
## @var{code} is a string or a cell array of strings.  @var{tf} is a logical
## array of the same size.  A valid check digit only proves that a value is well
## formed, not that it was ever issued.
##
## @example
## @group
## lt_is_company_code ("110003978")
##     @result{} 1
## @end group
## @end example
## @end deftypefn

function tf = lt_is_company_code (code)

  if (nargin != 1)
    print_usage ();
  endif
  if (ischar (code))
    code = {code};
  elseif (! iscell (code))
    error ("lt_is_company_code: CODE must be a string or a cell array of strings");
  endif

  tf = cellfun (@check_one, code);

endfunction

function ok = check_one (s)
  ok = false;
  if (! (ischar (s) && numel (s) == 9 && all (s >= "0" & s <= "9")))
    return;
  endif
  d = s - "0";
  ok = (check_digit (d(1:8)) == d(9));
endfunction

%!assert (lt_is_company_code ("110003978"), true)
%!assert (lt_is_company_code ("123033512"), true)
%!assert (lt_is_company_code ("121215434"), true)
%!assert (lt_is_company_code ("112021238"), true)
%!assert (lt_is_company_code ("110003979"), false)
%!assert (lt_is_company_code ("12303351"), false)
%!assert (lt_is_company_code ("1230335120"), false)
%!assert (lt_is_company_code ("12303351X"), false)
%!assert (lt_is_company_code (""), false)
%!assert (lt_is_company_code ({"110003978", "110003979"}), [true, false])
%!error <Invalid call> lt_is_company_code ()
%!error <must be a string> lt_is_company_code (12345)
