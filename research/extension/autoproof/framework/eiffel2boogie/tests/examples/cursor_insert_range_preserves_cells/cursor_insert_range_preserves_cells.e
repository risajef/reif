class
	CURSOR_INSERT_RANGE_PRESERVES_CELLS

feature -- Regression

	singly_left (cursor: V_LINKED_LIST_ITERATOR [INTEGER]; input: V_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			two_values: cursor.sequence.count = 2
			position: cursor.index_ = 2
			two_cells: cursor.target.cells.count = 2
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
			input_wrapped: input.is_wrapped
			input_target_wrapped: input.target.is_wrapped
			different_target: input.target /= cursor.target
			one_item_left: input.index_ = 1 and input.sequence.count = 1
		local
			first, second: V_LINKABLE [INTEGER]
			prefix, suffix: MML_SEQUENCE [V_LINKABLE [INTEGER]]
		do
			prefix := cursor.target.cells.front (1)
			suffix := cursor.target.cells.tail (2)
			first := prefix.first
			second := suffix.first
			cursor.insert_left (input)
			check
				prefix_preserved: cursor.target.cells.front (1) ~ prefix
				suffix_preserved: cursor.target.cells.tail (3) ~ suffix
				cells_preserved: cursor.target.cells [1] = first and cursor.target.cells [3] = second
			end
		ensure
			modify (cursor, cursor.target, input)
		end

	singly_right (cursor: V_LINKED_LIST_ITERATOR [INTEGER]; input: V_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			two_values: cursor.sequence.count = 2
			position: cursor.index_ = 1
			two_cells: cursor.target.cells.count = 2
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
			input_wrapped: input.is_wrapped
			input_target_wrapped: input.target.is_wrapped
			different_target: input.target /= cursor.target
			one_item_left: input.index_ = 1 and input.sequence.count = 1
		local
			first, second: V_LINKABLE [INTEGER]
			prefix, suffix: MML_SEQUENCE [V_LINKABLE [INTEGER]]
		do
			prefix := cursor.target.cells.front (1)
			suffix := cursor.target.cells.tail (2)
			first := prefix.first
			second := suffix.first
			cursor.insert_right (input)
			check
				prefix_preserved: cursor.target.cells.front (1) ~ prefix
				suffix_preserved: cursor.target.cells.tail (3) ~ suffix
				cells_preserved: cursor.target.cells [1] = first and cursor.target.cells [3] = second
			end
		ensure
			modify (cursor, cursor.target, input)
		end

	doubly_left (cursor: V_DOUBLY_LINKED_LIST_ITERATOR [INTEGER]; input: V_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			two_values: cursor.sequence.count = 2
			position: cursor.index_ = 2
			two_cells: cursor.target.cells.count = 2
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
			input_wrapped: input.is_wrapped
			input_target_wrapped: input.target.is_wrapped
			different_target: input.target /= cursor.target
			one_item_left: input.index_ = 1 and input.sequence.count = 1
		local
			first, second: V_DOUBLY_LINKABLE [INTEGER]
			prefix, suffix: MML_SEQUENCE [V_DOUBLY_LINKABLE [INTEGER]]
		do
			prefix := cursor.target.cells.front (1)
			suffix := cursor.target.cells.tail (2)
			first := prefix.first
			second := suffix.first
			cursor.insert_left (input)
			check
				prefix_preserved: cursor.target.cells.front (1) ~ prefix
				suffix_preserved: cursor.target.cells.tail (3) ~ suffix
				cells_preserved: cursor.target.cells [1] = first and cursor.target.cells [3] = second
			end
		ensure
			modify (cursor, cursor.target, input)
		end

	doubly_right (cursor: V_DOUBLY_LINKED_LIST_ITERATOR [INTEGER]; input: V_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			two_values: cursor.sequence.count = 2
			position: cursor.index_ = 1
			two_cells: cursor.target.cells.count = 2
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
			input_wrapped: input.is_wrapped
			input_target_wrapped: input.target.is_wrapped
			different_target: input.target /= cursor.target
			one_item_left: input.index_ = 1 and input.sequence.count = 1
		local
			first, second: V_DOUBLY_LINKABLE [INTEGER]
			prefix, suffix: MML_SEQUENCE [V_DOUBLY_LINKABLE [INTEGER]]
		do
			prefix := cursor.target.cells.front (1)
			suffix := cursor.target.cells.tail (2)
			first := prefix.first
			second := suffix.first
			cursor.insert_right (input)
			check
				prefix_preserved: cursor.target.cells.front (1) ~ prefix
				suffix_preserved: cursor.target.cells.tail (3) ~ suffix
				cells_preserved: cursor.target.cells [1] = first and cursor.target.cells [3] = second
			end
		ensure
			modify (cursor, cursor.target, input)
		end

end
