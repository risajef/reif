class
	DOUBLY_REMOVE_ALL_DETACHES_CELLS

feature -- Regression

	matching_cells (list: V_DOUBLY_LINKED_LIST [INTEGER])
		note
			explicit: wrapping
		require
			list_wrapped: list.is_wrapped
			observers_open: ∀ o: list.observers ¦ o.is_open
			four_items: list.sequence.count = 4 and list.cells.count = 4
			two_matches: list.sequence [1] = 7 and list.sequence [2] = 11 and
				list.sequence [3] = 7 and list.sequence [4] = 11
		local
			first_match, second_match: V_DOUBLY_LINKABLE [INTEGER]
		do
			check list.inv_only ("cells_exist") end
			first_match := list.cells [1]
			second_match := list.cells [3]
			list.remove_all (7)
			check first_detached: first_match.is_wrapped and first_match.left = Void and first_match.right = Void end
			check second_detached: second_match.is_wrapped and second_match.left = Void and second_match.right = Void end
			check items_preserved: first_match.item = 7 and second_match.item = 7 end
		ensure
			modify (list)
		end

end
