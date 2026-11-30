class
	ARRAY_CURSOR_QUERIES

feature -- Regression

	read_cursor_at_integer_endpoints
		local
			values: V_ARRAY [INTEGER]
			cursor: V_ARRAY_ITERATOR [INTEGER]
		do
			create values.make_filled ({INTEGER}.max_value, {INTEGER}.max_value, 7)
			cursor := values.at ({INTEGER}.max_value)
			check
				on_item: not cursor.after
				highest_item: cursor.item = 7
			end
			cursor.forth
			check past_item: cursor.after end

			create values.make_filled ({INTEGER}.min_value, {INTEGER}.min_value, 8)
			cursor := values.at ({INTEGER}.min_value)
			check
				on_item: not cursor.after
				lowest_item: cursor.item = 8
			end
		end

	write_cursor_at_upper_integer_endpoint
		local
			values: V_ARRAY [INTEGER]
			cursor: V_ARRAY_ITERATOR [INTEGER]
		do
			create values.make_filled ({INTEGER}.max_value, {INTEGER}.max_value, 7)
			cursor := values.at ({INTEGER}.max_value)
			cursor.put (9)
			check updated: cursor.item = 9 end
		end

end
