// The dispatch axiom below models an Eiffel class whose is_equal returns True.
const unique EqualValue, OtherValue: Type;
axiom (forall h: HeapType, a, b: ref :: { object_equal_result(h, a, b) }
  attached_exact(h, a, EqualValue) && attached_exact(h, b, EqualValue)
    ==> object_equal_result(h, a, b));

procedure equality_accepts_distinct_values(h: HeapType, a, b: ref, other: ref)
  requires a != b && attached_exact(h, a, EqualValue) && attached_exact(h, b, EqualValue);
  requires attached_exact(h, other, OtherValue);
{
  assert eiffel_object_equal(h, a, b);
  assert eiffel_object_equal(h, a, a);
  assert !eiffel_object_equal(h, a, other);
  assert !eiffel_object_equal(h, a, Void);
  assert eiffel_object_equal(h, Void, Void);
}

procedure equality_rejects_identity_only(h: HeapType, a, b: ref)
  requires a != b && attached_exact(h, a, EqualValue) && attached_exact(h, b, EqualValue);
{
  assert !eiffel_object_equal(h, a, b);
}
