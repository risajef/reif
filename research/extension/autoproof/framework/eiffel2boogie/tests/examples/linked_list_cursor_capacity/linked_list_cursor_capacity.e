class
	LINKED_LIST_CURSOR_CAPACITY

feature -- Regression

	singly (list: V_LINKED_LIST [INTEGER])
		note
			explicit: wrapping
		require
			wrapped_list: list.is_wrapped
		local
			cursor: V_LINKED_LIST_ITERATOR [INTEGER]
		do
			check list.inv end
			check reserved_after_index: list.sequence.count < {INTEGER}.max_value end
			if list.sequence.count = {INTEGER}.max_value - 1 then
				cursor := list.at ({INTEGER}.max_value - 1)
				cursor.forth
				check after_last: cursor.after and then cursor.index_ = {INTEGER}.max_value end
				cursor.go_after
				check same_after_index: cursor.index_ = {INTEGER}.max_value end
				list.forget_iterator (cursor)
			end
		ensure
			modify (list)
		end

	doubly (list: V_DOUBLY_LINKED_LIST [INTEGER])
		note
			explicit: wrapping
		require
			wrapped_list: list.is_wrapped
		local
			cursor: V_DOUBLY_LINKED_LIST_ITERATOR [INTEGER]
		do
			check list.inv end
			check reserved_after_index: list.sequence.count < {INTEGER}.max_value end
			if list.sequence.count = {INTEGER}.max_value - 1 then
				cursor := list.at ({INTEGER}.max_value - 1)
				cursor.forth
				check after_last: cursor.after and then cursor.index_ = {INTEGER}.max_value end
				cursor.go_after
				check same_after_index: cursor.index_ = {INTEGER}.max_value end
				list.forget_iterator (cursor)
			end
		ensure
			modify (list)
		end

	last_available_slot (list: V_LINKED_LIST [INTEGER])
		note
			explicit: wrapping
		require
			wrapped_list: list.is_wrapped
			no_iterators: list.observers.is_empty
			one_slot_left: list.sequence.count = {INTEGER}.max_value - 2
		do
			list.extend_back (7)
			check capacity_reached: list.sequence.count = {INTEGER}.max_value - 1 end
			check appended: list.sequence.last = 7 end
		ensure
			modify (list)
		end

end
