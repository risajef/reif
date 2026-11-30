class
	ARRAY_CURSOR_CAPACITY

feature -- Regression

	past_largest_traversable_array
		local
			values: V_ARRAY [INTEGER]
			cursor: V_ARRAY_ITERATOR [INTEGER]
			last: INTEGER
		do
			last := {INTEGER}.max_value - 1
			create values.make (1, last)
			cursor := values.at (last)
			cursor.forth
			check sentinel: cursor.index_ = {INTEGER}.max_value end
			check past_last: cursor.after end
			cursor.go_after
			check same_sentinel: cursor.index_ = {INTEGER}.max_value end
		end

end
