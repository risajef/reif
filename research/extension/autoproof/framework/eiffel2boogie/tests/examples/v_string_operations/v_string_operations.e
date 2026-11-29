class
	V_STRING_OPERATIONS

feature -- Tests

	search_and_order
			-- Exercise string queries over concrete characters.
		local
			text, pattern, missing, empty, higher, lower_case: V_STRING
		do
			create text.make_from_string ("ababa")
			create pattern.make_from_string ("aba")
			create missing.make_from_string ("abb")
			create empty.make_from_string ("")
			create higher.make_from_string ("ababb")
			create lower_case.make_from_string ("ABABA")
			check
				lengths: text.sequence.count = 5 and pattern.sequence.count = 3 and missing.sequence.count = 3
				first_window: text.sequence.interval (1, 3) = pattern.sequence
				second_window: text.sequence.interval (3, 5) = pattern.sequence
				intervening_first_character: text.sequence.interval (2, 4) [1] = 'b'
				patterns_first_character: pattern.sequence [1] = 'a' and missing.sequence [1] = 'a'
				intervening_window: text.sequence.interval (2, 4) /= pattern.sequence
				missing_first: text.sequence.interval (1, 3) /= missing.sequence
				missing_second: text.sequence.interval (2, 4) /= missing.sequence
				missing_third: text.sequence.interval (3, 5) /= missing.sequence
			end
			check
				prefix: text.starts_with (pattern)
				suffix: text.ends_with (pattern)
				missing_pattern: not text.has_substring (missing)
				contains_empty: text.has_substring (empty)
				empty_pattern: text.substring_index (empty, 6) = 6
				ordered: text < higher
				case_sensitive: not text.same_string (lower_case)
				case_insensitive: text.is_case_insensitive_equal (lower_case)
			end
		end

	slices_and_concatenation
			-- Use the sequence contracts of allocating string operations.
		local
			left, right, combined, prefix, suffix, middle: V_STRING
		do
			create left.make_from_string ("ab")
			create right.make_from_string ("cd")
			combined := left + right
			check concatenated: combined.sequence = left.sequence + right.sequence end
			prefix := combined.head (2)
			suffix := combined.tail (2)
			middle := combined.substring (2, 3)
			check
				head_model: prefix.sequence = combined.sequence.front (2)
				tail_model: suffix.sequence = combined.sequence.tail (3)
				substring_model: middle.sequence = combined.sequence.interval (2, 3)
			end
		end

end
