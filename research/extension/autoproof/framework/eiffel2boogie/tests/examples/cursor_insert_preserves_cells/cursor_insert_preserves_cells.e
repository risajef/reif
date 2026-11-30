class
	CURSOR_INSERT_PRESERVES_CELLS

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
		local
			original_cells: MML_SEQUENCE [V_LINKABLE [INTEGER]]
		do
			original_cells := cursor.target.cells
			cursor.extend_left (7)
			check original_cells_preserved: cursor.target.cells.removed_at (2) ~ original_cells end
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
		local
			original_cells: MML_SEQUENCE [V_DOUBLY_LINKABLE [INTEGER]]
		do
			original_cells := cursor.target.cells
			cursor.extend_left (7)
			check original_cells_preserved: cursor.target.cells.removed_at (2) ~ original_cells end
		ensure
			modify (cursor, cursor.target)
		end

end
