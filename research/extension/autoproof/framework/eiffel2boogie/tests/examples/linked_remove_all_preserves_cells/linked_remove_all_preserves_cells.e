class
	LINKED_REMOVE_ALL_PRESERVES_CELLS

feature -- Regression

	singly (list: V_LINKED_LIST [INTEGER])
		note
			explicit: wrapping
		require
			list_wrapped: list.is_wrapped
			observers_open: ∀ o: list.observers ¦ o.is_open
			four_items: list.sequence.count = 4
			four_cells: list.cells.count = 4
			two_matches: list.sequence [1] = 7 and list.sequence [2] = 11 and
				list.sequence [3] = 7 and list.sequence [4] = 11
		local
			original_cells: MML_SEQUENCE [V_LINKABLE [INTEGER]]
			original_values: MML_SEQUENCE [INTEGER]
		do
			original_values := list.sequence
			original_cells := list.cells
			check list.inv_only ("stores_link_cells") end
			use_definition (list.retained_cells (original_values, original_cells, 7))
			use_definition (list.retained_cells (original_values.front (3), original_cells.front (3), 7))
			use_definition (list.retained_cells (original_values.front (2), original_cells.front (2), 7))
			use_definition (list.retained_cells (original_values.front (1), original_cells.front (1), 7))
			use_definition (list.retained_cells (original_values.front (0), original_cells.front (0), 7))
			list.remove_all (7)
			check surviving_cells: list.cells ~ original_cells.removed_at (3).removed_at (1) end
		ensure
			modify (list)
		end

	doubly (list: V_DOUBLY_LINKED_LIST [INTEGER])
		note
			explicit: wrapping
		require
			list_wrapped: list.is_wrapped
			observers_open: ∀ o: list.observers ¦ o.is_open
			four_items: list.sequence.count = 4
			four_cells: list.cells.count = 4
			two_matches: list.sequence [1] = 7 and list.sequence [2] = 11 and
				list.sequence [3] = 7 and list.sequence [4] = 11
		local
			original_cells: MML_SEQUENCE [V_DOUBLY_LINKABLE [INTEGER]]
			original_values: MML_SEQUENCE [INTEGER]
		do
			original_values := list.sequence
			original_cells := list.cells
			check list.inv_only ("stores_link_cells") end
			use_definition (list.retained_cells (original_values, original_cells, 7))
			use_definition (list.retained_cells (original_values.front (3), original_cells.front (3), 7))
			use_definition (list.retained_cells (original_values.front (2), original_cells.front (2), 7))
			use_definition (list.retained_cells (original_values.front (1), original_cells.front (1), 7))
			use_definition (list.retained_cells (original_values.front (0), original_cells.front (0), 7))
			list.remove_all (7)
			check surviving_cells: list.cells ~ original_cells.removed_at (3).removed_at (1) end
		ensure
			modify (list)
		end

end
