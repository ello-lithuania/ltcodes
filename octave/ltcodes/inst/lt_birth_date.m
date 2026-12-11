## -*- texinfo -*-
## @deftypefn {} {@var{date} =} lt_birth_date (@var{code})
## Return the birth date stored in a Lithuanian personal code.
##
## @var{date} is a row vector @code{[year, month, day]}.  It is empty when the
## code has no valid date (codes that start with 9 carry none).  The check digit
## is not tested, use @code{lt_is_personal_code} for that.
##
## @example
## @group
## lt_birth_date ("33309240064")
##     @result{} 1933    9   24
## @end group
## @end example
## @end deftypefn

function date = lt_birth_date (code)

  if (nargin != 1)
    print_usage ();
  endif

  date = [];
  if (! (ischar (code) && numel (code) == 11 && all (code >= "0" & code <= "9")))
    return;
  endif
  d = code - "0";
  if (d(1) < 1 || d(1) > 6)
    return;
  endif
  year = 1800 + 100 * floor ((d(1) - 1) / 2) + 10 * d(2) + d(3);
  month = 10 * d(4) + d(5);
  day = 10 * d(6) + d(7);
  if (month < 1 || month > 12)
    return;
  endif
  days = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
  if (month == 2 && is_leap_year (year))
    days(2) = 29;
  endif
  if (day >= 1 && day <= days(month))
    date = [year, month, day];
  endif

endfunction

%!assert (lt_birth_date ("33309240064"), [1933, 9, 24])
%!assert (isempty (lt_birth_date ("90000000009")))
%!assert (isempty (lt_birth_date ("33313240064")))
%!assert (isempty (lt_birth_date ("abc")))
%!error <Invalid call> lt_birth_date ()
