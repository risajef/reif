class
	CURSOR_PUT_PRESERVES_CELLS

feature -- Regression

	singly (cursor: V_LINKED_LIST_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			two_cells: cursor.target.cells.count = 2
			at_second: cursor.index_ = 2
			on_item: cursor.sequence.domain [cursor.index_]
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
		local
			first, second: V_LINKABLE [INTEGER]
		do
			first := cursor.target.cells [1]
			second := cursor.target.cells [2]
			cursor.put (42)
			check
				cells_preserved: cursor.target.cells [1] = first and cursor.target.cells [2] = second
				item_replaced: cursor.target.sequence [2] = 42
			end
		ensure
			modify (cursor, cursor.target)
		end

	doubly (cursor: V_DOUBLY_LINKED_LIST_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			two_cells: cursor.target.cells.count = 2
			at_second: cursor.index_ = 2
			on_item: cursor.sequence.domain [cursor.index_]
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
		local
			first, second: V_DOUBLY_LINKABLE [INTEGER]
		do
			first := cursor.target.cells [1]
			second := cursor.target.cells [2]
			cursor.put (42)
			check
				cells_preserved: cursor.target.cells [1] = first and cursor.target.cells [2] = second
				item_replaced: cursor.target.sequence [2] = 42
			end
		ensure
			modify (cursor, cursor.target)
		end

end
