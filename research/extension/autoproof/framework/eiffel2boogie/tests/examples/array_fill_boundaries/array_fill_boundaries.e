class
	ARRAY_FILL_BOUNDARIES

feature -- Regression

	fill_and_clear_last_integer
		local
			values: V_ARRAY [INTEGER]
			last: INTEGER
		do
			last := {INTEGER}.max_value
			create values.make_filled (last - 1, last, 5)
			values.fill (7, last, last)
			check
				filled: values.sequence [2] = 7
				first_unchanged: values.sequence [1] = 5
			end
			values.clear (last, last)
			check
				cleared: values.sequence [2] = 0
				first_unchanged: values.sequence [1] = 5
			end
		end

end
