note
	description: "Verification regressions for polymorphic object equality"
	testing: "autoproof", "type/manual", "execution/isolated"

class
	REFERENCE_EQUALITY_TESTS

inherit
	AP_TEST_EXAMPLES

feature -- Tests

	verify_equal_distinct_objects
		do
			print_file ("equal_value.e", "[
				frozen class EQUAL_VALUE
				inherit ANY redefine is_equal end
				feature
					is_equal (other: like Current): BOOLEAN
						note
							status: functional
						do
							Result := True
						end
				end
			]")
			print_file ("equality_demo.e", "[
				class EQUALITY_DEMO
				create make
				feature
					make do end

					correct (a, b: EQUAL_VALUE)
						require
							a /= b
						do
							check a ~ b end
							check a ~ a end
							check not (a ~ Void) end
							check Void ~ Void end
						end

					incorrect (a, b: EQUAL_VALUE)
						require
							a /= b
						do
							check identity_only: not (a ~ b) end
						end
				end
			]")
			print_ecf ("EQUALITY_DEMO")
			command.add_feature ("correct", "EQUALITY_DEMO")
			command.add_feature ("incorrect", "EQUALITY_DEMO")
			verify

			assert ("Distinct equal objects and Void comparisons verify",
				across verification_results as r some
					attached {E2B_SUCCESSFUL_VERIFICATION} r and then
					r.context_feature.feature_name.same_string ("correct")
				end)
			assert_verification_failure_with_tag ("identity_only")
		end

end
