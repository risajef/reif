class
	DOUBLY_LINKED_REMOVAL_DETACHES_CELL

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
		do
			removed := list.cells [1]
			list.remove_front
			check removed_detached: removed.left = Void and removed.right = Void and removed.is_wrapped end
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
		do
			removed := list.cells [2]
			list.remove_back
			check removed_detached: removed.left = Void and removed.right = Void and removed.is_wrapped end
		ensure
			modify (list)
		end

	remove_at (list: V_DOUBLY_LINKED_LIST [INTEGER])
		note
			explicit: wrapping
		require
			list_wrapped: list.is_wrapped
			two_items: list.sequence.count = 2
			two_cells: list.cells.count = 2
			observers_open: ∀ o: list.observers ¦ o.is_open
		local
			removed: V_DOUBLY_LINKABLE [INTEGER]
		do
			removed := list.cells [2]
			list.remove_at (2)
			check removed_detached: removed.left = Void and removed.right = Void and removed.is_wrapped end
		ensure
			modify (list)
		end

end
