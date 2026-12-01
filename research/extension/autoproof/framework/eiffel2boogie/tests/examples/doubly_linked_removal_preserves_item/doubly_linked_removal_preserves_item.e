class
	DOUBLY_LINKED_REMOVAL_PRESERVES_ITEM

feature -- Regression

	remove_front (list: V_DOUBLY_LINKED_LIST [INTEGER])
		note
			explicit: wrapping
		require
			list_wrapped: list.is_wrapped
			two_items: list.sequence.count = 2
			two_cells: list.cells.count = 2
			observers_open: ∀ o: list.observers ¦ o.is_open
		local
			removed: V_DOUBLY_LINKABLE [INTEGER]
			item_before: INTEGER
		do
			removed := list.cells [1]
			item_before := removed.item
			list.remove_front
			check item_preserved: removed.item = item_before end
		ensure
			modify (list)
		end

	remove_back (list: V_DOUBLY_LINKED_LIST [INTEGER])
		note
			explicit: wrapping
		require
			list_wrapped: list.is_wrapped
			two_items: list.sequence.count = 2
			two_cells: list.cells.count = 2
			observers_open: ∀ o: list.observers ¦ o.is_open
		local
			removed: V_DOUBLY_LINKABLE [INTEGER]
			item_before: INTEGER
		do
			removed := list.cells [2]
			item_before := removed.item
			list.remove_back
			check item_preserved: removed.item = item_before end
		ensure
			modify (list)
		end

	remove_at (list: V_DOUBLY_LINKED_LIST [INTEGER])
		note
			explicit: wrapping
		require
			list_wrapped: list.is_wrapped
			three_items: list.sequence.count = 3
			three_cells: list.cells.count = 3
			observers_open: ∀ o: list.observers ¦ o.is_open
		local
			removed: V_DOUBLY_LINKABLE [INTEGER]
			item_before: INTEGER
		do
			removed := list.cells [2]
			item_before := removed.item
			list.remove_at (2)
			check item_preserved: removed.item = item_before end
		ensure
			modify (list)
		end

end
