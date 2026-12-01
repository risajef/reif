class
	DOUBLY_LINKABLE_SEGMENT_OVERLAP

feature

	reject_overlapping_segment (front, middle, successor, back: V_DOUBLY_LINKABLE [INTEGER])
		note
			explicit: wrapping
		require
			front_wrapped: front.is_wrapped
			middle_wrapped: middle.is_wrapped
			successor_wrapped: successor.is_wrapped
			back_wrapped: back.is_wrapped
			distinct_cells: front /= middle and front /= successor and front /= back and middle /= successor and middle /= back and successor /= back
			from_head: front.left = Void and front.right = middle
			through_middle: middle.right = successor and successor.right = back
			to_tail: back.right = Void
		do
			front.lemma_reaches_right (create {MML_SEQUENCE [V_DOUBLY_LINKABLE [INTEGER]]}.singleton (front) & middle & successor & back)
			middle.insert_right (front, back)
		ensure
			modify ([front, middle, successor, back])
		end

end
