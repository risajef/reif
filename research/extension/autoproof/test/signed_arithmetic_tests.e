note
	description: "Verification regressions for Eiffel integer division and conversion"
	testing: "autoproof", "type/manual", "execution/isolated"

class
	SIGNED_ARITHMETIC_TESTS

inherit
	AP_TEST_EXAMPLES

feature -- Tests

	verify_eiffel_arithmetic
		do
			print_file ("arithmetic_demo.e", "[
				class ARITHMETIC_DEMO
				create make
				feature
					make do end

					correct (a, b: INTEGER; x: REAL_64)
						require
							a = -7
							b = 3
							x = -1.5
						do
							check a // b = -2 end
							check a \\ b = -1 end
							check x.truncated_to_integer = -1 end
						end

					incorrect (a, b: INTEGER)
						require
							a = -7
							b = 3
						do
							check euclidean: a \\ b = 2 end
						end

					unsafe (a, b: INTEGER): INTEGER
						do
							Result := a // b
						end

					unrepresentable (a, b: INTEGER): INTEGER
						require
							a = -2147483648
							b = -1
						do
							Result := a // b
						end
				end
			]")
			print_ecf ("ARITHMETIC_DEMO")
			command.add_feature ("correct", "ARITHMETIC_DEMO")
			command.add_feature ("incorrect", "ARITHMETIC_DEMO")
			command.add_feature ("unsafe", "ARITHMETIC_DEMO")
			command.add_feature ("unrepresentable", "ARITHMETIC_DEMO")
			verify

			assert ("Signed arithmetic verifies",
				across verification_results as r some
					attached {E2B_SUCCESSFUL_VERIFICATION} r and then
					r.context_feature.feature_name.same_string ("correct")
				end)
			assert_verification_failure_with_tag ("euclidean")
			assert_verification_failure_with_tag ("nonzero_divisor")
			assert_verification_failure_with_tag ("division_overflow")
		end

end
