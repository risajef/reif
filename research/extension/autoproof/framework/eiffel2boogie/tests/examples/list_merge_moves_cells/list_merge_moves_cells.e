class
	LIST_MERGE_MOVES_CELLS

feature -- Regression

	merge_moves_cell (cursor: V_LINKED_LIST_ITERATOR [INTEGER]; source: V_LINKED_LIST [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
			source_wrapped: source.is_wrapped
			distinct: source /= cursor.target
			before_target: cursor.index_ = 0
			empty_target: cursor.target.cells.is_empty
			one_source_cell: source.cells.count = 1
			target_observers_open: ∀ o: cursor.target.observers ¦ o /= cursor implies o.is_open
			source_observers_open: ∀ o: source.observers ¦ o.is_open
		local
			source_cells: MML_SEQUENCE [V_LINKABLE [INTEGER]]
		do
			source_cells := source.cells
			cursor.merge (source)
			check same_cell: cursor.target.cells = source_cells end
		ensure
			modify (cursor, cursor.target, source)
		end

end
