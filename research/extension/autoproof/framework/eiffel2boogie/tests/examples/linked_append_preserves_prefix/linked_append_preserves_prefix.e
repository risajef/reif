class
	LINKED_APPEND_PRESERVES_PREFIX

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
			one_item_left: input.index_ = 1 and input.sequence.count = 1
		local
			prefix: MML_SEQUENCE [V_LINKABLE [INTEGER]]
		do
			prefix := list.cells
			list.append (input)
			check original_cells: list.cells.front (1) ~ prefix end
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
			one_item_left: input.index_ = 1 and input.sequence.count = 1
		local
			prefix: MML_SEQUENCE [V_DOUBLY_LINKABLE [INTEGER]]
		do
			prefix := list.cells
			list.append (input)
			check original_cells: list.cells.front (1) ~ prefix end
		ensure
			modify (list, input)
		end

end
