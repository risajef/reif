note
	description: "Tests for Boogie verification output"
	testing: "autoproof"

class
	E2B_BOOGIE_OUTPUT_PARSER_TESTS

inherit
	AP_TEST

feature -- Tests

	test_times_and_timeout
		local
			p: E2B_BOOGIE_OUTPUT_PARSER
		do
			create p.make
			p.parse ("[
				Verifying quick ...
				[TRACE] Using prover: z3
				  [2.000 s, solver resource count: 42, 1 proof obligation] verified
				Verifying slower ...
				  [5.000 s, 1 proof obligation] verified
				Verifying limited ...
				  [10.000 s, 1 proof obligation] timed out
				Boogie program verifier finished with 2 verified, 0 errors, 1 time out
			]", Void)
			assert ("trace matches summary", p.last_result.boogie_errors.is_empty)
			assert_equal ("all outcomes captured", 3, p.last_result.procedure_results.count)
			assert ("longer duration preserved", p.last_result.procedure_results [2].time = 5.0)
			assert ("timeout is inconclusive", p.last_result.procedure_results.last.is_inconclusive)
		end

	test_incomplete_output
		local
			p: E2B_BOOGIE_OUTPUT_PARSER
		do
			create p.make
			p.parse ("", Void)
			assert ("empty output is an error", not p.last_result.boogie_errors.is_empty)

			p.parse ("Boogie program verifier finished with 0 verified, 1 error", Void)
			assert ("missing error details detected", not p.last_result.boogie_errors.is_empty)

			p.parse ("Boogie program verifier finished with 0 verified, 0 errors", Void)
			assert ("empty completed run parses", p.last_result.boogie_errors.is_empty)
		end

end
