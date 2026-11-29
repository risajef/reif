// Activate the empty-removal length axiom. A consistent theory cannot prove False.
procedure empty_removal_probe() {
  var n: int;
  n := Seq#Length(Seq#RemovedAt(Seq#Empty(): Seq int, 1));
  if (n < 0) {
    assert false;
  } else {
    assert false;
  }
}

// Activate membership for a valid removal with an out-of-range source item.
procedure singleton_removal_probe() {
  var s, r: Seq int;
  s := Seq#Singleton(10);
  r := Seq#RemovedAt(s, 1);
  if (Seq#Has(r, Seq#Item(s, 2))) {
    assert false;
  } else {
    assert false;
  }
}

procedure valid_removal_length(s: Seq int, i: int)
  requires 1 <= i && i <= Seq#Length(s);
{
  assert Seq#Length(Seq#RemovedAt(s, i)) == Seq#Length(s) - 1;
}

procedure nested_prefix_preserves_items(s: Seq (Seq int))
  requires Seq#Length(s) > 0;
{
  assert (forall i: int :: 1 <= i && i < Seq#Length(s)
    ==> Seq#Equal(Seq#Item(Seq#ButLast(s), i), Seq#Item(s, i)));
}
