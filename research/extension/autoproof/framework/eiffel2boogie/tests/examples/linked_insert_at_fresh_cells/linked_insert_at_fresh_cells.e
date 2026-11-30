class
	LINKED_INSERT_AT_FRESH_CELLS

feature -- Regression

	singly (list: V_LINKED_LIST [INTEGER]; input: V_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			list_wrapped: list.is_wrapped
			one_cell: list.cells.count = 1
			observers_open: ∀ o: list.observers ¦ o.is_open
			input_wrapped: input.is_wrapped
			input_target_wrapped: input.target.is_wrapped
			different_target: input.target /= list
			two_items_left: input.index_ = 1 and input.sequence.count = 2
		do
			list.insert_at (input, 2)
			check inserted_cells_fresh: list.cells [2].is_fresh and list.cells [3].is_fresh end
		ensure
			modify (list, input)
		end

	doubly (list: V_DOUBLY_LINKED_LIST [INTEGER]; input: V_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			list_wrapped: list.is_wrapped
			one_cell: list.cells.count = 1
			observers_open: ∀ o: list.observers ¦ o.is_open
			input_wrapped: input.is_wrapped
			input_target_wrapped: input.target.is_wrapped
			different_target: input.target /= list
			two_items_left: input.index_ = 1 and input.sequence.count = 2
		do
			list.insert_at (input, 2)
			check inserted_cells_fresh: list.cells [2].is_fresh and list.cells [3].is_fresh end
		ensure
			modify (list, input)
		end

end
