## Check digit shared by personal, company and VAT codes: weights 1 to 9 repeating,
## and if that gives 10, a second pass starting from weight 3.

function c = check_digit (d)

  i = 0:numel (d) - 1;
  c = mod (sum ((1 + mod (i, 9)) .* d), 11);
  if (c == 10)
    c = mod (mod (sum ((1 + mod (i + 2, 9)) .* d), 11), 10);
  endif

endfunction
