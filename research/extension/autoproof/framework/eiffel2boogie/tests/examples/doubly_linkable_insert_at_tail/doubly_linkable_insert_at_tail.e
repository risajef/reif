class
	DOUBLY_LINKABLE_INSERT_AT_TAIL

feature -- Regression

	append_cell (tail, incoming: V_DOUBLY_LINKABLE [INTEGER])
		note
			explicit: wrapping
		require
			tail_wrapped: tail.is_wrapped
			incoming_wrapped: incoming.is_wrapped
			different_cells: tail /= incoming
			at_tail: tail.right = Void
			incoming_isolated: incoming.left = Void and incoming.right = Void
		do
			tail.insert_right (incoming, incoming)
			check
				inserted: tail.right = incoming
				new_tail: incoming.right = Void
			end
		ensure
			modify ([tail, incoming])
		end

end
