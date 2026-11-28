note
	description: "Verification regressions for inherited precondition alternatives"
	testing: "autoproof", "type/manual", "execution/isolated"
class
	INHERITED_PRECONDITION_TESTS
inherit
	AP_TEST_EXAMPLES
feature -- Tests

	verify_require_else_keeps_both_paths
		do
			print_file ("parent_rule.e", "[
				class PARENT_RULE
				feature
					score (n: INTEGER): INTEGER
						require non_negative: n >= 0
						do Result := n end
					probe (n: INTEGER): INTEGER
						require non_negative: n >= 0
						do Result := n end
				end
			]")
			print_file ("child_rule.e", "[
				class CHILD_RULE
				inherit PARENT_RULE redefine score, probe end
				feature
					score (n: INTEGER): INTEGER
						require else special: n = -1
						do Result := n end
					probe (n: INTEGER): INTEGER
						require else special: n = -1
						do
							check excludes_special: n /= -1 end
							Result := n
						end
				end
			]")
			print_file ("contract_client.e", "[
				class CONTRACT_CLIENT
				create make
				feature
					make do end
					legal_calls (c: CHILD_RULE)
						local value: INTEGER
						do
							value := c.score (0)
							value := c.score (-1)
						end
					illegal_call (c: CHILD_RULE)
						local value: INTEGER
						do
							value := c.score (-2)
						end
				end
			]")
			print_ecf ("CONTRACT_CLIENT")
			command.add_feature ("legal_calls", "CONTRACT_CLIENT")
			command.add_feature ("illegal_call", "CONTRACT_CLIENT")
			command.add_feature ("probe", "CHILD_RULE")
			verify

			assert ("Both precondition alternatives admit calls",
				across verification_results as r some
					attached {E2B_SUCCESSFUL_VERIFICATION} r and then
					r.context_feature.feature_name.same_string ("legal_calls")
				end)
			assert_verification_failure_with_tag ("inherited_precondition")
			assert_verification_failure_with_tag ("excludes_special")
		end
end
