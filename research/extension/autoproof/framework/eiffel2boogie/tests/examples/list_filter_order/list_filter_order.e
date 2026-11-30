class
	LIST_FILTER_ORDER

feature -- Regression

	filter_keeps_order (items: V_LIST [INTEGER])
		note
			explicit: wrapping
		require
			wrapped: items.is_wrapped
			observers_open: ∀ o: items.observers ¦ o.is_open
			four_items: items.sequence.count = 4
			first: items.sequence [1] = 3
			second: items.sequence [2] = 1
			third: items.sequence [3] = 4
			fourth: items.sequence [4] = 1
		local
			original: MML_SEQUENCE [INTEGER]
		do
			original := items.sequence
			items.lemma_removed_all_step (original, 1)
			items.lemma_removed_all_step (original.front (3), 1)
			items.lemma_removed_all_step (original.front (2), 1)
			items.remove_all (1)
			check kept_values: items.sequence.count = 2 and then items.sequence [1] = 3 and then items.sequence [2] = 4 end
		ensure
			modify (items)
		end

end
