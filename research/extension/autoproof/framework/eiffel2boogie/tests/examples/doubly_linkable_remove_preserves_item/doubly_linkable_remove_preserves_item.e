class
	DOUBLY_LINKABLE_REMOVE_PRESERVES_ITEM

feature -- Regression

	preserve_item (previous, tail: V_DOUBLY_LINKABLE [INTEGER])
		note
			explicit: wrapping
		require
			previous_wrapped: previous.is_wrapped
			tail_wrapped: tail.is_wrapped
			different_cells: previous /= tail
			tail_follows_previous: previous.right = tail
			at_tail: tail.right = Void
		local
			item_before: INTEGER
		do
			item_before := tail.item
			previous.remove_right
			check
				new_tail: previous.right = Void
				item_preserved: tail.item = item_before
			end
		ensure
			modify ([previous, tail])
		end

end
