class
	LINKED_CURSOR_REMOVAL_CELLS

feature -- Regression

	singly_remove (cursor: V_LINKED_LIST_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			three_cells: cursor.target.cells.count = 3
			three_items: cursor.sequence.count = 3
			in_middle: cursor.index_ = 2
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
		local
			survivors: MML_SEQUENCE [V_LINKABLE [INTEGER]]
		do
			survivors := cursor.target.cells.removed_at (2)
			cursor.remove
			check cells_preserved: cursor.target.cells ~ survivors end
		ensure
			modify (cursor, cursor.target)
		end

	singly_remove_left (cursor: V_LINKED_LIST_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			three_cells: cursor.target.cells.count = 3
			three_items: cursor.sequence.count = 3
			in_middle: cursor.index_ = 2
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
		local
			survivors: MML_SEQUENCE [V_LINKABLE [INTEGER]]
		do
			survivors := cursor.target.cells.removed_at (1)
			cursor.remove_left
			check cells_preserved: cursor.target.cells ~ survivors end
		ensure
			modify (cursor, cursor.target)
		end

	singly_remove_right (cursor: V_LINKED_LIST_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			three_cells: cursor.target.cells.count = 3
			three_items: cursor.sequence.count = 3
			in_middle: cursor.index_ = 2
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
		local
			survivors: MML_SEQUENCE [V_LINKABLE [INTEGER]]
		do
			survivors := cursor.target.cells.removed_at (3)
			cursor.remove_right
			check cells_preserved: cursor.target.cells ~ survivors end
		ensure
			modify (cursor, cursor.target)
		end

	doubly_remove (cursor: V_DOUBLY_LINKED_LIST_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			three_cells: cursor.target.cells.count = 3
			three_items: cursor.sequence.count = 3
			in_middle: cursor.index_ = 2
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
		local
			survivors: MML_SEQUENCE [V_DOUBLY_LINKABLE [INTEGER]]
		do
			survivors := cursor.target.cells.removed_at (2)
			cursor.remove
			check cells_preserved: cursor.target.cells ~ survivors end
		ensure
			modify (cursor, cursor.target)
		end

	doubly_remove_left (cursor: V_DOUBLY_LINKED_LIST_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			three_cells: cursor.target.cells.count = 3
			three_items: cursor.sequence.count = 3
			in_middle: cursor.index_ = 2
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
		local
			survivors: MML_SEQUENCE [V_DOUBLY_LINKABLE [INTEGER]]
		do
			survivors := cursor.target.cells.removed_at (1)
			cursor.remove_left
			check cells_preserved: cursor.target.cells ~ survivors end
		ensure
			modify (cursor, cursor.target)
		end

	doubly_remove_right (cursor: V_DOUBLY_LINKED_LIST_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			three_cells: cursor.target.cells.count = 3
			three_items: cursor.sequence.count = 3
			in_middle: cursor.index_ = 2
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
		local
			survivors: MML_SEQUENCE [V_DOUBLY_LINKABLE [INTEGER]]
		do
			survivors := cursor.target.cells.removed_at (3)
			cursor.remove_right
			check cells_preserved: cursor.target.cells ~ survivors end
		ensure
			modify (cursor, cursor.target)
		end

end
