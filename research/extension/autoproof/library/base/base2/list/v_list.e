note
	description: "[
			Indexable containers, where elements can be inserted and removed at any position. 
			Indexing starts from 1.
		]"
	author: "Nadia Polikarpova"
	revised_by: "Alexander Kogtenkov"
	model: sequence, has_link_cells, releases_link_cells
	manual_inv: true
	false_guards: true

deferred class
	V_LIST [G]

inherit
	V_MUTABLE_SEQUENCE [G]
		redefine
			item,
			at,
			is_model_equal
		end

feature -- Access

	item alias "[]" (i: INTEGER): G
			-- Value at index `i'.
		deferred
		ensure then
			definition_sequence: Result = sequence [i]
		end

feature -- Measurement

	lower: INTEGER
			-- Lower bound of index interval.
		note
			status: nonvariant
		do
			check inv_only ("lower_definition") end
			Result := 1
		end

	count: INTEGER
			-- Number of elements.
		note
			status: nonvariant
		do
			check inv_only ("count_definition", "bag_definition") end
			Result := count_
		end

feature -- Iteration

	at (i: INTEGER): V_LIST_ITERATOR [G]
			-- New iterator pointing at position `i'.
		note
			status: impure
			explicit: contracts
		deferred
		ensure then
			index_definition_in_bounds: 0 <= i and i <= sequence.count + 1 implies Result.index_ = i
		end

feature -- Capacity

	cursor_capacity_limited: BOOLEAN
			-- Does this list reserve a 32-bit index for the after position?
		note
			explicit: contracts
		require
			reads ([])
		do
			Result := False
		end

feature -- Extension

	extend_front (v: G)
			-- Insert `v' at the front.
		require
			within_cursor_capacity: cursor_capacity_limited implies sequence.count + 1 < {INTEGER}.max_value
			observers_open: ∀ o: observers ¦ o.is_open
		deferred
		ensure
			sequence_effect: sequence ~ old sequence.prepended (v)
			modify_model ("sequence", Current)
		end

	extend_back (v: G)
			-- Insert `v' at the back.
		require
			within_cursor_capacity: cursor_capacity_limited implies sequence.count + 1 < {INTEGER}.max_value
			observers_open: ∀ o: observers ¦ o.is_open
		deferred
		ensure
			sequence_effect: sequence ~ old (sequence & v)
			modify_model ("sequence", Current)
		end

	extend_at (v: G; i: INTEGER)
			-- Insert `v' at position `i'.
		require
			within_cursor_capacity: cursor_capacity_limited implies sequence.count + 1 < {INTEGER}.max_value
			valid_index: 1 <= i and i <= sequence.count + 1
			observers_open: ∀ o: observers ¦ o.is_open
		deferred
		ensure
			sequence_effect: sequence ~ old sequence.extended_at (i, v)
			modify_model ("sequence", Current)
		end

	append (input: V_ITERATOR [G])
			-- Append sequence of values produced by `input'.
		note
			status: nonvariant
		require
			within_cursor_capacity: cursor_capacity_limited implies sequence.count + input.sequence.tail (input.index_).count < {INTEGER}.max_value
			not_current: input /= Current
			different_target: input.target /= Current
			input_target_wrapped: input.target.is_wrapped
			not_before: not input.before
			observers_open: ∀ o: observers ¦ o.is_open
		do
			from
			invariant
				is_wrapped and input.is_wrapped
				input.inv
				cursor_capacity_limited implies
					sequence.count + input.sequence.tail (input.index_).count < {INTEGER}.max_value
				input.index_.old_ <= input.index_
				input.index_ <= input.sequence.count + 1
				sequence ~ sequence.old_ + input.sequence.interval (input.index_.old_, input.index_ - 1)
			until
				input.after
			loop
				extend_back (input.item)
				input.forth
			variant
				input.sequence.count - input.index_
			end
		ensure
			sequence_effect: sequence ~ old (sequence + input.sequence.tail (input.index_))
			input_index_effect: input.index_ = input.sequence.count + 1
			modify_model ("sequence", Current)
			modify_model ("index_", input)
		end

	prepend (input: V_ITERATOR [G])
			-- Prepend sequence of values produced by `input'.
		require
			within_cursor_capacity: cursor_capacity_limited implies sequence.count + input.sequence.tail (input.index_).count < {INTEGER}.max_value
			not_current: input /= Current
			different_target: input.target /= Current
			input_target_wrapped: input.target.is_wrapped
			not_before: not input.before
			observers_open: ∀ o: observers ¦ o.is_open
		deferred
		ensure
			sequence_effect: sequence ~ old (input.sequence.tail (input.index_) + sequence)
			input_index_effect: input.index_ = input.sequence.count + 1
			observers_preserved: observers ~ old observers
			modify_model (["sequence", "observers"], Current)
			modify_model ("index_", input)
		end

	insert_at (input: V_ITERATOR [G]; i: INTEGER)
			-- Insert starting at position `i' sequence of values produced by `input'.
		require
			within_cursor_capacity: cursor_capacity_limited implies sequence.count + input.sequence.tail (input.index_).count < {INTEGER}.max_value
			valid_index: 1 <= i and i <= sequence.count + 1
			not_current: input /= Current
			different_target: input.target /= Current
			input_target_wrapped: input.target.is_wrapped
			not_before: not input.before
			observers_open: ∀ o: observers ¦ o.is_open
		deferred
		ensure
			sequence_effect: sequence ~ old (sequence.front (i - 1) + input.sequence.tail (input.index_) + sequence.tail (i))
			input_index_effect: input.index_ = input.sequence.count + 1
			observers_preserved: observers ~ old observers
			modify_model (["sequence", "observers"], Current)
			modify_model ("index_", input)
		end

feature -- Removal

	remove_front
			-- Remove first element.
		require
			not_empty: not is_empty
			observers_open: ∀ o: observers ¦ o.is_open
		deferred
		ensure
			sequence_effect: sequence ~ old sequence.but_first
			modify_model ("sequence", Current)
		end

	remove_back
			-- Remove last element.
		require
			not_empty: not is_empty
			observers_open: ∀ o: observers ¦ o.is_open
		deferred
		ensure
			sequence_effect: sequence ~ old sequence.but_last
			modify_model ("sequence", Current)
		end

	remove_at (i: INTEGER)
			-- Remove element at position `i'.
		require
			has_index: 1 <= i and i <= sequence.count
			observers_open: ∀ o: observers ¦ o.is_open
		deferred
		ensure
			sequence_effect: sequence ~ old sequence.removed_at (i)
			modify_model ("sequence", Current)
		end

	remove (v: G)
			-- Remove the first occurrence of `v'.
		note
			status: nonvariant
		require
			has: sequence.has (v)
			observers_open: ∀ o: observers ¦ o.is_open
		local
			i: V_LIST_ITERATOR [G]
		do
			i := new_cursor
			i.search_forth (v)
			i.remove
			check i.inv_only ("target_bag_constraint", "sequence_definition") end
			forget_iterator (i)
		ensure
			sequence_effect: ∃ j: 1 |..| sequence.count.old_ ¦
					sequence.old_ [j] = v and
					not sequence.old_.front (j - 1).has (v) and
					sequence ~ sequence.old_.removed_at (j)
			observers_restored: observers ~ old observers
			modify_model (["sequence", "observers"], Current)
		end

	remove_all (v: G)
			-- Remove all occurrences of `v'.
		note
			status: nonvariant
		require
			observers_open: ∀ o: observers ¦ o.is_open
		local
			i: V_LIST_ITERATOR [G]
			n_, j_: INTEGER
			original_cells: MML_SEQUENCE [V_CELL [G]]
			original_objects: MML_SEQUENCE [ANY]
			tracks_cells, tracks_release: BOOLEAN
		do
			check inv_only ("tracked_cell_ownership") end
			if has_link_cells then
				original_cells := cell_sequence
				original_objects := original_cells
				tracks_cells := not original_cells.is_empty and original_cells.count = sequence.count
				tracks_release := tracks_cells and releases_link_cells
			end
			from
				i := new_cursor
				i.search_forth (v)
			invariant
				is_wrapped and i.is_wrapped
				i.target = Current
				i.inv_only ("sequence_definition", "index_constraint", "target_bag_constraint")
				1 <= i.index_ and i.index_ <= sequence.count + 1
				not i.off implies i.item = v
				not sequence.front (i.index_ - 1).has (v)
				sequence.count + n_ = sequence.old_.count
				sequence.front (i.index_ - 1) = removed_all (sequence.old_.front (i.index_ + n_ - 1), v)
				∀ j: i.index_ |..| sequence.count ¦ sequence [j] = sequence.old_ [j + n_]
				tracks_cells implies has_link_cells
				tracks_cells implies cell_sequence.count = sequence.count
				tracks_release implies tracks_cells and releases_link_cells
				tracks_release implies not original_objects.has (i) and not original_objects.has (Current)
				tracks_cells implies original_objects = original_cells
				tracks_cells implies original_cells.count = sequence.old_.count
				tracks_cells implies
					cell_sequence.front (i.index_ - 1) =
					retained_cells (sequence.old_.front (i.index_ + n_ - 1),
						original_cells.front (i.index_ + n_ - 1), v)
				tracks_cells implies (∀ j: i.index_ |..| sequence.count ¦ cell_sequence [j] = original_cells [j + n_])
				tracks_release implies (∀ j: 1 |..| (i.index_ + n_ - 1) ¦
					sequence.old_ [j] = v implies
						(attached {V_DOUBLY_LINKABLE [G]} original_cells [j] as former and then
							former.is_detached and then former.item = v))
				n_ >= 0
				modify_model ("sequence", Current)
				modify_model (["index_", "sequence"], i)
			until
				i.after
			loop
				use_definition (removed_all (sequence.old_.front (i.index_ + n_), v))
				check sequence.old_.front (i.index_ + n_).but_last = sequence.old_.front (i.index_ + n_ - 1) end
				if tracks_cells then
					use_definition (retained_cells (sequence.old_.front (i.index_ + n_),
						original_cells.front (i.index_ + n_), v))
					check original_cells.front (i.index_ + n_).but_last =
						original_cells.front (i.index_ + n_ - 1) end
				end
				i.remove
				if tracks_release then
					check split_here:
						attached {V_DOUBLY_LINKABLE [G]} original_cells [i.index_ + n_] as former and then
							former.is_detached and then former.item = v
					end
				end
				check i.inv_only ("target_bag_constraint", "sequence_definition") end
				j_ := i.index_

				i.search_forth (v)

				check sequence.old_.front (i.index_ + n_) = sequence.old_.front (j_ + n_) + sequence.old_.interval (j_ + n_ + 1, i.index_ + n_) end
				check sequence.interval (j_, i.index_ - 1) = sequence.old_.interval (j_ + n_ + 1, i.index_ + n_) end
				lemma_removed_all_concat (sequence.old_.front (j_ + n_), sequence.old_.interval (j_ + n_ + 1, i.index_ + n_), v)
				if tracks_cells then
					check split_here: cell_sequence.front (j_ - 1) =
						retained_cells (sequence.old_.front (j_ + n_), original_cells.front (j_ + n_), v)
					end
					check original_cells.front (i.index_ + n_) =
						original_cells.front (j_ + n_) + original_cells.interval (j_ + n_ + 1, i.index_ + n_) end
					check cell_sequence.interval (j_, i.index_ - 1) =
						original_cells.interval (j_ + n_ + 1, i.index_ + n_) end
					lemma_retained_cells_concat (sequence.old_.front (j_ + n_), original_cells.front (j_ + n_),
						sequence.old_.interval (j_ + n_ + 1, i.index_ + n_),
						original_cells.interval (j_ + n_ + 1, i.index_ + n_), v)
				end
				n_ := n_ + 1
			variant
				i.sequence.count - i.index_
			end
			bag.old_.lemma_remove_all (v)
			check split_here: tracks_release implies (∀ j: 1 |..| original_cells.count ¦
				sequence.old_ [j] = v implies
					(attached {V_DOUBLY_LINKABLE [G]} original_cells [j] as former and then
							former.is_detached and then former.item = v)) end
			forget_iterator (i)
		ensure
			sequence_effect: sequence ~ removed_all (old sequence, v)
			cells_effect:
				old has_link_cells and then old cell_sequence.count = old sequence.count and then
					not old cell_sequence.is_empty implies
						cell_sequence ~ retained_cells (old sequence, old cell_sequence, v)
			removed_cells_released:
				old releases_link_cells and then old has_link_cells and then old cell_sequence.count = old sequence.count and then
					not old cell_sequence.is_empty implies
						(∀ j: 1 |..| old sequence.count ¦ (old sequence) [j] = v implies
							(attached {V_DOUBLY_LINKABLE [G]} (old cell_sequence) [j] as former and then
								former.is_detached and then former.item = v))
			observers_restored: observers ~ old observers
			modify_model (["sequence", "observers"], Current)
		end

	wipe_out
			-- Remove all elements.
		require
			observers_open: ∀ o: observers ¦ o.is_open
		deferred
		ensure
			sequence_effect: sequence.is_empty
			modify_model ("sequence", Current)
		end

feature {V_LIST, V_LIST_ITERATOR} -- Implementation

	count_: INTEGER
			-- Number of elements.

feature -- Specification

	releases_link_cells: BOOLEAN
			-- Does cursor removal detach doubly linked cells?
		note
			status: ghost
		attribute
		end

	has_link_cells: BOOLEAN
			-- Does this implementation track the identities of link cells?
		note
			status: ghost
		attribute
		end

	cell_sequence: MML_SEQUENCE [V_CELL [G]]
			-- Cells in list order when the implementation records their identities.
		note
			status: ghost
		attribute
			check is_executable: False then end
		end

	is_model_equal (other: like Current): BOOLEAN
			-- Is the abstract state of `Current' equal to that of `other'?
		note
			status: ghost, functional, nonvariant
		do
			Result := sequence ~ other.sequence
		end

	removed_all (s: like sequence; x: G): like sequence
			-- Sequence `s' with all occurrences of `x' removed.
		note
			status: ghost, functional, nonvariant, static, opaque
		require
			reads ([])
		do
			Result := if s.is_empty then s else
					if s.last = x then removed_all (s.but_last, x) else removed_all (s.but_last, x) & s.last end end
		ensure
			not Result.has (x)
			not s.has (x) implies Result = s
		end

	lemma_removed_all_step (s: like sequence; x: G)
			-- Filtering a nonempty sequence retains its last element exactly when it differs from `x'.
		note
			status: lemma, static
		require
			not_empty: not s.is_empty
		do
			use_definition (removed_all (s, x))
		ensure
			last_removed: s.last = x implies removed_all (s, x) = removed_all (s.but_last, x)
			last_retained: s.last /= x implies removed_all (s, x) = removed_all (s.but_last, x) & s.last
		end

	lemma_removed_all_concat (s1, s2: like sequence; x: G)
			-- `removed_all' distributes over sequence concatenation.
		note
			status: lemma, static
		do
			use_definition (removed_all (s2, x))
			if not s2.is_empty then
				check (s1 + s2).but_last = s1 + s2.but_last end
				lemma_removed_all_concat (s1, s2.but_last, x)
				use_definition (removed_all (s1 + s2, x))
			else
				check s1 + s2 = s1 end
			end
		ensure
			removed_all (s1 + s2, x) = removed_all (s1, x) + removed_all (s2, x)
		end

	retained_cells (values: like sequence; links: MML_SEQUENCE [V_CELL [G]]; v: G): MML_SEQUENCE [V_CELL [G]]
			-- Cells at positions whose corresponding value differs from `v', in their original order.
		note
			status: ghost, functional, nonvariant, static, opaque
		require
			reads ([])
			aligned: values.count = links.count
		do
			Result := if links.is_empty then
				links
			elseif values.last = v then
				retained_cells (values.but_last, links.but_last, v)
			else
				retained_cells (values.but_last, links.but_last, v) & links.last
			end
		ensure
			no_match: not values.has (v) implies Result = links
		end

	lemma_retained_cells_concat (first_values: like sequence; first_links: MML_SEQUENCE [V_CELL [G]];
			second_values: like sequence; second_links: MML_SEQUENCE [V_CELL [G]]; v: G)
			-- Filtering the concatenation is equivalent to filtering each part in order.
		note
			status: lemma, static
		require
			first_aligned: first_values.count = first_links.count
			second_aligned: second_values.count = second_links.count
		do
			use_definition (retained_cells (second_values, second_links, v))
			if not second_links.is_empty then
				check
					values_split: (first_values + second_values).but_last = first_values + second_values.but_last
					links_split: (first_links + second_links).but_last = first_links + second_links.but_last
				end
				lemma_retained_cells_concat (first_values, first_links, second_values.but_last, second_links.but_last, v)
				use_definition (retained_cells (first_values + second_values, first_links + second_links, v))
			else
				check first_values + second_values = first_values and first_links + second_links = first_links end
			end
		ensure
			retained_cells (first_values + second_values, first_links + second_links, v) =
				retained_cells (first_values, first_links, v) + retained_cells (second_values, second_links, v)
		end

	lemma_concatenated_values (first_cells, second_cells: MML_SEQUENCE [V_CELL [G]]; first_values, second_values: like sequence)
			-- The values of two cell sequences are preserved when concatenated.
		note
			status: lemma, static
		require
			first_cells_exist: first_cells.non_void
			second_cells_exist: second_cells.non_void
			first_count: first_values.count = first_cells.count
			second_count: second_values.count = second_cells.count
			first_matches: ∀ i: 1 |..| first_cells.count ¦ first_values [i] = first_cells [i].item
			second_matches: ∀ i: 1 |..| second_cells.count ¦ second_values [i] = second_cells [i].item
		do
		ensure
			combined_count: (first_values + second_values).count = (first_cells + second_cells).count
			combined_matches: ∀ i: 1 |..| (first_cells + second_cells).count ¦
				(first_values + second_values) [i] = (first_cells + second_cells) [i].item
		end

invariant
	tracked_cell_ownership: has_link_cells and releases_link_cells implies owns = cell_sequence.range
	lower_definition: lower_ = 1
	count_definition: count_ = sequence.count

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
