note
	description: "Cells that can be linked to two neighbour cells."
	author: "Nadia Polikarpova"
	revised_by: "Alexander Kogtenkov"
	model: item, left, right

frozen class
	V_DOUBLY_LINKABLE [G]

inherit
	V_CELL [G]

create
	put

feature -- Access

	right: detachable V_DOUBLY_LINKABLE [G]
			-- Next cell.
		note
			guard: not_right
		attribute
		end

	left: detachable V_DOUBLY_LINKABLE [G]
			-- Previous cell.
		note
			guard: not_left
		attribute
		end

	frozen is_detached: BOOLEAN
			-- Is the cell wrapped and unlinked from both neighbors?
		note
			status: ghost, inv_unfriendly
			explicit: contracts
		require
			reads (Current)
		do
			Result := is_wrapped and then left = Void and then right = Void
		ensure
			definition: Result = (is_wrapped and then left = Void and then right = Void)
		end

feature -- Replacement

	connect_right (cell: V_DOUBLY_LINKABLE [G])
			-- Connect current list segment to the segment beginning with `cell'.
		note
			explicit: contracts
		require
			different: cell /= Current
			wrapped: is_wrapped
			cell_wrapped: cell.is_wrapped
			segment_end: right = Void
			segment_start: cell.left = Void
		do
			cell.unwrap
			put_right (cell)
			cell.put_left (Current)
			cell.wrap
		ensure
			wrapped: is_wrapped
			cell_wrapped: cell.is_wrapped
			connected: right = cell
			modify_model (["right", "subjects", "observers"], Current)
			modify_model (["left", "subjects", "observers"], cell)
		end

	insert_right (front, back: V_DOUBLY_LINKABLE [G])
			-- Insert a list segment `front'-`back' to the right of current cell.
		note
			explicit: contracts, wrapping
		require
			wrapped: is_wrapped
			front_wrapped: front.is_wrapped
			back_wrapped: back.is_wrapped
			right_wrapped: attached right as r implies r.is_wrapped
			segment_start: front.left = Void
			segment_end: back.right = Void
			detached_segment: front /= Current and back /= Current and back /= right
			connected_segment: front.reaches_right (back)
			receiver_outside_segment: front = back or else not front.reaches_right (Current)
			successor_outside_segment: front = back or else
				(attached right as successor implies not front.reaches_right (successor))
		do
			unwrap_all (
				create {MML_SET [ANY]}
					& Current
						-- if right is Void, then we put Current again as a no-op
						-- because we just added Current before
					& if attached right as r then r else Current end
					& front
					& back
			)
			if attached right as attached_right then
				back.put_right (attached_right)
				attached_right.put_left (back)
			end
			put_right (front)
			front.put_left (Current)
			wrap_all (
				create {MML_SET [ANY]}
					& Current
						-- if back_right is Void, then we put Current again as a no-op
						-- because we just added Current before
					& if attached back.right as back_right then back_right else Current end
					& front
					& back
			)
		ensure
			front_connected_and_wrapped: right = front
			back_connected: back.right = old right
			wrapped: is_wrapped
			front_wrapped: front.is_wrapped
			back_wrapped: back.is_wrapped
			right_wrapped: attached old right as old_right implies old_right.is_wrapped
			modify_model (["right", "subjects", "observers"], [Current, back])
			modify_model (["left", "subjects", "observers"],
				[front, if attached right as successor then successor else front end])
		end

	remove_right
			-- Remove the cell to the right of current cell.
		note
			explicit: contracts, wrapping
		require
			wrapped: is_wrapped
			right_wrapped: attached right as r and then r /= Current and then r.is_wrapped
			next_wrapped: attached right as current_right and then
				attached current_right.right as right_right implies right_right.is_wrapped
		local
			affected: MML_SET [ANY]
		do
			if attached right as removed then
				affected := create {MML_SET [ANY]}.singleton (Current) & removed
				if attached removed.right as successor then
					affected := affected & successor
					unwrap_all (affected)
					removed.put_right (Void)
					removed.put_left (Void)
					put_right (successor)
					successor.put_left (Current)
				else
					unwrap_all (affected)
					removed.put_left (Void)
					put_right (Void)
				end
				wrap_all (affected)
			end
		ensure
			right_set: right = old (if attached right as r then r.right else Void end)
			removed_detached: attached old right as r implies r.left = Void and r.right = Void
			wrapped: is_wrapped
			right_wrapped: attached right as r implies r.is_wrapped
			removed_wrapped: attached old right as r implies r.is_wrapped
			modify_model (["right", "subjects", "observers"], Current)
			modify_model (["left", "subjects", "observers"],
				if attached right as r and then attached r.right as successor then successor else right end)
			modify_field ("closed",
				[Current, if attached right as r and then attached r.right as successor then successor else Current end])
			modify_field (["left", "right", "subjects", "observers", "closed"], right)
		end

feature {V_DOUBLY_LINKABLE, V_DOUBLY_LINKED_LIST} -- Replacement

	put_right (cell: detachable V_DOUBLY_LINKABLE [G])
			-- Replace `right' with `cell'.
		require
			open: is_open
			right_open: attached right as r implies r.is_open
			inv_only ("subjects_definition", "observers_definition")
		do
			right := cell
			set_subjects
				(if attached left as c then create {MML_SET [ANY]}.singleton (c) else create {MML_SET [ANY]} end +
				if attached right as c then create {MML_SET [ANY]}.singleton (c) else create {MML_SET [ANY]} end)
			set_observers (subjects)
		ensure
			right_effect: right = cell
			inv_only ("subjects_definition", "observers_definition")
			modify_field (["right", "subjects", "observers"], Current)
		end

	put_left (cell: detachable V_DOUBLY_LINKABLE [G])
			-- Replace `left' with `cell'.
		require
			open: is_open
			left_open: attached left as l implies l.is_open
			inv_only ("subjects_definition", "observers_definition")
		do
			left := cell
			set_subjects
				(if attached left as c then create {MML_SET [ANY]}.singleton (c) else create {MML_SET [ANY]} end +
				if attached right as c then create {MML_SET [ANY]}.singleton (c) else create {MML_SET [ANY]} end)
			set_observers (subjects)
		ensure
			left_effect: left = cell
			inv_only ("subjects_definition", "observers_definition")
			modify_field (["left", "subjects", "observers"], Current)
		end

feature -- Segment queries

	reaches_right (last: V_DOUBLY_LINKABLE [G]): BOOLEAN
			-- Can 'last' be reached by following the right links from Current?
		require
			reads (universe)
		local
			next: detachable V_DOUBLY_LINKABLE [G]
			hops: INTEGER
		do
			from
				next := Current
				hops := {INTEGER}.max_value
			invariant
				0 <= hops
				reaches_right_within (Current, last, {INTEGER}.max_value) = reaches_right_within (next, last, hops)
			until
				next = last or next = Void or hops = 0
			loop
				if attached next as current_cell then
					next := current_cell.right
					hops := hops - 1
				end
			variant
				hops
			end
			Result := next = last
		ensure
			definition: Result = reaches_right_within (Current, last, {INTEGER}.max_value)
		end

feature -- Segment specification

	lemma_reaches_right (segment: MML_SEQUENCE [V_DOUBLY_LINKABLE [G]])
			-- A nonempty sequence of adjacent cells gives a path from Current to its last cell.
		note
			status: ghost
			explicit: wrapping
		require
			nonempty_segment: not segment.is_empty
			bounded_segment: segment.count <= {INTEGER}.max_value
			starts_here: segment.first = Current
			attached_cells: segment.non_void
			last_closed: segment.last.closed
			linked: ∀ j: 1 |..| (segment.count - 1) ¦ segment [j].right = segment [j + 1]
			reads (universe)
		local
			i: INTEGER
		do
			from
				i := segment.count
			invariant
				in_domain: 1 <= i and i <= segment.count
				path_from_i: reaches_right_within (segment [i], segment.last, {INTEGER}.max_value - (i - 1))
			until
				i = 1
			loop
				check adjacent: segment [i - 1].right = segment [i] end
				i := i - 1
			variant
				i - 1
			end
		ensure
			reachable_last: reaches_right (segment.last)
			modify ([])
		end

	lemma_disjoint_segment (segment: MML_SEQUENCE [V_DOUBLY_LINKABLE [G]]; receiver, successor: V_DOUBLY_LINKABLE [G])
			-- The complete right path recorded by 'segment' reaches its last cell and excludes the splice neighbors.
		note
			status: ghost
			explicit: wrapping
		require
			nonempty_segment: not segment.is_empty
			bounded_segment: segment.count <= {INTEGER}.max_value
			starts_here: segment.first = Current
			attached_cells: segment.non_void
			last_closed: segment.last.closed
			ends_at_tail: segment.last.right = Void
			linked: ∀ j: 1 |..| (segment.count - 1) ¦ segment [j].right = segment [j + 1]
			neighbors_closed: receiver.closed and successor.closed
			neighbors_outside: not segment.has (receiver) and not segment.has (successor)
			reads (universe)
		local
			i, hops: INTEGER
		do
			from
				i := segment.count
				hops := {INTEGER}.max_value - (i - 1)
				check not reaches_right_within (Void, receiver, hops - 1) end
				check not reaches_right_within (Void, successor, hops - 1) end
			invariant
				in_domain: 1 <= i and i <= segment.count
				hops_left: hops = {INTEGER}.max_value - (i - 1)
				reachable_from_suffix: reaches_right_within (segment [i], segment.last, hops)
				receiver_excluded: not reaches_right_within (segment [i], receiver, hops)
				successor_excluded: not reaches_right_within (segment [i], successor, hops)
			until
				i = 1
			loop
				check adjacent: segment [i - 1].right = segment [i] end
				i := i - 1
				hops := hops + 1
			variant
				i - 1
			end
		ensure
			reachable_last: reaches_right (segment.last)
			receiver_unreachable: not reaches_right (receiver)
			successor_unreachable: not reaches_right (successor)
			modify ([])
		end

feature {NONE} -- Segment specification

	reaches_right_within (first: detachable V_DOUBLY_LINKABLE [G]; last: V_DOUBLY_LINKABLE [G]; hops: INTEGER): BOOLEAN
			-- Does the right path from 'first' contain 'last' within 'hops' links?
		note
			status: functional, ghost, static
		require
			nonnegative_hops: 0 <= hops
			reads (universe)
			decreases (hops)
		do
			Result := first = last or else (hops > 0 and then attached first as initial and then
				reaches_right_within (initial.right, last, hops - 1))
		end

feature -- Specification

	not_left (new_left: V_DOUBLY_LINKABLE [G]; o: ANY): BOOLEAN
			-- Is `o' different from `left'?
		note
			status: functional, ghost
		do
			Result := o /= left
		end

	not_right (new_right: V_DOUBLY_LINKABLE [G]; o: ANY): BOOLEAN
			-- Is `o' different from `right'?
		note
			status: functional, ghost
		do
			Result := o /= right
		end

invariant
	subjects_definition: subjects =
		if attached left as c then create {MML_SET [ANY]}.singleton (c) else create {MML_SET [ANY]} end +
		if attached right as c then create {MML_SET [ANY]}.singleton (c) else create {MML_SET [ANY]} end
	observers_definition: observers = subjects
	left_consistent: attached left as l implies l.right = Current
	right_consistent: attached right as r implies r.left = Current

note
	explicit: subjects, observers
	copyright: "Copyright (c) 1984-2018, Eiffel Software and others"
	license: "Eiffel Forum License v2 (see http://www.eiffel.com/licensing/forum.txt)"
	source: "[
			Eiffel Software
			5949 Hollister Ave., Goleta, CA 93117 USA
			Telephone 805-685-1006, Fax 805-685-6869
			Website http://www.eiffel.com
			Customer support http://support.eiffel.com
		]"
end
