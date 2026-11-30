class
	ARRAY_CURSOR_BOUNDARIES

feature -- Regression

	cursor_at_extreme_indexes
		local
			values: V_ARRAY [INTEGER]
			cursor: V_ARRAY_ITERATOR [INTEGER]
			highest, found, missing: INTEGER
		do
			highest := {INTEGER}.max_value
			create values.make_filled (highest, highest, 7)
			cursor := values.at ({INTEGER}.min_value)
			check below_range: cursor.index_ = 0 end
			values.forget_iterator (cursor)
			cursor := values.at (highest)
			check on_item: cursor.index_ = 1 end
			values.forget_iterator (cursor)
			found := values.index_of (7)
			missing := values.index_of (8)
			check found_at_upper: found = highest end
			check missing_out_of_range: missing = {INTEGER}.min_value end

			create values.make_filled ({INTEGER}.min_value, {INTEGER}.min_value, 7)
			cursor := values.at (highest)
			check above_range: cursor.index_ = 2 end
		end

end
