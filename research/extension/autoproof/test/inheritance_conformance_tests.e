note
	description: "Verification regressions for nonconforming inheritance"
	testing: "autoproof", "type/manual", "execution/isolated"

class
	INHERITANCE_CONFORMANCE_TESTS

inherit
	AP_TEST_EXAMPLES

feature -- Tests

	verify_parent_attachment
		do
			print_file ("conformance_parent.e", "[
				class CONFORMANCE_PARENT
				end
			]")
			print_file ("conforming_child.e", "[
				class CONFORMING_CHILD
				inherit CONFORMANCE_PARENT
				end
			]")
			print_file ("nonconforming_child.e", "[
				frozen class NONCONFORMING_CHILD
				inherit {NONE} CONFORMANCE_PARENT
				end
			]")
			print_file ("conformance_demo.e", "[
				class CONFORMANCE_DEMO
				create make
				feature
					make do end

					correct (x: CONFORMING_CHILD; y: NONCONFORMING_CHILD)
						local
							a, b: ANY
						do
							a := x
							b := y
							check attached {CONFORMANCE_PARENT} a end
							check not attached {CONFORMANCE_PARENT} b end
						end

					incorrect (x: NONCONFORMING_CHILD)
						local
							a: ANY
						do
							a := x
							check spurious_parent: attached {CONFORMANCE_PARENT} a end
						end
				end
			]")
			print_ecf ("CONFORMANCE_DEMO")
			command.add_feature ("correct", "CONFORMANCE_DEMO")
			command.add_feature ("incorrect", "CONFORMANCE_DEMO")
			verify

			assert ("Only the conforming parent is attached",
				across verification_results as r some
					attached {E2B_SUCCESSFUL_VERIFICATION} r and then
					r.context_feature.feature_name.same_string ("correct")
				end)
			assert_verification_failure_with_tag ("spurious_parent")
		end

end
