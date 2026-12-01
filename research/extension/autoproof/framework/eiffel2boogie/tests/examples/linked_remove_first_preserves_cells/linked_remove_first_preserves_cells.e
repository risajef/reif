class
	LINKED_REMOVE_FIRST_PRESERVES_CELLS

feature -- Regression

	singly (list: V_LINKED_LIST [INTEGER])
		note
			explicit: wrapping
		require
			list_wrapped: list.is_wrapped
			observers_open: ∀ o: list.observers ¦ o.is_open
			three_items: list.sequence.count = 3
			three_cells: list.cells.count = 3
			two_matches: list.sequence [1] = 7 and list.sequence [2] = 7 and list.sequence [3] = 11
		local
			original_cells: MML_SEQUENCE [V_LINKABLE [INTEGER]]
		do
			original_cells := list.cells
			list.remove (7)
			check first_cell_only_removed: list.cells ~ original_cells.tail (2) end
		ensure
			modify (list)
		end

	doubly (list: V_DOUBLY_LINKED_LIST [INTEGER])
		note
			explicit: wrapping
		require
			list_wrapped: list.is_wrapped
			observers_open: ∀ o: list.observers ¦ o.is_open
			three_items: list.sequence.count = 3
			three_cells: list.cells.count = 3
			two_matches: list.sequence [1] = 7 and list.sequence [2] = 7 and list.sequence [3] = 11
		local
			original_cells: MML_SEQUENCE [V_DOUBLY_LINKABLE [INTEGER]]
		do
			original_cells := list.cells
			list.remove (7)
			check first_cell_only_removed: list.cells ~ original_cells.tail (2) end
		ensure
			modify (list)
		end

end
