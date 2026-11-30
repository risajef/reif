class
	CURSOR_INSERT_RIGHT_FRESH_CELLS

feature -- Regression

	singly_right (cursor: V_LINKED_LIST_ITERATOR [INTEGER]; input: V_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			two_values: cursor.sequence.count = 2
			position: cursor.index_ = 1
			two_cells: cursor.target.cells.count = 2
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
			input_wrapped: input.is_wrapped
			input_target_wrapped: input.target.is_wrapped
			different_target: input.target /= cursor.target
			two_items_left: input.index_ = 1 and input.sequence.count = 2
		do
			cursor.insert_right (input)
			check new_cells_fresh: cursor.target.cells [2].is_fresh and cursor.target.cells [3].is_fresh end
		ensure
			modify (cursor, cursor.target, input)
		end

	doubly_right (cursor: V_DOUBLY_LINKED_LIST_ITERATOR [INTEGER]; input: V_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			two_values: cursor.sequence.count = 2
			position: cursor.index_ = 1
			two_cells: cursor.target.cells.count = 2
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
			input_wrapped: input.is_wrapped
			input_target_wrapped: input.target.is_wrapped
			different_target: input.target /= cursor.target
			two_items_left: input.index_ = 1 and input.sequence.count = 2
		do
			cursor.insert_right (input)
			check new_cells_fresh: cursor.target.cells [2].is_fresh and cursor.target.cells [3].is_fresh end
		ensure
			modify (cursor, cursor.target, input)
		end

end
