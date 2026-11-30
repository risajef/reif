class
	V_STRING_CONVERSION

feature -- Tests

	round_trip (source: STRING)
		require
			source_closed: source.closed
		local
			text: V_STRING
			native_copy: STRING
		do
			create text.make_from_string (source)
			native_copy := text.out
			check
				independent_copy: native_copy /= source
				same_bytes: text.characters_of (native_copy) = text.characters_of (source)
			end
		end

end
