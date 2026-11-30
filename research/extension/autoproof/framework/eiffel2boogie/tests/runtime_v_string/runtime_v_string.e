class
	RUNTIME_V_STRING

create
	make

feature {NONE} -- Test driver

	make
		local
			original, exposed: STRING
			text, other, empty, slice: V_STRING
			bytes: MML_SEQUENCE [CHARACTER]
		do
			create original.make_from_string ("ababa")
			create text.make_from_string (original)
			original.put ('z', 1)
			check independent_input: text [1] = 'a' end
			exposed := text.out
			bytes := text.characters_of (exposed)
			check
				output_bytes: bytes.count = 5 and then bytes [1] = 'a' and bytes [2] = 'b' and
					bytes [3] = 'a' and bytes [4] = 'b' and bytes [5] = 'a'
				different_objects: exposed /= original
			end
			exposed.put ('z', 1)
			check independent_output: text [1] = 'a' end
			check independent_snapshot: bytes [1] = 'a' end

			create other.make_from_string ("aba")
			create empty.make_from_string ("")
			check
				prefix: text.starts_with (other)
				suffix: text.ends_with (other)
				first_match: text.substring_index (other, 1) = 1
				second_match: text.substring_index (other, 2) = 3
				empty_at_end: text.substring_index (empty, 6) = 6
				contains: text.has_substring (other)
			end
			slice := text.head (3)
			check head_contents: slice.same_string (other) end
			slice := text.tail (3)
			check tail_contents: slice.same_string (other) end
			slice := text.substring (2, 4)
			check substring_contents: slice.out.same_string ("bab") end
			check
				empty_tail: text.tail (0).is_empty
				clamped_head: text.head (99).same_string (text)
			end

			create other.make_from_string ("ababb")
			check
				ordered: text < other
				absent: not text.has_substring (other)
				equality_distinguishes_content: not text.is_equal_ (other)
			end
			slice := text + other
			check concatenated: slice.out.same_string ("ababaababb") end
			check prefix_ordered: text.head (4) < text end
			create other.make_from_string ("%/192/BC")
			create slice.make_from_string ("%/224/bc")
			check
				latin_1_case: other.is_case_insensitive_equal (slice)
				case_sensitive: not other.same_string (slice)
			end
			other.append (other)
			check self_append: other.out.same_string ("%/192/BC%/192/BC") end
			slice.prepend (slice)
			check self_prepend: slice.out.same_string ("%/224/bc%/224/bc") end
			slice := text + empty
			check concatenation_with_empty: slice.same_string (text) end

			create slice.make_from_string ("a")
			check single_character_hash: slice.hash_code = 97 end
			create slice.make_from_string ("ab")
			slice.multiply (3)
			check all_copies: slice.out.same_string ("ababab") end
			slice.remove_head (1)
			check suffix_retained: slice.out.same_string ("babab") end
			slice.remove_tail (1)
			check prefix_retained: slice.out.same_string ("baba") end
			slice.remove_head (99)
			check oversized_removal: slice.is_empty end
		end

end
