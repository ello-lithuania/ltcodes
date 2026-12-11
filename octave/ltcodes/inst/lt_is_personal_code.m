## -*- texinfo -*-
## @deftypefn {} {@var{tf} =} lt_is_personal_code (@var{code})
## Test a Lithuanian personal code (asmens kodas).
##
## @var{code} is a string or a cell array of strings.  @var{tf} is a logical
## array of the same size.  A valid check digit only proves that a value is well
## formed, not that it was ever issued.
##
## @example
## @group
## lt_is_personal_code ("33309240064")
##     @result{} 1
## @end group
## @end example
## @end deftypefn

function tf = lt_is_personal_code (code)

  if (nargin != 1)
    print_usage ();
  endif
  if (ischar (code))
    code = {code};
  elseif (! iscell (code))
    error ("lt_is_personal_code: CODE must be a string or a cell array of strings");
  endif

  tf = cellfun (@check_one, code);

endfunction

function ok = check_one (s)
  ok = false;
  if (! (ischar (s) && numel (s) == 11 && all (s >= "0" & s <= "9")))
    return;
  endif
  ## Codes starting with 9 carry no birth date
  if (s(1) != "9" && isempty (lt_birth_date (s)))
    return;
  endif
  d = s - "0";
  ok = (check_digit (d(1:10)) == d(11));
endfunction

%!assert (lt_is_personal_code ("33309240064"), true)
%!assert (lt_is_personal_code ("90000000009"), true)
%!assert (lt_is_personal_code ("33309240164"), false)
%!assert (lt_is_personal_code ("33313240064"), false)
%!assert (lt_is_personal_code ("3330924006"), false)
%!assert (lt_is_personal_code ("3330924006X"), false)
%!assert (lt_is_personal_code (""), false)
%!assert (lt_is_personal_code ("00000000000"), false)
%!assert (lt_is_personal_code ({"33309240064", "33309240164"}), [true, false])
%!error <Invalid call> lt_is_personal_code ()
%!error <must be a string> lt_is_personal_code (12345)
