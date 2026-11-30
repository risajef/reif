class
	LINKED_INSERT_FRESH_CELL

feature -- Regression

	singly (list: V_LINKED_LIST [INTEGER])
		note
			explicit: wrapping
		require
			list_wrapped: list.is_wrapped
			two_cells: list.cells.count = 2
			observers_open: ∀ o: list.observers ¦ o.is_open
		do
			list.extend_at (7, 2)
			check allocated_cell: list.cells [2].is_fresh end
		ensure
			modify (list)
		end

	doubly (list: V_DOUBLY_LINKED_LIST [INTEGER])
		note
			explicit: wrapping
		require
			list_wrapped: list.is_wrapped
			two_cells: list.cells.count = 2
			observers_open: ∀ o: list.observers ¦ o.is_open
		do
			list.extend_at (7, 2)
			check allocated_cell: list.cells [2].is_fresh end
		ensure
			modify (list)
		end

end
