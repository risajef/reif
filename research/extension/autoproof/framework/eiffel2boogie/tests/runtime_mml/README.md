## Testing contracts with MML

Run routines through AutoTest with assertion monitoring enabled to check
their contracts on concrete inputs. For array models use
`array.to_mml_sequence` or `array.to_mml_set`. These queries snapshot the
contents, so an expression such as `old array.to_mml_sequence` retains the
pre-call sequence even if the implementation later updates the array.
Sequence equality checks the element values in order.

The [runtime MML example](runtime_mml.e)
checks a model postcondition against an array update. Its ECF enables the
runtime assertions. Compile it with the AutoProof base library available
through `AP`, then run the executable once normally and once with `--bad`
to exercise the negative case. Other verification-only annotations and MML
features with no Eiffel implementation still require executable counterparts.
