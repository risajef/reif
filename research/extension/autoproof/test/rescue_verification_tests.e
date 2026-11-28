note
	description: "Verification regressions for unsupported rescue and retry"
	testing: "autoproof", "type/manual", "execution/isolated"

class
	RESCUE_VERIFICATION_TESTS

inherit
	AP_TEST_EXAMPLES

feature -- Tests

	verify_rescue_is_rejected
		local
			formatter: STRING_TEXT_FORMATTER
		do
			print_file ("rescue_demo.e", "[
				class RESCUE_DEMO
				create make
				feature
					make do end

					normal: INTEGER
						do
							Result := 7
						ensure
							Result = 7
						end

					with_retry: INTEGER
						do
							Result := 7
						ensure
							Result = 7
						rescue
							retry
						end
				end
			]")
			print_ecf ("RESCUE_DEMO")
			command.add_feature ("normal", "RESCUE_DEMO")
			command.add_feature ("with_retry", "RESCUE_DEMO")
			verify

			assert ("The ordinary body verifies",
				across verification_results as r some
					attached {E2B_SUCCESSFUL_VERIFICATION} r and then
					r.context_feature.feature_name.same_string ("normal")
				end)
			assert ("A rescue routine is never reported as verified",
				across verification_results as r all
					not attached {E2B_SUCCESSFUL_VERIFICATION} r or else
					not r.context_feature.feature_name.same_string ("with_retry")
				end)
			create formatter
			across verification_results as r loop
				if attached {E2B_AUTOPROOF_ERROR} r as e and then
					attached e.context_feature as f and then f.feature_name.same_string ("with_retry")
				then
					e.single_line_message (formatter)
				end
			end
			assert ("The unsupported rescue is diagnosed", formatter.buffer.has_substring ("Rescue clauses and retry"))
		end

end
