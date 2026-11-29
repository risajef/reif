class
	CHARACTER_CODE

feature -- Tests

	code_of_a: INTEGER
			-- Exercise character codes in both a body and a postcondition.
	do
			Result := ('A').code
	ensure
			known_code: Result = 65
			exact_code: Result = ('A').code
	end

end
