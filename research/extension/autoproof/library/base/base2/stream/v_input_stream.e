note
	description: "Streams that provide values one by one."
	author: "Nadia Polikarpova"
	revised_by: "Alexander Kogtenkov"
	model: box
	manual_inv: true
	false_guards: true

deferred class
	V_INPUT_STREAM [G]

feature -- Access

	item: G
			-- Item at current position.
		require
			subjects_closed: ∀ s: subjects ¦ s.closed
			not_off: not off
		deferred
		ensure
			definition: Result = box.any_item
		end

feature -- Status report

	off: BOOLEAN
			-- Is current position off scope?
		require
			subjects_closed: ∀ s: subjects ¦ s.closed
		deferred
		ensure
			definition: Result = box.is_empty
		end

feature -- Cursor movement

	forth
			-- Move one position forward.
		require
			subjects_closed: ∀ s: subjects ¦ s.closed
			not_off: not off
		deferred
		ensure
			remaining_step: has_finite_input implies remaining_input = old (remaining_input.but_first)
			modify_model (["box"], Current)
		end

	search (v: G)
			-- Move to the first occurrence of `v' at or after current position.
			-- If `v' does not occur, move `after'.
			-- (Use reference equality.)
		note
			status: nonvariant
		require
			subjects_closed: ∀ s: subjects ¦ s.is_wrapped
		do
			check inv_only ("finite_current_item", "finite_off") end
			from
			invariant
				decreases ([])
				is_wrapped
				inv_only ("finite_current_item", "finite_off")
				∀ s: subjects ¦ s.is_wrapped
				has_finite_input and not box.old_.is_empty implies
					remaining_input.count <= remaining_input.old_.count and then
					remaining_input = remaining_input.old_.tail (remaining_input.old_.count - remaining_input.count + 1) and then
					(∀ j: 1 |..| (remaining_input.old_.count - remaining_input.count) ¦ remaining_input.old_ [j] /= v)
			until
				off or else item = v
			loop
				forth
			end
		ensure
			box_effect: box.is_empty or else box.any_item = v
			remaining_suffix: has_finite_input and not old box.is_empty implies
				remaining_input.count <= old remaining_input.count and then
				remaining_input = (old remaining_input).tail (old remaining_input.count - remaining_input.count + 1)
			skipped_no_matches: has_finite_input and not old box.is_empty implies
				(∀ j: 1 |..| (old remaining_input.count - remaining_input.count) ¦ (old remaining_input) [j] /= v)
			modify_model (["box"], Current)
		end

feature -- Specification

	has_finite_input: BOOLEAN
			-- Does `remaining_input' describe all values left to read?
			-- Descendants with a finite model can enable it.
		note
			status: ghost
			explicit: contracts
		require
			reads ([])
		do
			Result := False
		end

	remaining_input: MML_SEQUENCE [G]
			-- Current item and subsequent items, when `has_finite_input'.
		note
			status: ghost
			explicit: contracts
		require
			reads (Current)
		do
			Result := {MML_SEQUENCE [G]}.empty_sequence
		end

	box: MML_SET [G]
			-- Current element in the stream.
		note
			status: ghost
		attribute
			check is_executable: False then end
		end

invariant
	box_count_constraint: box.count <= 1
	finite_current_item: has_finite_input and not box.is_empty implies
		not remaining_input.is_empty and then remaining_input.first = box.any_item
	finite_off: has_finite_input and box.is_empty implies remaining_input.is_empty
	no_observers: observers ~ create {MML_SET [ANY]}

note
	copyright: "Copyright (c) 1984-2021, Eiffel Software and others"
	license: "Eiffel Forum License v2 (see http://www.eiffel.com/licensing/forum.txt)"
	source: "[
			Eiffel Software
			5949 Hollister Ave., Goleta, CA 93117 USA
			Telephone 805-685-1006, Fax 805-685-6869
			Website http://www.eiffel.com
			Customer support http://support.eiffel.com
		]"

end
