class
	DOUBLY_LINKED_CURSOR_DETACHES_CELL

feature -- Regression

	remove (cursor: V_DOUBLY_LINKED_LIST_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			three_cells: cursor.target.cells.count = 3
			three_items: cursor.sequence.count = 3
			in_middle: cursor.index_ = 2
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
		local
			removed: V_DOUBLY_LINKABLE [INTEGER]
			item_before: INTEGER
		do
			removed := cursor.target.cells [2]
			item_before := removed.item
			cursor.remove
			check
				removed_detached: removed.left = Void and removed.right = Void and removed.is_wrapped
				item_preserved: removed.item = item_before
			end
		ensure
			modify (cursor, cursor.target)
		end

	remove_left (cursor: V_DOUBLY_LINKED_LIST_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			three_cells: cursor.target.cells.count = 3
			three_items: cursor.sequence.count = 3
			in_middle: cursor.index_ = 2
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
		local
			removed: V_DOUBLY_LINKABLE [INTEGER]
			item_before: INTEGER
		do
			removed := cursor.target.cells [1]
			item_before := removed.item
			cursor.remove_left
			check
				removed_detached: removed.left = Void and removed.right = Void and removed.is_wrapped
				item_preserved: removed.item = item_before
			end
		ensure
			modify (cursor, cursor.target)
		end

	remove_right (cursor: V_DOUBLY_LINKED_LIST_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			three_cells: cursor.target.cells.count = 3
			three_items: cursor.sequence.count = 3
			in_middle: cursor.index_ = 2
			observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
		local
			removed: V_DOUBLY_LINKABLE [INTEGER]
			item_before: INTEGER
		do
			removed := cursor.target.cells [3]
			item_before := removed.item
			cursor.remove_right
			check
				removed_detached: removed.left = Void and removed.right = Void and removed.is_wrapped
				item_preserved: removed.item = item_before
			end
		ensure
			modify (cursor, cursor.target)
		end

end
