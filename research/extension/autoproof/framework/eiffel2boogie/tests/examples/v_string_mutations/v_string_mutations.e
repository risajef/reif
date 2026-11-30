class
	V_STRING_MUTATIONS

feature -- Tests

	repeat_content
		local
			text: V_STRING
		do
			create text.make_from_string ("ab")
			text.multiply (3)
			check last_copy: text.sequence.tail (5) = text.sequence.front (2) end
		end

	remove_ends
		local
			text: V_STRING
		do
			create text.make_from_string ("abc")
			text.remove_head (1)
			check kept_suffix: text.sequence.count = 2 and then text.sequence [1] = 'b' end
			text.remove_tail (1)
			check kept_prefix: text.sequence.count = 1 and then text.sequence [1] = 'b' end
			text.remove_tail (5)
			check nothing_left: text.sequence.is_empty end
		end

end
