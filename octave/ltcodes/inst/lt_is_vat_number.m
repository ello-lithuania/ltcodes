## -*- texinfo -*-
## @deftypefn {} {@var{tf} =} lt_is_vat_number (@var{code})
## Test a Lithuanian VAT number (PVM mokėtojo kodas), with or without LT.
##
## @var{code} is a string or a cell array of strings.  @var{tf} is a logical
## array of the same size.  A valid check digit only proves that a value is well
## formed, not that it was ever issued.
##
## @example
## @group
## lt_is_vat_number ("LT119511515")
##     @result{} 1
## @end group
## @end example
## @end deftypefn

function tf = lt_is_vat_number (code)

  if (nargin != 1)
    print_usage ();
  endif
  if (ischar (code))
    code = {code};
  elseif (! iscell (code))
    error ("lt_is_vat_number: CODE must be a string or a cell array of strings");
  endif

  tf = cellfun (@check_one, code);

endfunction

function ok = check_one (s)
  ok = false;
  if (! ischar (s))
    return;
  endif
  s = upper (s(! (isspace (s) | s == "-")));
  if (strncmp (s, "LT", 2))
    s = s(3:end);
  endif
  n = numel (s);
  if (! ((n == 9 || n == 12) && all (s >= "0" & s <= "9")))
    return;
  endif
  d = s - "0";
  ## The 8th digit of a 9 digit number and the 11th of a 12 digit one is 1
  ok = (d(n - 1) == 1 && check_digit (d(1:n-1)) == d(n));
endfunction

%!assert (lt_is_vat_number ("LT119511515"), true)
%!assert (lt_is_vat_number ("119511515"), true)
%!assert (lt_is_vat_number ("LT100001919017"), true)
%!assert (lt_is_vat_number ("lt 100001919017"), true)
%!assert (lt_is_vat_number ("LT100001919018"), false)
%!assert (lt_is_vat_number ("LT119511516"), false)
%!assert (lt_is_vat_number ("LT11951151"), false)
%!assert (lt_is_vat_number ("DE119511515"), false)
%!assert (lt_is_vat_number (""), false)
%!assert (lt_is_vat_number ({"LT119511515", "LT100001919018"}), [true, false])
%!error <Invalid call> lt_is_vat_number ()
%!error <must be a string> lt_is_vat_number (12345)
