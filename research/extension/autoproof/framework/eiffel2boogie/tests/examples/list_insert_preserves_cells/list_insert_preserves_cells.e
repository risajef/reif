class
	LIST_INSERT_PRESERVES_CELLS

feature -- Regression

	singly (list: V_LINKED_LIST [INTEGER])
		note
			explicit: wrapping
		require
			list_wrapped: list.is_wrapped
			two_cells: list.cells.count = 2
			observers_open: ∀ o: list.observers ¦ o.is_open
		local
			first, second: V_LINKABLE [INTEGER]
		do
			first := list.cells [1]
			second := list.cells [2]
			list.extend_at (7, 2)
			check
				cells_preserved: list.cells [1] = first and list.cells [3] = second
			end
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
		local
			first, second: V_DOUBLY_LINKABLE [INTEGER]
		do
			first := list.cells [1]
			second := list.cells [2]
			list.extend_at (7, 2)
			check
				cells_preserved: list.cells [1] = first and list.cells [3] = second
			end
		ensure
			modify (list)
		end

end
