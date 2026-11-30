class
	DOUBLY_LINKABLE_REMOVE_TAIL

feature -- Regression

	remove_tail (previous, tail: V_DOUBLY_LINKABLE [INTEGER])
		note
			explicit: wrapping
		require
			previous_wrapped: previous.is_wrapped
			tail_wrapped: tail.is_wrapped
			different_cells: previous /= tail
			tail_follows_previous: previous.right = tail
			at_tail: tail.right = Void
		do
			previous.remove_right
			check
				new_tail: previous.right = Void
				removed_isolated: tail.left = Void and tail.right = Void
			end
		ensure
			modify ([previous, tail])
		end

end
