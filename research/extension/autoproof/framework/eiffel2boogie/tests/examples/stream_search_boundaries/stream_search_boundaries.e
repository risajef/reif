class
	STREAM_SEARCH_BOUNDARIES

feature -- Regression

	search_from_before (input: V_INPUT_STREAM [INTEGER])
		note
			explicit: wrapping
		require
			input_wrapped: input.is_wrapped
			subjects_wrapped: ∀ s: input.subjects ¦ s.is_wrapped
			finite: input.has_finite_input
			off: input.box.is_empty
			one_item: input.searchable_input.count = 1 and then input.searchable_input [1] = 7
		do
			input.search (7)
			check input.inv_only ("finite_off") end
			check found: not input.box.is_empty and then input.box.any_item = 7 end
		ensure
			modify (input)
		end

	search_from_after (input: V_INPUT_STREAM [INTEGER])
		note
			explicit: wrapping
		require
			input_wrapped: input.is_wrapped
			subjects_wrapped: ∀ s: input.subjects ¦ s.is_wrapped
			finite: input.has_finite_input
			off: input.box.is_empty
			no_input_left: input.searchable_input.is_empty
		do
			input.search (7)
			check input.inv_only ("finite_current_item") end
			check still_exhausted: input.box.is_empty end
		ensure
			modify (input)
		end

end
