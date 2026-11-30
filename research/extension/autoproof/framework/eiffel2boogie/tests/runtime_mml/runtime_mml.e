class
	RUNTIME_MML

create
	make

feature {NONE} -- Test driver

	make
		local
			l_values: ARRAY [INTEGER]
			l_snapshot: MML_SEQUENCE [INTEGER]
			l_removed: MML_SEQUENCE [INTEGER]
			l_items: MML_SET [INTEGER]
			l_sum: INTEGER
		do
			create l_values.make_filled (3, -2, 0)
			if (create {ARGUMENTS_32}).argument_count = 0 then
				l_snapshot := l_values.to_mml_sequence
				replace_first (l_values, 8, 8)
				check old_value_is_unchanged: l_snapshot [1] = 3 end
				check new_value_is_visible: l_values.to_mml_sequence [1] = 8 end
				across l_values.to_mml_sequence as value loop
					l_sum := l_sum + value
				end
				check sequence_iteration: l_sum = 14 end
				l_items := l_values.to_mml_set
				check set_deduplicates: l_items.count = 2 end
				check empty_snapshot: (create {ARRAY [INTEGER]}.make_empty).to_mml_sequence.is_empty end
				l_removed := (<<1, 2, 3>>).to_mml_sequence.removed_at (3)
				check removed_last: l_removed.count = 2 and then l_removed [1] = 1 and then l_removed [2] = 2 end
				l_removed := (<<1, 2, 3>>).to_mml_sequence.removed_at (1)
				check removed_first: l_removed.count = 2 and then l_removed [1] = 2 and then l_removed [2] = 3 end
				check
					interval_after_end: (<<1>>).to_mml_sequence.interval (3, 3).is_empty
					tail_after_end: (<<1>>).to_mml_sequence.tail ({INTEGER}.max_value).is_empty
					without_prefix_zero: (<<1, 2>>).to_mml_sequence.without_prefix (0) ~ (<<1, 2>>).to_mml_sequence
					without_prefix_one: (<<1, 2>>).to_mml_sequence.without_prefix (1) ~ (<<2>>).to_mml_sequence
					without_prefix_maximum: (<<1>>).to_mml_sequence.without_prefix ({INTEGER}.max_value).is_empty
					reversed_interval: (<<1, 2, 3>>).to_mml_sequence.interval (3, 1).is_empty
					clamped_interval: (<<1, 2, 3>>).to_mml_sequence.interval (0, 2) ~ (<<1, 2>>).to_mml_sequence
				end
				sequence_identity
			else
				replace_first (l_values, 8, 9)
			end
		end

	sequence_identity
		local
			first, equal_text: STRING
			values: ARRAY [STRING]
			items, equal_items: MML_SEQUENCE [STRING]
		do
			create first.make_from_string ("same")
			create equal_text.make_from_string ("same")
			values := <<first, equal_text, first>>
			values.compare_objects
			items := values.to_mml_sequence
			equal_items := (<<equal_text, equal_text, first>>).to_mml_sequence
			check
				distinct_equal_strings: first /= equal_text and then first ~ equal_text
				sequence_equality_uses_identity: not (items ~ equal_items)
				prefix_uses_identity: not (<<equal_text>>).to_mml_sequence.is_prefix_of (items)
				constant_uses_identity: not items.is_constant (first)
			membership_uses_identity: not (<<first>>).to_mml_sequence.has (equal_text)
				first_occurrence: items.index_of (first) = 1
			absent_occurrence: (<<first>>).to_mml_sequence.index_of (equal_text) = 0
				occurrences_use_identity: items.occurrences (first) = 2
			duplicate_reference: not items.no_duplicates
			distinct_references: (<<first, equal_text>>).to_mml_sequence.no_duplicates
			empty_is_unique: (create {MML_SEQUENCE [STRING]}).no_duplicates
			end
		end

	replace_first (a_values: ARRAY [INTEGER]; a_value, a_expected: INTEGER)
			-- Update the first array slot and check the model postcondition.
		require
			nonempty: not a_values.is_empty
		do
			a_values [a_values.lower] := a_value
		ensure
			model_update: a_values.to_mml_sequence ~ (old a_values.to_mml_sequence).replaced_at (1, a_expected)
		end

end
