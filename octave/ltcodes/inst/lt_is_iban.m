## -*- texinfo -*-
## @deftypefn {} {@var{tf} =} lt_is_iban (@var{code})
## Test a Lithuanian IBAN (20 characters, MOD-97 check).
##
## @var{code} is a string or a cell array of strings.  @var{tf} is a logical
## array of the same size.  A valid check digit only proves that a value is well
## formed, not that it was ever issued.
##
## @example
## @group
## lt_is_iban ("LT121000011101001000")
##     @result{} 1
## @end group
## @end example
## @end deftypefn

function tf = lt_is_iban (code)

  if (nargin != 1)
    print_usage ();
  endif
  if (ischar (code))
    code = {code};
  elseif (! iscell (code))
    error ("lt_is_iban: CODE must be a string or a cell array of strings");
  endif

  tf = cellfun (@check_one, code);

endfunction

function ok = check_one (s)
  ok = false;
  if (! ischar (s))
    return;
  endif
  s = upper (s(! (isspace (s) | s == "-")));
  if (! (numel (s) == 20 && strncmp (s, "LT", 2)))
    return;
  endif
  r = 0;
  for c = [s(5:end), s(1:4)]
    if (c >= "0" && c <= "9")
      r = mod (r * 10 + (c - "0"), 97);
    elseif (c >= "A" && c <= "Z")
      r = mod (r * 100 + (c - "A" + 10), 97);
    else
      return;
    endif
  endfor
  ok = (r == 1);
endfunction

%!assert (lt_is_iban ("LT121000011101001000"), true)
%!assert (lt_is_iban ("LT12 1000 0111 0100 1000"), true)
%!assert (lt_is_iban ("lt121000011101001000"), true)
%!assert (lt_is_iban ("LT121000011101001001"), false)
%!assert (lt_is_iban ("LT12100001110100100"), false)
%!assert (lt_is_iban ("DE121000011101001000"), false)
%!assert (lt_is_iban (""), false)
%!assert (lt_is_iban ({"LT121000011101001000", "LT121000011101001001"}), [true, false])
%!error <Invalid call> lt_is_iban ()
%!error <must be a string> lt_is_iban (12345)
