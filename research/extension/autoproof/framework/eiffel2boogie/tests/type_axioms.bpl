// Inheritance axioms in the form emitted by E2B_TYPE_TRANSLATOR.
const unique Parent, Child, Sibling, ImplementationOnly: Type;
axiom is_subtype(Parent, ANY);
axiom is_subtype(Child, Parent);
axiom is_subtype(Sibling, Parent);
// The Eiffel class inherits implementation from Parent with inherit {NONE}.
axiom is_subtype(ImplementationOnly, ANY);
axiom (forall t: Type :: { is_subtype(Parent, t) }
  is_subtype(Parent, t) <==> t == Parent || is_subtype(ANY, t));
axiom (forall t: Type :: { is_subtype(Child, t) }
  is_subtype(Child, t) <==> t == Child || is_subtype(Parent, t));
axiom (forall t: Type :: { is_subtype(Sibling, t) }
  is_subtype(Sibling, t) <==> t == Sibling || is_subtype(Parent, t));

axiom (forall t: Type :: { is_subtype(ImplementationOnly, t) }
  is_subtype(ImplementationOnly, t) <==> t == ImplementationOnly || is_subtype(ANY, t));

procedure type_partial_order(a, b, c: Type) {
  assert is_subtype(a, a);
  assert is_subtype(a, b) && is_subtype(b, c) ==> is_subtype(a, c);
  assert is_subtype(a, b) && is_subtype(b, a) ==> a == b;
}

procedure inheritance_and_attachment(h: HeapType, o: ref)
  requires o != Void && h[o, allocated] && type_of(o) == Child;
{
  assert is_subtype(Child, ANY);
  assert !is_subtype(Child, Sibling);
  assert !is_subtype(ImplementationOnly, Parent);
  assert attached(h, o, Parent);
  assert !attached(h, Void, Parent);
}

procedure reverse_conformance_probe() {
  assert is_subtype(Parent, Child) || is_subtype(ImplementationOnly, Parent);
}
