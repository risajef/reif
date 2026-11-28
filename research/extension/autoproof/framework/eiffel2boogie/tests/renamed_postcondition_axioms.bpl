// The parent predicate carries its base guarantee. For the exact child type
// the same predicate carries the guarantee of the renamed override.
const unique ScoreChild: Type;
function parent_score_post(receiver_type: Type, result: int): bool;
axiom (forall t: Type, r: int :: { parent_score_post(t, r) }
  parent_score_post(t, r) ==> r >= 0);
axiom (forall r: int :: { parent_score_post(ScoreChild, r) }
  parent_score_post(ScoreChild, r) ==> r == 7);

procedure renamed_override_strengthens_parent_call(r: int)
  requires parent_score_post(ScoreChild, r);
{
  assert r == 7;
}

procedure same_spelling_does_not_supply_the_postcondition(r: int)
  requires parent_score_post(ScoreChild, r);
{
  assert r == -100;
}
