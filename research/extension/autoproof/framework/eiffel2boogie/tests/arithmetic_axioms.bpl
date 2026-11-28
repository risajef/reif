procedure signed_truncating_arithmetic() {
  assert divide(-7, 3) == -2 && modulo(-7, 3) == -1;
  assert divide(7, -3) == -2 && modulo(7, -3) == 1;
  assert divide(-7, -3) == 2 && modulo(-7, -3) == -1;
  assert divide(7, 3) == 2 && modulo(7, 3) == 1;
  assert real_to_integer_32(-1.5) == -1 && real_to_integer_64(1.5) == 1;
}

procedure rejected_euclidean_remainder() {
  assert modulo(-7, 3) == 2;
}
