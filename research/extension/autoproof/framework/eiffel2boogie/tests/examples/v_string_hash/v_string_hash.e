class
	V_STRING_HASH

feature -- Tests

	hash_of_one_character
		local
			text: V_STRING
		do
			create text.make_from_string ("a")
			check hash_is_byte: text.hash_code = 97 end
		end

end
