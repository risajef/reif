// The parent and require-else clauses are independent alternatives.
function admitted(n: int) returns (bool) { n >= 0 || n == -1 }

procedure inherited_precondition_admits_both_paths() {
  assert admitted(0) && admitted(-1) && !admitted(-2);
}

procedure require_else_path_is_reachable(n: int)
  requires admitted(n);
{
  assert n != -1;
}
