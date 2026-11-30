class
	LINKED_COPY_CELL_IDENTITY

feature -- Regression

	singly (destination, source: V_LINKED_LIST [INTEGER])
		note
			explicit: wrapping
		require
			destination_wrapped: destination.is_wrapped
			source_wrapped: source.is_wrapped
			one_source_cell: source.cells.count = 1
			observers_open: ∀ o: destination.observers ¦ o.is_open
		local
			original_cells: MML_SEQUENCE [V_LINKABLE [INTEGER]]
		do
			original_cells := destination.cells
			destination.copy_ (source)
			if destination = source then
				check self_copy_preserves_cells: destination.cells ~ original_cells end
			else
				check copied_cell_fresh: destination.cells [1].is_fresh end
			end
		ensure
			modify ([destination, source])
		end

	doubly (destination, source: V_DOUBLY_LINKED_LIST [INTEGER])
		note
			explicit: wrapping
		require
			destination_wrapped: destination.is_wrapped
			source_wrapped: source.is_wrapped
			one_source_cell: source.cells.count = 1
			observers_open: ∀ o: destination.observers ¦ o.is_open
		local
			original_cells: MML_SEQUENCE [V_DOUBLY_LINKABLE [INTEGER]]
		do
			original_cells := destination.cells
			destination.copy_ (source)
			if destination = source then
				check self_copy_preserves_cells: destination.cells ~ original_cells end
			else
				check copied_cell_fresh: destination.cells [1].is_fresh end
			end
		ensure
			modify ([destination, source])
		end

end
