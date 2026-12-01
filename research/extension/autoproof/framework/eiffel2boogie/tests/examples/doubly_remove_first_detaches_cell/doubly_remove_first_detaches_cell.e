class
	DOUBLY_REMOVE_FIRST_DETACHES_CELL

feature -- Regression

	first_matching_cell (list: V_DOUBLY_LINKED_LIST [INTEGER])
		note
			explicit: wrapping
		require
			list_wrapped: list.is_wrapped
			observers_open: ∀ o: list.observers ¦ o.is_open
			three_items: list.sequence.count = 3 and list.cells.count = 3
			two_matches: list.sequence [1] = 7 and list.sequence [2] = 8 and list.sequence [3] = 7
		local
			former_cell: V_DOUBLY_LINKABLE [INTEGER]
		do
			check list.inv_only ("cells_exist") end
			former_cell := list.cells [1]
			list.remove (7)
			check removed_cell_detached:
				former_cell.is_wrapped and former_cell.left = Void and former_cell.right = Void
			end
			check removed_item_preserved: former_cell.item = 7 end
		ensure
			modify (list)
		end

end
