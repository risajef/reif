class
	DOUBLY_LINKABLE_SEGMENT_INSERTION

feature

	reject_disconnected_endpoints (cell, front, back, successor: V_DOUBLY_LINKABLE [INTEGER])
		note
			explicit: wrapping
		require
			cell_wrapped: cell.is_wrapped
			front_wrapped: front.is_wrapped
			back_wrapped: back.is_wrapped
			different_cells: cell /= front and cell /= back and front /= back
			existing_successor: cell.right = successor
			successor_wrapped: successor.is_wrapped
			distinct_successor: successor /= cell and successor /= front and successor /= back
			front_isolated: front.left = Void and front.right = Void
			back_isolated: back.left = Void and back.right = Void
		local
			segment: MML_SEQUENCE [V_DOUBLY_LINKABLE [INTEGER]]
		do
			create segment.singleton (front)
			front.lemma_disjoint_segment (segment, cell, successor)
			cell.insert_right (front, back)
		ensure
			modify ([cell, front, back, successor])
		end

	insert_connected_segment (cell, front, back, successor: V_DOUBLY_LINKABLE [INTEGER])
		note
			explicit: wrapping
		require
			cell_wrapped: cell.is_wrapped
			front_wrapped: front.is_wrapped
			back_wrapped: back.is_wrapped
			different_cells: cell /= front and cell /= back and front /= back
			existing_successor: cell.right = successor
			successor_wrapped: successor.is_wrapped
			distinct_successor: successor /= cell and successor /= front and successor /= back
			segment_start: front.left = Void and front.right = back
			segment_end: back.right = Void
		local
			segment: MML_SEQUENCE [V_DOUBLY_LINKABLE [INTEGER]]
		do
			create segment.singleton (front)
			segment := segment & back
			front.lemma_disjoint_segment (segment, cell, successor)
			cell.insert_right (front, back)
			check segment_inserted: cell.right = front and front.right = back and back.right = successor end
		ensure
			modify ([cell, front, back, successor])
		end

end
