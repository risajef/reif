class
	CURSOR_INSERT_FRESH_CELL

feature -- Regression

	singly_left (cursor: V_LINKED_LIST_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			two_values: cursor.sequence.count = 2
			two_cells: cursor.target.cells.count = 2
			on_second: cursor.index_ = 2
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
		do
			cursor.extend_left (7)
			check inserted_cell_is_fresh: cursor.target.cells [2].is_fresh end
		ensure
			modify (cursor, cursor.target)
		end

	singly_right (cursor: V_LINKED_LIST_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			two_values: cursor.sequence.count = 2
			two_cells: cursor.target.cells.count = 2
			on_second: cursor.index_ = 2
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
		do
			cursor.extend_right (7)
			check inserted_cell_is_fresh: cursor.target.cells [3].is_fresh end
		ensure
			modify (cursor, cursor.target)
		end

	doubly_left (cursor: V_DOUBLY_LINKED_LIST_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			two_values: cursor.sequence.count = 2
			two_cells: cursor.target.cells.count = 2
			on_second: cursor.index_ = 2
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
		do
			cursor.extend_left (7)
			check inserted_cell_is_fresh: cursor.target.cells [2].is_fresh end
		ensure
			modify (cursor, cursor.target)
		end

	doubly_right (cursor: V_DOUBLY_LINKED_LIST_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			two_values: cursor.sequence.count = 2
			two_cells: cursor.target.cells.count = 2
			on_second: cursor.index_ = 2
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
		do
			cursor.extend_right (7)
			check inserted_cell_is_fresh: cursor.target.cells [3].is_fresh end
		ensure
			modify (cursor, cursor.target)
		end

end
