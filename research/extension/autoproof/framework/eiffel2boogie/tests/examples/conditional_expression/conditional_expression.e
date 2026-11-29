class
	CONDITIONAL_EXPRESSION

feature -- Tests

	classify (n: INTEGER): INTEGER
			-- Exercise branch order and guard division with the first branch.
		do
			Result := if n = 0 then
				0
			elseif 12 // n = 6 then
				1
			elseif n > 0 then
				2
			else
				3
			end
		ensure
			first_branch: n = 0 implies Result = 0
			first_elseif: n = 2 implies Result = 1
			second_elseif: n = 4 implies Result = 2
			last_branch: n = -4 implies Result = 3
		end

end
