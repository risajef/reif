class
	LIST_INSERT_RANGE_PRESERVES_CELLS

feature -- Regression

	singly (list: V_LINKED_LIST [INTEGER]; input: V_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			list_wrapped: list.is_wrapped
			two_cells: list.cells.count = 2
			observers_open: ∀ o: list.observers ¦ o.is_open
			input_wrapped: input.is_wrapped
			input_target_wrapped: input.target.is_wrapped
			different_target: input.target /= list
			one_item_left: input.index_ = 1 and input.sequence.count = 1
		local
			first, second: V_LINKABLE [INTEGER]
			prefix, suffix: MML_SEQUENCE [V_LINKABLE [INTEGER]]
		do
			prefix := list.cells.front (1)
			suffix := list.cells.tail (2)
			first := prefix.first
			second := suffix.first
			list.insert_at (input, 2)
			check
				prefix_preserved: list.cells.front (1) ~ prefix
				suffix_preserved: list.cells.tail (3) ~ suffix
				cells_preserved: list.cells [1] = first and list.cells [3] = second
			end
		ensure
			modify (list, input)
		end

	doubly (list: V_DOUBLY_LINKED_LIST [INTEGER]; input: V_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			list_wrapped: list.is_wrapped
			two_cells: list.cells.count = 2
			observers_open: ∀ o: list.observers ¦ o.is_open
			input_wrapped: input.is_wrapped
			input_target_wrapped: input.target.is_wrapped
			different_target: input.target /= list
			one_item_left: input.index_ = 1 and input.sequence.count = 1
		local
			first, second: V_DOUBLY_LINKABLE [INTEGER]
			prefix, suffix: MML_SEQUENCE [V_DOUBLY_LINKABLE [INTEGER]]
		do
			prefix := list.cells.front (1)
			suffix := list.cells.tail (2)
			first := prefix.first
			second := suffix.first
			list.insert_at (input, 2)
			check
				prefix_preserved: list.cells.front (1) ~ prefix
				suffix_preserved: list.cells.tail (3) ~ suffix
				cells_preserved: list.cells [1] = first and list.cells [3] = second
			end
		ensure
			modify (list, input)
		end

end
