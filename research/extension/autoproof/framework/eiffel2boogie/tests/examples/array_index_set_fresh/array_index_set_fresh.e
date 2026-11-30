class
	ARRAY_INDEX_SET_FRESH

feature -- Regression

	get_two_independent_intervals (values: V_ARRAY [INTEGER])
		note
			explicit: wrapping
		require
			array_wrapped: values.is_wrapped
		local
			first, second: V_INTEGER_INTERVAL
		do
			first := values.index_set
			second := values.index_set
			check independent_intervals: first /= second end
		ensure
			modify ([])
		end

end
