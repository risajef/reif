note
	description: "Verification regressions for renamed features in descendant postconditions"
	testing: "autoproof", "type/manual", "execution/isolated"
class
	RENAMED_POSTCONDITION_TESTS
inherit
	AP_TEST_EXAMPLES
feature -- Tests

	verify_dispatch_follows_the_renamed_feature
		local
			l_options: E2B_OPTIONS
			l_enabled: BOOLEAN
		do
			print_file ("score_parent.e", "[
				class SCORE_PARENT
				feature
					score: INTEGER
						do Result := 0
						ensure Result >= 0
						end
				end
			]")
			print_file ("score_child.e", "[
				frozen class SCORE_CHILD
				inherit
					SCORE_PARENT
						rename score as actual_score
						redefine actual_score
						end
				feature
					actual_score: INTEGER
						do Result := 7
						ensure then Result = 7
						end
					score: INTEGER
						do Result := -100
						ensure Result = -100
						end
				end
			]")
			print_file ("score_client.e", "[
				class SCORE_CLIENT
				create make
				feature
					make do end
					correct (child: SCORE_CHILD)
						local p: SCORE_PARENT; n: INTEGER
						do
							p := child
							n := p.score
							check n = 7 end
						end
					wrong (child: SCORE_CHILD)
						local p: SCORE_PARENT; n: INTEGER
						do
							p := child
							n := p.score
							check wrong_feature: n = -100 end
						end
				end
			]")
			print_ecf ("SCORE_CLIENT")
			command.add_feature ("correct", "SCORE_CLIENT")
			command.add_feature ("wrong", "SCORE_CLIENT")
			l_options := (create {E2B_SHARED_CONTEXT}).options
			l_enabled := l_options.is_postcondition_predicate_enabled
			l_options.set_postcondition_predicate_enabled (True)
			verify
			l_options.set_postcondition_predicate_enabled (l_enabled)

			assert ("A parent-typed call gets the renamed override's guarantee",
				across verification_results as r some
					attached {E2B_SUCCESSFUL_VERIFICATION} r and then
					r.context_feature.feature_name.same_string ("correct")
				end)
			assert_verification_failure_with_tag ("wrong_feature")
		end
end
