class
	ITERATOR_AFTER_POSITION

feature -- Regression

	past_last (cursor: V_ITERATOR [INTEGER])
		note
			explicit: wrapping
		require
			cursor_wrapped: cursor.is_wrapped
			target_wrapped: cursor.target.is_wrapped
		do
			if cursor.after then
				check past_last: cursor.index_ = cursor.sequence.count + 1 end
			end
		ensure
			modify ([])
		end

end
